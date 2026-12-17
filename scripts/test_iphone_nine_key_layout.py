#!/usr/bin/env python3
"""Exercise the iPhone 9-key patch and verifier on a clean resource fixture."""
from __future__ import annotations

from pathlib import Path
import sys
import tempfile


ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

from apply_patches import patch_iphone_nine_key_layout
from verify_iphone_nine_key_layout import decode_smali_string, verify


def write(path: Path, content: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(content, encoding="utf-8", newline="\n")


def main() -> int:
    panel_source = (ROOT / "patches/java/com/google/android/inputmethod/pinyin/DigitSymbolPanel.java").read_text(encoding="utf-8")
    if '"， 。 ？ ！ …… ～ #"' not in panel_source:
        raise AssertionError("The Java T9 symbol source must include the full-width question mark")

    with tempfile.TemporaryDirectory(prefix="iphone-nine-key-") as temp_dir:
        decoded = Path(temp_dir)
        write(
            decoded / "res/layout/keyboard_candidates_body_chinese_9key_inner.xml",
            '<LinearLayout style="@style/BodyInner.Candidates" '
            'xmlns:android="http://schemas.android.com/apk/res/android">\n'
            '    <include layout="@layout/keyboard_candidates_body_inner_reading_text_candidates_with_function_key_panel" />\n'
            '    <include layout="@layout/keyboard_candidates_body_inner_pageable_candidates_panel" />\n'
            '    <include layout="@layout/keyboard_candidates_body_inner_9key_right_panel" />\n'
            '</LinearLayout>\n',
        )
        write(
            decoded / "res/layout/keyboard_9key_body_inner.xml",
            '<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android" '
            'style="@style/BodyInner">\n'
            '    <include layout="@layout/keyboard_9key_input_area" />\n'
            '    <include layout="@layout/keyboard_prime_bottom" />\n'
            '</LinearLayout>\n',
        )
        write(
            decoded / "res/xml/keyboard_zh_cn_pinyin_9key.xml",
            '<framework><keyboard class=".keyboard.T9Keyboard">'
            '<view layout="@layout/keyboard_prime_header" type="header" />'
            '<view layout="@layout/keyboard_9key_chinese_body" type="body" />'
            '</keyboard></framework>\n',
        )
        write(decoded / "res/values/ids.xml", "<resources>\n</resources>\n")
        write(decoded / "res/values/public.xml", "<resources>\n</resources>\n")
        write(
            decoded / "res/xml/softkeys_function.xml",
            """<framework>
  <softkeys>
    <softkey id="@id/softkey_switch_to_next_language">
      <action type="PRESS" keycode="SWITCH_TO_NEXT_LANGUAGE" data="globe" />
      <icon location="@id/icon" value="@attr/IconGlobeEnabled" />
    </softkey>
    <softkey id="@id/softkey_switch_to_emoji">
      <action type="PRESS" keycode="SWITCH_KEYBOARD" data="@string/action_key_popup_emoji_data" />
    </softkey>
    <softkey id="@id/softkey_switch_to_emoticon">
      <action type="PRESS" keycode="SWITCH_KEYBOARD" data="@string/action_key_popup_emoticon_data" />
    </softkey>
  </softkeys>
</framework>
""",
        )
        write(
            decoded / "res/xml/keymapping_body_zh_cn_pinyin_9key_left_panel.xml",
            '<framework>\n'
            '  <keygroup_mapping group_view_id="@id/softkey_holder_9key_left_panel">\n'
            '    <key key_id="@id/softkey_question_zh_left_panel" />\n'
            '  </keygroup_mapping>\n'
            '</framework>\n',
        )
        write(
            decoded / "res/xml/ime_zh_cn_pinyin_9key.xml",
            '<framework><ime inline_composing="false"><keyboard_group>'
            '<keyboard type="prime" def="@xml/keyboard_zh_cn_pinyin_9key" />'
            '<keyboard type="digit" def="@xml/keyboard_non_prime_digit" />'
            '<keyboard type="symbol" def="@xml/keyboard_non_prime_symbol_zh" />'
            '</keyboard_group></ime></framework>\n',
        )
        write(
            decoded / "res/xml/keyboard_non_prime_digit.xml",
            '<framework><keyboard><view layout="@layout/keyboard_non_prime_header_empty" type="header" />'
            '<view layout="@layout/keyboard_non_prime_digit_body" type="body">'
            '<include href="@xml/keymapping_body_digit_left_panel" />'
            '<include href="@xml/keymapping_body_digit_right_panel" />'
            '<include href="@xml/keymapping_body_digit" />'
            '<include href="@xml/keymapping_bottom_digit" />'
            '</view></keyboard></framework>\n',
        )
        digit_keys = "\n".join(
            f'<mapping view_id="@id/key_pos_digit_{digit}" key_id="@id/softkey_digit_{digit}" />'
            for digit in range(1, 10)
        )
        write(
            decoded / "res/xml/keymapping_body_digit.xml",
            f'<framework><key_mapping>{digit_keys}</key_mapping></framework>\n',
        )
        write(
            decoded / "res/xml/keymapping_bottom_digit.xml",
            '<framework><include href="@xml/keymapping_bottom_non_prime_main_category_holder" />'
            '<key_mapping><mapping view_id="@id/key_pos_space" key_id="@id/softkey_space_digit_0" />'
            '</key_mapping><include href="@xml/keymapping_function_ime_action_non_prime" />'
            '</framework>\n',
        )
        write(
            decoded / "res/xml/softkeys_non_prime_category.xml",
            '<framework><softkeys><softkey id="@id/softkey_non_prime_main_category_emoji">'
            '<action type="PRESS" keycode="SWITCH_KEYBOARD" data="smiley" />'
            '</softkey></softkeys></framework>\n',
        )
        write(
            decoded / "res/layout/keyboard_non_prime_digit_body.xml",
            '<com.google.android.apps.inputmethod.libs.framework.keyboard.SoftKeyboardView '
            'xmlns:android="http://schemas.android.com/apk/res/android">\n'
            '  <LinearLayout style="@style/NonPrimeBodyInner">\n'
            '    <FrameLayout style="@style/InputArea">\n'
            '      <com.google.android.apps.inputmethod.libs.framework.keyboard.widget.ReadingTextCandidateHolderView android:id="@id/softkey_holder_9key_left_panel" />\n'
            '    </FrameLayout>\n'
            '    <include layout="@layout/keyboard_non_prime_bottom_digit" />\n'
            '  </LinearLayout>\n'
            '  <FrameLayout style="@style/T9KeyboardRightPanel">\n'
            '    <LinearLayout style="@style/Linear.Vertical">\n'
            '      <com.google.android.apps.inputmethod.libs.framework.keyboard.SoftKeyView android:id="@id/key_pos_digit_right_symbol_1" />\n'
            '      <com.google.android.apps.inputmethod.libs.framework.keyboard.SoftKeyView android:id="@id/key_pos_digit_right_symbol_2" />\n'
            '      <com.google.android.apps.inputmethod.libs.framework.keyboard.SoftKeyView android:id="@id/key_pos_digit_right_symbol_3" />\n'
            '    </LinearLayout>\n'
            '  </FrameLayout>\n'
            '</com.google.android.apps.inputmethod.libs.framework.keyboard.SoftKeyboardView>\n',
        )
        write(
            decoded / "res/xml/keymapping_body_digit_right_panel.xml",
            '<framework><key_mapping>'
            '<mapping view_id="@id/key_pos_digit_right_symbol_1" key_id="@id/softkey_pound" />'
            '<mapping view_id="@id/key_pos_digit_right_symbol_2" key_id="@id/softkey_space_no_ime_picker_key" />'
            '<mapping view_id="@id/key_pos_digit_right_symbol_3" key_id="@id/softkey_del" />'
            '</key_mapping></framework>\n',
        )
        write(
            decoded / "res/layout-sw600dp-v13/keyboard_non_prime_digit_body.xml",
            '<com.google.android.apps.inputmethod.libs.framework.keyboard.SoftKeyboardView '
            'xmlns:android="http://schemas.android.com/apk/res/android">'
            '<LinearLayout><include layout="@layout/keyboard_non_prime_digit_input_area" />'
            '<include layout="@layout/keyboard_non_prime_bottom_digit" /></LinearLayout>'
            '</com.google.android.apps.inputmethod.libs.framework.keyboard.SoftKeyboardView>\n',
        )
        write(
            decoded / "res/xml-sw600dp-v13/keyboard_non_prime_digit.xml",
            '<framework><keyboard><view layout="@layout/keyboard_non_prime_header_empty" type="header" />'
            '<view layout="@layout/keyboard_non_prime_digit_body" type="body">'
            '<include href="@xml/keymapping_body_digit" />'
            '<include href="@xml/keymapping_bottom_digit_tablet" />'
            '<include href="@xml/keymapping_non_prime_digit_body_right_side" />'
            '</view></keyboard></framework>\n',
        )
        symbol_rows = ''.join(
            '<LinearLayout>'
            + ''.join(
                '<com.google.android.apps.inputmethod.libs.framework.keyboard.SoftKeyView />'
                for _ in range(count if row_index < 2 else count - 1)
            )
            + ('<com.google.android.apps.inputmethod.libs.framework.keyboard.SoftKeyView android:id="@id/key_pos_del" />'
               if row_index == 2 else '')
            + '</LinearLayout>'
            for row_index, count in enumerate((10, 10, 9))
        )
        write(
            decoded / "res/layout/keyboard_non_prime_page_symbol.xml",
            '<com.google.android.apps.inputmethod.libs.framework.keyboard.widget.LinearSoftKeyViewsPage '
            'xmlns:android="http://schemas.android.com/apk/res/android">'
            + symbol_rows
            + '</com.google.android.apps.inputmethod.libs.framework.keyboard.widget.LinearSoftKeyViewsPage>\n',
        )
        write(
            decoded / "res/xml/keymapping_body_symbol_zh.xml",
            '<framework><key_mapping><mapping view_id="@id/key_pos_del" key_id="@id/softkey_del" />'
            '</key_mapping></framework>\n',
        )
        write(
            decoded / "res/xml/keymapping_body_zh_cn_pinyin_9key_right_panel.xml",
            '<framework>\n'
            '  <key_mapping>\n'
            '    <mapping view_id="@id/key_pos_shift" key_id="@id/softkey_9key_zh_shift" />\n'
            '    <mapping view_id="@id/key_pos_move_cursor" key_id="@id/softkey_move_cursor" />\n'
            '    <mapping view_id="@id/key_pos_del" key_id="@id/softkey_del" />\n'
            '  </key_mapping>\n'
            '  <key_mapping state="SHIFT">\n'
            '    <mapping view_id="@id/key_pos_move_cursor" key_id="@id/softkey_space_key" />\n'
            '  </key_mapping>\n'
            '  <key_mapping state="COMPOSING">\n'
            '    <mapping view_id="@id/key_pos_move_cursor" key_id="@id/softkey_clear_all" />\n'
            '    <mapping view_id="@id/key_pos_del" key_id="@id/softkey_del_composing" />\n'
            '  </key_mapping>\n'
            '  <key_mapping state="SHIFT_LOCK">\n'
            '    <mapping view_id="@id/key_pos_shift" key_id="@id/softkey_9key_zh_shift_locked" />\n'
            '  </key_mapping>\n'
            '</framework>\n',
        )
        write(
            decoded / "res/xml/keymapping_9key_zh.xml",
            '<framework>\n'
            '  <include href="@xml/keymapping_9key" />\n'
            '  <key_mapping state="SHUANGPIN_MS_ZIGUANG" />\n'
            '</framework>\n',
        )
        digit_mappings = "\n".join(
            f'    <mapping view_id="@id/key_pos_9key_{digit}" key_id="@id/softkey_9key_{key}" />'
            for digit, key in zip(("1", "2", "3", "4", "5", "6", "7", "8", "9"),
                                  ("1", "abc", "def", "ghi", "jkl", "mno", "pqrs", "tuv", "wxyz"))
        )
        write(
            decoded / "res/xml/keymapping_9key.xml",
            f'<framework>\n  <key_mapping>\n{digit_mappings}\n  </key_mapping>\n</framework>\n',
        )
        write(
            decoded / "res/xml/keymapping_bottom_zh_cn_9key_symbol.xml",
            '<framework>\n'
            '  <key_mapping>\n'
            '    <mapping view_id="@id/key_pos_bottom_symbol_1" key_id="@id/softkey_bottom_comma_zh_popup_settings" />\n'
            '    <mapping view_id="@id/key_pos_bottom_symbol_2" key_id="@id/softkey_bottom_sentence_zh_popup_punctuation" />\n'
            '  </key_mapping>\n'
            '  <key_mapping state="SHIFT">\n'
            '    <mapping view_id="@id/key_pos_bottom_symbol_1" key_id="@id/softkey_bottom_comma_popup_settings" />\n'
            '    <mapping view_id="@id/key_pos_bottom_symbol_2" key_id="@id/softkey_bottom_sentence_popup_punctuation" />\n'
            '  </key_mapping>\n'
            '</framework>\n',
        )
        write(
            decoded / "res/xml/keymapping_zh_cn_pinyin_9key_space.xml",
            '<framework>\n'
            '  <key_mapping><mapping view_id="@id/key_pos_space" key_id="@id/softkey_9key_space_pinyin_zh" /></key_mapping>\n'
            '  <key_mapping state="SHIFT_LOCK"><mapping view_id="@id/key_pos_space" key_id="@id/softkey_9key_space_zh_shifted" /></key_mapping>\n'
            '  <key_mapping state="CANDIDATE_HIGHLIGHTED+SHIFT_LOCK"><mapping view_id="@id/key_pos_space" key_id="@id/softkey_9key_space_zh_shifted" /></key_mapping>\n'
            '</framework>\n',
        )
        write(
            decoded / "res/xml/softkeys_function_space_zh.xml",
            '<framework><softkeys><softkey id="@id/softkey_9key_space_pinyin_zh">'
            '<action type="PRESS" keycode="SPACE" data=" " />'
            '<action type="LONG_PRESS" keycode="KEYCODE_0" data="0" intention="COMMIT" />'
            '<label location="@id/label" value="@string/label_space_pinyin" />'
            '<label location="@id/label_sup" value="0" />'
            '</softkey></softkeys></framework>\n',
        )

        processor = decoded / (
            "smali/com/google/android/apps/inputmethod/pinyin/ime/hmm/"
            "HmmPinyinT9DecodeProcessor.smali"
        )
        write(
            processor,
            ".class public Lcom/google/android/apps/inputmethod/pinyin/ime/hmm/HmmPinyinT9DecodeProcessor;\n"
            ".field private static a:Lanm;\n"
            ".method static constructor <clinit>()V\n"
            "    .locals 1\n"
            "    return-void\n"
            ".end method\n"
            ".method protected onHandleEvent(Lcom/google/android/apps/inputmethod/libs/framework/core/Event;)Z\n"
            "    .locals 5\n"
            "    iget-object v0, p1, Lcom/google/android/apps/inputmethod/libs/framework/core/Event;->a:[Lcom/google/android/apps/inputmethod/libs/framework/core/KeyData;\n"
            "    :pswitch_0\n"
            "    invoke-virtual {p0}, Lcom/google/android/apps/inputmethod/pinyin/ime/hmm/HmmPinyinT9DecodeProcessor;->finishComposing()V\n"
            "    sget-object v0, Lcom/google/android/apps/inputmethod/pinyin/ime/hmm/HmmPinyinT9DecodeProcessor;->a:Lanm;\n"
            "    invoke-virtual {v0}, Lanm;->iterator()Ljava/util/Iterator;\n"
            "    move-result-object v0\n"
            "    invoke-virtual {p0, v0}, Lcom/google/android/apps/inputmethod/pinyin/ime/hmm/HmmPinyinT9DecodeProcessor;->updateTextCandidates(Ljava/util/Iterator;)V\n"
            "    move v0, v1\n"
            "    goto :goto_0\n"
            "    :cond_1\n"
            "    return v0\n"
            "    :goto_0\n"
            "    return v0\n"
            ".end method\n",
        )

        core = "Lcom/google/android/apps/inputmethod/libs/framework/core/"
        service = decoded / ("smali/" + core[1:] + "GoogleInputMethodService.smali")
        write(service, "# instance fields\n" + "".join(
            f".method public {signature}\n    .locals {count}\n\n    .prologue\n    return-void\n.end method\n"
            for signature, count in [
                (f"dispatchEvent({core}Event;)V", 12),
                ("commitText(Ljava/lang/CharSequence;ZI)V", 7),
                ("onStartInput(Landroid/view/inputmethod/EditorInfo;Z)V", 6),
                ("onFinishInputView(Z)V", 5),
                (f"onSelectionChanged({core}SelectionChangeTracker$Reason;IIIZ)V", 6),
            ]))
        patch_iphone_nine_key_layout(decoded)
        keyboard_path = decoded / "res/xml/keyboard_zh_cn_pinyin_9key.xml"
        keyboard_text = keyboard_path.read_text(encoding="utf-8").replace(
            'layout="@layout/keyboard_prime_header"',
            'layout="@layout/keyboard_iphone_t9_header"',
        )
        write(keyboard_path, keyboard_text)
        write(
            decoded / "res/layout/keyboard_iphone_t9_header.xml",
            (ROOT / "patches/res/layout/keyboard_iphone_t9_header.xml").read_text(encoding="utf-8"),
        )
        verify(decoded)
        ime_definition = decoded / "res/xml/ime_zh_cn_pinyin_9key.xml"
        enabled_ime = ime_definition.read_text(encoding="utf-8")
        write(ime_definition, enabled_ime.replace(
            'inline_composing="true"', 'inline_composing="false"', 1
        ))
        try:
            verify(decoded)
        except RuntimeError:
            pass
        else:
            raise AssertionError("Verifier accepted disabled app-field composition for Chinese T9")
        write(ime_definition, enabled_ime)

        candidate_body = (decoded / "res/layout/keyboard_candidates_body_chinese_9key_inner.xml").read_text(encoding="utf-8")
        if "<LinearLayout style=\"@style/BodyInner.Candidates\"" not in candidate_body:
            raise AssertionError("T9 must retain its native candidate container for platform inflation")
        if "IphoneT9CandidatesBodyView" in candidate_body:
            raise AssertionError("The experimental custom candidate container must not ship")

        function_keys = decoded / "res/xml/softkeys_function.xml"
        correct_actions = function_keys.read_text(encoding="utf-8")
        digit_action = (
            'id="@id/softkey_iphone_9key_digit_punctuation" layout="@layout/softkey_label_9key_1" popup_timing="ON_GESTURE" content_description="@string/ninekey_1_key_content_desc">\n'
            '      <action type="PRESS" data="iphone_digit_symbols_replace_period" keycode="SHOW_PUNCTUATION_CANDIDATES" intention="DECODE" />\n'
            '      <action type="LONG_PRESS" data="iphone_digit_symbols" keycode="SHOW_PUNCTUATION_CANDIDATES" intention="DECODE" />'
        )
        period_only_action = (
            'id="@id/softkey_iphone_9key_digit_punctuation" layout="@layout/softkey_label_9key_1" popup_timing="ON_GESTURE" content_description="@string/ninekey_1_key_content_desc">\n'
            '      <action type="PRESS" data="." keycode="PERIOD" intention="COMMIT" popup_label="." />\n'
            '      <action type="LONG_PRESS" data="iphone_digit_symbols" keycode="SHOW_PUNCTUATION_CANDIDATES" intention="DECODE" />'
        )
        wrong_digit_action = correct_actions.replace(digit_action, period_only_action)
        if wrong_digit_action == correct_actions:
            raise AssertionError("The test did not find the digit-page punctuation action")
        write(function_keys, wrong_digit_action)
        try:
            verify(decoded)
        except RuntimeError:
            pass
        else:
            raise AssertionError("Verifier accepted a digit-page period key without its symbol dropdown")
        write(function_keys, correct_actions)
        wrong_marker = correct_actions.replace(
            'data="iphone_digit_symbols_replace_period" keycode="SHOW_PUNCTUATION_CANDIDATES"',
            'data="wrong_symbols_replace_period" keycode="SHOW_PUNCTUATION_CANDIDATES"',
        )
        write(function_keys, wrong_marker)
        try:
            verify(decoded)
        except RuntimeError:
            pass
        else:
            raise AssertionError("Verifier accepted the wrong digit-page symbol-list selector")
        write(function_keys, correct_actions)

        processor_path = decoded / (
            "smali/com/google/android/apps/inputmethod/pinyin/ime/hmm/"
            "HmmPinyinT9DecodeProcessor.smali"
        )
        correct_processor = processor_path.read_text(encoding="utf-8")
        stale_class_reference = correct_processor.replace(
            "Lcom/google/android/apps/inputmethod/pinyin/ime/hmm/HmmPinyinT9DecodeProcessor;->finishComposing()V",
            "Lcom/google/android/inputmethod/pinyin/ime/hmm/HmmPinyinT9DecodeProcessor;->finishComposing()V",
            1,
        )
        if stale_class_reference == correct_processor:
            raise AssertionError("The test did not find the T9 processor method reference")
        write(processor_path, stale_class_reference)
        try:
            verify(decoded)
        except RuntimeError:
            pass
        else:
            raise AssertionError("Verifier accepted a T9 processor reference with the wrong package")
        write(processor_path, correct_processor)

        panel = decoded / "smali/com/google/android/inputmethod/pinyin/DigitSymbolPanel.smali"
        correct_panel = panel.read_text(encoding="utf-8")
        for marker in ("->replaceText(", "->addView(", "->expand(Z)V", "->setOnClickListener(",
                       "->insertPair(", "->moveCaretInsidePair(", "->getPairCaretTarget(",
                       "ScrollView;->addView(", "ScrollView;->scrollTo("):
            write(panel, correct_panel.replace(marker, "->missing("))
            try:
                verify(decoded)
            except RuntimeError:
                pass
            else:
                raise AssertionError(f"Verifier accepted a disconnected panel: {marker}")
        write(panel, correct_panel)

        # A paired symbol must be replaced as one string and only then move
        # the selection back by one character. Reintroducing split commits or
        # dropping the caret adjustment must fail the final-APK verifier.
        pair_helper_marker = ".method private insertPair(Ljava/lang/CharSequence;Z)V"
        if pair_helper_marker not in correct_panel:
            raise AssertionError("Generated panel is missing the complete-pair helper")
        pair_helper = correct_panel.split(pair_helper_marker, 1)[1].split(".end method", 1)[0]
        broken_pair_helpers = (
            pair_helper.replace("DigitSymbolPanel;->moveCaretInsidePair(I)V", "Missing;->moveCaretInsidePair(I)V"),
            pair_helper.replace("GoogleInputMethodService;->commitText(Ljava/lang/CharSequence;ZI)V",
                                "Missing;->commitText(Ljava/lang/CharSequence;ZI)V"),
        )
        for broken_pair_helper in broken_pair_helpers:
            write(panel, correct_panel.replace(pair_helper, broken_pair_helper, 1))
            try:
                verify(decoded)
            except RuntimeError:
                pass
            else:
                raise AssertionError("Verifier accepted pair insertion without a complete pair/caret move")
        write(panel, correct_panel)

        caret_helper_marker = ".method private moveCaretInsidePair(I)V"
        target_helper_marker = ".method private getPairCaretTarget(Z)I"
        correct_panel.split(target_helper_marker, 1)[1].split(".end method", 1)[0]
        for missing in (
            "GoogleInputMethodService;->getExtractedTextInApp(I)Landroid/view/inputmethod/ExtractedText;",
        ):
            write(panel, correct_panel.replace(missing, "Missing;->missing()V", 1))
            try:
                verify(decoded)
            except RuntimeError:
                pass
            else:
                raise AssertionError(f"Verifier accepted caret helper without {missing}")
            write(panel, correct_panel)
        for missing in ("GoogleInputMethodService;->setSelectionInApp(II)V",
                        "ExtractedText;->selectionStart:I"):
            write(panel, correct_panel.replace(missing, "Missing;->missing()V"))
            try:
                verify(decoded)
            except RuntimeError:
                pass
            else:
                raise AssertionError(f"Verifier accepted caret positioning without {missing}")
            write(panel, correct_panel)

        # Detect drift in the packed rows, including escaped Unicode and quotes.
        if decode_smali_string(r"\'") != "'":
            raise AssertionError("Verifier must decode Apktool's escaped apostrophe")
        write(panel, correct_panel.replace(r"\uff0c \u3002", r"\u3002 \uff0c", 1))
        try:
            verify(decoded)
        except RuntimeError:
            pass
        else:
            raise AssertionError("Verifier accepted a changed T9 punctuation order")
        write(panel, correct_panel)

        # Regressions: a collapsing empty row, putting candidates back into BODY,
        # a display-only label, or a header disconnected from native selection.
        header = decoded / "res/layout/keyboard_iphone_t9_header.xml"
        correct_header = header.read_text(encoding="utf-8")
        for broken_header in (
            correct_header.replace('android:visibility="invisible"', 'android:visibility="gone"'),
            correct_header.replace("softkey_holder_9key_left_panel", "header_reading_text"),
            correct_header.replace("HorizontalReadingTextCandidateHolderView", "TextView"),
            correct_header.replace('default_sub_view_count="1"', 'default_sub_view_count="4"'),
        ):
            write(header, broken_header)
            try:
                verify(decoded)
            except RuntimeError:
                pass
            else:
                raise AssertionError("Verifier accepted a malformed reading-candidate header")
        write(header, correct_header)
        body = decoded / "res/layout/keyboard_9key_body_inner.xml"
        correct_body = body.read_text(encoding="utf-8")
        write(body, correct_body.replace(
            '@layout/keyboard_9key_input_area', '@layout/missing_or_shrunken_grid'
        ))
        try:
            verify(decoded)
        except RuntimeError:
            pass
        else:
            raise AssertionError("Verifier accepted a T9 body without its full-size grid")
        write(body, correct_body)
        helper = decoded / (
            "smali/com/google/android/inputmethod/pinyin/"
            "HorizontalReadingTextCandidateHolderView.smali"
        )
        correct_helper = helper.read_text(encoding="utf-8")
        for missing in ("->measureText(", "->scrollBy(", "ScrollTouchCompat;->markScrolling()V"):
            write(helper, correct_helper.replace(missing, "missing"))
            try:
                verify(decoded)
            except RuntimeError:
                pass
            else:
                raise AssertionError(f"Verifier accepted a reading row missing {missing}")
        write(helper, correct_helper.replace("const/4 v0, 0x4", "const/4 v0, 0x8", 1))
        try:
            verify(decoded)
        except RuntimeError:
            pass
        else:
            raise AssertionError("Verifier accepted a candidate row that collapses when cleared")
        write(helper, correct_helper)
        write(helper, correct_helper.replace("->putCandidates(", "->displayOnly("))
        try:
            verify(decoded)
        except RuntimeError:
            pass
        else:
            raise AssertionError("Verifier accepted a display-only reading-candidate helper")
        write(helper, correct_helper)
        keyboard_helper = decoded / "smali/com/google/android/inputmethod/pinyin/IphoneT9Keyboard.smali"
        correct_keyboard_helper = keyboard_helper.read_text(encoding="utf-8")
        write(keyboard_helper, correct_keyboard_helper.replace(
            "HorizontalReadingTextCandidateHolderView;->putCandidates(", "HorizontalReadingTextCandidateHolderView;->displayOnly("
        ))
        try:
            verify(decoded)
        except RuntimeError:
            pass
        else:
            raise AssertionError("Verifier accepted a header disconnected from T9 candidates")
        write(keyboard_helper, correct_keyboard_helper)

        # Apktool escapes # and can normalize yen symbols during decode/rebuild.
        # round-trip. The final-APK verifier must accept that equivalent form.
        function_keys = decoded / "res/xml/softkeys_function.xml"
        decoded_keys = function_keys.read_text(encoding="utf-8")
        decoded_keys = decoded_keys.replace('value="#@￥"', 'value="\\#@¥"')
        function_keys.write_text(decoded_keys, encoding="utf-8", newline="\n")
        verify(decoded)

        # A similar-looking non-prime action can route the 9-key control back
        # to the digit page. Require the direct symbol keyboard action.
        wrong_symbol_action = decoded / "res/xml/softkeys_function.xml"
        correct_symbol_action = wrong_symbol_action.read_text(encoding="utf-8")
        wrong_symbol_action.write_text(
            correct_symbol_action.replace(
                'id="@id/softkey_iphone_9key_left_symbols" layout="@layout/softkey_function_key_label" multi_touch="true" content_description="@string/symbol_keyboard_key_content_desc">\n'
                '      <action type="PRESS" keycode="SWITCH_KEYBOARD" data="symbol" />',
                'id="@id/softkey_iphone_9key_left_symbols" layout="@layout/softkey_function_key_label" multi_touch="true" content_description="@string/symbol_keyboard_key_content_desc">\n'
                '      <action type="PRESS" keycode="SWITCH_TO_NON_PRIME_KEYBOARD" data="symbol" />',
            ),
            encoding="utf-8",
            newline="\n",
        )
        try:
            verify(decoded)
        except RuntimeError:
            pass
        else:
            raise AssertionError("Verifier accepted a #@$ action that can open the digit page")
        wrong_symbol_action.write_text(correct_symbol_action, encoding="utf-8", newline="\n")

        # The pinned source has a keygroup_mapping but no direct mappings for
        # the custom grid IDs. The patch must add each intended mapping once.
        left_map = decoded / "res/xml/keymapping_body_zh_cn_pinyin_9key_left_panel.xml"
        correct_left_map = left_map.read_text(encoding="utf-8")
        bad_left_maps = (
            correct_left_map.replace(
                '<mapping view_id="@id/iphone_9key_left_123" key_id="@id/softkey_iphone_9key_left_number" />',
                '<mapping view_id="@id/iphone_9key_left_123" key_id="@id/softkey_switch_to_non_prime_keyboard" />',
            ),
            correct_left_map.replace(
                '</framework>',
                '  <key_mapping><mapping view_id="@id/iphone_9key_left_123" '
                'key_id="@id/softkey_switch_to_non_prime_keyboard" /></key_mapping>\n</framework>',
            ),
        )
        for bad_left_map in bad_left_maps:
            write(left_map, bad_left_map)
            try:
                verify(decoded)
            except RuntimeError:
                pass
            else:
                raise AssertionError("Verifier accepted the wrong or duplicate 123 mapping")
        write(left_map, correct_left_map)

    print("iPhone 9-key patch fixture passed")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
