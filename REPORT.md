# JMComic3 × Miuix 实施报告（Phase 0–5）

> 工作目录：`E:\Documents\deepseek-harness\default-workspace\jm-miuix`
> 参考目录 `_ref\` 只读；`pubspec.lock` 与 `_ref` 逐字节一致；`pubspec.yaml` 仅新增 `flutter.shaders` 资源声明（液态玻璃）。

## 汇总数字

| 项 | 基线（Phase 0，干净副本） | 完成态 |
| --- | --- | --- |
| `flutter analyze` | 0 error / 0 warning / 184 info | `lib`：**0 error / 0 warning / 166 info**（新增 1 条 info：工具桥 import SDK Tooltip 的 deprecated 提示；总数仍低于基线） |
| `flutter test` | 766 passed / 0 failed | **787 passed / 0 failed**（`All tests passed!`，exit 0；`_work/test_glass_final.txt`）。基线 766 + 17 个设计系统/golden + 4 个液态玻璃用例 |
| `lib/` 中 `material_ui` import 文件数 | 118 | 6（全部为框架胶水：root shell / theme / route / tooltip / colors / legacy boundary；业务 screens、components、reader、configs（除 theme.dart）、basic 为 **0**） |
| `package:flutter/material.dart` import | 1（legacy boundary） | 2（legacy boundary + `lib/miuix/widgets/miuix_tooltip.dart` 兼容桥） |
| 页面 / 共享组件 / 阅读器文件 | — | 29 个 `*_screen.dart` 文件（28 页 + alias/主壳）、40 个共享组件、6 个阅读器文件全部处理 |
| 设计系统新文件 | — | `lib/miuix/` 27 个 Dart 文件（约 6.8k 行）+ `shaders/miuix_liquid_glass.frag` |
| 总改动 | — | 152 个已跟踪文件（+5588 / -4795 行）+ 新增 `lib/miuix/`、文档、测试、golden |
| APK | — | 本次交付：`jm-miuix-glass-release-arm64-signed.apk` 12,025,130 bytes（11.47 MiB，arm64-v8a，含液态玻璃 + 新图标）；8 Gen 2 变体按用户要求取消构建 |

## Phase 0 · 建工地与基线

- 复制 `_ref\JMcomic3-flutter` → `jm-miuix`；`_ref` 未修改（`git status` 为空）。
- Flutter **3.50.1** / Dart **3.14.0**（官方 3.50.1 SDK，sha256 `33c1e3d4…` 校验通过）安装在 `_flutter\flutter`。
- `flutter pub get` 后 `pubspec.lock` 未改变。
- 基线 analyze 0/0/184；基线测试在干净副本 `jm-baseline` 跑出 **766 passed / 0 failed**（`jm-baseline/baseline_test.txt`）。
- 备份点：`jm-miuix/_backups/jm-miuix-20270101-130304/`；每 Phase 的差异保留在 git 工作区 diff 中。
- 环境备注：非提权会话无法创建插件 symlink，已 `flutter config --no-enable-windows-desktop`；初版交付目标为 Android（用户指定）与骁龙 8 Gen 2 变体；2027-01-01 追加液态玻璃版时用户取消 8 Gen 2 变体。
- Android 工具链补齐：platforms android-35/36/37.0、build-tools 34/35/36/37、NDK 25.2.9519653 与 28.2.13676358、CMake 3.22.1、JDK 21；Gradle 9.5.0 从腾讯镜像预置到 `_flutter\gradle`。

## Phase 1 · 设计系统地基

交付文件（`lib/miuix/`）：

- `theme/miuix_colors.dart`：53 角色 × 2 套 = **106 个 ARGB**，深色 `onError` 按源码取 `#FFFFFFFF`。
- `theme/miuix_text_styles.dart`：14 个文字样式；只有 `subtitle` 加粗；只有 `paragraph` 带 `height:1.2`。
- `theme/miuix_theme.dart`：`MiuixTheme` / `MiuixThemeScope`；`MiuixColorScheme` 兼容 facade。
- `theme/miuix_motion.dart`：`folmeSpring(damping,response)`、命名弹簧表、显式 settle 阈值（0.001 / 0.00005 / 0.0015）、3 个缓动。
- `shape/squircle_path.dart` 与 `squircle_border.dart`：完整移植 Miuix `SquircleGeometry`（19 点/6 段贝塞尔、跨度夹住重解 smoothing、凸性修正、Path 缓存）。
- `feedback/miuix_indication.dart`、`miuix_overscroll.dart`：矩形按压反馈、0.94 Sink、8° Tilt、200ms hold、Miuix 回弹物理量。
- `dev/miuix_gallery.dart`：Debug 组件陈列页（53 色块 / 14 文字样式 / squircle 半径 / 按压反馈）；`test/goldens/miuix_gallery_light.png`、`miuix_gallery_dark.png`。

