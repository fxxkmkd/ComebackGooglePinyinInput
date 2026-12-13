package com.google.android.inputmethod.pinyin;

import android.content.res.Configuration;
import android.text.TextUtils;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.view.inputmethod.InputConnection;
import android.widget.FrameLayout;
import android.widget.LinearLayout;
import android.widget.TextView;

import com.google.android.apps.inputmethod.libs.framework.core.GoogleInputMethodService;

/** A digit-page strip above the keys. The non-prime keyboard has no candidates controller. */
public final class DigitSymbolPanel extends LinearLayout implements View.OnClickListener {
    private static final String[] ROWS = {
        ", : - / % ¥", "$ @ # ^ + −", "× ÷ = () ° ℃", "°F £ €"
    };
    private static final int HEADER_GROUP = 0x7f0f0050;
    private final GoogleInputMethodService ime;
    private final InputConnection connection;
    private final boolean replacePeriod;
    private final int foreground;
    private TextView arrow;

    private DigitSymbolPanel(GoogleInputMethodService service, View area, boolean replace) {
        super(area.getContext());
        ime = service;
        connection = service.getCurrentInputConnection();
        replacePeriod = replace;
        setOrientation(VERTICAL);
        setLayoutDirection(LAYOUT_DIRECTION_LTR);
        setClickable(true);
        boolean dark = (getResources().getConfiguration().uiMode & Configuration.UI_MODE_NIGHT_MASK)
                == Configuration.UI_MODE_NIGHT_YES;
        foreground = dark ? 0xfff2f2f7 : 0xff161619;
        setBackgroundColor(dark ? 0xff202023 : 0xfff3f3f6);
        View header = area.findViewById(HEADER_GROUP);
        int height = header != null && header.getHeight() > 0 ? header.getHeight()
                : Math.round(getResources().getDisplayMetrics().density * 40);
        height = Math.max(1, Math.min(height, area.getHeight() / ROWS.length));
        for (int i = 0; i < ROWS.length; i++) {
            LinearLayout row = new LinearLayout(getContext());
            row.setWeightSum(7);
            for (String symbol : ROWS[i].split(" ")) cell(row, symbol);
            if (i == 0) arrow = cell(row, "");
            addView(row, new LayoutParams(LayoutParams.MATCH_PARENT, height));
        }
        expand(!replace);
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
        arrow.setText(expanded ? "︿" : "﹀");
        arrow.setContentDescription(expanded ? "收起符号" : "展开符号");
        for (int i = 1; i < getChildCount(); i++) {
            getChildAt(i).setVisibility(expanded ? VISIBLE : GONE);
        }
    }

    public static void dismiss(GoogleInputMethodService service) {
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
        View area = service.getKeyboardArea();
        if (!(area instanceof FrameLayout)) return;
        DigitSymbolPanel panel = new DigitSymbolPanel(service, area, replace);
        service.digitSymbolPanel = panel;
        ((FrameLayout) area).addView(panel, new FrameLayout.LayoutParams(
                LayoutParams.MATCH_PARENT, LayoutParams.WRAP_CONTENT, Gravity.TOP));
    }

    @Override public void onClick(View view) {
        if (ime.digitSymbolPanel != this) return;
        if (view == arrow) {
            expand(getChildAt(1).getVisibility() != VISIBLE);
            return;
        }
        dismiss(ime);
        if (connection == null || connection != ime.getCurrentInputConnection()) return;
        CharSequence symbol = ((TextView) view).getText();
        if (!replacePeriod) {
            ime.commitText(symbol, false, 1);
        } else if (TextUtils.equals(".", connection.getTextBeforeCursor(1, 0))
                && TextUtils.isEmpty(connection.getSelectedText(0))) {
            ime.replaceText(1, 0, symbol, false);
        }
    }
}
