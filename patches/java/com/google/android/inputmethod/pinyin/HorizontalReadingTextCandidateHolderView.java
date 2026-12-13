package com.google.android.inputmethod.pinyin;

import android.content.Context;
import android.util.AttributeSet;
import android.view.MotionEvent;
import android.view.VelocityTracker;
import android.view.View;
import android.view.ViewConfiguration;
import android.view.ViewGroup;
import android.view.ViewParent;
import android.widget.LinearLayout;
import android.widget.OverScroller;
import android.widget.TextView;

import java.util.List;

import com.google.android.apps.inputmethod.libs.framework.core.Candidate;
import com.google.android.apps.inputmethod.libs.framework.keyboard.widget.ReadingTextCandidateHolderView;

/** Displays the stock reading candidates in a single horizontal iPhone-style strip. */
public final class HorizontalReadingTextCandidateHolderView
        extends ReadingTextCandidateHolderView {
    private static final int LABEL_ID = 0x7f0f0183;
    private static final int MIN_KEY_DP = 52;
    private final ViewConfiguration config;
    private final OverScroller fling;
    private VelocityTracker velocity;
    private float downX;
    private float lastX;
    private boolean dragging;

    public HorizontalReadingTextCandidateHolderView(Context context) {
        this(context, null);
    }

    public HorizontalReadingTextCandidateHolderView(Context context, AttributeSet attributes) {
        super(context, attributes);
        config = ViewConfiguration.get(context);
        fling = new OverScroller(context);
        setLayoutDirection(View.LAYOUT_DIRECTION_LTR);
    }

    @Override
    public int putCandidates(List<Candidate> candidates) {
        if (candidates == null || candidates.isEmpty()) {
            clearCandidates();
            return 0;
        }
        // The native holder defers binding while hidden. Store the new list
        // before showing it: a visibility change replays the pending list, which
        // may otherwise be empty and immediately hide the row again.
        resetPosition();
        int count = super.putCandidates(candidates);
        setVisibility(View.VISIBLE);
        updateHeaderHeight();
        requestLayout();
        return count;
    }

    @Override
    public void clearCandidates() {
        resetPosition();
        super.clearCandidates();
        // Keep the reading row's space reserved when there is nothing to show.
        // INVISIBLE preserves measurement without intercepting taps or drawing.
        setVisibility(View.INVISIBLE);
        updateHeaderHeight();
    }

    @Override
    protected void onAttachedToWindow() {
        super.onAttachedToWindow();
        updateHeaderHeight();
    }

    private void updateHeaderHeight() {
        ViewParent parent = getParent();
        while (parent instanceof View) {
            if (parent instanceof T9HeaderView) {
                ViewGroup.LayoutParams params = getLayoutParams();
                ((T9HeaderView) parent).setReadingRowHeight(
                        params != null ? Math.max(0, params.height) : 0);
                return;
            }
            parent = parent.getParent();
        }
    }

    @Override
    protected void onFinishInflate() {
        super.onFinishInflate();
        setHorizontalCandidateLayout();
    }

    @Override
    protected void onMeasure(int widthMeasureSpec, int heightMeasureSpec) {
        super.onMeasure(widthMeasureSpec, heightMeasureSpec);
        LinearLayout candidates = candidateLayout();
        if (candidates == null) return;

        int width = getMeasuredWidth();
        int height = getMeasuredHeight();
        if (width <= 0 || height <= 0) return;
        float density = getResources().getDisplayMetrics().density;
        int minimum = Math.round(MIN_KEY_DP * density);
        int contentWidth = 0;
        for (int index = 0; index < candidates.getChildCount(); index++) {
            View key = candidates.getChildAt(index);
            // The native holder pools views when the list shrinks.
            if (key.getVisibility() == View.GONE) continue;
            int keyWidth = minimum;
            View label = key.findViewById(LABEL_ID);
            if (label instanceof TextView) {
                TextView text = (TextView) label;
                // Use the original paint before AutoSizeTextView scales its canvas.
                int letters = (int) Math.ceil(text.getPaint().measureText(text.getText().toString()));
                keyWidth = Math.max(minimum, letters + text.getPaddingLeft()
                        + text.getPaddingRight() + Math.round(8 * density));
            }
            contentWidth += keyWidth;
            LinearLayout.LayoutParams params = (LinearLayout.LayoutParams) key.getLayoutParams();
            // Equal weights distribute extra space only when every label fits.
            if (params.width != keyWidth || params.height != height || params.weight != 1f) {
                params.width = keyWidth;
                params.height = height;
                params.weight = 1f;
                key.setLayoutParams(params);
            }
        }
        ViewGroup.LayoutParams row = candidates.getLayoutParams();
        int rowWidth = Math.max(width, contentWidth);
        if (row.width != rowWidth || row.height != height) {
            row.width = rowWidth;
            row.height = height;
            candidates.setLayoutParams(row);
        }
        super.onMeasure(widthMeasureSpec, heightMeasureSpec);
    }

    private void resetPosition() {
        fling.forceFinished(true);
        scrollTo(0, 0);
    }

    @Override
    public boolean onInterceptTouchEvent(MotionEvent event) {
        return dragging;
    }

    @Override
    public boolean onTouchEvent(MotionEvent event) {
        // SoftKeyView reports the hit to the keyboard but can return false on DOWN.
        return true;
    }

    @Override
    public boolean dispatchTouchEvent(MotionEvent event) {
        int action = event.getActionMasked();
        float x = event.getX();
        if (action == MotionEvent.ACTION_DOWN) {
            dragging = !fling.isFinished();
            fling.forceFinished(true);
            downX = lastX = x;
            if (velocity == null) velocity = VelocityTracker.obtain();
            velocity.clear();
        }
        if (velocity != null) velocity.addMovement(event);
        if (action == MotionEvent.ACTION_POINTER_DOWN) {
            dragging = true;
            releaseVelocity();
        }
        if (velocity != null && (action == MotionEvent.ACTION_MOVE || action == MotionEvent.ACTION_UP)) {
            if (!dragging && Math.abs(x - downX) > config.getScaledTouchSlop()) {
                dragging = true;
            }
            if (dragging) {
                // Scroll the real parent so hit testing follows the visible keys.
                scrollBy(Math.round(lastX - x), 0);
                lastX = x;
            }
        }
        if (dragging && action != MotionEvent.ACTION_DOWN) {
            // The IME also consumes the outer event, even on a drag at either edge.
            ScrollTouchCompat.markScrolling();
        }
        boolean handled = super.dispatchTouchEvent(event);
        if (action == MotionEvent.ACTION_UP || action == MotionEvent.ACTION_CANCEL) {
            if (dragging && action == MotionEvent.ACTION_UP && velocity != null) {
                velocity.computeCurrentVelocity(1000, config.getScaledMaximumFlingVelocity());
                int speed = Math.round(-velocity.getXVelocity());
                int range = getChildAt(0).getWidth() - getWidth();
                if (range > 0 && Math.abs(speed) >= config.getScaledMinimumFlingVelocity()) {
                    fling.fling(getScrollX(), 0, speed, 0, 0, range, 0, 0);
                    postInvalidateOnAnimation();
                }
            }
            releaseVelocity();
            dragging = false;
        }
        return handled;
    }

    private void releaseVelocity() {
        if (velocity != null) velocity.recycle();
        velocity = null;
    }

    @Override
    public void computeScroll() {
        if (fling.computeScrollOffset()) {
            scrollTo(fling.getCurrX(), 0);
            postInvalidateOnAnimation();
        }
    }

    @Override
    protected void onDetachedFromWindow() {
        releaseVelocity();
        resetPosition();
        super.onDetachedFromWindow();
    }

    private void setHorizontalCandidateLayout() {
        LinearLayout candidates = candidateLayout();
        if (candidates != null && candidates.getOrientation() != LinearLayout.HORIZONTAL) {
            candidates.setOrientation(LinearLayout.HORIZONTAL);
        }
    }

    private LinearLayout candidateLayout() {
        if (getChildCount() == 0) return null;
        View child = getChildAt(0);
        return child instanceof LinearLayout ? (LinearLayout) child : null;
    }
}
