"""Optional Android T9 voice integration for the 4.5.2 legacy keyboard."""
from pathlib import Path
import hashlib
import shutil
import xml.etree.ElementTree as ET

VOICE = "Lcom/google/android/inputmethod/pinyin/voice/VoiceSpace"
FRAMEWORK = "com/google/android/apps/inputmethod/libs/framework"
KEYBOARD = f"L{FRAMEWORK}/keyboard"
CORE = f"L{FRAMEWORK}/core"
BUNDLE = f"{KEYBOARD}/handler/TouchActionBundle"
IME = "Landroid/inputmethodservice/InputMethodService;"
A = "{http://schemas.android.com/apk/res/android}"


MODELS = {
    "zh.tzf.gz": "533cd1ccf30fc6f4e0308dfa81f80f0323bacc51a927c1850a24e7a8e176bb59",
    "silero_vad.onnx.gz": "4f4fd094f7d05a852d037c5c190c91fd2c0b87047f4f788da63ad7322e7fbc13",
}


def replace_once(path: Path, needle: str, replacement: str):
    source = path.read_text(encoding="utf-8")
    if source.count(needle) != 1:
        raise RuntimeError(f"Unexpected legacy code in {path}: {needle}")
    path.write_text(source.replace(needle, replacement), encoding="utf-8")


def hook(path: Path, method: str, code: str):
    source = path.read_text(encoding="utf-8")
    start = source.index(".method " + method + "\n")
    end = source.index("\n", source.index("    .locals ", start))
    if end >= source.index(".end method", start):
        raise RuntimeError(method)
    replace_once(path, source[start:end], source[start:end] + "\n\n" + code)


