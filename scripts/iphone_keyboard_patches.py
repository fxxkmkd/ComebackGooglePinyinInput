#!/usr/bin/env python3
"""Build the iPhone-style Chinese 9-key resource variant from the stock resources."""

from __future__ import annotations

from pathlib import Path
import shutil
from xml.sax.saxutils import escape


SYMBOL_PAGE_ONE = [
    "1", "2", "3", "4", "5", "6", "7", "8", "9", "0",
    "-", "/", ":", ";", "(", ")", "$", "@", "[", "]",
    "#+=", "°", ",", "`", "?", "!", ".", "⌫",
]
SYMBOL_PAGE_TWO = [
    "[", "]", "{", "}", "#", "%", "^", "*", "+", "=",
    "_", "—", "\\", "|", "~", "«", "»", "$", "&", ".",
    "123", "…", ",", "^^", "?", "!", "'", "⌫",
]
SYMBOL_ROW_SIZES = (10, 10, 8)


def _replace_once(path: Path, old: str, new: str) -> None:
    text = path.read_text(encoding="utf-8")
    count = text.count(old)
    if count != 1:
        raise RuntimeError(f"Expected one keyboard source fragment in {path}, found {count}")
    path.write_text(text.replace(old, new, 1), encoding="utf-8", newline="\n")


def _view(position: str, weight: int = 1, style: str = "@style/SoftKey.SmallInset") -> str:
    return (
        '        <com.google.android.apps.inputmethod.libs.framework.keyboard.SoftKeyView'
        f' android:id="@id/{position}" android:layout_width="0.0dip"'
        ' android:layout_height="fill_parent"'
        f' android:layout_weight="{weight}.0" style="{style}" />'
    )


def _row(positions: list[tuple[str, int]], style: str = "@style/SoftKey.SmallInset") -> str:
    children = "\n".join(_view(position, weight, style) for position, weight in positions)
    return (
        '    <LinearLayout android:orientation="horizontal"'
        ' android:layout_width="fill_parent" android:layout_height="0.0dip"'
        ' android:layout_weight="1.0">\n'
        f"{children}\n"
        "    </LinearLayout>"
    )


def _column_view(position: str, weight: int) -> str:
    return (
        '        <com.google.android.apps.inputmethod.libs.framework.keyboard.SoftKeyView'
        f' android:id="@id/{position}" android:layout_width="fill_parent"'
        ' android:layout_height="0.0dip"'
        f' android:layout_weight="{weight}.0"'
        ' style="@style/SoftKey.SmallInset.Dark.InColumn" />'
    )


def _columns_grid(rows: list[list[tuple[str, int]]], right: list[tuple[str, int]]) -> str:
    left_rows = "\n".join(_row(row) for row in rows)
    right_children = "\n".join(_column_view(position, weight) for position, weight in right)
    return f'''<?xml version="1.0" encoding="utf-8"?>
<LinearLayout android:orientation="horizontal" android:weightSum="5.0"
  style="@style/BodyInner"
  xmlns:android="http://schemas.android.com/apk/res/android">
    <LinearLayout android:orientation="vertical" android:weightSum="4.0"
      android:layout_width="0.0dip" android:layout_height="fill_parent"
      android:layout_weight="4.0">
{left_rows}
    </LinearLayout>
    <LinearLayout android:orientation="vertical" android:weightSum="4.0"
      android:layout_width="0.0dip" android:layout_height="fill_parent"
      android:layout_weight="1.0">
{right_children}
    </LinearLayout>
</LinearLayout>
'''


def _softkey(identifier: str, label: str, action: str, data: str = "") -> str:
    content_description = escape(label, {'"': '&quot;'})
    return f'''        <softkey id="@id/{identifier}" layout="@layout/softkey_function_key_label"
            multi_touch="false" content_description="{content_description}">
            <action type="PRESS" keycode="{action}" data="{escape(data, {'"': '&quot;'})}" />
            <label location="@id/label" value="{content_description}" />
        </softkey>'''


def _commit_softkey(identifier: str, label: str, *, keycode: str = "PLAIN_TEXT",
                    data: str | None = None) -> str:
    committed = label if data is None else data
    return f'''        <softkey id="@id/{identifier}" layout="@layout/softkey_label_medium_auto_centered"
            multi_touch="false" content_description="{escape(label, {'"': '&quot;'})}">
            <action type="PRESS" keycode="{keycode}" intention="COMMIT"
                data="{escape(committed, {'"': '&quot;'})}" />
            <label location="@id/label" value="{escape(label, {'"': '&quot;'})}" />
        </softkey>'''


def _symbol_softkey(identifier: str, value: str) -> str:
    return _commit_softkey(identifier, value)


