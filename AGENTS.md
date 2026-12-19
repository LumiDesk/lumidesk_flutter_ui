# LumiDesk UI Agent 开发指南

本文件是整个 monorepo 的执行规范。各包可以在自己的 `AGENTS.md` 中记录包级规则（例如 `packages/anchored_menu/AGENTS.md`），与根规则冲突时以根规则为准。与维护者沟通用中文；代码、API 名称、提交信息和面向 pub.dev 的包文档用英文。

## 项目定位

LumiDesk UI 是 LumiDesk 组织的 Flutter UI 组件 monorepo。它独立于 Veri Fin 等具体应用；应用只是这些包的消费者。组件的首要复用场景是组织内多个 Flutter 应用共享同一套交互与视觉风格，其次才是公开发布给其他开发者使用。

- 仓库：`LumiDesk/lumidesk_flutter_ui`
- 组织方式：Dart pub workspace（Dart 3.6+ 的官方 monorepo 支持）
- 固定工具链：Flutter 3.47.2 / Dart 3.13.2
- 发布：`packages/<name>` 各自独立发布到 pub.dev
- 许可证：新增包使用 MIT；历史包 `anchored_menu` 保持 BSD-3-Clause，除非维护者明确决定变更

## 目录结构

| 路径 | 职责 |
| --- | --- |
| `pubspec.yaml`（根） | workspace 根，不发布；用 `packages/*` 与 `packages/*/example` 通配所有成员 |
| `packages/<name>/` | 一个可独立发布的 Flutter/Dart 包；源码、测试、README、CHANGELOG、LICENSE、example 都在包目录内 |
| `packages/<name>/example/` | 该包的可运行示例，同时也是 workspace 成员 |
| `.github/workflows/ci.yml` | main / PR 的格式、分析、测试与发布 dry-run 门禁 |
| `.github/workflows/publish-<name>.yml` | 每个包独立的标签触发发布 workflow |
| `AGENTS.md` | 本文件，仓库级规范 |

## Workspace 规则

- 每个成员（包括 example）的 `pubspec.yaml` 必须有 `resolution: workspace`，SDK 约束统一为 `^3.13.2`（Flutter 约束按包需要声明）。
- 成员之间互相依赖照常写 hosted 版本约束，例如 `anchored_menu: ^0.1.4`，不要写 `path:`。workspace 内 pub 会自动解析到本地包（版本约束仍须满足），发布后消费者则拿到 pub.dev 上的版本。这也是允许不同组件互相引用的机制。
- 整个 workspace 只有根目录的 `pubspec.lock` 和 `.dart_tool/package_config.json`。根 `pubspec.lock` 纳入版本管理以保证 CI 可复现；成员目录内不要保留自己的 lockfile 或 `.dart_tool`。
- 在根目录执行一次 `flutter pub get` 即可解析全部成员，包括 example。新增包不需要修改根 pubspec 的成员列表，用 `dart pub workspace list` 确认已被纳入。不要跨包 `cd` 后单独 `pub get` 造成第二份解析。
- 每个可发布包必须自包含：只有包目录下的文件会进入发布归档，包内的 pubspec、analysis_options、README、LICENSE、CHANGELOG 不得引用包目录之外的文件。多个包需要的共享代码应抽成 `packages/` 下的独立包并作为依赖引用，不复制实现。
- 包不得依赖任何具体应用的代码、设计令牌文件、本地化文案、状态管理或业务模型。包对外保持中性命名，不加 `veri` 或某个应用的前缀；组件主题必须可由宿主通过参数或 `ThemeExtension` 覆盖，未指定时回退到外围 Material 主题。
- 不使用 `melos` 等额外工具链；需要批量脚本时用 Dart 编写并放在仓库根的工具目录，脚本不得成为包的运行时依赖。

## 开发与质量门禁

在仓库根目录执行：

```powershell
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
```

