# solid_dialog 开发指南

本文件是 `packages/solid_dialog` 的包级规范。仓库级规则（workspace、发布、许可证、提交）见 [../../AGENTS.md](../../AGENTS.md)，与之冲突时以仓库级规则为准。

## 项目定位

`solid_dialog` 是发布到 pub.dev 的独立 Flutter 弹窗包，提供实色卡片弹窗外壳、分级操作按钮、主题扩展、确认/说明/文本输入/阻塞加载/进度等通用 helper。

- 仓库：`LumiDesk/lumidesk_flutter_ui`，目录 `packages/solid_dialog`
- 包名：`solid_dialog`
- 许可证：BSD 3-Clause（见包内 `LICENSE`）
- 固定工具链：Flutter 3.47.2 / Dart 3.13.2
- 运行时依赖：仅 Flutter SDK
- 组件来源：从 Veri Fin 的 `VeriDialog` 抽取，公开命名不使用 `Veri` 前缀

这个包必须保持脱离任何具体应用可独立使用。不要在包内引入业务模型、账目/密码管理概念、应用设计令牌文件、应用本地化文案或应用状态管理。默认文案只使用 `MaterialLocalizations` 并允许调用方传入自己的文案。

与维护者沟通时使用中文；代码、API 名称、提交信息和包文档使用英文。

## 当前架构

| 路径 | 职责 |
| --- | --- |
| `lib/solid_dialog.dart` | 稳定的公开 barrel，消费者只需导入这个文件 |
| `lib/src/solid_dialog.dart` | 公开 `SolidDialog`、`SolidDialogAction`、`SolidDialogTone`、`SolidDialogActionKind` 与按钮/操作区布局 |
| `lib/src/solid_dialog_theme.dart` | 公开 `SolidDialogThemeData`（`ThemeExtension`）与内部 `ResolvedSolidDialogTheme` 解析 |
| `lib/src/solid_dialog_route.dart` | 内部 `SolidDialogRoute`（自绘 `PopupRoute`、转场、遮罩、减少动态效果）；不从 barrel 导出 |
| `lib/src/solid_dialog_helpers.dart` | 公开 `showSolidDialog`、确认/说明/文本输入/加载/进度 helper 与 `SolidDialogProgress` |
| `example/` | 可运行的组件陈列室（workspace 成员，依赖写版本约束） |
| `test/` | 交互与主题测试 |

`ResolvedSolidDialogTheme` 和 `SolidDialogRoute` 不是公开 API；如果其他文件需要复用，优先抽到明确的内部模块，不要直接从 barrel 导出实现细节。

## 公开 API 规则

当前公开入口：

- `SolidDialog`
- `SolidDialogAction`、`SolidDialogActionKind`、`SolidDialogTone`
- `SolidDialogThemeData`
- `showSolidDialog<T>`
- `showSolidConfirmDialog`、`showSolidInfoDialog`、`showSolidTextInputDialog`
- `runWithSolidLoadingDialog<T>`、`runWithSolidProgressDialog<T>`、`SolidDialogProgress`

遵守以下规则：

- 使用中性的产品命名，不添加 `Veri` 或任何应用前缀。
- 公开标识符必须有有效的 Dart 文档注释；行为或参数变化同步更新 README 与示例。
- 操作回调继续接收弹窗自己的 `BuildContext`，由调用方 `Navigator.of(context).pop(result)`；不要改为接收页面 context 或引入隐式的全局状态。
- `showSolidDialog` 等新 helper 的 `BuildContext` 参数使用具名 `context:`；默认按钮文案取 `MaterialLocalizations`，允许调用方覆盖。
- `SolidDialogThemeData` 的每个字段必须可选，未指定时从外围 Material 主题解析；不要在包内直接引用某个应用的令牌色或主题文件。
- 1.0 之前可以随 minor 版本发布破坏性 API 调整，但必须在 `CHANGELOG.md` 中明确说明。

## 行为不变量

除非需求明确要求修改，否则必须保留以下行为并有测试覆盖：

