"""Build the pinned tinyASR Android library without access to APK signing material."""
import argparse
import concurrent.futures
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import time
from urllib.request import urlopen

from voice_space import MODELS

ROOT = Path(__file__).resolve().parents[1]
MODEL_REVISION = "0b8ad96c026b90e3d47e20fa2b3d7b0c87a68239"
TARGET = "aarch64-linux-android"


def fetch(url, path, expected):
    path.parent.mkdir(parents=True, exist_ok=True)
    for attempt in range(4):
        try:
            with urlopen(url, timeout=120) as response, path.open("wb") as out:
                shutil.copyfileobj(response, out)
            if hashlib.sha256(path.read_bytes()).hexdigest() != expected:
                raise ValueError(f"Unexpected content for {path.name}")
            return
        except OSError:
            if attempt == 3:
                raise
            time.sleep(2 ** attempt)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--ndk", required=True, type=Path)
    parser.add_argument("--output", required=True, type=Path)
    args = parser.parse_args()
    output = args.output.resolve()
    output.mkdir(exist_ok=True, parents=True)
    lock = json.loads((ROOT / "voice/tinyasr.lock.json").read_text(encoding="utf-8"))
    source = "https://raw.githubusercontent.com/dkaraush/tinyasr/" + lock["revision"]
    models = f"https://huggingface.co/TelegramMessenger/TinyASR/resolve/{MODEL_REVISION}/models"
    with tempfile.TemporaryDirectory() as tmp:
        src = Path(tmp)
        with concurrent.futures.ThreadPoolExecutor(max_workers=5) as pool:
            jobs = [pool.submit(fetch, f"{source}/{name}", src / name, digest)
                    for name, digest in lock["files"].items()]
            jobs += [pool.submit(fetch, f"{models}/{name}", output / name, digest)
                     for name, digest in MODELS.items()]
            for job in jobs:
                job.result()

        shutil.copyfile(src / "LICENSE", output / "LICENSE-Apache-2.0.txt")
        shutil.copyfile(ROOT / "voice/LICENSE-Silero.txt", output / "LICENSE-Silero.txt")
        env = dict(os.environ, CARGO_TARGET_DIR=str(src / "target"))
        for task in (["test"], ["build", "--target", TARGET]):
            subprocess.run(["cargo", *task, "--offline", "--release", "--features", "c-api"],
                           check=True, cwd=src, env=env)
        host = "windows-x86_64" if os.name == "nt" else "linux-x86_64"
        toolchain = args.ndk.resolve() / "toolchains/llvm/prebuilt" / host / "bin"
        cc = toolchain / ("clang.exe" if os.name == "nt" else "clang")
        subprocess.run([
            str(cc), "--target=aarch64-linux-android23", "-shared", "-fPIC", "-O3",
            "-I", str(src / "include"), str(ROOT / "voice/tinyasr_jni.c"),
            str(src / "target" / TARGET / "release/libtinyasr.a"),
            "-Wl,-z,max-page-size=16384,--exclude-libs,ALL,--no-undefined,-soname,libvoice_tinyasr.so",
            "-llog", "-ldl", "-lm", "-s", "-o", str(output / "libvoice_tinyasr.so"),
        ], check=True)


if __name__ == "__main__":
    main()
