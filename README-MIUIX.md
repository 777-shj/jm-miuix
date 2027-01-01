# JMComic3 × Miuix 界面重做

<img src="docs/miuix-glass-icon.png" width="168" align="right" alt="Miuix 液态玻璃启动图标" />

本目录是 `JMcomic3-flutter` v1.8.40+169 的界面重做副本；业务逻辑、后端桥接方法、持久化 key/值域、国际化文案与测试语义全部保留，只替换前端骨架、组件与设计系统。

## 1. 这是什么 / 不是什么

- **是**：一套在 Flutter 里自实现的 Miuix 风格设计系统（`lib/miuix/`），以及把 28 个页面、40 个共享组件、6 个阅读器文件迁移到该系统的实现。
- **不是**：对 JMComic3 后端、下载/阅读状态机、分页去重、配置存储或 l10n 的重写。
- 与 Xiaomi / JetBrains 没有任何官方关系；没有引入 MiSans 字体、没有打包 `miuix-motion` 的 4 张应用截图、没有引入 Unsplash 图片。

## 2. 设计系统（`lib/miuix/`）

| 文件 | 内容 |
| --- | --- |
| `theme/miuix_colors.dart` | `MiuixColors extends ThemeExtension<MiuixColors>`，53 个颜色角色 × 浅/深两套（106 个 ARGB 值） |
| `theme/miuix_text_styles.dart` | 14 个文字样式（main/paragraph/body1/body2/button/footnote1/footnote2/headline1/headline2/subtitle/title1..4） |
| `theme/miuix_theme.dart` | `MiuixTheme` / `MiuixThemeScope` 访问入口；`colorScheme` 兼容 facade |
| `theme/miuix_motion.dart` | 唯一 `folmeSpring(damping, response)` 工厂；命名弹簧表；`MiuixSettle` 显式阈值（0.001 / 0.00005 / 0.0015）；三种缓动 |
| `shape/squircle_path.dart` | Miuix `SquircleGeometry.kt` 逐行移植：6 段三次贝塞尔/角、跨度夹住重解 smoothing、Float32 舍入凸性修正 |
| `shape/squircle_border.dart` | `MiuixSquircleBorder`、`squircleBackground/Surface/Clip/Border`、Path 缓存 |
| `feedback/miuix_indication.dart` | 矩形色块按压反馈（非 ripple）、200ms 松手保持、SinkFeedback 0.94、TiltFeedback 8° |
| `feedback/miuix_overscroll.dart` | Miuix 阻尼/临界阻尼回弹 Physics 与 SpringOperator |
| `widgets/` | Text/Icon、Surface/Card/BasicComponent/SmallTitle/Divider/Badge、Button/TextButton/IconButton/Fab/FloatingToolbar/Chip、TextField/SearchBar、Switch/Checkbox/Radio/Slider、Linear/Circular/Infinite Progress、Snackbar、Scaffold/TopAppBar/SmallTopAppBar/NavigationBar/FloatingNavigationBar/NavigationRail/TabRow、Preference 家族、Dialog/BottomSheet/ListPopup、**LiquidGlass / GlassCard** |
| `shaders/miuix_liquid_glass.frag` | 液态玻璃背景滤镜：squircle SDF 边缘折射、RGB 色散、冷白镜面高光（Impeller） |
| `dev/miuix_gallery.dart` | 组件陈列页（Debug 参考，不进正式导航） |
| `perf/miuix_perf_profile.dart` | 仅在 `SD8GEN2_PROFILE=true` 时生效的图片缓存容量调优 |

### 落地决策（D1–D10）

