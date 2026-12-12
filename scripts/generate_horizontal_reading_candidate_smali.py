#!/usr/bin/env python3
"""Compile the horizontal reading-candidate view into patch Smali."""

from __future__ import annotations

import os
import shutil
import subprocess
import tempfile
import zipfile
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "patches/java/com/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView.java"
OUTPUT = ROOT / "patches/smali/HorizontalReadingTextCandidateHolderView.smali"

READING_VIEW_STUB = r"""
package com.google.android.apps.inputmethod.libs.framework.keyboard.widget;
public class ReadingTextCandidateHolderView extends android.widget.ScrollView {
    public ReadingTextCandidateHolderView(android.content.Context context) { super(context); }
    public ReadingTextCandidateHolderView(android.content.Context context,
            android.util.AttributeSet attributes) { super(context, attributes); }
    protected void onFinishInflate() { }
    public int putCandidates(java.util.List<com.google.android.apps.inputmethod.libs.framework.core.Candidate> candidates) { return 0; }
    public void clearCandidates() { }
}
"""


def main() -> int:
    import argparse

    parser = argparse.ArgumentParser()
    parser.add_argument("--android-jar", type=Path, required=True)
    parser.add_argument("--jdk", type=Path, required=True)
    parser.add_argument("--build-tools", type=Path, required=True)
    parser.add_argument("--apktool", type=Path, required=True)
    args = parser.parse_args()

    android_jar = args.android_jar.resolve()
    jdk = args.jdk.resolve()
    javac = jdk / "bin/javac.exe"
    jar = jdk / "bin/jar.exe"
    d8 = args.build_tools.resolve() / "d8.bat"
    apktool = args.apktool.resolve()
    for path in (SOURCE, android_jar, javac, jar, d8, apktool):
        if not path.exists():
            raise FileNotFoundError(path)

    environment = os.environ.copy()
    environment["JAVA_HOME"] = str(jdk)
    environment["PATH"] = str(jdk / "bin") + os.pathsep + environment.get("PATH", "")

    with tempfile.TemporaryDirectory(prefix="horizontal-reading-candidate-") as temporary:
        root = Path(temporary)
        stubs = root / "stubs"
        stub_source = stubs / (
            "com/google/android/apps/inputmethod/libs/framework/keyboard/widget/"
            "ReadingTextCandidateHolderView.java"
        )
        stub_source.parent.mkdir(parents=True)
        stub_source.write_text(READING_VIEW_STUB, encoding="utf-8")
        candidate_source = stubs / (
            "com/google/android/apps/inputmethod/libs/framework/core/Candidate.java"
        )
        candidate_source.parent.mkdir(parents=True)
        candidate_source.write_text(
            "package com.google.android.apps.inputmethod.libs.framework.core;\n"
            "public class Candidate { }\n", encoding="utf-8",
        )
        stub_classes = root / "stub-classes"
        stub_classes.mkdir()
        subprocess.run(
            [str(javac), "-source", "7", "-target", "7", "-bootclasspath",
             str(android_jar), "-d", str(stub_classes), str(stub_source),
             str(candidate_source)],
            check=True, env=environment,
        )

        classes = root / "classes"
        classes.mkdir()
        subprocess.run(
            [str(javac), "-source", "7", "-target", "7", "-bootclasspath",
             str(android_jar), "-classpath", str(stub_classes), "-d", str(classes),
             str(SOURCE)],
            check=True, env=environment,
        )
        compiled = root / "horizontal-reading-candidate.jar"
        subprocess.run([str(jar), "cf", str(compiled), "-C", str(classes), "."],
                       check=True, env=environment)
        dex = root / "dex"
        dex.mkdir()
        subprocess.run(
            [str(d8), "--min-api", "17", "--lib", str(android_jar),
             "--classpath", str(stub_classes), "--output", str(dex), str(compiled)],
            check=True, env=environment,
        )
        apk = root / "horizontal-reading-candidate.apk"
        with zipfile.ZipFile(apk, "w", zipfile.ZIP_STORED) as archive:
            archive.write(dex / "classes.dex", "classes.dex")
        decoded = root / "decoded"
        subprocess.run(
            [str(jdk / "bin/java.exe"), "-jar", str(apktool), "d", "-f",
             str(apk), "-o", str(decoded)],
            check=True, env=environment,
        )
        generated = decoded / (
            "smali/com/google/android/inputmethod/pinyin/"
            "HorizontalReadingTextCandidateHolderView.smali"
        )
        if not generated.is_file():
            raise RuntimeError(f"Generated view Smali missing: {generated}")
        shutil.copyfile(generated, OUTPUT)

    print(f"Generated {OUTPUT.relative_to(ROOT)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
