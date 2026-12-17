#!/usr/bin/env python3
"""Verify the five-row iPhone-style Chinese 9-key layout and key actions."""
from __future__ import annotations

import argparse
import json
import math
import re
from pathlib import Path
import xml.etree.ElementTree as ET


ANDROID = "{http://schemas.android.com/apk/res/android}"
EXPECTED_T9_PUNCTUATION_ROWS = (
    ('，', '。', '？', '！', '……', '～', '#'),
    ('：', '、', '“”', '‘’', '（）', '-'),
    ('——', '；', '@', '*', '_', '~'),
    ('%', '&', '·', '•', '/', '\\'),
    ('《》', '〈〉', '「」', '『』', '〔〕', '【】'),
    ('［］', '[]', '｛｝', '{}', '()', '<>'),
    ('+', '−', '×', '÷', '=', '^'),
    ('¥', '$', '£', '€', '°C', '°F'),
    (',', '.', ':', ';', '?', '!'),
    ('｜', '|', '←', '↑', '→', '↓'),
    ('"', "'", '…', '￥', '＄', '￡'),
    ('＋', '－', '／', '＼', '＝', '°'),
    ('＊', '＃', '＠', '％', '＆', '＿'),
)
EXPECTED_DIGIT_PUNCTUATION_ROWS = (
    (',', ':', '-', '/', '%', '¥'),
    ('$', '@', '#', '^', '+', '−'),
    ('×', '÷', '=', '()', '°', '℃'),
    ('°F', '£', '€'),
)

EXPECTED_POSITIONS = {
    "@id/iphone_9key_left_123": (0, 0),
    "@id/iphone_9key_punctuation": (0, 1),
    "@id/key_pos_9key_2": (0, 2),
    "@id/key_pos_9key_3": (0, 3),
    "@id/key_pos_del": (0, 4),
    "@id/iphone_9key_left_symbol": (1, 0),
    "@id/key_pos_9key_4": (1, 1),
    "@id/key_pos_9key_5": (1, 2),
    "@id/key_pos_9key_6": (1, 3),
    "@id/key_pos_move_cursor": (1, 4),
    "@id/iphone_9key_left_english": (2, 0),
    "@id/key_pos_9key_7": (2, 1),
    "@id/key_pos_9key_8": (2, 2),
    "@id/key_pos_9key_9": (2, 3),
    "@id/key_pos_shift": (2, 4),
    "@id/key_pos_bottom_symbol_1": (3, 0),
    "@id/iphone_9key_globe": (3, 1),
    "@id/key_pos_space": (3, 2),
}


def require(condition: bool, message: str) -> None:
    if not condition:
        raise RuntimeError(message)


def xml(path: Path) -> ET.Element:
    return ET.parse(path).getroot()


def require_float(node: ET.Element, name: str, expected: float, message: str) -> None:
    raw = node.get(ANDROID + name)
    try:
        actual = float(raw.removesuffix("dip").removesuffix("dp"))
    except (AttributeError, ValueError):
        raise RuntimeError(f"{message}: {raw!r}") from None
    require(math.isclose(actual, expected, rel_tol=0.0, abs_tol=1e-6), message)


def normalize_label(value: str | None) -> str | None:
    if value is None:
        return None
    # Apktool escapes a literal # when it decodes binary resources and may
    # normalize the full-width yen sign to the visually equivalent yen sign.
    return value.replace(r"\#", "#").replace("¥", "￥")


