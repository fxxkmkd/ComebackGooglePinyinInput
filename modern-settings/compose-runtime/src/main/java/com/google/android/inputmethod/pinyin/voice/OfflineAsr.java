package com.google.android.inputmethod.pinyin.voice;

import android.content.Context;
import android.os.Handler;
import android.os.Looper;

import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.zip.GZIPInputStream;

/** All native operations run on one thread, including delayed teardown. */
final class OfflineAsr {
    private static final Handler MAIN = new Handler(Looper.getMainLooper());
    private static final ExecutorService WORKER = Executors.newSingleThreadExecutor();
    private static long model;
    private static int openStreams;
    private static final Runnable RELEASE = () -> WORKER.execute(() -> {
        if (openStreams != 0) return;
        if (model != 0) unload(model);
        model = 0;
    });

    private static native long load(String asr, String vad);
    private static native long openStream(long model, boolean traditional);
    private static native byte[] push(long stream, short[] samples, int count);
    private static native byte[] finish(long stream);
    private static native void closeStream(long stream);
    private static native void unload(long model);

    interface Callback {
        void result(String text, boolean complete);
    }

    // Start preparing weights during recording, without delaying microphone startup.
    static void prepare(Context context) {
        MAIN.removeCallbacks(RELEASE);
        WORKER.execute(() -> {
            if (model != 0) return;
            try {
                System.loadLibrary("voice_tinyasr");
                String asr = extract(context, "zh.tzf", 49852403,
                        "77e634e6b16298862169df056b9f279dc9d4fd13f982eccc4f690c86a35e1bdd");
                String vad = extract(context, "silero_vad.onnx", 2204103,
                        "f6f4407b41e05e277e7f5cfd9b9ae957b1dfe763c6076a934734c0b448e09b31");
                model = load(asr, vad);
            } catch (IOException | RuntimeException | LinkageError | NoSuchAlgorithmException ignored) {
                model = 0;
            }
        });
    }

    static void releaseLater() {
        MAIN.removeCallbacks(RELEASE);
        MAIN.postDelayed(RELEASE, 45000);
    }

    /** Enqueue blocks from the mic thread. Only WORKER accesses native state. */
    static final class Stream {
        private final Callback callback;
        private final Transcript transcript = new Transcript();
        private long handle;
        private volatile boolean cancelled;
        private String last = "";

        Stream(Context context, boolean traditional, Callback callback) {
            this.callback = callback;
            prepare(context);
            WORKER.execute(() -> {
                if (cancelled) return;
                try {
                    if (model != 0) handle = openStream(model, traditional);
                    if (handle != 0) openStreams++;
                    else fail();
                } catch (RuntimeException | LinkageError e) {
                    fail();
                }
            });
        }

        // Ownership of this block transfers to the worker until it is cleared.
        void offer(short[] samples, int count) {
            WORKER.execute(() -> {
                try {
                    if (cancelled || handle == 0) return;
                    String next = transcript.accept(push(handle, samples, count), false);
                    if (!next.equals(last)) {
                        last = next;
                        MAIN.post(() -> {
                            if (!cancelled) callback.result(next, false);
                        });
                    }
                } catch (JSONException | IOException | RuntimeException | LinkageError e) {
                    fail();
                } finally {
                    java.util.Arrays.fill(samples, (short) 0);
                }
            });
        }

        void complete() {
            WORKER.execute(() -> {
                if (cancelled || handle == 0) return;
                try {
                    String answer = transcript.accept(finish(handle), true);
                    MAIN.post(() -> {
                        if (!cancelled) callback.result(answer, true);
                    });
                } catch (JSONException | IOException | RuntimeException | LinkageError e) {
                    fail();
                } finally {
                    close();
                }
            });
        }

        private void fail() {
            close();
            MAIN.post(() -> {
                if (!cancelled) callback.result(null, true);
            });
        }

        private void close() {
            if (handle == 0) return;
            closeStream(handle);
            handle = 0;
            openStreams--;
        }

        void cancel() {
            cancelled = true;
            WORKER.execute(this::close);
            releaseLater();
        }
    }

    // Keep committed phrases internal until release, so swiping up can still
    // retract the entire utterance, including words before a long pause.
    static final class Transcript {
        private final StringBuilder stable = new StringBuilder();
        private String partial = "";

        String accept(byte[] json, boolean complete) throws JSONException, IOException {
            if (json == null) throw new IOException("Invalid streaming response");
            JSONArray events = new JSONArray(new String(json, StandardCharsets.UTF_8));
            for (int i = 0; i < events.length(); ++i) {
                JSONObject event = events.getJSONObject(i);
                String type = event.getString("type");
                if ("commit".equals(type) || "replace".equals(type)) {
                    if ("replace".equals(type)) stable.setLength(0);
                    append(stable, event.getJSONArray("words"));
                    partial = "";
                } else if ("partial".equals(type)) {
                    StringBuilder pending = new StringBuilder(stable);
                    append(pending, event.getJSONArray("open"));
                    append(pending, event.getJSONArray("tail"));
                    partial = pending.substring(stable.length());
                }
            }
            return complete ? stable.toString().trim() : (stable.toString() + partial).trim();
        }
    }

    private static void append(StringBuilder text, JSONArray words) throws JSONException {
        for (int i = 0; i < words.length(); i++) {
            JSONObject word = words.getJSONObject(i);
            String token = word.getString("text");
            int n = text.length();
            if (n > 0 && !token.isEmpty() && !word.optBoolean("join")
                    && latinOrDigit(text.charAt(n - 1)) && latinOrDigit(token.charAt(0))) {
                text.append(' ');
            }
            text.append(token);
        }
    }

    private static boolean latinOrDigit(char c) {
        return c < 128 && Character.isLetterOrDigit(c);
    }

    private static String extract(Context context, String name, int size, String sha)
            throws IOException, NoSuchAlgorithmException {
        File dir = new File(context.getNoBackupFilesDir(), "tinyasr");
        if (!dir.isDirectory() && !dir.mkdirs()) throw new IOException();
        File file = new File(dir, name + "-" + sha.substring(0, 12));
        if (file.length() == size) return file.getAbsolutePath();
        File temp = File.createTempFile("weights", ".tmp", dir);
        try {
            MessageDigest digest = MessageDigest.getInstance("SHA-256");
            try (GZIPInputStream input = new GZIPInputStream(
                    context.getAssets().open("tinyasr/" + name + ".gz"), 65536);
                 FileOutputStream output = new FileOutputStream(temp)) {
                byte[] buffer = new byte[65536];
                int n;
                while ((n = input.read(buffer)) != -1) {
                    digest.update(buffer, 0, n);
                    output.write(buffer, 0, n);
                }
            }
            StringBuilder actual = new StringBuilder();
            for (byte b : digest.digest()) {
                actual.append(Character.forDigit((b >>> 4) & 15, 16));
                actual.append(Character.forDigit(b & 15, 16));
            }
            if (temp.length() != size || !sha.contentEquals(actual) || !temp.renameTo(file)) {
                throw new IOException("Invalid model");
            }
            return file.getAbsolutePath();
        } finally {
            temp.delete();
        }
    }
}