def _add_ids(decoded: Path, names: list[str]) -> None:
    path = decoded / "res/values/iphone_nine_key_ids.xml"
    if path.exists():
        raise RuntimeError(f"Refusing to overwrite iPhone keyboard IDs: {path}")
    items = "\n".join(f'    <item type="id" name="{name}" />' for name in names)
    path.write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n'
        + items + "\n</resources>\n",
        encoding="utf-8",
        newline="\n",
    )


def _write_new(decoded: Path, relative: str, text: str) -> None:
    path = decoded / relative
    if path.exists():
        raise RuntimeError(f"Refusing to overwrite generated iPhone keyboard resource: {path}")
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text, encoding="utf-8", newline="\n")


def _make_prime_layout(decoded: Path) -> None:
    rows = [
        [("key_pos_digit_1", 1), ("key_pos_digit_2", 1), ("key_pos_digit_3", 1), ("key_pos_digit_4", 1)],
        [("key_pos_digit_6", 1), ("key_pos_digit_7", 1), ("key_pos_digit_8", 1), ("key_pos_digit_9", 1)],
        [("key_pos_iphone_en_switch", 1), ("key_pos_digit_symbol_1", 1), ("key_pos_digit_symbol_2", 1), ("key_pos_digit_right_symbol_2", 1)],
        [("key_pos_switch_to_smiley", 1), ("key_pos_switch_to_next_language", 1), ("key_pos_space", 2)],
    ]
    _write_new(decoded, "res/layout/keyboard_iphone_9key_input_area.xml", _columns_grid(
        rows,
        [("key_pos_del", 1), ("key_pos_digit_right_symbol_1", 1), ("key_pos_ime_action", 2)],
    ))
    _write_new(decoded, "res/layout/keyboard_iphone_9key_chinese_body.xml", '''<?xml version="1.0" encoding="utf-8"?>
<com.google.android.apps.inputmethod.libs.framework.keyboard.SoftKeyboardView style="@style/Body"
  xmlns:android="http://schemas.android.com/apk/res/android">
    <include layout="@layout/keyboard_incognito_overlay_body" />
    <include layout="@layout/keyboard_iphone_9key_input_area" />
    <include layout="@layout/keyboard_candidates_body_chinese_9key_inner" />
</com.google.android.apps.inputmethod.libs.framework.keyboard.SoftKeyboardView>
''')


def _make_prime_header(decoded: Path) -> None:
    _write_new(decoded, "res/layout/keyboard_iphone_9key_candidates_header_inner.xml", '''<?xml version="1.0" encoding="utf-8"?>
<LinearLayout android:orientation="vertical" android:weightSum="2.0"
  style="@style/HeaderInner.Candidates"
  xmlns:android="http://schemas.android.com/apk/res/android">
    <com.google.android.inputmethod.pinyin.HorizontalReadingTextCandidateHolderView
      android:id="@id/softkey_holder_9key_left_panel"
      android:layout_width="fill_parent" android:layout_height="0.0dip"
      android:layout_weight="1.0" style="@style/T9KeyboardReadingTextCandidateView"
      default_sub_view_count="9" />
    <FrameLayout android:layout_width="fill_parent" android:layout_height="0.0dip"
      android:layout_weight="1.0">
        <FrameLayout android:paddingLeft="?KeyboardInnerPadding"
          android:paddingRight="?KeyboardInnerPadding"
          android:layout_width="fill_parent" android:layout_height="fill_parent">
            <com.google.android.apps.inputmethod.libs.framework.keyboard.widget.FixedSizeCandidatesHolderView
              android:id="@id/softkey_holder_fixed_candidates" style="@style/CandidateBar"
              max_candidates_count="@integer/max_candidates_per_row"
              candidate_background="@attr/BgCandidate"
              last_column_candidate_background="@attr/BgCandidateLastColumn"
              candidate_layout="@layout/softkey_candidate" deletable_label="…" />
            <com.google.android.apps.inputmethod.libs.framework.keyboard.SoftKeyView
              android:layout_gravity="right" android:id="@id/key_pos_show_more_candidates"
              android:layout_width="wrap_content" android:layout_height="fill_parent">
                <ImageView style="@style/SoftKeyCandidateBarShowMoreCandidateSeparator" />
                <FrameLayout android:id="@id/host"
                  style="@style/SoftKeyCandidateBarShowMoreCandidate" />
            </com.google.android.apps.inputmethod.libs.framework.keyboard.SoftKeyView>
            <FrameLayout android:tag="compat_clipboard_dismiss" android:visibility="gone"
              android:clickable="true" android:focusable="true"
              android:contentDescription="@string/clipboard_candidate_dismiss_content_description"
              android:layout_gravity="right"
              android:layout_width="@dimen/softkey_show_more_candidates_min_width"
              android:layout_height="fill_parent"
              android:minWidth="@dimen/softkey_show_more_candidates_min_width"
              android:background="?BgShowMoreCandidatesButton" android:paddingLeft="1.0dip">
                <TextView android:tag="compat_clipboard_dismiss_symbol"
                  android:text="@string/clipboard_candidate_dismiss_symbol"
                  android:textColor="?ColorLabelCandidate" android:textSize="24.0sp"
                  android:gravity="center" android:layout_width="fill_parent"
                  android:layout_height="fill_parent" />
            </FrameLayout>
        </FrameLayout>
    </FrameLayout>
</LinearLayout>
''')
    _write_new(decoded, "res/layout/keyboard_iphone_9key_header_chinese.xml", '''<?xml version="1.0" encoding="utf-8"?>
<com.google.android.apps.inputmethod.libs.framework.keyboard.SoftKeyboardView style="@style/Header"
  xmlns:android="http://schemas.android.com/apk/res/android">
    <include layout="@layout/keyboard_incognito_overlay_header" />
    <FrameLayout android:tag="header-platform-native-layer"
      android:layout_width="fill_parent" android:layout_height="fill_parent">
        <include layout="@layout/keyboard_prime_header_inner_chinese" />
        <include layout="@layout/keyboard_iphone_9key_candidates_header_inner" />
    </FrameLayout>
    <com.google.android.inputmethod.pinyin.headerplatform.HeaderPlatformHostView
      android:visibility="gone" android:layout_width="fill_parent"
      android:layout_height="fill_parent" />
</com.google.android.apps.inputmethod.libs.framework.keyboard.SoftKeyboardView>
''')
    _write_new(decoded, "res/xml/keymapping_iphone_header_reading_candidates.xml", '''<?xml version="1.0" encoding="utf-8"?>
<framework>
    <keygroup_mapping group_view_id="@id/softkey_holder_9key_left_panel">
        <key key_id="@id/softkey_question_zh_left_panel" />
        <key key_id="@id/softkey_exclamation_zh_left_panel" />
        <key key_id="@id/softkey_ellipsis_zh_left_panel" />
        <key key_id="@id/softkey_wave_zh_left_panel" />
        <key key_id="@id/softkey_colon_zh_left_panel" />
        <key key_id="@id/softkey_semicolon_zh_left_panel" />
        <key key_id="@id/softkey_minus" />
        <key key_id="@id/softkey_at" />
        <key key_id="@id/softkey_slash" />
        <key key_id="@id/softkey_quote" />
        <key key_id="@id/softkey_percent" />
    </keygroup_mapping>
</framework>
''')