def verify(decoded: Path) -> None:
    layout = xml(decoded / "res/layout/keyboard_9key_input_area.xml")
    require(layout.tag == "GridLayout", "Keyboard body must use an aligned grid")
    require(layout.get(ANDROID + "columnCount") == "5", "Keyboard must have five aligned columns")
    require(layout.get(ANDROID + "rowCount") == "4", "Keyboard must have four rows below the candidate area")
    require_float(layout, "layout_weight", 1000.0, "Grid must fill the available keyboard body")
    require_float(layout, "layout_height", 0.0, "Grid must share its parent's weighted height")

    views = {node.get(ANDROID + "id"): node for node in layout if node.get(ANDROID + "id")}
    require(set(views) == set(EXPECTED_POSITIONS), "Grid must contain all 18 intended key cells exactly once")
    for view_id, (row, column) in EXPECTED_POSITIONS.items():
        node = views[view_id]
        require(node.get(ANDROID + "layout_row") == str(row), f"Wrong row: {view_id}")
        require(node.get(ANDROID + "layout_column") == str(column), f"Wrong column: {view_id}")
        require(node.get(ANDROID + "layout_gravity") in ("fill", "0x00000077", "119"), f"Key does not fill its cell: {view_id}")
        if column == 0:
            require_float(node, "layout_rowWeight", 1.0, f"Row weight missing: {view_id}")
        else:
            require(ANDROID + "layout_rowWeight" not in node.attrib, f"Row weight is duplicated: {view_id}")
        if row == 0:
            require_float(node, "layout_columnWeight", 1.0, f"Column weight missing: {view_id}")
        else:
            require(ANDROID + "layout_columnWeight" not in node.attrib, f"Column weight is duplicated: {view_id}")
    require(views["@id/key_pos_shift"].get(ANDROID + "layout_rowSpan") == "2", "One enter key must span the last two rows")
    require(views["@id/key_pos_space"].get(ANDROID + "layout_columnSpan") == "2", "Space key must span the two center bottom cells")
    require("@id/key_pos_ime_action" not in views, "A duplicate enter key remains")
    require("@id/key_pos_digit_0" not in views, "Zero must remain a long-press on the pinyin space key")
    require("@id/key_pos_9key_1" not in views, "The custom 1-mark key must not be duplicated")

    candidate_body = xml(decoded / "res/layout/keyboard_candidates_body_chinese_9key_inner.xml")
    require(
        candidate_body.tag == "LinearLayout",
        "The Chinese T9 candidate panel must keep the platform-native container for reliable IME inflation",
    )
    candidate_includes = [item.get("layout") for item in candidate_body.findall("include")]
    require(
        candidate_includes == [
            "@layout/keyboard_candidates_body_inner_reading_text_candidates_with_function_key_panel",
            "@layout/keyboard_candidates_body_inner_pageable_candidates_panel",
            "@layout/keyboard_candidates_body_inner_9key_right_panel",
        ],
        "The T9 candidate panel must retain its native candidate and function-key children",
    )

    body = xml(decoded / "res/layout/keyboard_9key_body_inner.xml")
    require(
        [item.get("layout") for item in body.findall("include")] == ["@layout/keyboard_9key_input_area"],
        "Grid must fill the body without a second bottom row",
    )
    require(
        not any(item.get(ANDROID + "id") == "@id/softkey_holder_9key_left_panel" for item in body.iter()),
        "Reading candidates must not consume T9 body height",
    )

    keyboard = xml(decoded / "res/xml/keyboard_zh_cn_pinyin_9key.xml").find("keyboard")
    require(keyboard is not None, "Missing Chinese T9 keyboard definition")
    require(
        keyboard.get("class") == "com.google.android.inputmethod.pinyin.IphoneT9Keyboard",
        "Chinese T9 must bind reading candidates to its header",
    )
    header_ref = next((item for item in keyboard.findall("view") if item.get("type") == "header"), None)
    require(header_ref is not None and header_ref.get("layout") == "@layout/keyboard_iphone_t9_header",
            "Chinese T9 must use the taller iPhone candidate header")
    header = xml(decoded / "res/layout/keyboard_iphone_t9_header.xml")
    require(header.tag == "com.google.android.inputmethod.pinyin.T9HeaderView",
            "The T9 header must preserve SoftKeyboardView event dispatch")
    header_column = next((item for item in header if item.tag == "LinearLayout"), None)
    require(header_column is not None and header_column.get(ANDROID + "orientation") == "vertical",
            "The reading strip and existing header must be vertically stacked")
    require(header_column.get(ANDROID + "layout_height") == "fill_parent",
            "Header contents must follow its dynamic height")
    require(len(header_column) == 2, "Header must contain the reading strip and existing header")
    reading_view, regular_header = list(header_column)
    require(reading_view.get("default_sub_view_count") == "1", "Horizontal candidates must use the full row height")
    require(reading_view.get(ANDROID + "visibility") == "invisible", "The empty reading row must reserve space from keyboard open")
    require_float(reading_view, "layout_height", 40.0, "Reading candidates need a tappable row height")
    require(
        reading_view.tag == "com.google.android.inputmethod.pinyin.HorizontalReadingTextCandidateHolderView"
        and reading_view.get(ANDROID + "id") == "@id/softkey_holder_9key_left_panel",
        "The top strip must be the native selectable T9 reading-candidate holder",
    )
    require(regular_header.tag == "FrameLayout", "Existing candidate/header layer must stay below pinyin")
    require(regular_header.get(ANDROID + "layout_height") == "@dimen/keyboard_header_height",
            "Existing Chinese candidate/header geometry must be retained")
    regular_header_text = ET.tostring(regular_header, encoding="unicode")
    require("keyboard_prime_header_inner_chinese" in regular_header_text
            and "keyboard_candidates_header_inner" in regular_header_text
            and "HeaderPlatformHostView" in regular_header_text,
            "Existing Chinese header, Hanzi candidates, and platform slot must remain intact")
    helper = (decoded / (
        "smali/com/google/android/inputmethod/pinyin/"
        "HorizontalReadingTextCandidateHolderView.smali"
    )).read_text(encoding="utf-8")
    clear_method = helper.split(".method public clearCandidates()V", 1)[1].split(".end method", 1)[0]
    require("const/4 v0, 0x4" in clear_method,
            "Clearing T9 candidates must hide content while preserving the row's layout space")
    require("->resetPosition()V" in clear_method and "->scrollTo(II)V" in helper,
            "Clearing the reading row must return to its first candidate")
    require("->measureText(Ljava/lang/String;)F" in helper and "->weight:F" in helper,
            "Reading keys need space for full-size labels and must share any extra width")
    require("->getScaledTouchSlop()I" in helper and "->scrollBy(II)V" in helper
            and "ScrollTouchCompat;->markScrolling()V" in helper,
            "Horizontal dragging must cancel the outer IME key without blocking taps")
    height_method = helper.split(".method private updateHeaderHeight()V", 1)[1].split(".end method", 1)[0]
    require("LayoutParams;->height:I" in height_method
            and "->setReadingRowHeight(I)V" in height_method
            and "->getVisibility()" not in height_method,
            "The T9 reading row height must stay reserved regardless of candidate visibility")
    native_holder = "Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/ReadingTextCandidateHolderView;"
    require(f".super {native_holder}" in helper, "Reading row must inherit native candidate selection")
    require(
        f"{native_holder}->putCandidates(Ljava/util/List;)I" in helper,
        "Reading row must pass the original Candidate objects to native binding",
    )
    keyboard_helper = (decoded / "smali/com/google/android/inputmethod/pinyin/IphoneT9Keyboard.smali").read_text(encoding="utf-8")
    require("->findViewById(I)" in keyboard_helper and "0x7f0f02b9" in keyboard_helper,
            "T9 must discover the new header holder")
    require("HorizontalReadingTextCandidateHolderView;->putCandidates(Ljava/util/List;)I" in keyboard_helper,
            "T9 must populate selectable reading candidates in the header")
    require("PrimeKeyboard;->setReadingTextCandidates(Ljava/util/List;)V" in keyboard_helper,
            "Native Chinese candidate updates must remain connected")
    header_helper = (decoded / "smali/com/google/android/inputmethod/pinyin/T9HeaderView.smali").read_text(encoding="utf-8")
    require("SoftKeyboardView;" in header_helper and "->setLayoutParams(" in header_helper,
            "Header expansion must keep framework touch dispatch and reserve strip height")

    left = xml(decoded / "res/xml/keymapping_body_zh_cn_pinyin_9key_left_panel.xml")
    left_entries = left.findall(".//mapping")
    left_map = {item.get("view_id"): item.get("key_id") for item in left_entries}
    expected_left = {
        "@id/iphone_9key_left_123": "@id/softkey_iphone_9key_left_number",
        "@id/iphone_9key_punctuation": "@id/softkey_iphone_9key_punctuation",
        "@id/iphone_9key_left_symbol": "@id/softkey_iphone_9key_left_symbols",
        "@id/iphone_9key_left_english": "@id/softkey_iphone_9key_left_english",
        "@id/iphone_9key_globe": "@id/softkey_switch_to_next_language",
    }
    for view_id, key_id in expected_left.items():
        require(
            sum(item.get("view_id") == view_id for item in left_entries) == 1,
            f"Duplicate or missing left-key mapping: {view_id}",
        )
        require(left_map.get(view_id) == key_id, f"Wrong action mapping: {view_id}")

    functions = xml(decoded / "res/xml/softkeys_function.xml")
    definitions = {item.get("id"): item for item in functions.findall(".//softkey")}
    expected_keys = (
        ("@id/softkey_iphone_9key_left_number", "123", "SWITCH_KEYBOARD", "digit"),
        ("@id/softkey_iphone_9key_left_symbols", "#@" + chr(0xffe5), "SWITCH_KEYBOARD", "symbol"),
        ("@id/softkey_iphone_9key_left_english", "ABC", "SWITCH_LANGUAGE", "en"),
    )
    for key_id, label, keycode, data in expected_keys:
        node = definitions.get(key_id)
        require(node is not None, f"Missing key definition: {key_id}")
        label_node = node.find("label")
        action_node = node.find("action")
        actual_label = label_node.get("value") if label_node is not None else None
        require(normalize_label(actual_label) == normalize_label(label), f"Wrong key label: {key_id}")
        require(action_node is not None and action_node.get("keycode") == keycode, f"Wrong key action: {key_id}")
        require(action_node.get("data") == data, f"Wrong key target: {key_id}")

    punctuation = definitions.get("@id/softkey_iphone_9key_punctuation")
    require(punctuation is not None, "Missing punctuation/1 key definition")
    punctuation_labels = {node.get("location"): node.get("value") for node in punctuation.findall("label")}
    require(punctuation_labels.get("@id/label") == ",.?!", "The 1 key must show the common punctuation mark")
    require(punctuation_labels.get("@id/label_sup") == "1", "The punctuation key must retain its 1 marker")
    punctuation_actions = {node.get("type"): node for node in punctuation.findall("action")}
    press = punctuation_actions.get("PRESS")
    long_press = punctuation_actions.get("LONG_PRESS")
    require(press is not None and press.get("keycode") == "SHOW_PUNCTUATION_CANDIDATES", "Tapping the 1 key must open punctuation candidates")
    require(press.get("data") == "iphone_t9_symbols_replace_comma", "Missing T9 comma selector")
    require(press.get("intention") == "DECODE", "Punctuation candidates must use the decoder")
    require(long_press is not None and long_press.get("keycode") == "KEYCODE_1" and long_press.get("data") == "1", "Long-pressing the 1 key must insert 1")

    globe = definitions.get("@id/softkey_switch_to_next_language")
    require(globe is not None, "Missing bottom-row globe key")
    globe_action = globe.find("action")
    globe_icon = globe.find("icon")
    require(globe_action is not None and globe_action.get("keycode") == "SWITCH_TO_NEXT_LANGUAGE", "Globe key must switch input languages")
    require(globe_icon is not None and globe_icon.get("value") == "@attr/IconGlobeEnabled", "Bottom-row language key must show the globe icon")
    for key_id, expected_action in (
        ("@id/softkey_switch_to_emoji", "@string/action_key_popup_emoji_data"),
        ("@id/softkey_switch_to_emoticon", "@string/action_key_popup_emoticon_data"),
    ):
        node = definitions.get(key_id)
        require(node is not None, f"Missing emoji/emoticon key definition: {key_id}")
        action = node.find("action")
        require(action is not None and action.get("data") == expected_action, f"Wrong emoji/emoticon action: {key_id}")

    right = xml(decoded / "res/xml/keymapping_body_zh_cn_pinyin_9key_right_panel.xml")
    default = right.find("./key_mapping")
    require(default is not None, "Missing default right-side mappings")
    right_map = {item.get("view_id"): item.get("key_id") for item in default.findall("mapping")}
    require(right_map.get("@id/key_pos_del") == "@id/softkey_del", "Backspace key changed")
    require(right_map.get("@id/key_pos_move_cursor") == "@id/softkey_switch_to_emoticon", "Right-side middle key must open emoticons")
    require(right_map.get("@id/key_pos_shift") == "@id/softkey_enter", "Right-side key must confirm input")
    for state in right.findall("./key_mapping"):
        for view_id in ("@id/key_pos_move_cursor", "@id/key_pos_shift"):
            mapped = next((item for item in state.findall("mapping") if item.get("view_id") == view_id), None)
            if mapped is not None:
                expected = "@id/softkey_switch_to_emoticon" if view_id == "@id/key_pos_move_cursor" else "@id/softkey_enter"
                require(mapped.get("key_id") == expected, f"Right-side key changed in {state.get('state', 'default')} state")
    emoticon_states = {
        state.get("state", "default")
        for state in right.findall("./key_mapping")
        if any(item.get("view_id") == "@id/key_pos_move_cursor" for item in state.findall("mapping"))
    }
    require(emoticon_states == {"default", "SHIFT", "COMPOSING"}, "Emoticon key must work in all typing states")

    digits = xml(decoded / "res/xml/keymapping_9key.xml")
    mapping = digits.find("./key_mapping")
    require(mapping is not None, "Missing native T9 digit mappings")
    digit_keys = {item.get("view_id"): item.get("key_id") for item in mapping.findall("mapping")}
    for digit, letters in zip(("2", "3", "4", "5", "6", "7", "8", "9"), ("abc", "def", "ghi", "jkl", "mno", "pqrs", "tuv", "wxyz")):
        row = "0" if digit in ("2", "3") else "1" if digit in ("4", "5", "6") else "2"
        column = str(int(digit) if row == "0" else int(digit) - 3 if row == "1" else int(digit) - 6)
        view_id = f"@id/key_pos_9key_{digit}"
        require(digit_keys.get(view_id) == f"@id/softkey_9key_{letters}", f"Native letter mapping changed for {digit}")
        require(views[view_id].get(ANDROID + "layout_row") == row and views[view_id].get(ANDROID + "layout_column") == column, f"Digit {digit} is out of position")

    expected_space_maps = (
        (None, "@id/softkey_9key_space_pinyin_zh"),
        ("SHIFT_LOCK", "@id/softkey_9key_space_zh_shifted"),
        ("CANDIDATE_HIGHLIGHTED+SHIFT_LOCK", "@id/softkey_9key_space_zh_shifted"),
    )
    space_file = xml(decoded / "res/xml/keymapping_zh_cn_pinyin_9key_space.xml")
    actual_space_maps = []
    for state in space_file.findall("./key_mapping"):
        item = next((child for child in state.findall("mapping") if child.get("view_id") == "@id/key_pos_space"), None)
        if item is not None:
            actual_space_maps.append((state.get("state"), item.get("key_id")))
    require(tuple(actual_space_maps) == expected_space_maps, "Pinyin space key mappings must retain all native states")
    space_definition = xml(decoded / "res/xml/softkeys_function_space_zh.xml").find(".//softkey[@id='@id/softkey_9key_space_pinyin_zh']")
    require(space_definition is not None, "Missing native pinyin space key")
    space_actions = {item.get("type"): item for item in space_definition.findall("action")}
    require(space_actions.get("PRESS") is not None and space_actions["PRESS"].get("keycode") == "SPACE", "Pinyin space must retain its native press behavior")
    require(space_actions.get("LONG_PRESS") is not None and space_actions["LONG_PRESS"].get("keycode") == "KEYCODE_0", "Pinyin space long-press must insert 0")
    space_labels = {item.get("location"): item.get("value") for item in space_definition.findall("label")}
    require(space_labels.get("@id/label") == "@string/label_space_pinyin" and space_labels.get("@id/label_sup") == "0", "Space key must retain its pinyin label and 0 hint")

    bottom = xml(decoded / "res/xml/keymapping_bottom_zh_cn_9key_symbol.xml")
    emoji_states = 0
    for state in bottom.findall("./key_mapping"):
        entries = {item.get("view_id"): item.get("key_id") for item in state.findall("mapping")}
        if "@id/key_pos_bottom_symbol_1" in entries:
            emoji_states += 1
            require(entries["@id/key_pos_bottom_symbol_1"] == "@id/softkey_switch_to_emoji", "Bottom-left key must open emoji")
        require("@id/key_pos_bottom_symbol_2" not in entries, "The unused punctuation key must not duplicate the 1-key behavior")
    require(emoji_states == 2, "Emoji key must work in both symbol states")

    ids = xml(decoded / "res/values/ids.xml")
    defined_ids = {item.get("name") for item in ids.findall("item")}
    public = xml(decoded / "res/values/public.xml")
    stable = {item.get("name"): item.get("id") for item in public.findall("public")}
    expected_ids = (
        ("iphone_9key_left_123", "0x7f0f06eb"),
        ("iphone_9key_left_symbol", "0x7f0f06ec"),
        ("iphone_9key_left_english", "0x7f0f06ed"),
        ("iphone_9key_punctuation", "0x7f0f06ee"),
        ("softkey_iphone_9key_left_number", "0x7f0f06ef"),
        ("softkey_iphone_9key_left_symbols", "0x7f0f06f0"),
        ("softkey_iphone_9key_left_english", "0x7f0f06f1"),
        ("softkey_iphone_9key_punctuation", "0x7f0f06f4"),
        ("iphone_9key_globe", "0x7f0f06f5"),
        ("softkey_iphone_9key_digit_pinyin", "0x7f0f06f2"),
        ("softkey_iphone_9key_digit_more", "0x7f0f06f3"),
        ("softkey_iphone_9key_digit_space", "0x7f0f06f6"),
        ("softkey_iphone_9key_digit_punctuation", "0x7f0f06f7"),
    )
    for name, value in expected_ids:
        require(name in defined_ids, f"Missing resource ID: {name}")
        require(stable.get(name) == value, f"Wrong stable resource ID: {name}")

    verify_native_digit_and_symbol_delete_positions(decoded)
    verify_t9_punctuation_order(decoded)


