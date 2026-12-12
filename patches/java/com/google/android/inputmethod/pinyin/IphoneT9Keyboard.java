package com.google.android.inputmethod.pinyin;

import java.util.List;

import android.view.View;

import com.google.android.apps.inputmethod.libs.framework.core.Candidate;
import com.google.android.apps.inputmethod.libs.framework.core.metadata.KeyboardViewDef;
import com.google.android.apps.inputmethod.libs.framework.keyboard.PrimeKeyboard;
import com.google.android.apps.inputmethod.libs.framework.keyboard.SoftKeyboardView;

/** The stock T9 reading-candidate binding, scoped to the iPhone-style HEADER. */
public final class IphoneT9Keyboard extends PrimeKeyboard {
    private static final int READING_HOLDER = 0x7f0f02b9;

    private HorizontalReadingTextCandidateHolderView readingHolder;
    private List<Candidate> readingCandidates;

    @Override
    public void a(SoftKeyboardView view, KeyboardViewDef definition) {
        super.a(view, definition);
        if (definition.a == KeyboardViewDef.Type.HEADER) {
            readingHolder = (HorizontalReadingTextCandidateHolderView)
                    view.findViewById(READING_HOLDER);
            if (readingHolder != null) readingHolder.putCandidates(readingCandidates);
        }
    }

    @Override
    protected void a(KeyboardViewDef definition) {
        if (definition.a == KeyboardViewDef.Type.HEADER) {
            if (readingHolder != null) readingHolder.clearCandidates();
            readingHolder = null;
        }
        super.a(definition);
    }

    @Override
    public void setReadingTextCandidates(List<Candidate> candidates) {
        // PrimeKeyboard still populates the stock expanded candidate panel.
        super.setReadingTextCandidates(candidates);
        readingCandidates = candidates;
        if (readingHolder != null && readingHolder.putCandidates(candidates) > 0) {
            super.setComposingText(null);
        }
    }

    @Override
    public boolean setComposingText(CharSequence text) {
        if (readingHolder == null || readingHolder.getVisibility() != View.VISIBLE) {
            return super.setComposingText(text);
        }
        // Replace the noninteractive preview, instead of showing it above a
        // second reading row. The editor's composing text is managed by the IME.
        super.setComposingText(null);
        return true;
    }

    @Override
    public void onDeactivate() {
        readingCandidates = null;
        if (readingHolder != null) readingHolder.clearCandidates();
        super.onDeactivate();
    }
}