def _make_digit_layout(decoded: Path) -> None:
    rows = [
        [("key_pos_back_to_prime", 1), ("key_pos_digit_1", 1), ("key_pos_digit_2", 1), ("key_pos_digit_3", 1)],
        [("key_pos_digit_symbol_1", 1), ("key_pos_digit_4", 1), ("key_pos_digit_5", 1), ("key_pos_digit_6", 1)],
        [("key_pos_digit_symbol_2", 1), ("key_pos_digit_7", 1), ("key_pos_digit_8", 1), ("key_pos_digit_9", 1)],
        [("key_pos_switch_to_smiley", 1), ("key_pos_non_prime_symbol_1", 1), ("key_pos_digit_0", 1), ("key_pos_space", 1)],
    ]
    _write_new(decoded, "res/layout/keyboard_iphone_9key_digit_grid.xml", _columns_grid(
        rows,
        [("key_pos_del", 1), ("key_pos_digit_right_symbol_1", 1), ("key_pos_ime_action", 2)],
    ))
    _write_new(decoded, "res/layout/keyboard_iphone_9key_digit_body.xml", '''<?xml version="1.0" encoding="utf-8"?>
<com.google.android.apps.inputmethod.libs.framework.keyboard.SoftKeyboardView style="@style/Body"
  xmlns:android="http://schemas.android.com/apk/res/android">
    <include layout="@layout/keyboard_incognito_overlay_body" />
    <include layout="@layout/keyboard_iphone_9key_digit_grid" />
</com.google.android.apps.inputmethod.libs.framework.keyboard.SoftKeyboardView>
''')
    _write_new(decoded, "res/xml/keyboard_iphone_9key_digit.xml", '''<?xml version="1.0" encoding="utf-8"?>
<framework>
    <keyboard id="@id/keyboard_non_prime_digit" class=".keyboard.Keyboard" initial_states="LOCK_KEYBOARD">
        <view layout="@layout/keyboard_non_prime_header_empty" scalable="false" type="header" />
        <view layout="@layout/keyboard_iphone_9key_digit_body" type="body">
            <softkeys href="@xml/softkeys_input_digit" />
            <softkeys href="@xml/softkeys_function" />
            <softkeys href="@xml/softkeys_function_ime_action" />
            <softkeys href="@xml/softkeys_function_zh_common" />
            <softkeys href="@xml/softkeys_iphone_nine_key" />
            <include href="@xml/keymapping_body_digit" />
            <include href="@xml/keymapping_iphone_9key_digit" />
        </view>
    </keyboard>
</framework>
''')
    _write_new(decoded, "res/xml/keymapping_iphone_9key_digit.xml", '''<?xml version="1.0" encoding="utf-8"?>
<framework>
    <key_mapping>
        <mapping view_id="@id/key_pos_back_to_prime" key_id="@id/softkey_iphone_back_pinyin" />
        <mapping view_id="@id/key_pos_digit_1" key_id="@id/softkey_digit_1" />
        <mapping view_id="@id/key_pos_digit_2" key_id="@id/softkey_digit_2" />
        <mapping view_id="@id/key_pos_digit_3" key_id="@id/softkey_digit_3" />
        <mapping view_id="@id/key_pos_digit_4" key_id="@id/softkey_digit_4" />
        <mapping view_id="@id/key_pos_digit_5" key_id="@id/softkey_digit_5" />
        <mapping view_id="@id/key_pos_digit_6" key_id="@id/softkey_digit_6" />
        <mapping view_id="@id/key_pos_digit_7" key_id="@id/softkey_digit_7" />
        <mapping view_id="@id/key_pos_digit_8" key_id="@id/softkey_digit_8" />
        <mapping view_id="@id/key_pos_digit_9" key_id="@id/softkey_digit_9" />
        <mapping view_id="@id/key_pos_digit_0" key_id="@id/softkey_digit_0" />
        <mapping view_id="@id/key_pos_digit_symbol_1" key_id="@id/softkey_iphone_symbols" />
        <mapping view_id="@id/key_pos_digit_symbol_2" key_id="@id/softkey_iphone_back_abc" />
        <mapping view_id="@id/key_pos_del" key_id="@id/softkey_del" />
        <mapping view_id="@id/key_pos_ime_action" key_id="@id/softkey_enter" />
        <mapping view_id="@id/key_pos_digit_right_symbol_1" key_id="@id/softkey_iphone_digit_more" />
        <mapping view_id="@id/key_pos_non_prime_symbol_1" key_id="@id/softkey_iphone_digit_punctuation" />
        <mapping view_id="@id/key_pos_space" key_id="@id/softkey_space_pinyin" />
        <mapping view_id="@id/key_pos_switch_to_smiley" key_id="@id/softkey_switch_to_emoji" />
    </key_mapping>
</framework>
''')