def decode_smali_string(value: str) -> str:
    """Decode the string escapes emitted by Apktool's Smali disassembler."""
    return json.loads('"' + value.replace("\\'", "'") + '"')


def verify_t9_punctuation_order(decoded: Path) -> None:
    """Keep the screenshot order scoped to the Chinese T9 1-key candidate list."""
    processor = (
        decoded / "smali/com/google/android/apps/inputmethod/pinyin/ime/hmm/"
        "HmmPinyinT9DecodeProcessor.smali"
    ).read_text(encoding="utf-8")
    require(
        ".class public Lcom/google/android/apps/inputmethod/pinyin/ime/hmm/HmmPinyinT9DecodeProcessor;" in processor
        and "Lcom/google/android/inputmethod/pinyin/ime/hmm/HmmPinyinT9DecodeProcessor;" not in processor
        and "Lcom/google/android/inputmethod/pinyin/ime/hmm/AbstractHmmPinyinDecodeProcessor;" not in processor,
        "T9 processor injections must reference the APK's actual apps/inputmethod classes",
    )
    event = processor.split(".method protected onHandleEvent(", 1)[1].split(".end method", 1)[0]
    require('"iphone_t9_symbols_replace_comma"' in event
            and ('"，"' in event or r'"\uff0c"' in event)
            and 0 <= event.find("->finishComposing()V") < event.find("AbstractHmmDecodeProcessor;->commitText(Ljava/lang/CharSequence;)V"),
            "The tagged Chinese key must finish composition before committing the comma")
    candidate_hook = processor.split(
        ".method protected onSelectTextCandidate(", 1
    )[-1].split(".end method", 1)[0]
    candidate_hook_normalized = candidate_hook.replace(r"\'", "'")
    require(
        "invoke-super {p0, p1, p2}, Lcom/google/android/apps/inputmethod/pinyin/ime/hmm/AbstractHmmPinyinDecodeProcessor;->onSelectTextCandidate(" in candidate_hook
        and re.search(r"if-eqz p2, :\w+", candidate_hook) is not None
        and re.search(r"if-eqz v\d+, :\w+", candidate_hook) is not None
        and "AbstractHmmDecodeProcessor;->isComposing()Z" in candidate_hook
        and "PairedPunctuationProcessor;->a(Ljava/lang/String;)Ljava/lang/String;" in candidate_hook
        and "const-string" in candidate_hook_normalized
        and "''" in candidate_hook_normalized
        and "ProcessMessage;->a(IILjava/lang/Object;)Lcom/google/android/apps/inputmethod/libs/framework/ime/ProcessMessage;" in candidate_hook
        and len(re.findall(r"const/4 v\d+, -0x1", candidate_hook)) >= 2,
        "Tapping a paired symbol from the Chinese T9 1-key list must move the caret inside it after native selection",
    )
    panel = (decoded / "smali/com/google/android/inputmethod/pinyin/DigitSymbolPanel.smali").read_text(encoding="utf-8")
    rows = panel.split(".method static constructor <clinit>()V", 1)[1].split(".end method", 1)[0]
    encoded = re.findall(r'^\s*const-string(?:/jumbo)? v\d+, "(.*)"$', rows, re.MULTILINE)
    require(tuple(tuple(decode_smali_string(row).split(" ")) for row in encoded)
            == EXPECTED_DIGIT_PUNCTUATION_ROWS + EXPECTED_T9_PUNCTUATION_ROWS,
            "Preserve all four digit and thirteen Chinese punctuation rows in order")
    require(len(re.findall(
        r"new-instance \w+, Landroid/widget/ScrollView;", panel)) == 1
        and "ScrollView;->addView(" in panel and "ScrollView;->scrollTo(" in panel,
        "All T9 symbol rows must share a single scroll container")
    service = (decoded / "smali/com/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService.smali").read_text(encoding="utf-8")
    dispatch = service.split(".method public dispatchEvent(", 1)[1].split(".end method", 1)[0]
    require("-0x2725" in dispatch and '"iphone_digit_symbols_replace_period"' in dispatch
            and '"iphone_digit_symbols"' in dispatch and "DigitSymbolPanel;->show(" in dispatch
            and "iphone_digit_symbols" not in processor,
            "Digit symbols must open from the service, independently of the T9 decoder")
    commit = service.split(".method public commitText(", 1)[1].split(".end method", 1)[0]
    require('"iphone_t9_symbols_replace_comma"' in dispatch and "->t9CommaPending:Z" in dispatch
            and "DigitSymbolPanel;->afterCommit(" in commit,
            "T9 must open its symbol panel after committing the pending comma")
    pair_helper = panel.split(
        ".method private static isPairedSymbol(Ljava/lang/CharSequence;)Z", 1
    )[-1].split(".end method", 1)[0]
    opener_match = re.search(r'const-string v\d+, "(.*)"', pair_helper)
    expected_openers = "([{<\"（［｛〈《【〔‘“「『«‹❛❝❨❲❴〘︵︷︹︻︽︿﹁"
    require(opener_match is not None
            and decode_smali_string(opener_match.group(1)) == expected_openers
            and "CharSequence;->length()I" in pair_helper
            and "String;->indexOf(I)I" in pair_helper,
            "Every paired symbol candidate, including straight double quotes, must be recognised")
    attach = panel.split(".method private static attach(", 1)[1].split(".end method", 1)[0]
    show = panel.split(".method public static show(", 1)[1].split(".end method", 1)[0]
    require('"."' in show and "->commitText(" in show and "->attach(" in show and "->getKeyboardArea()" in attach
            and "->addView(" in attach and "->setOnClickListener(" in panel,
            "The period must be accompanied by a clickable panel attached to the keyboard")
    click = panel.split(".method public onClick(", 1)[1].split(".end method", 1)[0]
    require("->expand(Z)V" in click and "->setVisibility(I)V" in panel
            and "->getTextBeforeCursor(" in click and "->getSelectedText(" in click
            and "->replaceText(IILjava/lang/CharSequence;Z)Z" in click and "->dismiss(" in click,
            "Digit candidates must expand and replace only the pending period")
    require(click.count("DigitSymbolPanel;->isPairedSymbol(Ljava/lang/CharSequence;)Z") == 2
            and click.count("DigitSymbolPanel;->insertPair(Ljava/lang/CharSequence;Z)V") == 2,
            "Both direct and pending pair insertion must use the shared complete-pair helper")
    target_caret = panel.split(
        ".method private getPairCaretTarget(Z)I", 1
    )[-1].split(".end method", 1)[0]
    move_caret = panel.split(
        ".method private moveCaretInsidePair(I)V", 1
    )[-1].split(".end method", 1)[0]
    pair_insert = panel.split(
        ".method private insertPair(Ljava/lang/CharSequence;Z)V", 1
    )[-1].split(".end method", 1)[0]
    batch_end = pair_insert.find("InputConnection;->endBatchEdit()Z")
    caret_move = pair_insert.find("DigitSymbolPanel;->moveCaretInsidePair(I)V")
    target_read = pair_insert.find("DigitSymbolPanel;->getPairCaretTarget(Z)I")
    batch_start = pair_insert.find("InputConnection;->beginBatchEdit()Z")
    commit_pair_call = re.search(
        r"invoke-virtual \{([^}]*)\}, .*GoogleInputMethodService;->commitText\(Ljava/lang/CharSequence;ZI\)V",
        pair_insert,
    )
    replace_pair_call = re.search(
        r"invoke-virtual \{([^}]*)\}, .*GoogleInputMethodService;->replaceText\(IILjava/lang/CharSequence;Z\)Z",
        pair_insert,
    )
    require(commit_pair_call is not None and replace_pair_call is not None
            and commit_pair_call.group(1).split(",")[1].strip() == "p1"
            and replace_pair_call.group(1).split(",")[3].strip() == "p1"
            and batch_start >= 0 and target_read >= 0 and target_read < batch_start
            and batch_end >= 0 and caret_move > batch_end
            and "CharSequence;->subSequence(II)Ljava/lang/CharSequence;" not in pair_insert,
            "Read the editor selection first, insert the complete pair once, then restore the caret")
    extracted_call = "GoogleInputMethodService;->getExtractedTextInApp(I)Landroid/view/inputmethod/ExtractedText;"
    selection_call = "GoogleInputMethodService;->setSelectionInApp(II)V"
    fallback_call = "GoogleInputMethodService;->offsetSelection(II)V"
    require(extracted_call in target_caret and selection_call in move_caret
            and fallback_call in move_caret
            and target_caret.count("ExtractedText;->selectionStart:I") >= 2
            and "ExtractedText;->selectionEnd:I" in target_caret
            and "ExtractedText;->startOffset:I" in target_caret
            and "Math;->min(II)I" in target_caret
            and re.search(r"xor-int/lit8 p\d+, p\d+, 0x1", target_caret) is not None
            and move_caret.find(selection_call) < move_caret.find(fallback_call),
            "Snapshot the editor selection, account for each insertion route, and set the absolute caret")
    for method in ("onFinishInputView", "onStartInput", "onSelectionChanged"):
        body = service.split(f".method public {method}(", 1)[1].split(".end method", 1)[0]
        require("DigitSymbolPanel;->dismiss(" in body, f"Dismiss stale digit panel on {method}")


