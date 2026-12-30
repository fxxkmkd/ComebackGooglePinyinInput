"""Verify that the final, signed host contains the offline Mandarin input path."""
import hashlib
from pathlib import Path
import sys
import xml.etree.ElementTree as ET
from zipfile import ZipFile

from voice_space import A, MODELS, VOICE


def check(apk: Path, decoded: Path):
    manifest = ET.parse(decoded / "AndroidManifest.xml")
    if not any(node.get(A + "name") == "android.permission.RECORD_AUDIO"
               for node in manifest.findall("uses-permission")):
        raise ValueError("Missing RECORD_AUDIO permission")
    with ZipFile(apk) as archive:
        for name, digest in MODELS.items():
            if hashlib.sha256(archive.read("assets/tinyasr/" + name)).hexdigest() != digest:
                raise ValueError("Incorrect offline weights: " + name)
        for notice in ("LICENSE-Apache-2.0.txt", "LICENSE-Silero.txt", "NOTICE.txt"):
            if not archive.read("assets/tinyasr/" + notice):
                raise ValueError("Missing voice notices")
        native = archive.read("lib/arm64-v8a/libvoice_tinyasr.so")
        for method in ("load", "openStream", "push", "finish", "closeStream", "unload"):
            if b"Java_com_google_android_inputmethod_pinyin_voice_OfflineAsr_" + method.encode() not in native:
                raise ValueError("Missing JNI entry point: " + method)
        legacy = archive.read("classes.dex")
        modern = b"".join(archive.read(n) for n in archive.namelist()
                          if n.startswith("classes") and n.endswith(".dex") and n != "classes.dex")
        for feature in (VOICE + ";", VOICE + "$Host;", "voiceInsertionPoint",
                        "voiceComposingLength", "bindHint", "selection", "touch", "begin"):
            if not all(feature.encode() in dex for dex in (legacy, modern)):
                raise ValueError("Missing voice bridge: " + feature)
        for feature in ("enable_t9_space_voice", "openStream", "setComposingText", "zh.tzf"):
            if feature.encode() not in modern:
                raise ValueError("Missing speech integration: " + feature)
    print("Verified voice permission, keyboard bridge, native streaming library and model hashes")


if __name__ == "__main__":
    check(Path(sys.argv[1]), Path(sys.argv[2]))
