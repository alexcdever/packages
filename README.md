# CardMind packages

CardMind 的 Scoop bucket 与 Homebrew tap。**应用二进制由本仓 release 托管，stable release 另附 CLI
二进制**（原 alexcdever/CardMind 仓已私有化，不再承担分发）。本仓只有分发清单、更新工作流和文档，
没有应用源码或构建脚本；二进制在别处构建后手动上传到本仓 release。

两种包管理器的清单都只安装桌面应用，不安装独立的 `cardmind-cli`。Scoop 的 `cardmind` 命令启动的是桌面应用。

正式版和测试版的包名不同，但在默认大小写不敏感的 APFS 上会占用同一个 `cardmind.app` 位置，
在 Scoop 下会使用相同的命令名 `cardmind` 和快捷方式名「CardMind」。请只选一条轨道安装。

| 轨道 | 包名 | 清单 | 状态 |
|------|------|------|------|
| 正式版 stable | `cardmind` | `bucket/cardmind.json`、`Casks/cardmind.rb` | **v0.1.2 已发布** |
| 测试版 beta | `cardmind-beta` | `bucket/cardmind-beta.json`、`Casks/cardmind-beta.rb` | **0.1.0-beta.2 已发布（多设备 E2EE + 附件分享）** |

当前正式版：**v0.1.2**（tag `v0.1.2`，[release 页面](https://github.com/alexcdever/packages/releases/tag/v0.1.2)）。

当前测试版：**0.1.0-beta.2**（tag `beta-0.1.0-beta.2`，[release 页面](https://github.com/alexcdever/packages/releases/tag/beta-0.1.0-beta.2)）。
这是 Go 重写后的第二个 beta，包含多设备端到端加密（E2EE）、跨助记词附件共享、设置跨设备传播、
新 CLI 命令、附件 UI、Onboarding 抽词验证与 emoji 搜索。macOS 产物是 ad hoc 签名、未公证，Windows 产物未签名；
macOS 首次打开可能需在「系统设置 → 隐私与安全性」手动放行 Gatekeeper，Windows 运行时会弹 SmartScreen 提示。

## 分发结构

每次发版在**本仓**创建一个 GitHub release，按轨道使用其中的资产：

- `CardMind-macOS-arm64-<版本>.dmg` —— macOS（Apple Silicon）桌面应用，Homebrew cask 用它
- `CardMind-Windows-x64-<版本>.zip` —— Windows 免安装包，Scoop 用它
- `CardMind-Setup-<版本>.exe` —— Windows 安装器，手动下载用，Scoop 清单不引用
- `CardMind-Linux-x64-<版本>.AppImage` —— Linux x86_64 免安装包，手动下载用
- `cardmind-cli-macos-arm64` / `cardmind-cli-windows-x64.exe` —— 命令行工具
- `SHA256SUMS.txt` —— 全部资产的 SHA-256 校验值

两条轨道的资产范围不同：stable 的 release 附上表中的全部产物（包括两个 CLI 二进制）；
beta 轨道 `0.1.0-beta.1` 起只发 DMG、ZIP、Setup 与校验值，`0.1.0-beta.2` 增加 Linux AppImage，
仍不附独立 CLI 二进制。需要 CLI 时可从 stable release 下载，或从源码构建：beta 的 CLI 是单独的
`go/cmd/cardmind-cli` 构建目标。

清单里的 `url` 一律指向 `https://github.com/alexcdever/packages/releases/download/<tag>/<资产名>`。

两条轨道的构建代际不同：stable 是 NSH 前端 + Rust 内核（iroh 直连 + Loro CRDT），
beta 是 Go + NSGo（SQLCipher 加密，libp2p 同步）。macOS 上两者的应用 id 也不同，
`--zap` 清理的数据目录因此不互通（见下文 Homebrew 一节）。

tag 与资产名的对应关系（以现有清单为准）：stable 的 tag 是 `v<版本>`，beta 的 tag 是 `beta-<版本>`，
而资产名里的 `<版本>` 不带 tag 前缀——`v0.1.2` 配 `CardMind-Windows-x64-0.1.2.zip`，
`beta-0.1.0-beta.2` 配 `CardMind-Windows-x64-0.1.0-beta.2.zip`。

## Scoop（Windows）

```powershell
scoop bucket add alexcdever https://github.com/alexcdever/packages
scoop install cardmind        # 正式版 v0.1.2
scoop install cardmind-beta   # 测试版 0.1.0-beta.2
```

- 清单只声明 `64bit` 架构，装的是免安装的 `CardMind-Windows-x64-<版本>.zip`（不是 `CardMind-Setup-*.exe`）。
- zip 解压后是 `cardmind\cardmind.exe`：Scoop 生成的 `cardmind` shim 直接启动桌面应用，
  开始菜单有「CardMind」快捷方式。
- 更新：`scoop update cardmind` / `scoop update cardmind-beta`（清单里没写 `checkver`，版本由发版时手动写入本仓）。
- 测试版 Windows 产物未签名，首次运行会有 SmartScreen 提示。

## Homebrew（macOS）

```bash
brew tap alexcdever/packages https://github.com/alexcdever/packages
brew trust alexcdever/packages     # Homebrew 7 起，第三方 tap 要先信任才能装
brew install --cask cardmind        # 正式版 v0.1.2
brew install --cask cardmind-beta   # 测试版 0.1.0-beta.2
```

- **tap 必须带 URL**：`brew tap alexcdever/packages` 会去找 `alexcdever/homebrew-packages`
  （Homebrew 对 tap 仓名强制 `homebrew-` 前缀），而本仓叫 `packages`，所以要显式给 URL。
  如果把仓库改名为 `homebrew-packages`，就可以直接 `brew tap alexcdever/packages`。
- 目前只有 Apple Silicon 产物（`CardMind-macOS-arm64-<版本>.dmg`），清单里没有 Intel Mac 的下载项。
- 正式版 DMG 挂载后顶层 app 名是 `cardmind.app`（小写），测试版（Go/NSGo 产物）是 `CardMind.app`（大写）。
  两份 cask 的 `app` 分别按实际名字填写；默认的大小写不敏感 APFS 上二者仍是同一个应用位置，
  都安装到 Homebrew 的应用目录（默认 `/Applications/`）。
- 安装后，`postflight` 用 `xattr -dr` 递归尝试移除应用的 `com.apple.quarantine` 隔离属性。
  两份 cask 都设置了 `must_succeed: false`，因此安装成功不代表移除成功。两条轨道的 macOS 产物都是
  ad hoc 签名、未公证，首次打开仍可能被 Gatekeeper 拦，按提示在「系统设置 → 隐私与安全性」里放行。
- 普通卸载用 `brew uninstall --cask cardmind`（测试版换 `cardmind-beta`）。加 `--zap` 还会按轨道清理：
  - 正式版：`~/Library/Application Support/com.cardmind.nsh`、`~/Library/Application Support/com.cardmind`
  - 测试版（Go 版应用 id `com.cardmind.go`）：`~/Library/Application Support/com.cardmind.go`、
    `~/Library/Caches/com.cardmind.go`、`~/Library/Logs/com.cardmind.go`
  切换版本时如需保留数据，不要加 `--zap`。

## Linux（AppImage）

测试版 `0.1.0-beta.2` 起提供 Linux x86_64 AppImage，没有对应的包管理器清单，直接下载运行：

```bash
curl -LO https://github.com/alexcdever/packages/releases/download/beta-0.1.0-beta.2/CardMind-Linux-x64-0.1.0-beta.2.AppImage
chmod +x CardMind-Linux-x64-0.1.0-beta.2.AppImage
./CardMind-Linux-x64-0.1.0-beta.2.AppImage
```

- 产物未签名，首次运行可能需要在文件管理器里允许执行，或按发行版要求安装 FUSE。
- 依赖 GTK 4（deb 包声明为 `libgtk-4-1`）；不带 FUSE 的环境可用 `--appimage-extract-and-run` 运行。

## 核对清单里的校验值

按文件名对照 release 的 `SHA256SUMS.txt`，核对清单中对应的 SHA-256：

| 清单字段 | 对应的下载文件 |
|---|---|
| `bucket/cardmind.json` → `architecture.64bit.hash` | `CardMind-Windows-x64-<版本>.zip` |
| `Casks/cardmind.rb` → `sha256` | `CardMind-macOS-arm64-<版本>.dmg` |

测试版清单也指向本仓 release 资产，当前版本 `0.1.0-beta.2`，`bucket/cardmind-beta.json` 与
`Casks/cardmind-beta.rb` 里的 `hash` / `sha256` 按同样的方式核验。Linux AppImage 不被任何清单引用，
只能直接对照 release 的 `SHA256SUMS.txt` 或本地实算。

## 发版与 bump workflow

二进制托管在本仓，发版为手动流程：在别处构建产物 → 上传本仓 release → 手动更新对应轨道的两份清单
（stable 或 beta；version / url / sha256|hash）→ commit push。本仓的发版流程没有 CI 重新计算或回填
release 资产校验值的环节。

**不要用 [bump 工作流](.github/workflows/bump.yml) 发布本仓版本。** 定时轮询已禁用，保留的两个入口都不创建 release，也不上传资产。
`UPSTREAM_REPO` 仍指向已私有化的 `alexcdever/CardMind`。工作流使用本仓的 `github.token`
查询该仓的 release，没有跨仓读取权限时会在查询阶段失败。即使查询成功，写回清单时也会用这个上游仓名
拼接下载 URL，而不是指向 `alexcdever/packages`；每次只改所选轨道在 `bucket/` 与 `Casks/` 下对应的两份清单，不碰其他文件。

### 保留的触发接口

| 事件 | 轨道参数 |
|---|---|
| `workflow_dispatch`（手动触发） | `inputs.tracks`，可选 `all`（默认）、`beta`、`stable` |
| `repository_dispatch`（事件类型 `cardmind-release`） | `client_payload.channel`，取值同上；`tag` 和 `version` 读取后未使用，不参与任何处理 |

轨道参数缺失、为空或无效时按 `all` 处理，先检查 beta，再检查 stable。

工作流通过 concurrency group `bump-cardmind-manifests` 串行执行，且不取消进行中的运行，避免并发写清单。

### 查询成功后的清单更新逻辑

1. **筛选版本**：排除草稿。stable 只看 `prerelease: false` 且标签为 `vX.Y.Z` 的版本；
   beta 只看 `prerelease: true` 且标签为 `beta-X.Y.Z-<预发布标识>` 的版本。按版本号从高到低检查，不按发布时间。
2. **比较清单**：任一清单文件缺失就跳过该轨道。版本基准只取 Scoop 的 `version`，不比较 cask。
   基准可解析时只考虑更高版本，因此同版本重发不会刷新校验值；基准解析失败时不做版本比较。
   候选必须同时包含上文命名的 Windows ZIP 和 macOS DMG，缺一就继续检查下一候选。
3. **获取校验值**：优先使用 GitHub 资产的 `digest`（`sha256:` 加 64 位十六进制数），缺失或格式不符时下载文件计算 SHA-256。工作流不读取 `SHA256SUMS.txt`。
4. **写回清单**：更新该轨道两份清单的版本、下载地址和校验值。cask 的 `version`、`sha256`、`url` 按行首匹配替换第一个匹配行；任一项找不到匹配行时工作流报错终止，存在多个匹配行时不报错、只改第一行。工作流申请 `contents: write` 权限，只有清单目录有差异时才提交，最多尝试推送 3 次。

## 目录结构

```
.
├── README.md
├── bucket/
│   ├── cardmind.json         # stable（Scoop）
│   └── cardmind-beta.json    # beta（Scoop）
├── Casks/
│   ├── cardmind.rb           # stable（Homebrew cask）
│   └── cardmind-beta.rb      # beta（Homebrew cask）
├── docs/
│   └── spec-lifecycle.md     # 文档结构规范（ADR + 现状）
└── .github/workflows/bump.yml
```
