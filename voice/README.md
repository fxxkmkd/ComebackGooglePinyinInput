# 中文九键离线语音输入

在「键盘 → 按键与切换」中启用「长按空格语音输入」并允许录音。中文拼音九键的空格上标由 0 改为麦克风。短按保留空格或选词功能。按住直到出现「正在听」后说普通话，输入框实时显示识别结果，松手确认，上滑 64 dp 取消，最长 30 秒。未选字的拼音组合需要先完成。密码和数字输入框保留原键行为。

实时转写使用 tinyasr_session 接口，每 80 ms 送入一块 PCM。合并已确定的语句和可修订的部分结果后，调用输入法的 setComposingText 更新同一段临时文字。松手时只提交一次。选中原文或无法获取插入位置时，在键盘上预览，避免提前覆盖选区。实时上屏需要编辑器支持 Android 组合文字。

只在传入 `--voice-assets` 时为旧版键盘打补丁、声明录音权限和打包模型。从 2.1.48 起，GitHub Actions 的正式构建会自动传入此参数。语音由 AudioRecord 以 16 kHz 单声道 PCM16 采集，后台解码，跟随 enable_sc_tc_conversion 选择 zh-Hans 或 zh-Hant。音频不落盘，不调用网络。模型首次提取到内部 noBackupFilesDir，需要约 52 MB 可用空间。识别结果仅在原输入连接仍有效时提交。

## 正式版构建

GitHub Actions 在独立的 Linux 作业中运行 `python3 scripts/build_voice_assets.py --ndk "$NDK" --output work/voice-assets`，按 voice/tinyasr.lock.json 校验源码，编译 ARM64 库并校验模型。Windows 作业将产物交给 scripts/build_modern_settings_host.py，沿用正式包名和签名。构建后 scripts/verify_voice_space.py 检查最终 APK 的语音权限、DEX 接口、原生库和模型。正式包通过同包名、同证书及递增版本码从 2.1.47 覆盖升级。

## 单独构建 ARM64 库

准备 Rust 的 aarch64-linux-android 目标、Android NDK r28c、tinyASR 源码 c2e03f26442ab2e4b9e14c3919a85eede2f86d84 和空的资源目录。以下 PowerShell 示例从仓库根目录运行，先把环境变量 TINYASR_SRC、ANDROID_NDK_HOME、VOICE_ASSETS 设为绝对路径。

```powershell
$src = $env:TINYASR_SRC
$assets = $env:VOICE_ASSETS
$bin = "$env:ANDROID_NDK_HOME/toolchains/llvm/prebuilt/windows-x86_64/bin"
$env:CARGO_TARGET_DIR = "$PWD/work/voice-cargo"
cargo build --manifest-path "$src/Cargo.toml" --offline --release --target aarch64-linux-android --features c-api
& "$bin/aarch64-linux-android23-clang.cmd" -shared -fPIC -O3 -I "$src/include" voice/tinyasr_jni.c "$env:CARGO_TARGET_DIR/aarch64-linux-android/release/libtinyasr.a" '-Wl,-z,max-page-size=16384,--exclude-libs,ALL,--no-undefined,-soname,libvoice_tinyasr.so' -llog -ldl -lm -s -o "$assets/libvoice_tinyasr.so"
Copy-Item "$src/LICENSE" "$assets/LICENSE-Apache-2.0.txt"
```

将 [TelegramMessenger/TinyASR](https://huggingface.co/TelegramMessenger/TinyASR/tree/0b8ad96) 的 zh.tzf.gz 和 silero_vad.onnx.gz 放入该目录，保留 gzip 文件。将 [Silero 许可证](https://github.com/snakers4/silero-vad/blob/master/LICENSE) 保存为 LICENSE-Silero.txt。scripts/voice_space.py 在构建时验证两个 gzip 的 SHA-256，OfflineAsr 在首次提取时验证解压后的哈希。引擎和模型来源见 NOTICE.txt。

使用 scripts/build_modern_settings_host.py 的完整构建流程，附加以下参数，使用独立签名及独立的 work 目录。

```text
--voice-assets <VOICE_ASSETS> --application-id com.fxxkmkd.comebackgooglepinyininput.voicetest --version-name 2.1.47-voice.3 --version-code 4520468 --launcher-label "Google 拼音九键·语音试用" --ime-label "Google 拼音九键·语音试用"
```

实机回归时检查关闭开关、拒绝权限、中文九键长按和短按、笔画与英文键盘、静音、上滑取消、简繁切换和录音中隐藏输入法。打开飞行模式可单独验证语音离线工作。