验证：`test/miuix_design_system_test.dart` **15 passed**；`test/miuix_gallery_golden_test.dart` **2 passed**。此 Phase 未改业务页面。

## Phase 2 · 基础组件 + 导航骨架

- 实现并导出 25+ 基础/导航/Preference 组件（`lib/miuix/widgets/`）：Text/Icon、Surface/Card/BasicComponent/SmallTitle/Divider/Badge、Button/TextButton/IconButton/Fab/FloatingToolbar/Chip、TextField/SearchBar、Switch/Checkbox/Radio/Slider、Linear/Circular/Infinite Progress、Snackbar、Scaffold/TopAppBar/SmallTopAppBar/NavigationBar/FloatingNavigationBar/NavigationRail/TabRow、Arrow/Switch/Checkbox/Radio/Slider/TextField/Dropdown Preference、Dialog/BottomSheet/ListPopup、Tooltip 桥、150 项图标常量桥。
- `main.dart` 挂 `MiuixThemeScope` 并应用性能 profile；`app_screen.dart` 换 `MiuixScaffold` + 宽屏 `MiuixNavigationRail` / 窄屏 `MiuixFloatingNavigationBar`；保留 PageView、jumpToPage、签到/版本/后台更新逻辑。
- 保留 `legacyMaterialBoundary` 并在其中扩展 Miuix token 样式映射（AppBar 10 字段、dialog/bottomSheet/chip、ripple 颜色、button/textStyle/card 形状）。
- 修复的真实 UI 缺陷：`MiuixButton` 在受限宽度下内容溢出（LayoutBuilder + Flexible，不破坏未受限布局）；`MiuixScaffold` 增加 Miuix `DefaultTextStyle`/`IconTheme`，避免无 Material 祖先时回退到测试 fallback 样式造成超大字号与溢出。

## Phase 3 · 浮层 + 反馈

- `dialogs.dart` 四个封装（`displayTextInputDialog`/`chooseListDialog`/`chooseMapDialog`/`confirmDialog`）全部走 `showMiuixDialog`/`showMiuixBottomSheet`；输入框 controller 按 route 持有并在 dispose 释放，不跨对话框共享。
- `feedback.dart` toast 仍在 **root navigator overlay**，2 秒过期、替换旧 toast；气泡改为 `MiuixSnackbar`，`Semantics(container, liveRegion)` 保留。
- `browser_bottom_sheet.dart` 换 `MiuixBottomSheet`（28dp 圆角，最大宽 560，wrap 网格保持 2/4 列与 8 个入口）。
- `showMiuixDialog` 增加 viewInsets 底部留白 + 可滚动内容，修复登录对话框在键盘弹出时按钮落到屏幕外的问题。
- `showMiuixBottomSheet` 支持背景色/maxHeightFactor/showHandle 覆盖，阅读器章节/设置面板复用。
- 修复 `_MiuixRefreshView` 滚动通知中同步 setState 导致的 “Build scheduled during frame”，改为合并的 post-frame 更新。

## Phase 4 · 页面逐页重做

所有 28 页 + 共享 40 组件 + 阅读器 6 文件迁移完成；关键保留项：

- **设置页**：`ExpansionTile` → 平铺 `MiuixSmallTitle` + `MiuixCard`；**42 个设置项**全部保留；条件项（Android 刷新率、屏幕方向、音量键、右键返回、应用锁、`hasProAccess` 两项）逻辑未动；对齐修复：图标/设置项标题对齐、卡片扁平后测试初始化全部 config。
- **用户页**：账号卡、资料库卡、7 个 `Navigator.push` 入口、`loginDialog`、登录失败详情、每日签到、推荐链接全部保留；顶部 3 个工具（签到/设置/关于）宽度 48。
- **浏览/搜索/详情**：分类栏（窄屏 `MiuixTabRow` / 宽屏 `MiuixChip`）、排序入口、分页/去重计数语义保留；详情大标题 + `MiuixFloatingToolbar` 底部操作条 + 三面板；下拉刷新自写 `_MiuixRefreshView`（非 Material RefreshIndicator）。
- **下载/导出**：下载轮询逻辑未动；6 种已完成导出 + 3 种含未完成导出按钮数量不变；并发数入口保留；下载章节选择保留 `MiuixCheckbox`（非 checkbox 语义）与自定义 sliver `ChapterFlow` 布局算法。
- **登录/初启**：登录/游客/连接设置三入口、appIcon 72×72、版本号 7 连点、连接设置由折叠改平铺、`maxWidth>=600` 判据保留；登录表单键盘弹出可滚动、按钮高度 48、按钮文本换行不溢出。
- **阅读器**：`_buildViewer()` 零改动；连续/可缩放连续（vendored zoomable_positioned_list）与单页/双页（photo_view）两路不动；`ReaderPosition` 三态、串行进度写入、预加载、手势语义、缓存四层、`@visibleForTesting` 钩子、3 条本地补丁全部保留；只换 chrome 与章节/设置浮层、滑块/顶底栏/信息栏。`ReaderSettingTile` 保留 Semantics 并补上 onTap action。
- **弹窗/反馈**：`update_dialog` 去 Material 后修复多按钮 Row 溢出；`NetworkHostDialog`/手动输入用 Miuix 面板与文本输入框，保留探测状态/重试/tooltip 文案；`login_agreement` 保留只读正文与关闭按钮。
- **测试断言同步**：不删除任何测试；修改/新增测试文件 30+ 个，覆盖 finder 映射、Semantics 断言、Miuix 组件属性、平铺设置页初始化、对话框动画等待与 reader 章节/设置面板。新增 `test/support_settings_init.dart` 用于平铺设置页的全量配置初始化（旧折叠分组不构建被折叠子项，测试无需初始化；这是测试支持，不改运行时代码）。

