package com.google.android.inputmethod.pinyin;

import android.content.res.ColorStateList;
import android.text.TextUtils;
import android.view.Gravity;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.view.inputmethod.ExtractedText;
import android.view.inputmethod.InputConnection;
import android.widget.FrameLayout;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;

import com.google.android.apps.inputmethod.libs.framework.core.GoogleInputMethodService;

/** Shared symbol strip. T9 and the digit keyboard keep separate rows and defaults. */
public final class DigitSymbolPanel extends LinearLayout implements View.OnClickListener {
    private static final String[] ROWS = {
        ", : - / % ¥", "$ @ # ^ + −", "× ÷ = () ° ℃", "°F £ €"
    };
    private static final String[] T9_ROWS = {
        "， 。 ？ ！ …… ～ #", "： 、 “” ‘’ （） -", "—— ； @ * _ ~", "% & · • / \\",
        "《》 〈〉 「」 『』 〔〕 【】", "［］ [] ｛｝ {} () <>", "+ − × ÷ = ^", "¥ $ £ € °C °F",
        ", . : ; ? !", "｜ | ← ↑ → ↓", "\" ' … ￥ ＄ ￡", "＋ － ／ ＼ ＝ °", "＊ ＃ ＠ ％ ＆ ＿"
    };
    private static final String PAIR_OPENERS = "([{<\"（［｛〈《【〔‘“「『«‹❛❝❨❲❴〘︵︷︹︻︽︿﹁";
    private static final int SYMBOL_PALETTE = 0x7f0401ce;
    private static final int HEADER_GROUP = 0x7f0f0050;
    private final GoogleInputMethodService ime;
    private final InputConnection connection;
    private final String pending;
    private ScrollView page;
    private boolean expanded;
    private int rowHeight;
    private int pageHeight;
    private int topInset;
    private final ColorStateList foreground;
    private TextView arrow;

    private DigitSymbolPanel(GoogleInputMethodService service, View area, String pending) {
        super(area.getContext());
        ime = service;
        connection = service.getCurrentInputConnection();
        this.pending = pending;
        setOrientation(VERTICAL);
        setLayoutDirection(LAYOUT_DIRECTION_LTR);
        setClickable(true);
        // The IME inflater applies the active keyboard style sheet, including
        // fixed themes and the currently selected automatic or dynamic palette.
        ViewGroup palette = (ViewGroup) LayoutInflater.from(service).inflate(
                SYMBOL_PALETTE, null, false);
        foreground = ((TextView) palette.getChildAt(0)).getTextColors();
        setBackground(palette.getBackground());
        View header = area.findViewById(HEADER_GROUP);
        int height = header != null && header.getHeight() > 0 ? header.getHeight()
                : Math.round(getResources().getDisplayMetrics().density * 40);
        if ("，".equals(pending)) {
            // The reserved pinyin preview stays above the strip. Every symbol,
            // including the first column and top row, scrolls in the same view.
            int normal = Math.round(getResources().getDisplayMetrics().density * 40);
            rowHeight = Math.min(height, normal);
            topInset = Math.max(0, height - rowHeight);
            pageHeight = Math.max(rowHeight, area.getHeight() - topInset
                    - area.getPaddingTop() - area.getPaddingBottom());
            setOrientation(HORIZONTAL);
            setWeightSum(7);
            page = new ScrollView(getContext());
            LinearLayout grid = new LinearLayout(getContext());
            grid.setOrientation(VERTICAL);
            page.addView(grid, new FrameLayout.LayoutParams(LayoutParams.MATCH_PARENT,
                    LayoutParams.WRAP_CONTENT));
            for (String symbols : T9_ROWS) {
                LinearLayout row = new LinearLayout(getContext());
                for (String symbol : symbols.split(" ")) cell(row, symbol);
                grid.addView(row, new LayoutParams(LayoutParams.MATCH_PARENT, rowHeight));
            }
            addView(page, new LayoutParams(0, rowHeight, 6));
            arrow = cell(this, "");
            arrow.getLayoutParams().height = rowHeight;
            expand(false);
            return;
        }
        height = Math.max(1, Math.min(height, area.getHeight() / ROWS.length));
        for (int i = 0; i < ROWS.length; i++) {
            LinearLayout row = new LinearLayout(getContext());
            row.setWeightSum(7);
            for (String symbol : ROWS[i].split(" ")) cell(row, symbol);
            if (i == 0) arrow = cell(row, "");
            addView(row, new LayoutParams(LayoutParams.MATCH_PARENT, height));
        }
        expand(pending == null);
    }

    private TextView cell(LinearLayout row, String text) {
        TextView cell = new TextView(getContext());
        cell.setGravity(Gravity.CENTER);
        cell.setTextColor(foreground);
        cell.setTextSize(19);
        cell.setText(text);
        cell.setSingleLine();
        cell.setOnClickListener(this);
        row.addView(cell, new LayoutParams(0, LayoutParams.MATCH_PARENT, 1));
        return cell;
    }