def _make_symbol_layout(decoded: Path) -> tuple[list[str], str]:
    positions = [
        f"key_pos_iphone_symbol_{index:02d}"
        for index in range(1, sum(SYMBOL_ROW_SIZES) + 1)
    ]
    rows = []
    offset = 0
    for row_size in SYMBOL_ROW_SIZES:
        row = "\n".join(
            _view(position, 1, "@style/SoftKey.BigInset")
            for position in positions[offset:offset + row_size]
        )
        offset += row_size
        rows.append(
            '    <LinearLayout android:orientation="horizontal" android:layout_width="fill_parent"'
            ' android:layout_height="0.0dip" android:layout_weight="1.0">\n'
            f"{row}\n    </LinearLayout>"
        )
    bottom = '''    <LinearLayout android:orientation="horizontal" android:layout_width="fill_parent"
      android:layout_height="0.0dip" android:layout_weight="1.0">
        <com.google.android.apps.inputmethod.libs.framework.keyboard.SoftKeyView
          android:id="@id/key_pos_back_to_prime" android:layout_width="0.0dip"
          android:layout_height="fill_parent" android:layout_weight="2.0" style="@style/SoftKey.Bottom.Dark" />
        <com.google.android.apps.inputmethod.libs.framework.keyboard.SoftKeyView
          android:id="@id/key_pos_space" android:layout_width="0.0dip"
          android:layout_height="fill_parent" android:layout_weight="4.0" style="@style/SoftKey.Bottom.Space" />
        <com.google.android.apps.inputmethod.libs.framework.keyboard.SoftKeyView
          android:id="@id/key_pos_ime_action" android:layout_width="0.0dip"
          android:layout_height="fill_parent" android:layout_weight="2.0" style="@style/SoftKey.Bottom.ImeAction" />
    </LinearLayout>'''
    layout = '''<?xml version="1.0" encoding="utf-8"?>
<LinearLayout android:orientation="vertical" android:weightSum="4.0" style="@style/BodyInner"
  xmlns:android="http://schemas.android.com/apk/res/android">
''' + "\n".join(rows) + "\n" + bottom + "\n</LinearLayout>\n"
    _write_new(decoded, "res/layout/keyboard_iphone_symbol_grid.xml", layout)
    _write_new(decoded, "res/layout/keyboard_iphone_symbol_body.xml", '''<?xml version="1.0" encoding="utf-8"?>
<com.google.android.apps.inputmethod.libs.framework.keyboard.SoftKeyboardView style="@style/Body"
  xmlns:android="http://schemas.android.com/apk/res/android">
    <include layout="@layout/keyboard_incognito_overlay_body" />
    <include layout="@layout/keyboard_iphone_symbol_grid" />
</com.google.android.apps.inputmethod.libs.framework.keyboard.SoftKeyboardView>
''')
    _write_new(decoded, "res/xml/keyboard_iphone_symbol_zh.xml", '''<?xml version="1.0" encoding="utf-8"?>
<framework>
    <keyboard id="@id/keyboard_non_prime_symbol_zh" class=".keyboard.Keyboard" initial_states="LOCK_KEYBOARD">
        <view layout="@layout/keyboard_non_prime_header_empty" scalable="false" type="header" />
        <view layout="@layout/keyboard_iphone_symbol_body" type="body">
            <softkeys href="@xml/softkeys_iphone_symbol_pages" />
            <softkeys href="@xml/softkeys_iphone_nine_key" />
            <softkeys href="@xml/softkeys_function" />
            <softkeys href="@xml/softkeys_function_ime_action" />
            <softkeys href="@xml/softkeys_function_zh_common" />
            <include href="@xml/keymapping_iphone_symbols" />
        </view>
    </keyboard>
</framework>
''')

    return positions, _symbol_softkey_xml(SYMBOL_PAGE_ONE, SYMBOL_PAGE_TWO)


