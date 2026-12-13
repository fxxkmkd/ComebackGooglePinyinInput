<p align="center">
  <img src="images/icon.png" width="88" alt="Google 拼音输入法图标">
</p>
<h1 align="center">Google 拼音输入法 · 苹果风味 T9 版</h1>
<p align="center">
  iPhone 风格中文九键 · 可滑动的拼音栏 · 独立数字页<br>
  Android 6.0 及以上 · arm64-v8a
</p>
<p align="center">
  <strong><a href="https://github.com/fxxkmkd/ComebackGooglePinyinInput/releases/latest">下载最新正式版</a></strong> ·
  <a href="#与上游的区别">与上游的区别</a> ·
  <a href="#安装与迁移">安装与迁移</a> ·
  <a href="https://github.com/fxxkmkd/ComebackGooglePinyinInput/releases">历次更新</a>
</p>

本版沿用 Google 拼音的输入引擎，重新排列了中文九键和数字页。**上排滑动选拼音，下排点选汉字。** 拼音多时可以左右滑动，数字、符号和英文入口固定在左侧。

![键位示意图。左侧为中文九键，拼音栏位于汉字候选上方。右侧为数字页，点选百分号即可替换刚输入的句点。](images/t9-layout.png)

*图为键位与操作示意，分别采用浅色和深色配色。两页都跟随当前键盘主题。*

## 与上游的区别

本项目基于 [huaxianyan 维护的 Google 拼音兼容版](https://github.com/huaxianyan/ComebackGooglePinyinInput) 修改。下表对比 [上游 v2.1.14](https://github.com/huaxianyan/ComebackGooglePinyinInput/releases/tag/v2.1.14) 和 [本版 v2.1.38](https://github.com/fxxkmkd/ComebackGooglePinyinInput/releases/tag/v2.1.38) 的正式包。两个仓库各自发布，版本号独立递增。

| 使用场景 | 上游版 | 本版 |
| --- | --- | --- |
| 选拼音 | 在九键左侧竖排浏览 | 在汉字候选上方左右滑动，点选后更新下方汉字 |
| 九键布局 | 左侧放标点和拼音候选，底部另设功能栏 | 五列四行，左侧依次是 `123`、`#@￥`、`ABC` 和表情 |
| 使用右侧按键 | 默认有删除、移动光标和 Shift 键 | 右上角删除，中间打开颜文字，右下角回车键跨两行 |
| 轻点标点键 | `1` 键调出原生标点候选 | 先输入 `，`，再点备选即可替换。展开后可上下滑动查看 78 个符号 |
| 输入数字和运算符 | 数字页左侧是加减等运算符 | 数字页与九键对齐，`0` 左侧的标点键可展开四行符号 |
| 更新应用 | 从上游仓库下载 | 使用独立包名和签名，从本仓库下载。两版可共存，设置和词库各自保存 |

**两版都支持**简繁切换、手写、悬浮键盘、系统自动主题、动态配色、剪贴板候选、内联自动填充、词典备份和 Rime 同步。这些功能沿用上游实现，具体用法见 [上游使用说明](https://github.com/huaxianyan/ComebackGooglePinyinInput/blob/v2.1.14/README.md)。

## 九键怎么用

- **选拼音**　在最上排左右滑动查找 `xu`、`xun` 等拼音，轻点后再从下一排选字。每项至少宽 52 dp，长拼音会加宽。候选少时铺满整行，清空后保留行高，键盘不会上下跳动。
- **打标点**　轻点中文九键第一排的 `,.?!`，直接继续打字就保留逗号。想改成句号，点备选栏里的 `。` 即可。点右侧箭头展开符号表，选 `《》` 后可以直接在中间输入书名。
- **输数字**　长按中文标点键输入 `1`，长按「拼音」空格键输入 `0`。连续输数字可点 `123`。要输入 `12%`，在数字页输入 `12`，轻点 `0` 左边的标点键，再选 `%`。
- **换主题**　在「设置 → 键盘 → 主题」选择固定主题或「系统自动」。中文九键和数字页的标点备选栏、展开菜单与箭头都跟随键盘配色。Android 12 及以上还可以使用动态配色。

## 安装与迁移

1. 打开 [本仓库的下载页](https://github.com/fxxkmkd/ComebackGooglePinyinInput/releases/latest)，在 **Assets** 中下载文件名以 `.apk` 结尾的安装包。设备需支持 64 位 ARM（`arm64-v8a`）。
2. 安装后打开应用，按照引导完成「启用输入法」和「选择输入法」。
3. 在中文键盘布局中选择「拼音 9 键键盘」。切换后，左上角会显示 `123` 键，打字时拼音出现在汉字上方。

**已经装了上游版？** 可以直接安装本版。两版的应用数据相互独立，可通过包名区分。

| 版本 | Android 包名 |
| --- | --- |
| 本版 | `com.fxxkmkd.comebackgooglepinyininput` |
| 上游版 | `com.google.android.inputmethod.pinyin.compat` |

**从上游或旧包名迁移**时，在旧版的「其他 → 设置备份与恢复」中导出设置和自定义主题，再到「词典与备份」单独备份用户词典。在本版分别导入，重新授权备份目录，确认常用词和主题都已恢复后再决定是否卸载旧版。

**更新本版**时，包名和签名相同的正式版可直接覆盖安装。也可以用 [Obtainium](https://github.com/ImranR98/Obtainium) 跟踪本仓库的更新。

<a href="https://apps.obtainium.imranr.dev/redirect?r=obtainium://app/%7B%22id%22%3A%22com.fxxkmkd.comebackgooglepinyininput%22%2C%22url%22%3A%22https%3A%2F%2Fgithub.com%2Ffxxkmkd%2FComebackGooglePinyinInput%22%2C%22author%22%3A%22fxxkmkd%22%2C%22name%22%3A%22Comeback%20Google%20Pinyin%20Input%22%7D"><img src="images/obtainium-badge.png" alt="Get it on Obtainium" height="48"></a>

## 源码与致谢

感谢 [huaxianyan](https://github.com/huaxianyan/ComebackGooglePinyinInput) 和上游贡献者维护 Google 拼音输入法 4.5.2 的 Android 兼容补丁、现代设置和词典工具。本版主要改动中文九键、数字页和标点交互。

查阅或构建某个正式版时，请选择与安装包对应的版本标签。默认分支与已发布版本的代码可能不同。

- [v2.1.38 源码](https://github.com/fxxkmkd/ComebackGooglePinyinInput/tree/v2.1.38) · [更新记录](https://github.com/fxxkmkd/ComebackGooglePinyinInput/blob/v2.1.38/CHANGELOG.md) · [构建与发布](https://github.com/fxxkmkd/ComebackGooglePinyinInput/blob/v2.1.38/docs/research/build-and-release.md)
- [用户词典自动备份](docs/research/dictionary-auto-backup-design.md) · [Rime 同步](docs/research/rime-auto-sync-design.md) · [原始 APK 来源](docs/research/original-apk-provenance.md)

本项目由社区非商业维护，与 Google 无隶属关系，未获 Google 官方背书。[MPL-2.0](LICENSE) 仅适用于 [NOTICE](NOTICE) 列明的原创内容。原始 APK、Google 代码与资源、词库、模型、商标及第三方组件的权利归各自权利人所有。