def install(decoded: Path, assets: Path, label: str | None):
    public = ET.parse(decoded / "res/values/public.xml")
    space_id = public.find("./public[@name='softkey_9key_space_pinyin_zh']").attrib["id"]
    smali = decoded / "smali"
    kb = smali / FRAMEWORK / "keyboard/SoftKeyboardView.smali"
    service = smali / FRAMEWORK / "core/GoogleInputMethodService.smali"
    pinyin = smali / "com/google/android/inputmethod/pinyin/PinyinIME.smali"

    # Track only the supplementary label, including rebindings to other layouts.
    sup_id = public.find("./public[@name='label_sup']").attrib["id"]
    set_text = "    invoke-virtual {v0, v7}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V"
    replace_once(smali / FRAMEWORK / "keyboard/SoftKeyView.smali", set_text, set_text + f"""
    invoke-virtual {{v0}}, Landroid/widget/TextView;->getId()I
    move-result v6
    const v7, {sup_id}
    if-ne v6, v7, :voice_label_done
    iget-object v6, p0, {KEYBOARD}/SoftKeyView;->a:{CORE}/metadata/SoftKeyDef;
    iget v6, v6, {CORE}/metadata/SoftKeyDef;->a:I
    const v7, {space_id}
    if-ne v6, v7, :voice_other_key
    const/4 v6, 0x1
    goto :voice_bind
    :voice_other_key
    const/4 v6, 0x0
    :voice_bind
    invoke-static {{v0, v6}}, {VOICE};->bindHint(Landroid/widget/TextView;Z)V
    :voice_label_done""")

    anchor = "    if-eqz v1, :cond_0"
    replace_once(smali / "aup.smali", anchor, anchor + f"""

    invoke-virtual {{v0}}, {BUNDLE};->a(){CORE}/metadata/SoftKeyDef;
    move-result-object v2
    if-eqz v2, :voice_skip
    iget v2, v2, {CORE}/metadata/SoftKeyDef;->a:I
    const v3, {space_id}
    if-ne v2, v3, :voice_skip
    iget-object v2, v0, {BUNDLE};->a:{BUNDLE}Delegate;
    invoke-interface {{v2}}, {BUNDLE}Delegate;->getSoftKeyboardView(){KEYBOARD}/SoftKeyboardView;
    move-result-object v2
    iget-object v3, v0, {BUNDLE};->a:{KEYBOARD}/SoftKeyView;
    invoke-static {{v2, v3}}, {VOICE};->begin(Landroid/view/ViewGroup;Landroid/view/View;)Z
    move-result v2
    if-nez v2, :cond_0
    :voice_skip""")

    hook(kb, "public final b(Landroid/view/MotionEvent;)Z", f"""    invoke-static {{p0, p1}}, {VOICE};->touch(Landroid/view/View;Landroid/view/MotionEvent;)Z
    move-result v0
    if-eqz v0, :voice_pass
    return v0
    :voice_pass""")
    hook(kb, "protected onDetachedFromWindow()V",
         f"    invoke-static {{p0}}, {VOICE};->detached(Landroid/view/View;)V")
    for method in ("onStartInput(Landroid/view/inputmethod/EditorInfo;Z)V",
                   "onStartInputView(Landroid/view/inputmethod/EditorInfo;Z)V",
                   "onFinishInput()V", "onFinishInputView(Z)V", "onWindowHidden()V", "onDestroy()V"):
        action = "start" if method.startswith("onStart") else "end"
        hook(pinyin, "public " + method, f"    invoke-static {{p0}}, {VOICE};->{action}({IME})V")

    hook(service, "public onUpdateSelection(IIIIII)V",
         f"    invoke-static/range {{p1 .. p6}}, {VOICE};->selection(IIIIII)V")
    replace_once(service, "# interfaces", f"# interfaces\n.implements {VOICE}$Host;")
    with service.open("a", encoding="utf-8") as out:
        out.write(f"""
.method public final voiceInsertionPoint()I
    .locals 2
    iget-object v0, p0, {CORE}/GoogleInputMethodService;->a:Lajx;
    if-eqz v0, :unknown
    iget-object v0, v0, Lajx;->a:{CORE}/SelectionChangeTracker;
    if-eqz v0, :unknown
    invoke-virtual {{v0}}, {CORE}/SelectionChangeTracker;->b()I
    move-result v1
    if-nez v1, :unknown
    invoke-virtual {{v0}}, {CORE}/SelectionChangeTracker;->a()I
    move-result v0
    return v0
    :unknown
    const/4 v0, -0x1
    return v0
.end method

.method public final voiceComposingLength()I
    .locals 1
    iget-object v0, p0, {CORE}/GoogleInputMethodService;->a:Lajx;
    if-eqz v0, :none
    iget-object v0, v0, Lajx;->a:{CORE}/SelectionChangeTracker;
    if-eqz v0, :none
    invoke-virtual {{v0}}, {CORE}/SelectionChangeTracker;->d()I
    move-result v0
    return v0
    :none
    const/4 v0, 0x0
    return v0
.end method
""")

    manifest = decoded / "AndroidManifest.xml"
    tree = ET.parse(manifest)
    root = tree.getroot()
    root.insert(0, ET.Element("uses-permission", {A + "name": "android.permission.RECORD_AUDIO"}))
    if label:
        root.find("application").set(A + "label", label)
    ET.register_namespace("android", A[1:-1])
    tree.write(manifest, encoding="utf-8", xml_declaration=True)
    target = decoded / "assets/tinyasr"
    target.mkdir(parents=True)
    for name, expected in MODELS.items():
        if hashlib.sha256((assets / name).read_bytes()).hexdigest() != expected:
            raise RuntimeError("Unexpected TinyASR model: " + name)
        shutil.copyfile(assets / name, target / name)
    for name in ("LICENSE-Apache-2.0.txt", "LICENSE-Silero.txt"):
        shutil.copyfile(assets / name, target / name)
    shutil.copyfile(Path(__file__).resolve().parents[1] / "voice/NOTICE.txt", target / "NOTICE.txt")
    shutil.copyfile(assets / "libvoice_tinyasr.so", decoded / "lib/arm64-v8a/libvoice_tinyasr.so")