    private void expand(boolean expanded) {
        this.expanded = expanded;
        arrow.setText(expanded ? "︿" : "﹀");
        arrow.setContentDescription(expanded ? "收起符号" : "展开符号");
        if (page != null) {
            ViewGroup grid = (ViewGroup) page.getChildAt(0);
            if (!expanded) page.scrollTo(0, 0);
            for (int i = 1; i < grid.getChildCount(); i++) {
                grid.getChildAt(i).setVisibility(expanded ? VISIBLE : GONE);
            }
            ViewGroup.LayoutParams params = page.getLayoutParams();
            params.height = expanded ? pageHeight : rowHeight;
            page.setLayoutParams(params);
            return;
        }
        for (int i = 1; i < getChildCount(); i++) {
            getChildAt(i).setVisibility(expanded ? VISIBLE : GONE);
        }
    }

    public static void dismiss(GoogleInputMethodService service) {
        service.t9CommaPending = false;
        DigitSymbolPanel panel = service.digitSymbolPanel;
        service.digitSymbolPanel = null;
        if (panel != null && panel.getParent() instanceof ViewGroup) {
            ((ViewGroup) panel.getParent()).removeView(panel);
        }
    }

    public static void show(GoogleInputMethodService service, boolean replace) {
        dismiss(service);
        if (service.getCurrentInputConnection() == null) return;
        if (replace) service.commitText(".", false, 1);
        attach(service, replace ? "." : null);
    }

    // The T9 decoder finishes a pending syllable before committing the comma.
    public static void afterCommit(GoogleInputMethodService service, CharSequence text) {
        if (service.t9CommaPending && TextUtils.equals("，", text)) {
            service.t9CommaPending = false;
            attach(service, "，");
        }
    }

    private static boolean isPairedSymbol(CharSequence symbol) {
        return symbol != null && symbol.length() == 2
                && PAIR_OPENERS.indexOf(symbol.charAt(0)) >= 0;
    }

    private int getPairCaretTarget(boolean replacePending) {
        // Snapshot the editor's real selection before changing text. The IME
        // offset helper can still hold the old selection while commitText is
        // being delivered to remote editors such as WebView-based apps.
        ExtractedText extracted = ime.getExtractedTextInApp(0);
        if (extracted == null || extracted.startOffset < 0
                || extracted.selectionStart < 0 || extracted.selectionEnd < 0) return -1;
        int selectionStart = Math.min(extracted.selectionStart, extracted.selectionEnd);
        return extracted.startOffset + selectionStart + (replacePending ? 0 : 1);
    }

    private void moveCaretInsidePair(int absoluteCaret) {
        if (absoluteCaret >= 0) {
            ime.setSelectionInApp(absoluteCaret, absoluteCaret);
        } else {
            ime.offsetSelection(-1, -1);
        }
    }

    private void insertPair(CharSequence symbol, boolean replacePending) {
        int caretTarget = getPairCaretTarget(replacePending);
        boolean inserted = false;
        connection.beginBatchEdit();
        try {
            if (replacePending) {
                inserted = ime.replaceText(1, 0, symbol, false);
            } else {
                ime.commitText(symbol, false, 1);
                inserted = true;
            }
        } finally {
            connection.endBatchEdit();
        }
        // Restore the exact target derived from the editor selection before
        // insertion, after the complete pair has been committed.
        if (inserted) moveCaretInsidePair(caretTarget);
    }

    private static void attach(GoogleInputMethodService service, String pending) {
        View area = service.getKeyboardArea();
        if (!(area instanceof FrameLayout)) return;
        DigitSymbolPanel panel = new DigitSymbolPanel(service, area, pending);
        service.digitSymbolPanel = panel;
        FrameLayout.LayoutParams params = new FrameLayout.LayoutParams(
                LayoutParams.MATCH_PARENT, LayoutParams.WRAP_CONTENT, Gravity.TOP);
        params.topMargin = panel.topInset;
        ((FrameLayout) area).addView(panel, params);
    }

    @Override public void onClick(View view) {
        if (ime.digitSymbolPanel != this) return;
        if (view == arrow) {
            expand(!expanded);
            return;
        }
        dismiss(ime);
        if (connection == null || connection != ime.getCurrentInputConnection()) return;
        CharSequence symbol = ((TextView) view).getText();
        if (pending == null) {
            boolean pair = isPairedSymbol(symbol);
            if (pair) insertPair(symbol, false);
            else ime.commitText(symbol, false, 1);
        } else if (TextUtils.equals(pending, connection.getTextBeforeCursor(1, 0))
                && TextUtils.isEmpty(connection.getSelectedText(0))) {
            boolean pair = isPairedSymbol(symbol);
            if (pair) insertPair(symbol, true);
            else ime.replaceText(1, 0, symbol, false);
        }
    }
}