### 已知视觉/实现取舍（非业务改动）

- `MiuixTopAppBar` 目前是静态大标题 + 紧凑动作行，未做随滚动折叠联动动画（保持布局稳定与测试可预期）。
- 已实现液态玻璃（见下节）：`BackdropFilter` 只用于 chrome/浮层（阅读器顶底栏、信息栏、页码预览、Dialog/BottomSheet/ListPopup、Snackbar、底部胶囊导航）；列表项、普通卡片和阅读器画布仍无离屏模糊。
- `SelectableText`（material）在 3 处改为普通 `Text`（文案与复制入口保留）；`SelectionArea` 属 SDK Material。
- `MiuixTooltip` 使用 SDK `Tooltip`（单个兼容桥文件）以保证 `find.byTooltip` 兼容；`MiuixIconButton` 同时把 tooltip 映射到 Semantics(label/tooltip)。
- 进度指示器为自绘（Linear 1.25s / Circular 1s）；indeterminate spinner 在 widget test 里会阻止 `pumpAndSettle`，相关测试使用有限帧/`_pumpUntil`。
- 文本主题沿用 Miuix token 作为新组件默认；`legacyMaterialBoundary` 的第三方 Material 控件使用更新后的 shapes/colors 但与 Miuix token 对齐，未逐项重写第三方内部组件。

## Phase 5 · 清理与收口

- 业务代码中 `material_ui` 与 SDK `material` import 已清零（仅保留上述框架胶水 + 兼容桥）。`lib/miuix/navigation.dart` 继承 `MaterialPageRoute` 以保持 `routeObserver`/返回语义，业务页面仅用 `MiuixPageRoute`。
- 依赖版本与 `pubspec.lock` 未改；`pubspec.yaml` 仅新增 `flutter.shaders` 资源声明；未新增 `build_runner` / freezed / json_serializable / flutter_miuix；未引入 MiSans 字体、Unsplash 图片、miuix-motion 截图。
- 品牌自检：`lib/` 中无 `Xiaomi` / `MIUI` / `HyperOS` / `MiSans`（大小写敏感检查为空）。
- 文档与授权：`README-MIUIX.md`、`THIRD_PARTY_NOTICES.md`、`BASELINE.md`、`REPORT.md`；Miuix 版权/SPDX 已在派生源文件头保留；JMComic3 MIT LICENSE 原样保留。

## 液态玻璃增强（2027-01-01 追加）

- **新文件**：`lib/miuix/widgets/miuix_liquid_glass.dart`（`MiuixLiquidGlass`、`MiuixGlassCard`、色调/描边/投影）与 `shaders/miuix_liquid_glass.frag`。
- **实现**：squircle 轮廓用 `ClipPath` 精确裁剪；`BackdropFilter` 内先做高斯模糊与饱和度提升；Impeller 环境用 `ImageFilter.shader` 对背景做边缘法线采样，内部光平、边缘折射带 + RGB 色散 + 冷白高光；Skia/测试环境自动退回模糊+色调+描边。色调层使用奶白/烟熏渐变与径向柔光，不直接把系统色块盖死。
- **接入位置**：阅读器顶栏、阅读器底栏、全屏状态信息栏、阅读器页码预览、`showMiuixDialog`、`showMiuixBottomSheet`、`showMiuixListPopup`、`MiuixSnackbar`、`MiuixFloatingNavigationBar`。阅读器顶/底栏保留原尺寸与交互区域，测试断言的 rect 与可点击性均不变。
- **性能约束**：不挂在 `ListView` item / `MiuixCard` / 阅读器画布；组件以 `RepaintBoundary` 隔离，`enabled: false` 可跳过离屏，`refraction: 0` 只保留模糊四件套。
- **验证**：`flutter analyze --no-pub lib` = 0 error / 0 warning / 166 info（`_work/analyze_glass.txt`）；`flutter build bundle --release --target-platform android-arm64` 编译通过并产出 `build/flutter_assets/shaders/miuix_liquid_glass.frag`（13,008 bytes）；专项 + 受影响套件 68 passed；全量见 `_work/test_glass_final.txt`（787 passed / 0 failed）。Impeller 真机折射视觉未人工验收（本机无 Android 设备）。
- **新图标（同类追加）**：`docs/miuix-glass-icon.png` 是 512px 预览；adaptive foreground/background、legacy 与 round 共 20 个 PNG 已替换（legacy 标准尺寸 48/72/96/144/192）；Manifest 增加 `android:roundIcon`；旧图标备份 `_backups/icon-before-glass-20270101/`。图标替换后 `app_presentation_test` + `login_layout_test` + `update_ui_test` 共 53 passed（`_work/t_icon.txt`）。

