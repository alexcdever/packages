# CardMind packages

CardMind 的公开分发仓：用本仓 GitHub Releases 托管安装包与更新清单，同时提供 Scoop bucket、
Homebrew tap 和自动更新清单的 bump workflow。应用源码在私有的 CardMind 仓构建，本仓只包含
分发清单、更新工作流与文档。

本仓 release 只附桌面/移动安装包、官方 NSH 更新归档和签名更新清单，**不再附独立 CLI 二进制**；
两种包管理器的清单也都只安装桌面应用。Scoop 的 `cardmind` 命令启动的是桌面应用。

正式版和开发版的包名不同，但都安装同一个 `cardmind.app`（macOS）和同名 `cardmind` 命令/快捷方式
（Windows）。请只选一条轨道安装；切换轨道时优先卸载旧包。

| 轨道 | 包名 | 清单 |
|------|------|------|
| 正式版 stable | `cardmind` | `bucket/cardmind.json`、`Casks/cardmind.rb` |
| 开发版 develop | `cardmind-develop` | `bucket/cardmind-develop.json`、`Casks/cardmind-develop.rb` |

当前发布版本以 [Releases](https://github.com/alexcdever/packages/releases) 与上述清单文件为准。

## 分发结构与 tag 约定

每次发版由 CardMind CI 在本仓创建同名 release，并上传该次构建的资产：

- `CardMind-Windows-x64-<版本>.zip` —— Windows 免安装包，Scoop 使用
- `CardMind-Setup-<版本>.exe` —— Windows 安装器，手动首次安装用，Scoop 不引用
- `CardMind-macOS-arm64-<版本>.dmg` —— macOS（Apple Silicon）桌面应用，Homebrew cask 使用
- `CardMind-Android-<版本>.apk` —— Android 安装包
- `cardmind-<版本>-<os>-<arch>.*` —— 官方 NSH 更新归档（桌面平台各自上传，更新清单只收录实际存在的归档）
- 签名更新清单：stable 为 `latest.json` + `latest.json.sig`；develop 为 `develop.json` + `develop.json.sig`
  与 `develop-package.json` + `develop-package.json.sig` 两对

tag 约定：stable 为 `v<版本>`（如 `v0.1.3`），develop 为 `develop-<版本>`（如 `develop-0.1.3-develop.72`，
版本串 `0.1.3-develop.72`）。
资产名里的 `<版本>` 不带 tag 前缀：`v0.1.3` 对应 `CardMind-Windows-x64-0.1.3.zip`，
`develop-0.1.3-develop.72` 对应 `CardMind-Windows-x64-0.1.3-develop.72.zip`。

stable release 标 `latest` 且不是 prerelease；develop release 标 prerelease 且不标 `latest`。develop
还会把 `develop.json`/`develop.json.sig` 与 `develop-package.json`/`develop-package.json.sig` 两对
覆盖上传到长期指针 release `channel-develop`（prerelease、不标 `latest`）；stable 只上传
`latest.json`/`latest.json.sig`、不创建也不修改 `channel-develop`。

清单里的 `url` 一律指向 `https://github.com/alexcdever/packages/releases/download/<tag>/<资产名>`。

## Scoop（Windows）

```powershell
scoop bucket add alexcdever https://github.com/alexcdever/packages
scoop install cardmind         # 正式版
scoop install cardmind-develop # 开发版
```

- 清单只声明 `64bit` 架构，装的是免安装的 `CardMind-Windows-x64-<版本>.zip`（不是 `CardMind-Setup-*.exe`）。
- zip 解压后是 `cardmind\cardmind.exe`：Scoop 生成的 `cardmind` 命令直接启动桌面应用，
  开始菜单有「CardMind」快捷方式。
- 更新：`scoop update cardmind` / `scoop update cardmind-develop`。清单没有 `checkver`，版本由
  bump workflow 在每次发版后写回。
- Windows 产物未签名，首次运行会弹 SmartScreen 提示，选择「更多信息 → 仍要运行」即可。

## Homebrew（macOS）

```bash
brew tap alexcdever/packages https://github.com/alexcdever/packages
brew trust alexcdever/packages     # Homebrew 7 起，第三方 tap 要先信任才能装
brew install --cask cardmind         # 正式版
brew install --cask cardmind-develop # 开发版
```

- **tap 必须带 URL**：`brew tap alexcdever/packages` 会去找 `alexcdever/homebrew-packages`
  （Homebrew 对 tap 仓名强制 `homebrew-` 前缀），而本仓叫 `packages`，所以要显式给 URL。
  如果把仓库改名为 `homebrew-packages`，就可以直接 `brew tap alexcdever/packages`。
- 目前只提供 Apple Silicon 产物（`CardMind-macOS-arm64-<版本>.dmg`），清单里没有 Intel Mac 下载项。
- DMG 挂载后顶层 app 名是 `cardmind.app`（小写），两份 cask 的 `app` 都是 `cardmind.app`，
  安装到 Homebrew 的应用目录（默认 `/Applications/`）。
- 安装后 `postflight` 用 `xattr -dr` 递归尝试移除 `cardmind.app` 的 `com.apple.quarantine` 隔离属性：
  `-r` 是因为只删 bundle 根时内层文件仍会保留 quarantine；属性不存在时 `xattr` 返回非 0，
  因此设置 `must_succeed: false`，安装成功不代表移除一定成功。
- macOS 产物是 ad hoc 签名、未公证，首次打开可能被 Gatekeeper 拦；按提示在「系统设置 → 隐私与安全性」
  中手动放行。
- 普通卸载用 `brew uninstall --cask cardmind`（开发版换 `cardmind-develop`）。加 `--zap` 时两条轨道都清理
  当前 NSH 应用数据 `~/Library/Application Support/com.cardmind.nsh`；正式版 cask 另清理
  `~/Library/Application Support/com.cardmind`，开发版 cask 另保留旧版 `com.cardmind.go` 的
  Application Support / Caches / Logs 清理项。切换版本时如需保留数据，不要加 `--zap`。

## Android

- Android 提供 `CardMind-Android-<版本>.apk`，没有对应的包管理器清单，从 release 下载安装。

## 核对清单里的校验值

清单中的 `hash`（Scoop）与 `sha256`（Homebrew cask）由 bump workflow 自动回填：优先取 GitHub release
资产的 `digest`（`sha256:` 加 64 位十六进制），缺失或格式不符时下载资产实算 SHA-256。需要人工核对时，
下载对应资产本地计算 SHA-256 与清单对比即可：

| 清单字段 | 对应的下载文件 |
|---|---|
| `bucket/cardmind.json` → `architecture.64bit.hash` | `CardMind-Windows-x64-<版本>.zip` |
| `bucket/cardmind-develop.json` → `architecture.64bit.hash` | `CardMind-Windows-x64-<版本>.zip`（develop） |
| `Casks/cardmind.rb` → `sha256` | `CardMind-macOS-arm64-<版本>.dmg` |
| `Casks/cardmind-develop.rb` → `sha256` | `CardMind-macOS-arm64-<版本>.dmg`（develop） |

## 应用内更新

CardMind 内置 NSH updater，更新源指向本仓：

- stable：`https://github.com/alexcdever/packages/releases/latest/download/latest.json`
- develop：`https://github.com/alexcdever/packages/releases/download/channel-develop/develop.json`（`nsh.json` 的
  `updater.channels.develop`）；热更包清单为
  `https://github.com/alexcdever/packages/releases/download/channel-develop/develop-package.json`
- 应用按自身版本号选择通道：版本串含 `-develop` 走 develop，否则走 stable。
- 更新清单的验签公钥写在 CardMind 仓的 `nsh.json`（`updater.publicKey`）里；签名私钥只存在
  CardMind 仓的 secret 中，由 CardMind CI 生成 `latest.json.sig` / `develop.json.sig` /
  `develop-package.json.sig`，不进入本仓。

## 发版与 bump workflow

发版由 CardMind 仓的 release workflow 自动完成：

1. CardMind CI 构建各平台产物，生成官方更新归档与签名更新清单。
2. 在本仓创建/更新同名 release（tag `v<版本>` 或 `develop-<版本>`）并上传安装包、官方 NSH 更新归档与
   本次清单；develop 另外更新 `channel-develop` 指针 release（含两对清单与签名）。
3. 向本仓发送 `repository_dispatch`（event_type `cardmind-release`，`client_payload` 含
   `channel`/`tag`/`version`，develop 发版带 `channel=develop`），触发本仓 [bump 工作流](.github/workflows/bump.yml)。
4. bump 工作流更新对应轨道在 `bucket/` 与 `Casks/` 下的两份清单并提交推送，CardMind CI 等待该次
   workflow 成功。

bump 工作流还保留 `schedule`（cron `*/30 * * * *`，每 30 分钟）轮询作为兜底：dispatch 丢失或需要补发时
仍能追上最新版本。

### bump 工作流行为

- 查询对象：`UPSTREAM_REPO = alexcdever/packages`（用本仓 `github.token` 读取本仓 release）。
- 触发入口：
  - `repository_dispatch`（类型 `cardmind-release`）：`client_payload.channel` 指定轨道，缺省按 `all`；
    `tag`、`version` 字段读取但未参与处理。
  - `workflow_dispatch`：`inputs.tracks` 可选 `all`（默认）、`develop`、`stable`。
  - `schedule`（cron `*/30 * * * *`）：每 30 分钟轮询全部轨道。
  轨道参数缺失、为空或无效时按 `all` 处理，先 develop 后 stable。
- 挑选版本：排除 draft。stable 只看 `prerelease: false` 且 tag 为 `vX.Y.Z` 的 release；develop 只看
  `prerelease: true` 且 tag 为 `develop-X.Y.Z-<预发布标识>` 的 release。按 semver 从高到低检查，不按发布时间。
- 比较与候选：版本基准只取 Scoop 清单的 `version`（该轨道的 Scoop 清单或 cask 任一缺失就跳过该轨道）。
  基准可解析时只考虑更高版本，因此同版本重发不刷新校验值；不可解析时不做版本比较，取最新合规候选。
  候选 release 必须同时包含对应的 `CardMind-Windows-x64-<版本>.zip` 与
  `CardMind-macOS-arm64-<版本>.dmg`，否则继续检查下一个候选。
- 获取校验值：优先用资产的 `digest`，缺失或格式不符时下载资产实算 SHA-256；不读取额外校验值文件。
- 写回清单：只改对应轨道的 `bucket/cardmind{,-develop}.json` 与 `Casks/cardmind{,-develop}.rb` 两份文件
  （version / url / sha256 或 hash）；cask 的 `version`、`sha256`、`url` 按 `^\s*<key>\s+"..."` 匹配替换
  第一个匹配行，任一项匹配不到时以非零状态终止。
- 提交推送：`permissions: contents: write`，用默认 `github.token`；只有清单有变化才 commit push，
  最多尝试推送 3 次（失败后 rebase 再试）。concurrency group 为 `bump-cardmind-manifests`，不取消进行中的运行。

## 目录结构

```
.
├── .gitignore
├── README.md
├── bucket/
│   ├── cardmind.json         # stable（Scoop）
│   └── cardmind-develop.json # develop（Scoop）
├── Casks/
│   ├── cardmind.rb           # stable（Homebrew cask）
│   └── cardmind-develop.rb   # develop（Homebrew cask）
├── docs/
│   └── spec-lifecycle.md     # 文档结构规范（ADR + 现状）
└── .github/workflows/bump.yml
```
