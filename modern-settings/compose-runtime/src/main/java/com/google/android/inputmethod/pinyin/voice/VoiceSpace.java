package com.google.android.inputmethod.pinyin.voice;

import android.Manifest;
import android.content.Context;
import android.content.SharedPreferences;
import android.content.pm.PackageManager;
import android.graphics.drawable.GradientDrawable;
import android.inputmethodservice.InputMethodService;
import android.media.AudioFormat;
import android.media.AudioRecord;
import android.media.MediaRecorder;
import android.os.Handler;
import android.os.Looper;
import android.os.SystemClock;
import android.text.InputType;
import android.view.HapticFeedbackConstants;
import android.view.MotionEvent;
import android.view.View;
import android.view.ViewGroup;
import android.view.inputmethod.EditorInfo;
import android.view.inputmethod.InputConnection;
import android.widget.TextView;
import android.widget.Toast;

import java.lang.ref.WeakReference;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

/** Entry points called by the optional legacy keyboard patch, on the main thread. */
public final class VoiceSpace {
    public interface Host {
        int voiceComposingLength();
        int voiceInsertionPoint();
        void setComposingText(CharSequence text, int cursorPosition);
        void commitText(CharSequence text, boolean flag, int cursorPosition);
    }

    public static final String KEY = "enable_t9_space_voice";
    private static final int RATE = 16000;
    private static final int LIMIT = 30;
    private static final Handler MAIN = new Handler(Looper.getMainLooper());
    private static final ExecutorService MIC = Executors.newSingleThreadExecutor();
    private static WeakReference<InputMethodService> service = new WeakReference<>(null);
    private static WeakReference<View> finger = new WeakReference<>(null);
    private static final java.util.WeakHashMap<TextView, Boolean> hints = new java.util.WeakHashMap<>();
    private static boolean captured;
    private static float startY;
    private static long downTime;
    private static Session active;

    public static void start(InputMethodService ime) {
        cancel();
        service = new WeakReference<>(ime);
        for (TextView hint : hints.keySet()) updateHint(hint);
    }

    public static void bindHint(TextView label, boolean pinyinSpace) {
        if (pinyinSpace) {
            hints.put(label, true);
            updateHint(label);
        } else {
            hints.remove(label);
        }
    }

    private static boolean enabled(Context context) {
        if (android.os.Build.VERSION.SDK_INT >= 24 &&
                !context.getSystemService(android.os.UserManager.class).isUserUnlocked()) return false;
        return context.checkSelfPermission(Manifest.permission.RECORD_AUDIO) ==
                PackageManager.PERMISSION_GRANTED &&
                context.getSharedPreferences(context.getPackageName() + "_preferences", 0)
                        .getBoolean(KEY, false);
    }

    private static void updateHint(TextView label) {
        InputMethodService ime = service.get();
        boolean voice = ime != null && allowed(ime.getCurrentInputEditorInfo()) && enabled(ime);
        label.setText(voice ? "🎙" : "0");
    }

    public static void end(InputMethodService ime) {
        if (service.get() != ime) return;
        cancel();
        service.clear();
        finger.clear();
        captured = false;
    }

    public static void detached(View view) {
        if (active != null && active.keyboard == view) cancel();
        if (finger.get() == view) {
            finger.clear();
            captured = false;
        }
    }

    public static void selection(int oldStart, int oldEnd, int newStart, int newEnd,
                                 int composingStart, int composingEnd) {
        Session current = active;
        if (current == null) return;
        if (!current.preview.isEmpty()) {
            // The editor can coalesce or delay acknowledgements of our own updates.
            if (newStart == newEnd && composingStart == current.anchor &&
                    composingEnd == newEnd && current.expectedEnds.contains(newEnd)) {
                int index = current.expectedEnds.lastIndexOf(newEnd);
                current.expectedEnds.subList(0, index).clear();
                return;
            }
            // Never clear a different selection or overwrite text after the
            // editor stopped honoring the composing span.
            if (composingStart != current.anchor || composingEnd != current.anchor + current.preview.length())
                current.preview = "";
            cancel();
        } else if (oldStart != newStart || oldEnd != newEnd) {
            cancel();
        }
    }

