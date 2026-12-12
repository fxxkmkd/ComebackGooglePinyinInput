package com.google.android.inputmethod.pinyin;

import android.content.Context;
import android.util.AttributeSet;
import android.view.ViewGroup;

import com.google.android.apps.inputmethod.libs.framework.keyboard.SoftKeyboardView;

/** Adds reading-row height to the HEADER without taking space from the BODY. */
public final class T9HeaderView extends SoftKeyboardView {
    private int baseHeight;

    public T9HeaderView(Context context) { super(context); }

    public T9HeaderView(Context context, AttributeSet attributes) {
        super(context, attributes);
    }

    void setReadingRowHeight(int rowHeight) {
        ViewGroup.LayoutParams params = getLayoutParams();
        if (params == null || params.height <= 0) return;
        if (baseHeight == 0) baseHeight = params.height;
        int height = baseHeight + rowHeight;
        if (params.height != height) {
            params.height = height;
            setLayoutParams(params);
        }
    }
}