- **D1** 未引入 `flutter_miuix`；设计层自写，仅参考公开源码与文档。
- **D2** `MiuixColors` 以 `ThemeExtension` 挂到 `ThemeData.extensions`；`AppSemanticColors` 原值保留；`ColorScheme` 保留供兼容桥/第三方使用，主色改为 `#3482FF` / `#277AF7`。
- **D3** squircle 自绘 `Path` + `ShapeBorder`，未引入 `smooth_border` / `figma_squircle`。
- **D4** 没有移植 920 个图标：新增 `lib/miuix/icons/miuix_icons.dart` 作为 Material Icons 的 150 项过渡常量桥；没有引入 MiSans。
- **D5（2027-01-01 升级）** 主文档原 D5 只做“模糊 + 颜色层 + 描边 + 阴影”；按用户追加的“液态玻璃”要求，现已实现真正的折射/色散：Impeller 下使用 `ImageFilter.shader` + `shaders/miuix_liquid_glass.frag`，Skia / widget 测试自动回退到模糊四件套。
- **D6** 全线使用 `folmeSpring` + 显式 settle 阈值。
- **D7** 保留 `Navigator` / `routeObserver`；`MiuixPageRoute` 继承自 `MaterialPageRoute`，路由语义不变。
- **D8** 宽屏判据仍为 `>= 840dp`（浮层大屏判据 `width>=840 && height>=480`）。
- **D9** 设置页由 6 个 `ExpansionTile` 改为平铺的 `MiuixSmallTitle` + `MiuixCard` + Preference 行。
- **D10** 在 `jm-miuix/` 副本施工；`_ref/` 全程只读。

### 液态玻璃增强（2027-01-01 追加）

- **材质实现**：`MiuixLiquidGlass`（`lib/miuix/widgets/miuix_liquid_glass.dart`）提供 squircle 裁剪 + `BackdropFilter` + 奶白/烟熏色调层 + 径向柔光 + 1px/1.6px 渐变描边 + 投影；`MiuixGlassTone` 支持 `auto` / `light` / `dark`。
- **真实折射**：在支持 `ImageFilter.isShaderFilterSupported` 的 Impeller 设备上，滤镜 shader 按 squircle 有符号距离场计算边缘法线：内部保持光平，边缘 meniscus 带位移采样，R/B 通道相对 G 通道做轻微色散，并叠一层很克制的冷白高光。Skia 环境（widget test、旧渲染后端）退化为 `ImageFilter.blur` + 饱和度矩阵 + 色调 + 描边，不会抛异常或画出无样式黑块。
- **接入位置（只用于 chrome / 浮层）**：阅读器顶栏、阅读器底栏、全屏状态信息栏、阅读器页码预览；全局 `showMiuixDialog` / `showMiuixBottomSheet` / `showMiuixListPopup`；`MiuixSnackbar`；底部 `MiuixFloatingNavigationBar`。**不**用于列表项、`MiuixCard` 或阅读器画布（遵循主文档的离屏性能约束）。
- **着色器打包**：`pubspec.yaml` 在 `flutter:` 下新增 `shaders: [shaders/miuix_liquid_glass.frag]`；只是资源声明，未改动依赖版本或 `pubspec.lock`。
- **降级开关**：组件参数 `enabled: false` 时跳过离屏；`refraction: 0` 时仅保留模糊/色调/描边，便于超大浮层或低端机进一步收敛。

### 液态玻璃图标（2027-01-01 追加）

- 新图标保留原 **JM** 单字母组合识别，把字标放进一块浮起的液态玻璃 squircle 中；背景是 Miuix 蓝到靛紫的渐变，玻璃片带白色高光、内阴影与顶部镜面反射点。
- 资源：adaptive icon 的 `ic_launcher_background.png` / `ic_launcher_foreground.png`（108dp 全幅 / 432px 尖峰），legacy `ic_launcher.png` 与 `ic_launcher_round.png`（mdpi 48 → xxxhdpi 192）；`mipmap-anydpi-v26/ic_launcher.xml` 与单色 `drawable/ic_launcher_monochrome.xml` 保留。`AndroidManifest.xml` 增加 `android:roundIcon`。
- 源文件与预览：`docs/miuix-glass-icon.png`（512px）；生成脚本 `_work/gen_icon.py`（构建期工具，未入库）；旧图标备份在 `_backups/icon-before-glass-20270101/`。
- 应用内 `JmLogo` 与首启/关于/启动页共用 `mipmap-xxxhdpi/ic_launcher.png`，无需额外业务改动。

## 3. 页面与组件迁移

