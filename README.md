# CardMind packages

CardMind 的 Scoop bucket 与 Homebrew tap。**应用与 CLI 二进制由本仓 release 托管**
（原 alexcdever/CardMind 仓已私有化，不再承担分发）。两条轨道（track）的包名与清单文件各自独立
（`cardmind` / `cardmind-beta`），但声明的安装目标是同一套：Homebrew 都装到 `/Applications/cardmind.app`，
Scoop 的 `bin` 都是 `cardmind\cardmind.exe`（命令名 `cardmind`、快捷方式「CardMind」），
所以同一台机器上装两条轨道会撞同一个应用路径与命令名。

| 轨道 | 包名 | 清单 | 状态 |
|------|------|------|------|
| 正式版 stable | `cardmind` | `bucket/cardmind.json`、`Casks/cardmind.rb` | **v0.1.2 已发布** |
| 测试版 beta | `cardmind-beta` | `bucket/cardmind-beta.json`、`Casks/cardmind-beta.rb` | 等待首个 beta release（暂不可安装） |

当前正式版：**v0.1.2**（tag `v0.1.2`，[release 页面](https://github.com/alexcdever/packages/releases/tag/v0.1.2)）。

## 分发结构

每次发版在**本仓**创建一个 GitHub release，资产包括：

- `CardMind-macOS-arm64-<版本>.dmg` —— macOS（Apple Silicon）桌面应用，Homebrew cask 用它
- `CardMind-Windows-x64-<版本>.zip` —— Windows 免安装包，Scoop 用它
- `CardMind-Setup-<版本>.exe` —— Windows Inno Setup 安装器（手动下载用）
- `cardmind-cli-macos-arm64` / `cardmind-cli-windows-x64.exe` —— 命令行工具
- `SHA256SUMS.txt` —— 全部资产的 SHA-256 校验值

清单里的 `url` 一律指向 `https://github.com/alexcdever/packages/releases/download/<tag>/<资产名>`。

tag 与资产名的对应关系（以现有清单为准）：stable 的 tag 是 `v<版本>`，beta 的 tag 是 `beta-<版本>`，
而资产名里的 `<版本>` 不带 tag 前缀——`v0.1.2` 配 `CardMind-Windows-x64-0.1.2.zip`，
`beta-0.1.0-beta.56` 配 `CardMind-Windows-x64-0.1.0-beta.56.zip`。

## Scoop（Windows）

```powershell
scoop bucket add alexcdever https://github.com/alexcdever/packages
scoop install cardmind        # 正式版 v0.1.2
scoop install cardmind-beta   # beta（等待首个 beta release，暂不可安装）
```

- 只提供 `64bit` 架构，装的是免安装的 `CardMind-Windows-x64-<版本>.zip`（不是 Inno 的 `CardMind-Setup-*.exe`）。
- zip 解压后是 `cardmind\cardmind.exe`：命令行 shim 名为 `cardmind`，开始菜单有「CardMind」快捷方式。
- 更新：`scoop update cardmind`（清单里没写 `checkver`，版本由发版时手动写入本仓）。

## Homebrew（macOS）

```bash
brew tap alexcdever/packages https://github.com/alexcdever/packages
brew trust alexcdever/packages     # Homebrew 7 起，第三方 tap 要先信任才能装
brew install --cask cardmind        # 正式版 v0.1.2
brew install --cask cardmind-beta   # beta（等待首个 beta release，暂不可安装）
```

- **tap 必须带 URL**：`brew tap alexcdever/packages` 会去找 `alexcdever/homebrew-packages`
  （Homebrew 对 tap 仓名强制 `homebrew-` 前缀），而本仓叫 `packages`，所以要显式给 URL。
  如果把仓库改名为 `homebrew-packages`，就可以直接 `brew tap alexcdever/packages`。
- 只提供 Apple Silicon（`CardMind-macOS-arm64-<版本>.dmg`），Intel Mac 暂不支持。
- DMG 挂载后顶层 app 名是 `cardmind.app`（小写），装到 `/Applications/cardmind.app`。
  beta 与正式版装的是同一个路径，不能共存。
- 安装后 `postflight` 会去掉 `com.apple.quarantine`；产物是 ad hoc 签名、未公证，
  首次打开仍可能被 Gatekeeper 拦，按提示在「系统设置 → 隐私与安全性」里放行。
- 卸载：`brew uninstall --cask cardmind`；连数据一起清：`brew uninstall --cask --zap cardmind`。

## 清单里的校验值从哪来

`sha256` 一律取自 release 资产的**真实内容**，不是手抄：

- `bucket/cardmind.json` 的 `hash` = `CardMind-Windows-x64-<版本>.zip` 的 SHA-256；
- `Casks/cardmind.rb` 的 `sha256` = `CardMind-macOS-arm64-<版本>.dmg` 的 SHA-256；
- 每次发版随资产附 `SHA256SUMS.txt`，可与清单交叉核对。

## 发版与 bump workflow

二进制托管在本仓，发版为手动流程：构建产物 → 上传本仓 release → 手动更新两份 stable 清单
（version / url / sha256|hash）→ commit push。

`.github/workflows/bump.yml` 的定时轮询**已禁用**。注意：该 workflow 的轮询对象仍是已私有化的
alexcdever/CardMind，仓库自带的 `github.token` 跨仓读不到私有 release（私有化后全部 schedule
运行均失败），所以**整个 bump workflow 目前已不可用**——`workflow_dispatch` 与 `repository_dispatch`
入口虽在代码里保留，触发后也只会同样失败，别把它们当作可用的发版手段。将来若要恢复自动化，
需要先把轮询对象改成本仓（或恢复上游可见性）再启用。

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