def _symbol_softkey_xml(first: list[str], second: list[str]) -> str:
    entries: list[str] = []
    for page, values in ((1, first), (2, second)):
        for index, value in enumerate(values, start=1):
            if index == len(values):
                continue
            key_id = f"softkey_iphone_symbol_p{page}_{index:02d}"
            if value == "#+=":
                body = '''        <softkey id="@id/softkey_iphone_symbol_page_two" layout="@layout/softkey_label_medium_auto_centered" multi_touch="false">
            <action type="PRESS" keycode="KEYBOARD_STATE_ON" data="SHIFT" />
            <label location="@id/label" value="#+=" />
        </softkey>'''
            elif page == 2 and value == "123":
                body = '''        <softkey id="@id/softkey_iphone_symbol_page_one" layout="@layout/softkey_label_medium_auto_centered" multi_touch="false">
            <action type="PRESS" keycode="KEYBOARD_STATE_OFF" data="SHIFT" />
            <label location="@id/label" value="123" />
        </softkey>'''
            else:
                body = _symbol_softkey(key_id, value)
            entries.append(body)
    return '''<?xml version="1.0" encoding="utf-8"?>
<framework>
    <softkeys>
''' + "\n".join(entries) + '''
    </softkeys>
</framework>
'''


def _symbol_mapping_xml(positions: list[str], first: list[str], second: list[str]) -> str:
    def map_page(values: list[str], state: str | None) -> str:
        lines = []
        for index, value in enumerate(values, start=1):
            if index == len(values):
                key = "softkey_del"
            elif value == "#+=":
                key = "softkey_iphone_symbol_page_two"
            elif state and value == "123":
                key = "softkey_iphone_symbol_page_one"
            else:
                key = f"softkey_iphone_symbol_p{1 if state is None else 2}_{index:02d}"
            lines.append(
                f'        <mapping view_id="@id/{positions[index - 1]}" key_id="@id/{key}" />'
            )
        state_attr = f' state="{state}"' if state else ""
        return f"    <key_mapping{state_attr}>\n" + "\n".join(lines) + "\n    </key_mapping>"

    shared = '''    <key_mapping>
        <mapping view_id="@id/key_pos_back_to_prime" key_id="@id/softkey_iphone_back_pinyin" />
        <mapping view_id="@id/key_pos_space" key_id="@id/softkey_space_pinyin" />
        <mapping view_id="@id/key_pos_ime_action" key_id="@id/softkey_enter" />
    </key_mapping>'''
    return '''<?xml version="1.0" encoding="utf-8"?>
<framework>
''' + map_page(first, None) + "\n" + map_page(second, "SHIFT") + "\n" + shared + '''
</framework>
'''