    public static boolean touch(View view, MotionEvent event) {
        int action = event.getActionMasked();
        if (action == MotionEvent.ACTION_DOWN) {
            cancel();
            finger = new WeakReference<>(view);
            startY = event.getY();
            downTime = event.getDownTime();
            captured = false;
            return false;
        }
        if (finger.get() != view) return false;
        boolean consume = captured;
        boolean up = action == MotionEvent.ACTION_UP;
        boolean abort = action == MotionEvent.ACTION_CANCEL || event.getPointerCount() != 1;
        if (consume && active != null && !active.released) {
            if (abort || startY - event.getY() >= 64 * view.getResources().getDisplayMetrics().density) {
                cancel();
                message(view, "已取消语音输入");
            } else if (up) {
                active.finish();
            }
        }
        if (up || action == MotionEvent.ACTION_CANCEL || (!consume && abort)) {
            finger.clear();
            captured = false;
        }
        return consume;
    }

    // Called only by the existing long press timer for softkey_9key_space_pinyin_zh.
    public static boolean begin(ViewGroup keyboard, View key) {
        InputMethodService ime = service.get();
        if (!(ime instanceof Host) || keyboard == null || key == null || captured ||
                keyboard != finger.get() || !keyboard.isShown() || !ime.isInputViewShown() ||
                !allowed(ime.getCurrentInputEditorInfo())) return false;
        if (!enabled(ime)) return false;
        SharedPreferences prefs = ime.getSharedPreferences(ime.getPackageName() + "_preferences", 0);

        // End the legacy touch inside the keyboard bounds. An out-of-bounds
        // CANCEL is translated into UP by this particular keyboard.
        MotionEvent cancel = MotionEvent.obtain(downTime, SystemClock.uptimeMillis(),
                MotionEvent.ACTION_CANCEL, keyboard.getWidth() / 2f, keyboard.getHeight() / 2f, 0);
        try {
            keyboard.dispatchTouchEvent(cancel);
        } finally {
            cancel.recycle();
        }
        finger = new WeakReference<>(keyboard);
        captured = true;
        if (((Host) ime).voiceComposingLength() > 0) {
            message(keyboard, "请先选字，再长按空格说话");
        } else if (ime.getCurrentInputConnection() != null) {
            key.performHapticFeedback(HapticFeedbackConstants.LONG_PRESS);
            active = new Session(keyboard, ime.getCurrentInputConnection(),
                    ((Host) ime).voiceInsertionPoint(), prefs.getBoolean("enable_sc_tc_conversion", false));
            active.record();
        }
        return true;
    }

    static boolean allowed(EditorInfo editor) {
        if (editor == null || (editor.inputType & InputType.TYPE_MASK_CLASS) != InputType.TYPE_CLASS_TEXT)
            return false;
        int variation = editor.inputType & InputType.TYPE_MASK_VARIATION;
        return variation != InputType.TYPE_TEXT_VARIATION_PASSWORD &&
                variation != InputType.TYPE_TEXT_VARIATION_VISIBLE_PASSWORD &&
                variation != InputType.TYPE_TEXT_VARIATION_WEB_PASSWORD;
    }

    private static void message(View view, String text) {
        Toast.makeText(view.getContext().getApplicationContext(), text, Toast.LENGTH_SHORT).show();
    }

    private static void cancel() {
        if (active == null) return;
        Session old = active;
        active = null;
        old.released = true;
        MAIN.removeCallbacks(old.timeout);
        old.keyboard.getOverlay().remove(old.label);
        old.stream.cancel();
        InputMethodService ime = service.get();
        if (!old.preview.isEmpty() && ime != null && ime.getCurrentInputConnection() == old.connection &&
                ((Host) ime).voiceComposingLength() == old.preview.length()) {
            ((Host) ime).commitText("", false, 1);
        }
    }

    private static final class Session {
        final ViewGroup keyboard;
        final TextView label;
        final InputConnection connection;
        final int anchor;
        final OfflineAsr.Stream stream;
        final java.util.ArrayList<Integer> expectedEnds = new java.util.ArrayList<>();
        String preview = "";
        volatile boolean released;
        final Runnable timeout = () -> {
            if (active == this) finish();
        };

        Session(ViewGroup view, InputConnection input, int insertionPoint, boolean useTraditional) {
            keyboard = view;
            connection = input;
            anchor = insertionPoint;
            Context context = keyboard.getContext();
            label = new TextView(context);
            int dp = Math.round(8 * context.getResources().getDisplayMetrics().density);
            GradientDrawable background = new GradientDrawable();
            background.setColor(0xf222303c);
            background.setCornerRadius(2 * dp);
            label.setBackground(background);
            label.setTextSize(15);
            label.setTextColor(0xffffffff);
            label.setPadding(2 * dp, dp, 2 * dp, dp);
            keyboard.getOverlay().add(label);
            stream = new OfflineAsr.Stream(context.getApplicationContext(), useTraditional, this::update);
        }