def verify_native_digit_and_symbol_delete_positions(decoded: Path) -> None:
    """Keep the T9 number/symbol routes and the supplied 5x4 number layout."""
    ime = xml(decoded / "res/xml/ime_zh_cn_pinyin_9key.xml")
    ime_definition = ime.find("ime")
    require(ime_definition is not None
            and ime_definition.get("inline_composing") == "true",
            "Chinese T9 must expose its live composition in the app's text field")
    keyboards = {item.get("type"): item.get("def") for item in ime.findall(".//keyboard")}
    require(keyboards.get("digit") == "@xml/keyboard_non_prime_digit",
            "Tapping 123 must open the digit keypad")
    require(keyboards.get("symbol") == "@xml/keyboard_non_prime_symbol_zh",
            "The #@$ key must keep the native Chinese symbol keyboard")

    digit_keyboard = xml(decoded / "res/xml/keyboard_non_prime_digit.xml").find("keyboard")
    require(digit_keyboard is not None, "Missing digit keyboard definition")
    digit_body_ref = next((item for item in digit_keyboard.findall("view")
                           if item.get("type") == "body"), None)
    require(digit_body_ref is not None
            and digit_body_ref.get("layout") == "@layout/keyboard_non_prime_digit_body",
            "The digit keyboard must use the corrected 5x4 body")
    digit_mapping_refs = {
        item.get("href") for item in digit_body_ref.findall("include")
    }
    require({
        "@xml/keymapping_body_digit",
        "@xml/keymapping_body_digit_right_panel",
        "@xml/keymapping_bottom_digit",
    }.issubset(digit_mapping_refs), "Digit page must load all number, delete, and bottom-key mappings")

    tablet_keyboard_paths = sorted(
        (decoded / "res").glob("xml-sw600dp*/keyboard_non_prime_digit.xml")
    )
    require(tablet_keyboard_paths, "Missing large-screen digit keyboard definition")
    for tablet_keyboard_path in tablet_keyboard_paths:
        tablet_keyboard = xml(tablet_keyboard_path).find("keyboard")
        require(tablet_keyboard is not None,
                f"Missing large-screen keyboard node: {tablet_keyboard_path}")
        tablet_body_ref = next((item for item in tablet_keyboard.findall("view")
                                if item.get("type") == "body"), None)
        require(tablet_body_ref is not None
                and tablet_body_ref.get("layout") == "@layout/keyboard_non_prime_digit_body",
                f"Large-screen digit keyboard must use the patched 5x4 body: {tablet_keyboard_path}")
        tablet_mapping_refs = {
            item.get("href") for item in tablet_body_ref.findall("include")
        }
        require({
            "@xml/keymapping_body_digit",
            "@xml/keymapping_body_digit_right_panel",
            "@xml/keymapping_bottom_digit",
        }.issubset(tablet_mapping_refs),
            f"Large-screen digit page must load patched mappings: {tablet_keyboard_path}")
        require("@xml/keymapping_bottom_digit_tablet" not in tablet_mapping_refs
                and "@xml/keymapping_non_prime_digit_body_right_side" not in tablet_mapping_refs,
                f"Large-screen page retains stock tablet key overrides: {tablet_keyboard_path}")

    digit_positions = {
        "@id/key_pos_back_to_prime": (0, 0),
        "@id/key_pos_digit_1": (0, 1),
        "@id/key_pos_digit_2": (0, 2),
        "@id/key_pos_digit_3": (0, 3),
        "@id/key_pos_del": (0, 4),
        "@id/key_pos_non_prime_category_1": (1, 0),
        "@id/key_pos_digit_4": (1, 1),
        "@id/key_pos_digit_5": (1, 2),
        "@id/key_pos_digit_6": (1, 3),
        "@id/key_pos_digit_right_symbol_1": (1, 4),
        "@id/key_pos_non_prime_category_2": (2, 0),
        "@id/key_pos_digit_7": (2, 1),
        "@id/key_pos_digit_8": (2, 2),
        "@id/key_pos_digit_9": (2, 3),
        "@id/key_pos_ime_action": (2, 4),
        "@id/key_pos_non_prime_symbol_1": (3, 0),
        "@id/key_pos_digit_symbol_1": (3, 1),
        "@id/key_pos_digit_0": (3, 2),
        "@id/key_pos_space": (3, 3),
    }
    tablet_digit_layouts = sorted(
        (decoded / "res").glob("layout-sw600dp*/keyboard_non_prime_digit_body.xml")
    )
    require(tablet_digit_layouts, "Missing large-screen digit layout resource variant")
    for layout_path in (
        decoded / "res/layout/keyboard_non_prime_digit_body.xml",
        *tablet_digit_layouts,
    ):
        digit = xml(layout_path)
        digit_grid = next((item for item in digit.iter() if item.tag == "GridLayout"), None)
        require(digit_grid is not None, f"Digit keypad must use the reference grid: {layout_path}")
        require(digit_grid.get(ANDROID + "columnCount") == "5",
                f"Digit keypad must have five aligned columns: {layout_path}")
        require(digit_grid.get(ANDROID + "rowCount") == "4",
                f"Digit keypad must have four rows: {layout_path}")
        require_float(digit_grid, "layout_weight", 1000.0,
                      f"Digit grid must fill the keyboard body: {layout_path}")
        digit_views = {
            item.get(ANDROID + "id"): item
            for item in digit_grid
            if item.get(ANDROID + "id")
        }
        require(set(digit_views) == set(digit_positions),
                f"Digit keypad cells must match the reference exactly: {layout_path}")
        for view_id, (row, column) in digit_positions.items():
            view = digit_views[view_id]
            require(view.get(ANDROID + "layout_row") == str(row),
                    f"Digit key is in the wrong row: {view_id}")
            require(view.get(ANDROID + "layout_column") == str(column),
                    f"Digit key is in the wrong column: {view_id}")
        require(digit_views["@id/key_pos_ime_action"].get(ANDROID + "layout_rowSpan") == "2",
                f"Digit-page enter key must span the bottom two rows: {layout_path}")
        require(not any("softkey_holder_9key_left_panel" in str(node.attrib) for node in digit.iter()),
                f"Digit page must not retain the native arithmetic candidate list: {layout_path}")

    digit_bottom = xml(decoded / "res/xml/keymapping_bottom_digit.xml")
    digit_bottom_map = {
        item.get("view_id"): item.get("key_id")
        for item in digit_bottom.findall("./key_mapping/mapping")
    }
    expected_digit_bottom = {
        "@id/key_pos_back_to_prime": "@id/softkey_iphone_9key_digit_pinyin",
        "@id/key_pos_non_prime_category_1": "@id/softkey_iphone_9key_left_symbols",
        "@id/key_pos_non_prime_category_2": "@id/softkey_iphone_9key_left_english",
        "@id/key_pos_non_prime_symbol_1": "@id/softkey_non_prime_main_category_emoji",
        "@id/key_pos_digit_symbol_1": "@id/softkey_iphone_9key_digit_punctuation",
        "@id/key_pos_digit_0": "@id/softkey_digit_0",
        "@id/key_pos_space": "@id/softkey_iphone_9key_digit_space",
    }
    require(digit_bottom_map == expected_digit_bottom,
            "Digit-page left, punctuation, zero, or space key action is wrong")
    digit_right = xml(decoded / "res/xml/keymapping_body_digit_right_panel.xml")
    digit_right_map = {
        item.get("view_id"): item.get("key_id")
        for item in digit_right.findall("./key_mapping/mapping")
    }
    require(digit_right_map == {
        "@id/key_pos_digit_right_symbol_1": "@id/softkey_iphone_9key_digit_more",
        "@id/key_pos_del": "@id/softkey_del",
    }, "Digit-page delete or More key mapping is wrong")

    digit_input = xml(decoded / "res/xml/keymapping_body_digit.xml")
    digit_input_map = {
        item.get("view_id"): item.get("key_id")
        for item in digit_input.findall("./key_mapping/mapping")
    }
    expected_digit_input = {
        f"@id/key_pos_digit_{digit}": f"@id/softkey_digit_{digit}"
        for digit in range(1, 10)
    }
    require(expected_digit_input.items() <= digit_input_map.items(),
            "Digit-page keys 1–9 must keep their native digit actions")

    functions = xml(decoded / "res/xml/softkeys_function.xml")
    definitions = {item.get("id"): item for item in functions.findall(".//softkey")}
    expected_digit_actions = (
        ("@id/softkey_iphone_9key_digit_pinyin", "拼音", "SWITCH_KEYBOARD", "prime"),
        ("@id/softkey_iphone_9key_left_symbols", "#@" + chr(0xffe5), "SWITCH_KEYBOARD", "symbol"),
        ("@id/softkey_iphone_9key_digit_more", "更多", "SWITCH_KEYBOARD", "symbol"),
        ("@id/softkey_iphone_9key_left_english", "ABC", "SWITCH_LANGUAGE", "en"),
        ("@id/softkey_iphone_9key_digit_space", "空格", "SPACE", " "),
    )
    for key_id, label, keycode, data in expected_digit_actions:
        node = definitions.get(key_id)
        require(node is not None, f"Missing digit-page action: {key_id}")
        label_node = node.find("label")
        action_node = node.find("action")
        require(label_node is not None and normalize_label(label_node.get("value")) == normalize_label(label),
                f"Wrong digit-page label: {key_id}")
        require(action_node is not None and action_node.get("keycode") == keycode,
                f"Wrong digit-page keycode: {key_id}")
        require(action_node.get("data") == data, f"Wrong digit-page destination: {key_id}")

    digit_punctuation = definitions.get("@id/softkey_iphone_9key_digit_punctuation")
    digit_punctuation_actions = {
        item.get("type"): item for item in digit_punctuation.findall("action")
    } if digit_punctuation is not None else {}
    digit_press = digit_punctuation_actions.get("PRESS")
    digit_long_press = digit_punctuation_actions.get("LONG_PRESS")
    digit_punctuation_label = next(
        (item for item in digit_punctuation.findall("label")
         if item.get("location") == "@id/label"),
        None,
    ) if digit_punctuation is not None else None
    require(
        digit_press is not None
        and digit_press.get("keycode") == "SHOW_PUNCTUATION_CANDIDATES"
        and digit_press.get("data") == "iphone_digit_symbols_replace_period"
        and digit_press.get("intention") == "DECODE",
        "Tapping the digit-page punctuation key must insert a period and show replaceable candidates",
    )
    require(
        digit_long_press is not None
        and digit_long_press.get("keycode") == "SHOW_PUNCTUATION_CANDIDATES"
        and digit_long_press.get("intention") == "DECODE"
        and digit_long_press.get("data") == "iphone_digit_symbols",
        "Long-pressing the digit-page punctuation key must open its native symbol list",
    )
    require(
        digit_punctuation_label is not None
        and digit_punctuation_label.get("value") == ",.?!",
        "The digit-page 1 key must show the same punctuation label as T9",
    )

    category = xml(decoded / "res/xml/softkeys_non_prime_category.xml")
    emoji = next((item for item in category.findall(".//softkey")
                  if item.get("id") == "@id/softkey_non_prime_main_category_emoji"), None)
    emoji_action = emoji.find("action") if emoji is not None else None
    require(emoji_action is not None and emoji_action.get("keycode") == "SWITCH_KEYBOARD"
            and emoji_action.get("data") == "smiley", "Digit-page emoji key must open emoji")

    symbol_page = xml(decoded / "res/layout/keyboard_non_prime_page_symbol.xml")
    symbol_rows = [item for item in symbol_page if item.tag.endswith("LinearLayout")]
    require(len(symbol_rows) == 3, "Symbol page must keep its three symbol rows")
    third_row = [item for item in symbol_rows[2]
                 if item.tag.endswith("SoftKeyView")]
    require(
        len(third_row) == 9
        and third_row[-1].get(ANDROID + "id") == "@id/key_pos_del",
        "Symbol-page delete key must stay at the far right of the third row",
    )
    symbol_map = xml(decoded / "res/xml/keymapping_body_symbol_zh.xml")
    symbol_mappings = {
        item.get("view_id"): item.get("key_id")
        for item in symbol_map.findall(".//mapping")
    }
    require(
        symbol_mappings.get("@id/key_pos_del") == "@id/softkey_del",
        "Symbol-page delete key action changed",
    )


