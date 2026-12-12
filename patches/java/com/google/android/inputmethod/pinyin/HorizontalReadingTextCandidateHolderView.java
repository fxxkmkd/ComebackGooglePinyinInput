package com.google.android.inputmethod.pinyin;

import android.content.Context;
import android.util.AttributeSet;
import android.view.View;
import android.view.ViewGroup;
import android.view.ViewParent;
import android.widget.LinearLayout;

import java.util.List;

import com.google.android.apps.inputmethod.libs.framework.core.Candidate;
import com.google.android.apps.inputmethod.libs.framework.keyboard.widget.ReadingTextCandidateHolderView;

/** Displays the stock reading candidates in a single horizontal iPhone-style strip. */
public final class HorizontalReadingTextCandidateHolderView
        extends ReadingTextCandidateHolderView {
    public HorizontalReadingTextCandidateHolderView(Context context) {
        super(context);
    }

    public HorizontalReadingTextCandidateHolderView(Context context, AttributeSet attributes) {
        super(context, attributes);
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
        int count = super.putCandidates(candidates);
        setVisibility(View.VISIBLE);
        updateHeaderHeight();
        requestLayout();
        return count;
    }

    @Override
    public void clearCandidates() {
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
        int count = 0;
        for (int index = 0; index < candidates.getChildCount(); index++) {
            if (candidates.getChildAt(index).getVisibility() != View.GONE) count++;
        }
        if (width <= 0 || height <= 0 || count == 0) return;

        setHorizontalCandidateLayout();
        ViewGroup.LayoutParams containerParams = candidates.getLayoutParams();
        if (containerParams != null
                && (containerParams.width != width || containerParams.height != height)) {
            containerParams.width = width;
            containerParams.height = height;
            candidates.setLayoutParams(containerParams);
        }
        int candidateWidth = Math.max(1, width / count);
        for (int index = 0; index < candidates.getChildCount(); index++) {
            View candidate = candidates.getChildAt(index);
            // The native holder pools views and hides unused ones after the
            // candidate list shrinks. They must not consume horizontal space.
            if (candidate.getVisibility() == View.GONE) continue;
            ViewGroup.LayoutParams params = candidate.getLayoutParams();
            if (params != null && (params.width != candidateWidth || params.height != height)) {
                params.width = candidateWidth;
                params.height = height;
                candidate.setLayoutParams(params);
            }
        }

        // The parent recomputes each child's height from default_sub_view_count. Re-measuring
        // after changing the generated SoftKeyViews gives the horizontal strip full row height.
        super.onMeasure(widthMeasureSpec, heightMeasureSpec);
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