def _patch_t9_reading_holder(decoded: Path) -> None:
    path = decoded / (
        "smali/com/google/android/apps/inputmethod/libs/framework/keyboard/T9Keyboard.smali"
    )
    old_reset = '''.method protected final a(Lcom/google/android/apps/inputmethod/libs/framework/core/metadata/KeyboardViewDef;)V
    .locals 2

    .prologue
    .line 9
    invoke-super {p0, p1}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/PrimeKeyboard;->a(Lcom/google/android/apps/inputmethod/libs/framework/core/metadata/KeyboardViewDef;)V

    .line 10
    iget-object v0, p1, Lcom/google/android/apps/inputmethod/libs/framework/core/metadata/KeyboardViewDef;->a:Lcom/google/android/apps/inputmethod/libs/framework/core/metadata/KeyboardViewDef$Type;

    sget-object v1, Lcom/google/android/apps/inputmethod/libs/framework/core/metadata/KeyboardViewDef$Type;->BODY:Lcom/google/android/apps/inputmethod/libs/framework/core/metadata/KeyboardViewDef$Type;

    if-ne v0, v1, :cond_0

    .line 11
    const/4 v0, 0x0

    iput-object v0, p0, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/T9Keyboard;->b:Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/NonAppendableCandidatesHolder;

    .line 12
    :cond_0
    return-void
.end method'''
    new_reset = '''.method protected final a(Lcom/google/android/apps/inputmethod/libs/framework/core/metadata/KeyboardViewDef;)V
    .locals 0

    invoke-super {p0, p1}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/PrimeKeyboard;->a(Lcom/google/android/apps/inputmethod/libs/framework/core/metadata/KeyboardViewDef;)V

    return-void
.end method'''
    _replace_once(path, old_reset, new_reset)

    old_view_binding = '''.method protected final a(Lcom/google/android/apps/inputmethod/libs/framework/keyboard/SoftKeyboardView;Lcom/google/android/apps/inputmethod/libs/framework/core/metadata/KeyboardViewDef;)V
    .locals 2

    .prologue
    .line 2
    invoke-super {p0, p1, p2}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/PrimeKeyboard;->a(Lcom/google/android/apps/inputmethod/libs/framework/keyboard/SoftKeyboardView;Lcom/google/android/apps/inputmethod/libs/framework/core/metadata/KeyboardViewDef;)V

    .line 3
    iget-object v0, p2, Lcom/google/android/apps/inputmethod/libs/framework/core/metadata/KeyboardViewDef;->a:Lcom/google/android/apps/inputmethod/libs/framework/core/metadata/KeyboardViewDef$Type;

    sget-object v1, Lcom/google/android/apps/inputmethod/libs/framework/core/metadata/KeyboardViewDef$Type;->BODY:Lcom/google/android/apps/inputmethod/libs/framework/core/metadata/KeyboardViewDef$Type;

    if-ne v0, v1, :cond_0

    .line 4
    const v0, 0x7f0f02b9

    .line 5
    invoke-virtual {p1, v0}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/SoftKeyboardView;->findViewById(I)Landroid/view/View;

    move-result-object v0

    check-cast v0, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/NonAppendableCandidatesHolder;

    iput-object v0, p0, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/T9Keyboard;->b:Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/NonAppendableCandidatesHolder;

    .line 6
    iget-object v0, p0, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/T9Keyboard;->b:Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/NonAppendableCandidatesHolder;

    if-eqz v0, :cond_0

    .line 7
    iget-object v0, p0, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/T9Keyboard;->b:Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/NonAppendableCandidatesHolder;

    invoke-interface {v0}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/NonAppendableCandidatesHolder;->clearCandidates()V

    .line 8
    :cond_0
    return-void
.end method'''
    new_view_binding = '''.method protected final a(Lcom/google/android/apps/inputmethod/libs/framework/keyboard/SoftKeyboardView;Lcom/google/android/apps/inputmethod/libs/framework/core/metadata/KeyboardViewDef;)V
    .locals 2

    invoke-super {p0, p1, p2}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/PrimeKeyboard;->a(Lcom/google/android/apps/inputmethod/libs/framework/keyboard/SoftKeyboardView;Lcom/google/android/apps/inputmethod/libs/framework/core/metadata/KeyboardViewDef;)V

    iget-object v0, p2, Lcom/google/android/apps/inputmethod/libs/framework/core/metadata/KeyboardViewDef;->a:Lcom/google/android/apps/inputmethod/libs/framework/core/metadata/KeyboardViewDef$Type;
    sget-object v1, Lcom/google/android/apps/inputmethod/libs/framework/core/metadata/KeyboardViewDef$Type;->HEADER:Lcom/google/android/apps/inputmethod/libs/framework/core/metadata/KeyboardViewDef$Type;
    if-ne v0, v1, :check_body

    const v0, 0x7f0f02b9
    invoke-virtual {p1, v0}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/SoftKeyboardView;->findViewById(I)Landroid/view/View;
    move-result-object v0
    check-cast v0, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/NonAppendableCandidatesHolder;
    iput-object v0, p0, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/T9Keyboard;->b:Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/NonAppendableCandidatesHolder;
    if-eqz v0, :view_done
    invoke-interface {v0}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/NonAppendableCandidatesHolder;->clearCandidates()V
    goto :view_done

    :check_body
    sget-object v1, Lcom/google/android/apps/inputmethod/libs/framework/core/metadata/KeyboardViewDef$Type;->BODY:Lcom/google/android/apps/inputmethod/libs/framework/core/metadata/KeyboardViewDef$Type;
    if-ne v0, v1, :view_done

    const v0, 0x7f0f02b9
    invoke-virtual {p1, v0}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/SoftKeyboardView;->findViewById(I)Landroid/view/View;
    move-result-object v0
    check-cast v0, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/NonAppendableCandidatesHolder;
    if-eqz v0, :view_done
    iput-object v0, p0, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/T9Keyboard;->b:Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/NonAppendableCandidatesHolder;
    invoke-interface {v0}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/NonAppendableCandidatesHolder;->clearCandidates()V

    :view_done
    return-void
.end method'''
    _replace_once(path, old_view_binding, new_view_binding)