## Android 构建与产物

- `android/app/build.gradle` `ndkVersion` 由 `25.2.9519653` 调整为 `28.2.13676358`：Flutter 3.50.1 的 4 个插件声明需要 NDK 28.2；Rust 库为预编译 `librust.so`，未重编 Rust。
- 为让 release Java 编译通过，移除了 Flutter 生成的 `GeneratedPluginRegistrant.java` 中 dev-only `integration_test` 插件注册条目（该文件是构建生成物，不是业务源码；测试入口不受影响）。
- 生成物（`jm-miuix/dist/`，本次交付）：
  - `jm-miuix-glass-release-arm64-signed.apk` — **12,025,130 bytes（11.47 MiB）**，arm64 release，通用版，含 Miuix + 液态玻璃 + 新图标；使用本机 Android debug keystore 测试签名；SHA-256 `B5DF72B4F55D545C4100D46AD51C7E747304562FD7144301A7E7DD21A65A7A47`。`apksigner verify` 通过，APK 内含 `assets/flutter_assets/shaders/miuix_liquid_glass.frag` 与 `assets/.../ic_launcher.png`。
  - **8 Gen 2 变体本次不构建**：用户 2027-01-01 表示「另外那个 8 gen 2 的版本不用做了」；`dist/` 中旧的 `jm-miuix-release-sd8gen2-arm64-signed.apk`、`jm-miuix-release-arm64-signed.apk`、`jm-miuix-debug-arm64.apk` 均为玻璃/新图标之前的初版文件，不随本次交付，也不再更新。
- 初版构建（供追溯）：三份 APK 的 `lib/` 只有 `arm64-v8a`；初版通用 release 与 SD8Gen2 的 `libapp.so` SHA-256 不同（`DEF9A72F…` vs `A2BC34E2…`），曾验证性能开关进入产物；本次未重建 SD 版本。

### 骁龙 8 Gen 2 变体做了什么 / 没做什么

- 做：只打包 arm64-v8a；编译期常量 `SD8GEN2_PROFILE=true` 使 `MiuixPerfProfile.apply()` 将 Flutter `imageCache` 设为 800 项 / 192 MiB（默认 1000 项 / 100 MiB）；Flutter 3.50.1 在 Android API 29+ 默认走 Impeller/Vulkan 渲染路径；其余业务/持久化/解码档位/四层缓存契约完全不变。
- 没做：没有硬件绑定、超频、内核调度器/厂商私有 API 改动、没有引入新的第三方性能库或改 README 承诺的通用构建。它面向 8 Gen 2 的 12GB 级设备调优，但同样可在其他 arm64 设备安装（只是内存缓存预算更高）。

## 仍需人工完成 / 我无法在本会话确认的项

1. **真机/模拟器完整手工回归**：登录/游客、浏览、搜索、详情、四种阅读模式 × 三方向、收藏/历史、下载/导入/导出、WebDAV、60+ 设置项（含 20+ 隐藏入口）、主题/语言/字号、缓存清理/标签屏蔽/发电/应用锁/更新/签到、Windows 窗口尺寸持久化。本会话没有连接 Android 设备或真实账号，**未执行**；只执行了编译、analyze、全量 widget/单元测试与测试断言同步。
2. **正式发布签名**：本次通用 glass release APK 使用 Android debug keystore 签名，仅用于测试安装；商店/分发请提供你自己的 `key.properties` 后重跑 release 构建。
3. 截图为测试层 golden（`test/goldens/miuix_gallery_light.png` / `miuix_gallery_dark.png`）与各布局测试的 checkpoint；未在真机逐页截取 28 页浅/深色实机截图。
4. 主文档中的可选增强里，Monet 动态取色与静态大标题折叠动画未做；液态玻璃已实现，但 Impeller 真机上的折射/高光强弱尚未人工验收（见“液态玻璃增强”）。
