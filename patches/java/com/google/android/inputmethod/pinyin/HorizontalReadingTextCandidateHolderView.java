package com.google.android.inputmethod.pinyin;

import android.content.Context;
import android.util.AttributeSet;
import android.view.View;
import android.view.ViewGroup;
import android.widget.LinearLayout;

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
        int count = candidates.getChildCount();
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
        for (int index = 0; index < count; index++) {
            View candidate = candidates.getChildAt(index);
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
