package com.google.android.inputmethod.pinyin;

import android.content.Context;
import android.util.AttributeSet;
import android.view.MotionEvent;
import android.view.View;
import android.view.ViewConfiguration;
import android.widget.LinearLayout;

/** Lets horizontal candidate-page swipes begin on the fixed left rail too. */
public final class IphoneT9CandidatesBodyView extends LinearLayout {
    private static final int LEFT_READING_CANDIDATES = 0x7f0f02be;
    private static final int PAGEABLE_CANDIDATES = 0x7f0f02bd;

    private View leftRail;
    private View pageableCandidates;
    private MotionEvent downEvent;
    private float downX;
    private float downY;
    private int touchSlop;
    private boolean trackingLeftRail;
    private boolean forwardingSwipe;

    public IphoneT9CandidatesBodyView(Context context, AttributeSet attributes) {
        super(context, attributes);
        touchSlop = ViewConfiguration.get(context).getScaledTouchSlop();
    }

    public IphoneT9CandidatesBodyView(Context context) {
        this(context, null);
    }

    @Override
    protected void onFinishInflate() {
        super.onFinishInflate();
        leftRail = findViewById(LEFT_READING_CANDIDATES);
        pageableCandidates = findViewById(PAGEABLE_CANDIDATES);
    }

    @Override
    public boolean dispatchTouchEvent(MotionEvent event) {
        int action = event.getActionMasked();
        if (action == MotionEvent.ACTION_DOWN) {
            clearGesture();
            trackingLeftRail = isOnLeftRail(event.getX(), event.getY());
            if (trackingLeftRail) {
                downX = event.getX();
                downY = event.getY();
                downEvent = MotionEvent.obtain(event);
            }
            return super.dispatchTouchEvent(event);
        }

        if (!trackingLeftRail) {
            return super.dispatchTouchEvent(event);
        }

        if (action == MotionEvent.ACTION_MOVE && !forwardingSwipe) {
            float dx = event.getX() - downX;
            float dy = event.getY() - downY;
            if (Math.abs(dx) > touchSlop && Math.abs(dx) > Math.abs(dy)
                    && beginForwardedSwipe(event)) {
                return true;
            }
        }

        if (forwardingSwipe) {
            dispatchToCandidatePager(event);
            if (action == MotionEvent.ACTION_UP || action == MotionEvent.ACTION_CANCEL) {
                clearGesture();
            }
            return true;
        }

        boolean handled = super.dispatchTouchEvent(event);
        if (action == MotionEvent.ACTION_UP || action == MotionEvent.ACTION_CANCEL) {
            clearGesture();
        }
        return handled;
    }

    private boolean isOnLeftRail(float x, float y) {
        if (leftRail == null || leftRail.getVisibility() != View.VISIBLE) return false;
        int[] rootLocation = new int[2];
        int[] railLocation = new int[2];
        getLocationOnScreen(rootLocation);
        leftRail.getLocationOnScreen(railLocation);
        float left = railLocation[0] - rootLocation[0];
        float top = railLocation[1] - rootLocation[1];
        return x >= left && x < left + leftRail.getWidth()
                && y >= top && y < top + leftRail.getHeight();
    }

    private boolean beginForwardedSwipe(MotionEvent currentEvent) {
        if (pageableCandidates == null || pageableCandidates.getWidth() <= 0) return false;
        MotionEvent cancel = MotionEvent.obtain(currentEvent);
        cancel.setAction(MotionEvent.ACTION_CANCEL);
        super.dispatchTouchEvent(cancel);
        cancel.recycle();
        forwardingSwipe = true;
        dispatchToCandidatePager(downEvent);
        dispatchToCandidatePager(currentEvent);
        return true;
    }

    private void dispatchToCandidatePager(MotionEvent source) {
        if (pageableCandidates == null || source == null) return;
        MotionEvent forwarded = MotionEvent.obtain(source);
        float x = pageableCandidates.getWidth() / 2.0f + source.getX() - downX;
        float y = pageableCandidates.getHeight() / 2.0f + source.getY() - downY;
        forwarded.setLocation(x, y);
        pageableCandidates.dispatchTouchEvent(forwarded);
        forwarded.recycle();
    }

    private void clearGesture() {
        trackingLeftRail = false;
        forwardingSwipe = false;
        if (downEvent != null) {
            downEvent.recycle();
            downEvent = null;
        }
    }
}