def _make_prime_and_mode_softkeys(decoded: Path) -> list[str]:
    names = ["key_pos_iphone_en_switch"]
    names.extend([
        "softkey_iphone_nine_digits", "softkey_iphone_symbols", "softkey_iphone_switch_en",
        "softkey_iphone_back_pinyin", "softkey_iphone_back_abc", "softkey_iphone_digit_more",
        "softkey_iphone_digit_punctuation", "softkey_iphone_separator", "softkey_iphone_symbol_page_two",
        "softkey_iphone_symbol_page_one",
    ])
    xml = '''<?xml version="1.0" encoding="utf-8"?>
<framework>
    <softkeys>
''' + "\n".join([
        _softkey("softkey_iphone_nine_digits", "123", "SWITCH_KEYBOARD", "digit"),
        _softkey("softkey_iphone_symbols", "#@$", "SWITCH_KEYBOARD", "symbol"),
        _softkey("softkey_iphone_switch_en", "ABC", "SWITCH_TO_NEXT_LANGUAGE"),
        _softkey("softkey_iphone_back_pinyin", "拼音", "SWITCH_KEYBOARD", "prime"),
        _softkey("softkey_iphone_back_abc", "ABC", "SWITCH_TO_NEXT_LANGUAGE"),
        _softkey("softkey_iphone_digit_more", "更多", "SWITCH_KEYBOARD", "symbol"),
        '''        <softkey id="@id/softkey_iphone_separator" layout="@layout/softkey_label_medium_auto_centered"
            multi_touch="false" content_description="分隔">
            <action type="PRESS" keycode="APOSTROPHE" intention="DECODE" data="'" />
            <label location="@id/label" value="分隔" />
        </softkey>''',
        '''        <softkey id="@id/softkey_iphone_digit_punctuation" layout="@layout/softkey_label_medium_auto_centered"
            popup_timing="ON_GESTURE" multi_touch="false" content_description="标点">
            <action type="PRESS" keycode="SHOW_PUNCTUATION_CANDIDATES" intention="DECODE" />
            <action type="LONG_PRESS" data="1" keycode="KEYCODE_1" intention="COMMIT"
                popup_label="1" popup_layout="@layout/popup_square_bubble" />
            <label location="@id/label" value="，。?!" />
        </softkey>''',
    ]) + '''
    </softkeys>
</framework>
'''
    _write_new(decoded, "res/xml/softkeys_iphone_nine_key.xml", xml)
    return names


