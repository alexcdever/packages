# CardMind packages

CardMind 的 Scoop bucket 与 Homebrew tap。**应用与 CLI 二进制由本仓 release 托管**
（原 alexcdever/CardMind 仓已私有化，不再承担分发）。两种包管理器的清单都只安装桌面应用，
不安装独立的 `cardmind-cli`。Scoop 的 `cardmind` 命令启动的是桌面应用。

正式版和测试版的包名不同，但在同一 Homebrew 应用目录下会占用同一个 `cardmind.app`，
在 Scoop 下会使用相同的命令名 `cardmind` 和快捷方式名「CardMind」。请只选一条轨道安装。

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
```

- `scoop install cardmind-beta` 暂不可用。beta 清单的 `notes` 标明对应资产尚未发布。
- 只提供 `64bit` 架构，装的是免安装的 `CardMind-Windows-x64-<版本>.zip`（不是 Inno 的 `CardMind-Setup-*.exe`）。
- zip 解压后是 `cardmind\cardmind.exe`：命令行 shim 名为 `cardmind`，开始菜单有「CardMind」快捷方式。
- 更新：`scoop update cardmind`（清单里没写 `checkver`，版本由发版时手动写入本仓）。

## Homebrew（macOS）

```bash
brew tap alexcdever/packages https://github.com/alexcdever/packages
brew trust alexcdever/packages     # Homebrew 7 起，第三方 tap 要先信任才能装
brew install --cask cardmind        # 正式版 v0.1.2
```

- `brew install --cask cardmind-beta` 暂不可用。beta cask 注明对应资产尚未发布。
- **tap 必须带 URL**：`brew tap alexcdever/packages` 会去找 `alexcdever/homebrew-packages`
  （Homebrew 对 tap 仓名强制 `homebrew-` 前缀），而本仓叫 `packages`，所以要显式给 URL。
  如果把仓库改名为 `homebrew-packages`，就可以直接 `brew tap alexcdever/packages`。
- 只提供 Apple Silicon（`CardMind-macOS-arm64-<版本>.dmg`），Intel Mac 暂不支持。
- DMG 挂载后顶层 app 名是 `cardmind.app`（小写），安装到 Homebrew 的应用目录（默认 `/Applications/cardmind.app`）。
- 安装后，`postflight` 用 `xattr -dr` 递归尝试移除应用的 `com.apple.quarantine` 隔离属性。
  两份 cask 都设置了 `must_succeed: false`，因此安装成功不代表移除成功。产物是 ad hoc 签名、未公证，
  首次打开仍可能被 Gatekeeper 拦，按提示在「系统设置 → 隐私与安全性」里放行。
- 普通卸载用 `brew uninstall --cask cardmind`。`brew uninstall --cask --zap cardmind` 还会将以下两个目录移到废纸篓。
  **两条轨道的清理路径相同**，切换版本时如需保留数据，不要加 `--zap`。
  - `~/Library/Application Support/com.cardmind.nsh`
  - `~/Library/Application Support/com.cardmind`

## 核对清单里的校验值

按文件名对照 release 的 `SHA256SUMS.txt`，核对正式版清单中对应的 SHA-256：

| 清单字段 | 对应的下载文件 |
|---|---|
| `bucket/cardmind.json` → `architecture.64bit.hash` | `CardMind-Windows-x64-<版本>.zip` |
| `Casks/cardmind.rb` → `sha256` | `CardMind-macOS-arm64-<版本>.dmg` |

两份 beta 清单中的 `0.1.0-beta.56` 和校验值是占位信息，不代表本仓已有可供核验的 beta 资产。

## 发版与 bump workflow

二进制托管在本仓，发版为手动流程：构建产物 → 上传本仓 release → 手动更新两份 stable 清单
（version / url / sha256|hash）→ commit push。

**不要用 [bump 工作流](.github/workflows/bump.yml) 发布本仓版本。** 定时轮询已禁用，保留的两个入口都不创建 release，也不上传资产。
`UPSTREAM_REPO` 仍指向私有仓 `alexcdever/CardMind`。工作流使用本仓的 `github.token` 查询该仓的 release，
没有跨仓读取权限时会在查询阶段失败。即使查询成功，更新清单时也会用这个上游仓名拼接下载 URL，而不是指向 `alexcdever/packages`。

### 保留的触发接口

| 事件 | 轨道参数 |
|---|---|
| `workflow_dispatch`（手动触发） | `inputs.tracks`，可选 `all`（默认）、`beta`、`stable` |
| `repository_dispatch`（事件类型 `cardmind-release`） | `client_payload.channel`，取值同上；`tag` 和 `version` 不参与选版 |

轨道参数缺失、为空或无效时按 `all` 处理，先检查 beta，再检查 stable。

### 查询成功后的清单更新逻辑

1. **筛选版本**：排除草稿。stable 只看 `prerelease: false` 且标签为 `vX.Y.Z` 的版本；
   beta 只看 `prerelease: true` 且标签为 `beta-X.Y.Z-<预发布标识>` 的版本。按版本号从高到低检查，不按发布时间。
2. **比较清单**：任一清单文件缺失就跳过该轨道。版本基准只取 Scoop 的 `version`，不比较 cask。
   基准可解析时只考虑更高版本，因此同版本重发不会刷新校验值。候选必须同时包含上文命名的 Windows ZIP 和 macOS DMG，缺一就继续检查下一候选。
3. **获取校验值**：优先使用 GitHub 资产的 `digest`（`sha256:` 加 64 位十六进制数），缺失或格式不符时下载文件计算 SHA-256。工作流不读取 `SHA256SUMS.txt`。
4. **写回清单**：更新该轨道两份清单的版本、下载地址和校验值。工作流申请 `contents: write` 权限，只有清单目录有差异时才提交，最多尝试推送 3 次。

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