- 28 个页面全部迁移到 `MiuixScaffold` / Miuix 顶栏 / Miuix 组件；40 个共享组件与 6 个阅读器文件逐一处理。
- 具体页面：about、runtime_log、text_preview、file_photo_view、network_setting、image_cache、tag_block、access_key_replace、settings（42 个设置项全部保留）、user（全部入口保留）、pro/pro_oh、favorites、view_log、week、comments、comic_search、browser、comic_info、download_album、downloads、download_import、download_export_selection、downloads_exporting、incomplete_download_export、comic_download、init/first_login、comic_reader；
- 阅读器严格按主文档 §8：`_buildViewer()` 画布零改动；`ReaderPosition` 三态、进度串行写入、四种模式的两路分发、预加载、手势语义、四层图片缓存与 3 条 vendored 补丁均保留；只改 chrome（顶栏、底栏、滑块、章节/设置浮层）。
- 共享组件：dialogs/feedback/browser_bottom_sheet 切 Miuix；`comic_pager` 保留 80 条页容量、去重、2 次自动跳过、失败不耗额度、10 页未发电限制与计数语义；`images` 未改解码/缓存；`legacy_material_boundary` 保留并扩展样式映射（AppBar 10 字段、dialog/bottomSheet/chip、ripple 色、按钮/卡片形状等）。

### 依赖 material_ui / SDK material 的剩余文件（全部为框架胶水，不是业务页面）

JM 的 `lib/miuix/` 需要 `ThemeExtension` / `ThemeData`，根壳需要 `MaterialApp`，`MiuixPageRoute` 需要继承 `MaterialPageRoute`，`MiuixTooltip` 需要 SDK `Tooltip` 以兼容 `find.byTooltip`。因此以下 7 个文件仍 import `material_ui` 或 `flutter/material.dart`：

```
lib/main.dart
lib/configs/theme.dart
lib/miuix/navigation.dart
lib/miuix/theme/miuix_colors.dart
lib/miuix/theme/miuix_theme.dart
lib/miuix/widgets/miuix_tooltip.dart
lib/screens/components/legacy_material_boundary.dart  (允许的 SDK material 兼容桥)
```

业务代码（`lib/screens/**`、`lib/screens/components/**`、`lib/screens/reader/**`、`lib/configs/**`（除 theme.dart）、`lib/basic/**`）中的 `material_ui` import 已清零。

## 4. 安卓构建

工具链：Flutter 3.50.1 / Dart 3.14.0；Android SDK `D:\android-sdk`（已装 platform 35/36/37.0、build-tools 34/35/36/37、NDK 25.2.9519653 与 28.2.13676358、CMake 3.22.1）；JDK 21 `D:\jdk21`。

```powershell
cd E:\Documents\deepseek-harness\default-workspace\jm-miuix
..\_flutter\fl.cmd pub get
..\_flutter\fl.cmd build apk --release --target-platform android-arm64 --no-pub
```

说明：`android/app/build.gradle` 的 `ndkVersion` 调为 `28.2.13676358`，因为 Flutter 3.50.1 的 `android_file_picker` / `permission_handler_android` / `url_launcher_android` / `integration_test` 声明要求 NDK >= 28.2；Rust JNI 库是仓库内预编译 `src/main/jniLibs/*/librust.so`，不需要 cargo-ndk 重编。

### 骁龙 8 Gen 2 优化版（初版构建方案；2027-01-01 液态玻璃版按用户要求取消）

> 用户原话：「另外那个 8 gen 2 的版本不用做了」。因此本次液态玻璃版**不构建、不签名、不交付** SD8GEN2_PROFILE 变体；下面保留的是初版构建方案与背景记录。

```powershell
..\_flutter\fl.cmd build apk --release --target-platform android-arm64 --split-per-abi --dart-define=SD8GEN2_PROFILE=true --no-pub
```

它相对通用版只做三件事：
1. **ABI 只保留 `arm64-v8a`**（骁龙 8 Gen 2 / Adreno 740 为 ARM64；减小体积、避免 32 位库）。
2. **Dart 编译期常量 `SD8GEN2_PROFILE=true`**：`MiuixPerfProfile.apply()` 把 Flutter `imageCache` 调为 800 张 / 192 MiB（默认 1000 张 / 100 MiB），面向 12GB 级内存设备改善封面与页图滚动命中；不替换 JM 自己的四层缓存，不改解码档位、不改变离线/在线契约。
3. **Android Impeller/Vulkan 路径**：Flutter 3.50.1 在 API 29+ 默认启用 Impeller（Vulkan），未额外引入硬件绑定或闭源库。该变体不能、也没有做 CPU/GPU 超频、内核调度器或厂商私有 API 之类系统级改动。

未启用该 dart-define 的通用版行为与默认构建一致。

## 5. 验证记录