def apply_iphone_keyboard_patches(decoded: Path) -> None:
    """Create iPhone-style main, numeric and two-page symbol keys for Chinese 9-key only."""
    names = _make_prime_and_mode_softkeys(decoded)
    _make_prime_layout(decoded)
    _make_prime_header(decoded)
    _make_digit_layout(decoded)
    positions, symbol_softkeys = _make_symbol_layout(decoded)
    for page in (1, 2):
        page_size = len(SYMBOL_PAGE_ONE if page == 1 else SYMBOL_PAGE_TWO)
        names.extend(f"softkey_iphone_symbol_p{page}_{index:02d}" for index in range(1, page_size))
    names.extend(positions)
    # Register the two page controls and all positional keys before resource linking.
    _add_ids(decoded, names)
    _write_new(decoded, "res/xml/softkeys_iphone_symbol_pages.xml", symbol_softkeys)
    _write_new(decoded, "res/xml/keymapping_iphone_symbols.xml", _symbol_mapping_xml(
        positions,
        SYMBOL_PAGE_ONE,
        SYMBOL_PAGE_TWO,
    ))

    prime = decoded / "res/xml/keyboard_zh_cn_pinyin_9key.xml"
    _replace_once(prime,
                  '<view layout="@layout/keyboard_prime_header_chinese" scalable="false" type="header">',
                  '<view layout="@layout/keyboard_iphone_9key_header_chinese" scalable="false" type="header">')
    _replace_once(prime,
                  '            <include href="@xml/keymapping_header_zh_cn_pinyin_9key" />',
                  '            <include href="@xml/keymapping_header_zh_cn_pinyin_9key" />\n'
                  '            <include href="@xml/keymapping_iphone_header_reading_candidates" />')
    _replace_once(prime, '<view layout="@layout/keyboard_9key_chinese_body" type="body">',
                  '<view layout="@layout/keyboard_iphone_9key_chinese_body" type="body">')
    _replace_once(prime, '            <softkeys href="@xml/softkeys_function_zh" />',
                  '            <softkeys href="@xml/softkeys_function_zh" />\n'
                  '            <softkeys href="@xml/softkeys_iphone_nine_key" />')
    _replace_once(prime, '            <include href="@xml/keymapping_body_zh_cn_pinyin_9key" />',
                  '            <include href="@xml/keymapping_body_zh_cn_pinyin_9key" />\n'
                  '            <include href="@xml/keymapping_iphone_9key_prime" />')
    _write_new(decoded, "res/xml/keymapping_iphone_9key_prime.xml", '''<?xml version="1.0" encoding="utf-8"?>
<framework>
    <key_mapping>
        <mapping view_id="@id/key_pos_digit_1" key_id="@id/softkey_iphone_nine_digits" />
        <mapping view_id="@id/key_pos_digit_2" key_id="@id/softkey_iphone_digit_punctuation" />
        <mapping view_id="@id/key_pos_digit_3" key_id="@id/softkey_9key_abc" />
        <mapping view_id="@id/key_pos_digit_4" key_id="@id/softkey_9key_def" />
        <mapping view_id="@id/key_pos_digit_6" key_id="@id/softkey_iphone_symbols" />
        <mapping view_id="@id/key_pos_digit_7" key_id="@id/softkey_9key_ghi" />
        <mapping view_id="@id/key_pos_digit_8" key_id="@id/softkey_9key_jkl" />
        <mapping view_id="@id/key_pos_digit_9" key_id="@id/softkey_9key_mno" />
        <mapping view_id="@id/key_pos_iphone_en_switch" key_id="@id/softkey_iphone_switch_en" />
        <mapping view_id="@id/key_pos_digit_symbol_1" key_id="@id/softkey_9key_pqrs" />
        <mapping view_id="@id/key_pos_digit_symbol_2" key_id="@id/softkey_9key_tuv" />
        <mapping view_id="@id/key_pos_digit_right_symbol_2" key_id="@id/softkey_9key_wxyz" />
        <mapping view_id="@id/key_pos_digit_right_symbol_1" key_id="@id/softkey_iphone_separator" />
        <mapping view_id="@id/key_pos_switch_to_smiley" key_id="@id/softkey_switch_to_emoji" />
    </key_mapping>
    <key_mapping state="SHIFT">
        <mapping view_id="@id/key_pos_digit_3" key_id="@id/softkey_9key_up_abc" />
        <mapping view_id="@id/key_pos_digit_4" key_id="@id/softkey_9key_up_def" />
        <mapping view_id="@id/key_pos_digit_7" key_id="@id/softkey_9key_up_ghi" />
        <mapping view_id="@id/key_pos_digit_8" key_id="@id/softkey_9key_up_jkl" />
        <mapping view_id="@id/key_pos_digit_9" key_id="@id/softkey_9key_up_mno" />
        <mapping view_id="@id/key_pos_digit_symbol_1" key_id="@id/softkey_9key_up_pqrs" />
        <mapping view_id="@id/key_pos_digit_symbol_2" key_id="@id/softkey_9key_up_tuv" />
        <mapping view_id="@id/key_pos_digit_right_symbol_2" key_id="@id/softkey_9key_up_wxyz" />
    </key_mapping>
</framework>
''')

    ime = decoded / "res/xml/ime_zh_cn_pinyin_9key.xml"
    _replace_once(ime, '<keyboard type="digit" def="@xml/keyboard_non_prime_digit" />',
                  '<keyboard type="digit" def="@xml/keyboard_iphone_9key_digit" />')
    _replace_once(ime, '<keyboard type="symbol" def="@xml/keyboard_non_prime_symbol_zh" />',
                  '<keyboard type="symbol" def="@xml/keyboard_iphone_symbol_zh" />')

    # The holder is the same stock T9 view class hierarchy, but lays its
    # generated SoftKeyDefs out horizontally. Its PRESS actions, listener and
    # view mapping still come from the 2.1.10 engine.
    candidate_helper = decoded / (
        "smali/com/google/android/inputmethod/pinyin/"
        "HorizontalReadingTextCandidateHolderView.smali"
    )
    if candidate_helper.exists():
        raise RuntimeError(f"Refusing to overwrite horizontal reading view: {candidate_helper}")
    candidate_helper.parent.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(
        Path(__file__).resolve().parents[1]
        / "patches/smali/HorizontalReadingTextCandidateHolderView.smali",
        candidate_helper,
    )
    _patch_t9_reading_holder(decoded)