def verify_symbol_theme(decoded: Path) -> None:
    """Check the shipped palette against the native candidate styles and DEX resource ID."""
    palette = xml(decoded / "res/layout/keyboard_symbol_palette.xml")
    styles = xml(decoded / "res/values/styles.xml")
    require(palette.tag == "FrameLayout" and len(palette) == 1 and palette[0].tag == "TextView",
            "Symbol panel needs a background and a single candidate label")
    for node, style, attribute in ((palette, "BodyInner.Candidates", "background"),
                                   (palette[0], "Label.Candidate", "textColor")):
        native = styles.find(f"style[@name='{style}']")
        for key in ("tag", attribute):
            value = native.findtext(f"item[@name='android:{key}']")
            require(value and node.get(ANDROID + key) == value,
                    f"Symbol {key} must match {style} for the active keyboard theme")
    resource = xml(decoded / "res/values/public.xml").find(
        "public[@type='layout'][@name='keyboard_symbol_palette']")
    panel = (decoded / "smali/com/google/android/inputmethod/pinyin/DigitSymbolPanel.smali").read_text(encoding="utf-8")
    constructor = panel.split(".method private constructor <init>(", 1)[1].split(".end method", 1)[0]
    require(resource is not None and resource.get("id") in constructor
            and "LayoutInflater;->from(" in constructor and "->getTextColors()" in constructor
            and "->getBackground()" in constructor and "->uiMode:I" not in panel,
            "Symbol colors must come from the keyboard palette at each opening")