        void status(String text) {
            label.setText(text);
            label.measure(View.MeasureSpec.makeMeasureSpec(keyboard.getWidth(), View.MeasureSpec.AT_MOST), 0);
            int x = (keyboard.getWidth() - label.getMeasuredWidth()) / 2;
            int y = keyboard.getHeight() / 6;
            label.layout(x, y, x + label.getMeasuredWidth(), y + label.getMeasuredHeight());
            keyboard.invalidate();
        }

        void record() {
            status("正在打开麦克风……");
            MAIN.postDelayed(timeout, LIMIT * 1000L);
            MIC.execute(this::capture);
        }

        void finish() {
            if (released) return;
            released = true;
            MAIN.removeCallbacks(timeout);
            status("正在确认……");
        }

        void capture() {
            if (released) {
                MAIN.post(() -> fail("说话时间太短，请重试"));
                return;
            }
            // 80 ms per block. Microphone reads stay at 20 ms for prompt release.
            short[] pcm = new short[1280];
            int offset = 0;
            int count = 0;
            AudioRecord mic = null;
            try {
                int channel = AudioFormat.CHANNEL_IN_MONO;
                int format = AudioFormat.ENCODING_PCM_16BIT;
                int min = AudioRecord.getMinBufferSize(RATE, channel, format);
                if (min <= 0) throw new IllegalStateException();
                mic = new AudioRecord(MediaRecorder.AudioSource.VOICE_RECOGNITION,
                        RATE, channel, format, Math.max(min, 8192));
                if (!released) {
                    mic.startRecording();
                    if (mic.getRecordingState() != AudioRecord.RECORDSTATE_RECORDING)
                        throw new IllegalStateException();
                    MAIN.post(() -> {
                        if (active == this && !released) status("正在听 · 松开确认 · 上滑取消");
                    });
                    while (!released && count < RATE * LIMIT) {
                        int n = mic.read(pcm, offset, Math.min(320, pcm.length - offset));
                        if (n <= 0) throw new IllegalStateException();
                        count += n;
                        offset += n;
                        if (offset == pcm.length) {
                            stream.offer(pcm, offset);
                            pcm = new short[1280];
                            offset = 0;
                        }
                    }
                    if (offset != 0) stream.offer(pcm, offset);
                    mic.stop();
                }
            } catch (RuntimeException error) {
                MAIN.post(() -> fail("无法录音，请检查麦克风权限或占用情况"));
                return;
            } finally {
                if (mic != null) mic.release();
            }
            int size = count;
            MAIN.post(() -> {
                if (active != this) return;
                finish();
                if (size < RATE / 5) fail("说话时间太短，请重试");
                else stream.complete();
            });
        }

        void fail(String reason) {
            if (active != this) return;
            cancel();
            message(keyboard, reason);
        }

        void update(String text, boolean complete) {
            if (active != this) return;
            InputMethodService ime = service.get();
            if (ime == null || !enabled(ime) || !ime.isInputViewShown() || !keyboard.isShown() ||
                    connection != ime.getCurrentInputConnection() || !allowed(ime.getCurrentInputEditorInfo())) {
                cancel();
                return;
            }
            Host host = (Host) ime;
            if (host.voiceComposingLength() != preview.length() ||
                    (anchor >= 0 && host.voiceInsertionPoint() != anchor + preview.length())) {
                cancel();
                return;
            }
            if (text == null) {
                fail("语音模型加载或识别失败，请检查剩余空间");
            } else if (complete) {
                if (text.isEmpty()) {
                    fail("没有听清，请重试");
                    return;
                }
                // A single commit replaces the provisional text in the editor.
                preview = "";
                cancel();
                host.commitText(text, false, 1);
            } else if (!released && !text.isEmpty() && !preview.equals(text)) {
                if (anchor < 0) {
                    // Keep an existing selection intact until the user confirms.
                    status(text.substring(text.offsetByCodePoints(0,
                            Math.max(0, text.codePointCount(0, text.length()) - 20))));
                    return;
                }
                preview = text;
                expectedEnds.add(anchor + text.length());
                host.setComposingText(text, 1);
            }
        }
    }
}