然后对每个改动涉及的包及其 `example/` 目录执行 `flutter test`（例如 `cd packages/anchored_menu; flutter test`）。同样在 example 目录执行 `flutter test` 与 `flutter analyze`。如果根 `flutter analyze` 未覆盖某个成员，应显式逐包分析，并在汇报中说明实际执行了哪些命令。

提交前对每个内容或元数据有变化、可能发布的包执行发布校验，必须为 0 warnings，并核对归档文件列表中没有生成物、临时文件或本机信息：

```powershell
dart pub -C packages/<name> publish --dry-run
```

行为变化必须有针对性测试；修 bug 先补能在修复前失败的回归测试。不要用 golden 测试替代交互测试。发布包的规则沿用各包 AGENTS 中的测试覆盖要求。

## 发布规则

- 各包版本互相独立，各自在 `CHANGELOG.md` 顶部维护 `## [Unreleased]` 段落；用户可见变化才写 CHANGELOG，纯内部改动不写。
- 发布时更新该包的 `pubspec.yaml` 版本和 `CHANGELOG.md`，创建 annotated tag `<package>-vX.Y.Z`（例如 `anchored_menu-v0.1.4`）并推送。每个包在 `.github/workflows/publish-<package>.yml` 有独立 workflow，只在匹配 `on.push.tags` 的标签推送时运行，通过官方 `dart-lang/setup-dart/.github/workflows/publish.yml@v1` reusable workflow 与 GitHub OIDC 发布，`working-directory` 指向 `packages/<package>`。
- pub.dev 上每个包的 Automated publishing 已配置为仓库 `LumiDesk/lumidesk_flutter_ui`、tag pattern `<package>-v{{version}}`：`anchored_menu` 使用 `anchored_menu-v{{version}}`，`solid_dialog` 使用 `solid_dialog-v{{version}}`。每个包在 `.github/workflows/publish-<package>.yml` 有对应的标签触发 workflow，并使用 GitHub OIDC 发布。
- 全新包第一次发布只能由维护者在本地执行 `dart pub publish` 创建；包在 pub.dev 上存在之后才能开启自动化发布。
- 不要把长期有效的 pub.dev token 放入 GitHub Secrets；不要使用 `--skip-validation`。
- 已发布版本不可覆盖；发布标签不得复用、移动或删除。未经维护者明确授权，不要 push、打发布标签、运行发布脚本或执行 `dart pub publish`。
- `anchored_menu` 0.1.4 及以后与 `solid_dialog` 0.1.0 的 pub.dev 元数据指向本仓库；旧仓库 `LumiDesk/anchored_menu` 中 0.1.3 及以前版本的历史页面仍指向旧仓库链接。

## 文档与提交

- 包目录里的 `README.md` 是公开包页面，必须准确覆盖安装、最小用法、主题、行为、截图与许可证；公开标识符要有有效的 Dart 文档注释。
- 新包或行为变化需同步各包 README、CHANGELOG、pubspec 元数据（topics、screenshots 等）与 example。
- 不在仓库内保留计划、过程记录、评审 transcript 或迁移中间态；文档只写当前事实，实现与文档冲突时以源码、测试、workflow 和脚本为准再修正文档。
- 提交信息使用 `type: summary`（`feat` / `fix` / `docs` / `style` / `refactor` / `test` / `chore`），不写 AI 或 Codex 署名。完成相对独立的改动并验证后及时提交；未经要求不要推送。
- 外部 PR 创建保持关闭（collaborators only），Issue 开放接收反馈；除非维护者明确决定，不重新开放外部 PR。
- 可能时由维护者设置 main 分支保护与 `*-v*` 发布标签保护；发布标签只允许维护者创建。

## 许可证

- 根目录 `LICENSE` 为 MIT，新包默认在包目录放 MIT 的 `LICENSE`。
- `packages/anchored_menu/LICENSE` 是 BSD-3-Clause，迁移时保持不变。变更已发布包的许可证必须由维护者明确决定，并在该包 CHANGELOG 中说明；已发布版本的许可证不可追溯更改。
