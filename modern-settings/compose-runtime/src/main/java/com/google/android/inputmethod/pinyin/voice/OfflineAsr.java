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
    private static final Runnable RELEASE = () -> WORKER.execute(() -> {
        if (model != 0) unload(model);
        model = 0;
    });

    private static native long load(String asr, String vad);
    private static native byte[] decode(long model, short[] audio, int size, boolean traditional);
    private static native void unload(long model);

    interface Callback {
        void result(String text);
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

    static void recognize(short[] audio, int count, boolean traditional, Callback callback) {
        WORKER.execute(() -> {
            String text = null;
            try {
                byte[] json = model == 0 ? null : decode(model, audio, count, traditional);
                if (json != null) text = assemble(new String(json, StandardCharsets.UTF_8));
            } catch (JSONException | RuntimeException | LinkageError ignored) {
                // Never log input, speech or transcripts.
            } finally {
                java.util.Arrays.fill(audio, (short) 0);
            }
            String answer = text;
            MAIN.post(() -> callback.result(answer));
        });
        releaseLater();
    }

    static String assemble(String json) throws JSONException {
        StringBuilder text = new StringBuilder();
        for (String line : json.split("\n")) {
            if (line.isEmpty()) continue;
            JSONArray words = new JSONArray(line);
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
        return text.toString().trim();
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