| 项 | 结果 |
| --- | --- |
| 基线 `flutter analyze --no-pub`（干净副本） | 0 error / 0 warning / 184 info |
| 迁移后 `flutter analyze --no-pub lib` | 0 error / 0 warning / 166 info（加入液态玻璃后复核，详见 `_work/analyze_glass.txt`；其中新增 1 条为 tooltip 兼容桥的 SDK Material deprecated 提示） |
| 基线测试（干净副本 766 个用例） | 766 passed / 0 failed |
| 迁移后全量测试 | **787 passed / 0 failed**（`All tests passed!`，exit 0，`_work/test_glass_final.txt`）；基线 766 + 17 个设计系统/golden + 4 个液态玻璃用例 |
| 新图标替换后复测 | `app_presentation_test.dart` + `login_layout_test.dart` + `update_ui_test.dart` = **53 passed / 0 failed**（`_work/t_icon.txt`） |
| 液态玻璃专项 | 4 个新增用例 + 受影响套件（阅读器回归 / 导航布局 / gallery golden）合计 **68 passed**；GLSL 经 `flutter build bundle --release` 编译通过并产出 `build/flutter_assets/shaders/miuix_liquid_glass.frag` |
| `pubspec.lock` | 与 `_ref` 逐字节一致（`pubspec.yaml` 仅新增 shader 资源声明） |
| `_ref/` | 无任何修改 |
| 设计系统单测 | `test/miuix_design_system_test.dart` 15 条全过（106 色值、14 文字样式、squircle 数值、folmeSpring、显式阈值、gallery） |
| 陈列页截图 | `test/goldens/miuix_gallery_light.png` / `miuix_gallery_dark.png` |
| APK 产物 | `dist/jm-miuix-glass-release-arm64-signed.apk`（12,025,130 bytes / 11.47 MiB，arm64 release，含液态玻璃 + 新图标；debug keystore 测试签名，SHA-256 `B5DF72B4F55D545C4100D46AD51C7E747304562FD7144301A7E7DD21A65A7A47`）；**8 Gen 2 变体本次不构建（用户取消）**；`dist/` 里旧的 pre-glass debug/release/sd8gen2 文件不再作为本次交付物 |

### 未做 / 未验证 / 需人工确认

- **未在真机/模拟器上做完整人工回归**：登录/浏览/阅读/下载/WebDAV/发电/应用锁/更新/签到/窗口尺寸等全局手工验证清单需要一台 Android 设备与真实账号；本会话只做到编译 APK、静态检查、widget/单元测试与测试断言同步。
- `MiuixTopAppBar` 目前是静态大标题 + 紧凑动作行，未实现随滚动折叠/展开的联动动画（保持原页面结构稳定，但视觉上少了折叠过场）。
- Monet 动态取色仍未实现；液态玻璃（Glass 面板/Dialog/BottomSheet/列表弹层/阅读器 chrome）已实现，见上方“液态玻璃增强”。
- **液态玻璃的 Impeller 真机视觉尚未人工验收**：本会话没有 Android 设备；已做到 shader 编译成功、Skia 回退路径与布局/交互全量测试通过。若真机出现折射方向或高光强弱不合适，可只在 `shaders/miuix_liquid_glass.frag` 调整 `u_refraction`/`u_specular` 或在调用处调整 `MiuixLiquidGlass` 参数，不影响业务层。
- `MiuixCircularProgress` / `MiuixLinearProgress` 为自绘动画（Linear 1.25s / Circular 1s）；在测试中 `pumpAndSettle` 遇到 indeterminate spinner 会等待，因此既有相关测试均用有限帧推进或等价 Miuix finder 断言。
- 部分原 `SelectableText` 文案改为普通 `Text`（`SelectionArea` 属 SDK Material）；文案、复制入口（长按确认复制）保留。

## 6. 授权

- Miuix 部分：改写自 Miuix（compose-miuix-ui/miuix），Copyright 2025/2026, compose-miuix-ui contributors，SPDX-License-Identifier: Apache-2.0。完整声明见 `THIRD_PARTY_NOTICES.md`。
- 液态玻璃：`shaders/miuix_liquid_glass.frag` 与 `MiuixLiquidGlass` 为参考 Miuix 玻璃光学思路后的独立实现，按 Apache-2.0 声明保留在 `THIRD_PARTY_NOTICES.md`。
- JMComic3：MIT，原始 LICENSE 保留未改。
