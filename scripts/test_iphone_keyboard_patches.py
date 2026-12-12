#!/usr/bin/env python3
"""Structural checks for the Chinese 9-key iPhone layout generator."""

from __future__ import annotations

from pathlib import Path
import sys
import tempfile
import xml.etree.ElementTree as ET

from iphone_keyboard_patches import (
    SYMBOL_PAGE_ONE,
    SYMBOL_PAGE_TWO,
    SYMBOL_ROW_SIZES,
    apply_iphone_keyboard_patches,
)


def require(condition: bool, message: str) -> None:
    if not condition:
        raise AssertionError(message)


def main() -> int:
    with tempfile.TemporaryDirectory(prefix="iphone-nine-key-") as directory:
        root = Path(directory)
        xml = root / "res/xml"
        values = root / "res/values"
        xml.mkdir(parents=True)
        values.mkdir(parents=True)
        (xml / "keyboard_zh_cn_pinyin_9key.xml").write_text(
            '<framework>\n'
            '        <view layout="@layout/keyboard_prime_header_chinese" scalable="false" type="header">\n'
            '            <softkeys href="@xml/softkeys_header_prime" />\n'
            '            <include href="@xml/keymapping_header_zh_cn_pinyin_9key" />\n'
            '        </view>\n'
            '        <view layout="@layout/keyboard_9key_chinese_body" type="body">\n'
            '            <softkeys href="@xml/softkeys_function_zh" />\n'
            '            <include href="@xml/keymapping_body_zh_cn_pinyin_9key" />\n'
            '            <include href="@xml/keymapping_body_zh_cn_candidates_with_reading_text_candidates" />\n'
            '        </view>\n'
            '</framework>',
            encoding="utf-8",
        )
        (xml / "ime_zh_cn_pinyin_9key.xml").write_text(
            '<framework>\n'
            '<keyboard type="digit" def="@xml/keyboard_non_prime_digit" />\n'
            '<keyboard type="symbol" def="@xml/keyboard_non_prime_symbol_zh" />\n'
            '</framework>',
            encoding="utf-8",
        )
        for filename, key_id in (
            ("softkeys_function.xml", "softkey_del"),
            ("softkeys_function_ime_action.xml", "softkey_enter"),
            ("softkeys_function_zh_common.xml", "softkey_space_pinyin"),
        ):
            (xml / filename).write_text(
                f'<framework><softkeys><softkey id="@id/{key_id}" /></softkeys></framework>',
                encoding="utf-8",
            )

        t9_keyboard = root / (
            "smali/com/google/android/apps/inputmethod/libs/framework/keyboard/"
            "T9Keyboard.smali"
        )
        t9_keyboard.parent.mkdir(parents=True)
        t9_keyboard.write_text('''.method protected final a(Lcom/google/android/apps/inputmethod/libs/framework/core/metadata/KeyboardViewDef;)V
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
.end method

.method protected final a(Lcom/google/android/apps/inputmethod/libs/framework/keyboard/SoftKeyboardView;Lcom/google/android/apps/inputmethod/libs/framework/core/metadata/KeyboardViewDef;)V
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
.end method
''', encoding="utf-8")

        apply_iphone_keyboard_patches(root)
        resources = root / "res"
        for path in resources.rglob("*.xml"):
            ET.parse(path)

        ime = (xml / "ime_zh_cn_pinyin_9key.xml").read_text(encoding="utf-8")
        require("keyboard_iphone_9key_digit" in ime, "Chinese 9-key digit page is not routed")
        require("keyboard_iphone_symbol_zh" in ime, "Chinese 9-key symbol page is not routed")
        symbol_keyboard = ET.parse(xml / "keyboard_iphone_symbol_zh.xml").getroot()
        defined_softkeys = set()
        for declaration in symbol_keyboard.iter("softkeys"):
            href = declaration.attrib.get("href")
            if not href:
                continue
            softkey_path = xml / f"{href.removeprefix('@xml/')}.xml"
            require(softkey_path.exists(), f"symbol page softkey resource is missing: {href}")
            defined_softkeys.update(
                node.attrib["id"]
                for node in ET.parse(softkey_path).iter("softkey")
                if "id" in node.attrib
            )
        symbol_mapping = ET.parse(xml / "keymapping_iphone_symbols.xml").getroot()
        mapped_softkeys = {
            node.attrib["key_id"]
            for node in symbol_mapping.iter("mapping")
        }
        require(mapped_softkeys <= defined_softkeys,
                "symbol page references softkeys not declared by its keyboard: "
                + ", ".join(sorted(mapped_softkeys - defined_softkeys)))
        prime = (xml / "keyboard_zh_cn_pinyin_9key.xml").read_text(encoding="utf-8")
        require("keyboard_iphone_9key_chinese_body" in prime, "prime layout is not replaced")
        require("keymapping_iphone_9key_prime" in prime, "prime mappings are not connected")
        prime_mapping = ET.parse(xml / "keymapping_iphone_9key_prime.xml").getroot()
        punctuation_target = next(
            node.attrib["key_id"] for node in prime_mapping.iter("mapping")
            if node.attrib.get("view_id") == "@id/key_pos_digit_2"
        )
        require(punctuation_target == "@id/softkey_iphone_digit_punctuation",
                "the 9-key 1 position must open the punctuation candidates")
        mode_softkeys = ET.parse(xml / "softkeys_iphone_nine_key.xml").getroot()
        punctuation = next(
            node for node in mode_softkeys.iter("softkey")
            if node.attrib.get("id") == "@id/softkey_iphone_digit_punctuation"
        )
        punctuation_actions = punctuation.findall("action")
        require(any(action.attrib.get("type") == "PRESS"
                    and action.attrib.get("keycode") == "SHOW_PUNCTUATION_CANDIDATES"
                    for action in punctuation_actions),
                "the 9-key punctuation softkey must show native punctuation candidates")
        require(any(action.attrib.get("type") == "LONG_PRESS"
                    and action.attrib.get("keycode") == "KEYCODE_1"
                    and action.attrib.get("data") == "1"
                    for action in punctuation_actions),
                "long-pressing the 9-key punctuation softkey must commit 1")
        digit_mapping = ET.parse(xml / "keymapping_iphone_9key_digit.xml").getroot()
        abc_target = next(
            node.attrib["key_id"] for node in digit_mapping.iter("mapping")
            if node.attrib.get("view_id") == "@id/key_pos_digit_symbol_2"
        )
        require(abc_target == "@id/softkey_iphone_back_abc",
                "the digit-page ABC key must return to the letter keyboard")
        abc = next(
            node for node in mode_softkeys.iter("softkey")
            if node.attrib.get("id") == "@id/softkey_iphone_back_abc"
        )
        require(any(action.attrib.get("keycode") == "SWITCH_TO_NEXT_LANGUAGE"
                    for action in abc.findall("action")),
                "the digit-page ABC key must switch to the next language")

        candidate_header = resources / "layout/keyboard_iphone_9key_candidates_header_inner.xml"
        header_text = candidate_header.read_text(encoding="utf-8")
        require("HorizontalReadingTextCandidateHolderView" in header_text,
                "the iPhone header must render reading candidates horizontally")
        require('android:id="@id/softkey_holder_9key_left_panel"' in header_text,
                "T9 must keep the native reading-candidate holder ID")
        require('default_sub_view_count="9"' in header_text,
                "the iPhone reading strip must allocate nine candidate slots")
        require("keyboard_iphone_9key_header_chinese" in prime,
                "the custom reading strip must appear above the Chinese candidate bar")
        header_mapping = ET.parse(xml / "keymapping_iphone_header_reading_candidates.xml").getroot()
        require(any(node.attrib.get("group_view_id") == "@id/softkey_holder_9key_left_panel"
                    for node in header_mapping.iter("keygroup_mapping")),
                "the header reading strip must keep the native T9 candidate mapping")
        require("keymapping_body_zh_cn_candidates_with_reading_text_candidates" in prime,
                "the stock candidate mapping must stay connected for native selection")
        body_text = (resources / "layout/keyboard_iphone_9key_chinese_body.xml").read_text(
            encoding="utf-8")
        require("keyboard_candidates_body_chinese_9key_inner" in body_text,
                "expanded candidates must retain the stock T9 body")
        t9_text = t9_keyboard.read_text(encoding="utf-8")
        require("KeyboardViewDef$Type;->HEADER" in t9_text
                and "HorizontalReadingTextCandidateHolder" not in t9_text,
                "T9 must route its native reading list into the header holder")

        layouts = {
            "prime": resources / "layout/keyboard_iphone_9key_input_area.xml",
            "digit": resources / "layout/keyboard_iphone_9key_digit_grid.xml",
            "symbols": resources / "layout/keyboard_iphone_symbol_grid.xml",
        }
        prime_ids = [node.attrib["{http://schemas.android.com/apk/res/android}id"]
                     for node in ET.parse(layouts["prime"]).iter()
                     if "{http://schemas.android.com/apk/res/android}id" in node.attrib]
        require(len(prime_ids) == len(set(prime_ids)), "prime layout has duplicate view IDs")
        require("@id/key_pos_iphone_en_switch" in prime_ids, "ABC switch position is missing")
        require("@id/key_pos_ime_action" in prime_ids, "enter key position is missing")
        prime_mapping_text = (xml / "keymapping_iphone_9key_prime.xml").read_text(encoding="utf-8")
        require("@id/softkey_iphone_separator" in prime_mapping_text,
                "the prime keyboard must keep its syllable-separator key")

        digit_ids = [node.attrib["{http://schemas.android.com/apk/res/android}id"]
                     for node in ET.parse(layouts["digit"]).iter()
                     if "{http://schemas.android.com/apk/res/android}id" in node.attrib]
        require(len(digit_ids) == len(set(digit_ids)), "digit layout has duplicate view IDs")
        require("@id/key_pos_digit_0" in digit_ids, "zero key is missing")
        require("@id/key_pos_back_to_prime" in digit_ids, "pinyin return key is missing")
        digit_root = ET.parse(layouts["digit"]).getroot()
        enter = next(node for node in digit_root.iter()
                     if node.attrib.get("{http://schemas.android.com/apk/res/android}id")
                     == "@id/key_pos_ime_action")
        require(enter.attrib.get("{http://schemas.android.com/apk/res/android}layout_height")
                == "0.0dip", "vertical Enter key must span its assigned row weights")
        require(enter.attrib.get("{http://schemas.android.com/apk/res/android}layout_width")
                == "fill_parent", "vertical Enter key must fill the right column")
        require(any(node.attrib.get("view_id") == "@id/key_pos_digit_right_symbol_1"
                    and node.attrib.get("key_id") == "@id/softkey_iphone_digit_more"
                    for node in digit_mapping.iter("mapping")),
                "the numeric page must retain its symbol-page access key")

        symbol_root = ET.parse(layouts["symbols"]).getroot()
        require(symbol_root.attrib.get("{http://schemas.android.com/apk/res/android}weightSum")
                == f"{len(SYMBOL_ROW_SIZES) + 1}.0",
                "symbol grid weightSum must match its three key rows plus footer")
        symbol_positions = [node.attrib["{http://schemas.android.com/apk/res/android}id"]
                            for node in symbol_root.iter()
                            if "{http://schemas.android.com/apk/res/android}id" in node.attrib]
        require(sum("key_pos_iphone_symbol_" in position for position in symbol_positions)
                == sum(SYMBOL_ROW_SIZES), "symbol pages must have 28 positions")
        symbol_rows = list(symbol_root)[:3]
        row_sizes = [len(row) for row in symbol_rows]
        require(row_sizes == list(SYMBOL_ROW_SIZES),
                "symbol rows must contain 10, 10 and 8 centered keys")
        bottom_row = list(symbol_root)[3]
        bottom_weights = [
            child.attrib.get("{http://schemas.android.com/apk/res/android}layout_weight")
            for child in bottom_row
        ]
        require(bottom_weights == ["2.0", "4.0", "2.0"],
                "symbol footer must align pinyin, space and Enter as 1:2:1")
        page1 = symbol_mapping.find("key_mapping")
        page2 = symbol_mapping.find("key_mapping[@state='SHIFT']")
        require(page1 is not None and len(page1.findall("mapping")) == len(SYMBOL_PAGE_ONE),
                "first symbol page must map all keys")
        require(page2 is not None and len(page2.findall("mapping")) == len(SYMBOL_PAGE_TWO),
                "second symbol page must map all keys")
        page1_keys = [node.attrib["key_id"] for node in page1.findall("mapping")]
        page2_keys = [node.attrib["key_id"] for node in page2.findall("mapping")]
        require(page1_keys[20] == "@id/softkey_iphone_symbol_page_two",
                "#+= must be the first key of row three on symbol page one")
        require(page2_keys[20] == "@id/softkey_iphone_symbol_page_one",
                "123 must be the first key of row three on symbol page two")
        require(page1_keys[-1] == "@id/softkey_del" and page2_keys[-1] == "@id/softkey_del",
                "the final key on both symbol pages must be Backspace")
        print("iPhone 9-key resource structure passed")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