def verify_reading_candidate_selection(decoded: Path) -> None:
    """Check the packaged native path from the HEADER holder to the IME decoder."""
    framework = decoded / "smali/com/google/android/apps/inputmethod/libs/framework"
    t9 = (decoded / "smali/com/google/android/inputmethod/pinyin/IphoneT9Keyboard.smali").read_text(encoding="utf-8")
    stable = {
        item.get("name"): item.get("id")
        for item in xml(decoded / "res/values/public.xml").findall("public")
    }
    require(stable.get("softkey_holder_9key_left_panel") == "0x7f0f02b9", "Native T9 holder ID changed")
    require("0x7f0f02b9" in t9 and "->findViewById(I)" in t9, "T9 must find its HEADER reading holder")
    require("HorizontalReadingTextCandidateHolderView;->putCandidates(Ljava/util/List;)I" in t9, "T9 must populate reading candidates")
    holder = (framework / "keyboard/widget/ReadingTextCandidateHolderView.smali").read_text(encoding="utf-8")
    require("-0x2713" in holder, "Native READING_TEXT_SELECT action is missing")
    require(
        "->a(ILcom/google/android/apps/inputmethod/libs/framework/core/KeyData$a;Ljava/lang/Object;)" in holder,
        "Reading selection must carry the native Candidate object",
    )
    require("->setSoftKeyDefs(" in holder, "Reading candidates must bind native SoftKeyViews")
    view = (framework / "keyboard/SoftKeyboardView.smali").read_text(encoding="utf-8")
    require("->setSoftKeyViewListener(" in view, "Reading candidate keys need the keyboard event listener")
    bundle = (framework / "core/InputBundle.smali").read_text(encoding="utf-8")
    require("-0x2713 ->" in bundle, "InputBundle must handle READING_TEXT_SELECT")
    require(
        "IIme;->selectReadingTextCandidate(Lcom/google/android/apps/inputmethod/libs/framework/core/Candidate;Z)V" in bundle,
        "Reading selection must reach the IME decoder, rather than commit the pinyin label",
    )


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("decoded", type=Path)
    args = parser.parse_args()
    verify(args.decoded)
    verify_reading_candidate_selection(args.decoded)
    verify_symbol_theme(args.decoded)
    print("iPhone nine-key positions and actions verified")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
