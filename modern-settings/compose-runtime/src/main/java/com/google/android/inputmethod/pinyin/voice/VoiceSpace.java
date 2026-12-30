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

    public static void selection(int oldStart, int oldEnd, int newStart, int newEnd) {
        if (active != null && (oldStart != newStart || oldEnd != newEnd)) cancel();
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
                    prefs.getBoolean("enable_sc_tc_conversion", false));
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
        active.released = true;
        MAIN.removeCallbacks(active.timeout);
        active.keyboard.getOverlay().remove(active.label);
        active = null;
        OfflineAsr.releaseLater();
    }

    private static final class Session {
        final ViewGroup keyboard;
        final TextView label;
        final InputConnection connection;
        final boolean traditional;
        volatile boolean released;
        final Runnable timeout = () -> {
            if (active == this) finish();
        };

        Session(ViewGroup view, InputConnection input, boolean useTraditional) {
            keyboard = view;
            connection = input;
            traditional = useTraditional;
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
            status("正在打开麦克风…");
            MAIN.postDelayed(timeout, LIMIT * 1000L);
            MIC.execute(this::capture);
            OfflineAsr.prepare(keyboard.getContext().getApplicationContext());
        }

        void finish() {
            if (released) return;
            released = true;
            MAIN.removeCallbacks(timeout);
            status("正在离线识别…");
        }

        void capture() {
            if (released) {
                MAIN.post(() -> fail("说话时间太短，请重试"));
                return;
            }
            short[] pcm = new short[RATE * LIMIT];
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
                        if (active == this && !released) status("正在听 · 松开输入 · 上滑取消");
                    });
                    while (!released && count < pcm.length) {
                        int n = mic.read(pcm, count, Math.min(320, pcm.length - count));
                        if (n <= 0) throw new IllegalStateException();
                        count += n;
                    }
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
                else OfflineAsr.recognize(pcm, size, traditional, this::submit);
            });
        }

        void fail(String reason) {
            if (active != this) return;
            cancel();
            message(keyboard, reason);
        }

        void submit(String text) {
            if (active != this) return;
            InputMethodService ime = service.get();
            cancel();
            if (ime == null || !enabled(ime) || !ime.isInputViewShown() || !keyboard.isShown() ||
                    connection != ime.getCurrentInputConnection() || !allowed(ime.getCurrentInputEditorInfo()) ||
                    ((Host) ime).voiceComposingLength() > 0) return;
            if (text == null) message(keyboard, "语音模型加载或识别失败，请检查剩余空间");
            else if (text.isEmpty()) message(keyboard, "没有听清，请重试");
            else ((Host) ime).commitText(text, false, 1);
        }
    }
}