- 卡片表面不透明（不透明实色 + 细描边 + 圆角）；禁止模糊、折射、着色器滤镜或整屏渐变。
- 状态图标四种 tone：`neutral` 与 `info` 用 `infoColor`，`warning` 用 `warningColor`，`danger` 用 `dangerColor`；图标圆底在亮色为 10%、暗色为 20% 透明度。
- 操作按钮：1 个通栏；普通字号下 2 个等宽并排（LTR 下第一个在左；RTL 镜像）；3 个及以上竖排；标签字号放大到超过 20sp（默认 15sp）时 2 个也改为竖排。`secondary`/`destructiveText` 是浅底 `TextButton`，`primary`/`destructive` 是 `FilledButton`；`onPressed: null` 禁用。
- 标题、正文与自定义内容共用一个滚动区，超出可用高度时可滚动；操作区固定在底部。卡片最大宽度默认 360dp、最大高度为屏幕高度的 82%（均可通过主题覆盖）。
- 键盘弹出（`viewInsets.bottom` 增大）时卡片上移；`MediaQuery.disableAnimations` 为真时 `AnimatedPadding` 和路由转场时长均为 0，转场直接返回子节点。
- 默认路由转场：160ms 键盘 padding 动画；进入 170ms、退出 140ms，淡入 + 0.96→1 缩放；遮罩默认黑色 46%，可由主题覆盖。`barrierDismissible` / `PopScope.canPop` 行为保持：不可关闭的弹窗只能通过代码按路由身份移除。
- 弹窗内 `InputDecorationTheme` 必须 `filled: true`，填充色与卡片表面不同，启用态有可见描边；聚焦/错误态使用包解析的 info/danger 颜色与一致圆角。不要依赖宿主碰巧让输入框可见。
- `showSolidDialog` 默认根导航；返回 `Future<T?>`，遮罩/返回/取消得到 `null`。`showSolidConfirmDialog` 仅在确认操作时返回 `true`，否则 `false`。
- `showSolidInfoDialog` 为单个 `primary` 操作 + `info_outline_rounded` 图标。`showSolidTextInputDialog` 返回 trim 后文本；取消、或 `allowEmpty: false` 时的空文本返回 `null`；`initialValue` 不 trim；`maxLength` 限制输入长度。
- `runWithSolidLoadingDialog` / `runWithSolidProgressDialog` 是不可通过遮罩或系统返回关闭的阻塞弹窗；任务结束（成功或抛错）必须按**本次路由身份**关闭并返回任务结果/抛出原错误。即使期间上层推入了其它页面，也不能误关那些页面。取消按钮只调用 `onCancel`，弹窗保留到任务结束。
- 进度弹窗显示阶段文案与进度条；`fraction != null` 时显示四舍五入百分比；`onCancel == null` 不显示取消按钮。加载 helper 在未传文案与 `progressMessage` 时只显示转圈，不硬编码本地化文字。
- 主题 `lerp`/`copyWith` 保持可用；不因为切换主题或动画丢失未指定值的回退。

## 测试与质量

每项行为变化都必须有针对性 Widget 或单元测试。在仓库根目录执行：

```powershell
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
```

然后分别在本包目录与 `example/` 目录执行 `flutter test`，并在仓库根执行 `dart pub -C packages/solid_dialog publish --dry-run`（必须 0 warnings）。

测试必须覆盖：确认框的三种取消路径（按钮/遮罩/系统返回）、按钮布局（1/2/3+ 与放大字体竖排）、操作语义与禁用、四种 tone 的亮暗颜色、主题覆盖与 Material 回退、长内容滚动、键盘上移、减少动态效果、RTL、窄屏大字号不溢出、输入框可见性、文本输入 trim/allowEmpty/maxLength/取消、加载弹窗阻止关闭与路由身份安全、任务抛错、进度百分比/取消/不确定态、主题 `copyWith`/`lerp`、example 集成。

不要用 golden 测试替代交互测试。测试里出现无限循环动画（`CircularProgressIndicator` 等）时不要使用 `pumpAndSettle` 等待弹窗出现；用定长的 `pump` 推进，任务结束后再 settle。

## 文档与完成标准

- `README.md` 是公开包页面，必须准确覆盖安装、用法、主题默认值、无障碍与动效行为、许可证。
- `CHANGELOG.md` 顶部保留 `## [Unreleased]`，用户可见变化写面向用户的措辞。
- 不在仓库中添加计划、过程记录或评审 transcript；文档只陈述当前事实。
- 汇报时列出已执行命令与结果、创建/更新的提交，以及明确未执行的验证（例如真机验收或发布）。
