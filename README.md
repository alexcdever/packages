# CardMind packages

[CardMind](https://github.com/alexcdever/CardMind) 的 Scoop bucket 与 Homebrew tap。
两条轨道（track）分开装，互不覆盖：

| 轨道 | 包名 | 清单 |
|------|------|------|
| 正式版 stable | `cardmind` | `bucket/cardmind.json`、`Casks/cardmind.rb` |
| 测试版 beta | `cardmind-beta` | `bucket/cardmind-beta.json`、`Casks/cardmind-beta.rb` |

> **stable 尚未发布**：CardMind 还没有 `v*.*.*` tag，`cardmind` / `cardmind` cask 目前是占位清单
> （version `0.0.0`、sha256 全 0、URL 指向不存在的 release），安装会失败。首个正式版 tag 发布后，
> `bump.yml` 会自动填入真实值。现在请用 beta 轨道。

## Scoop（Windows）

```powershell
scoop bucket add alexcdever https://github.com/alexcdever/packages
scoop install cardmind        # 正式版
scoop install cardmind-beta   # beta
```

- 只提供 `64bit` 架构，装的是免安装的 `CardMind-Windows-x64-<版本>.zip`（不是 Inno 的 `CardMind-Setup-*.exe`）。
- zip 解压后是 `cardmind\cardmind.exe`：命令行 shim 名为 `cardmind`，开始菜单有「CardMind」快捷方式。
- 更新：`scoop update cardmind-beta`（清单里没写 `checkver`，版本由本仓 CI 推送，见下文）。

## Homebrew（macOS）

```bash
brew tap alexcdever/packages
brew install --cask cardmind        # 正式版
brew install --cask cardmind-beta   # beta
```

- 只提供 Apple Silicon（`CardMind-macOS-arm64-<版本>.dmg`），Intel Mac 暂不支持。
- DMG 挂载后顶层 app 名是 `cardmind.app`（小写），装到 `/Applications/cardmind.app`。
- 安装后 `postflight` 会去掉 `com.apple.quarantine`；产物是 ad hoc 签名、未公证，
  首次打开仍可能被 Gatekeeper 拦，按提示在「系统设置 → 隐私与安全性」里放行。
- 卸载：`brew uninstall --cask cardmind-beta`；连数据一起清：`brew uninstall --cask --zap cardmind-beta`。

## 清单里的校验值从哪来

`sha256` 一律取自 CardMind release 资产的**真实内容**，不是手抄：

- `bucket/cardmind-beta.json` 的 `hash` = `CardMind-Windows-x64-<版本>.zip` 的 SHA-256；
- `Casks/cardmind-beta.rb` 的 `sha256` = `CardMind-macOS-arm64-<版本>.dmg` 的 SHA-256；
- 由 `bump.yml` 从 GitHub API 的 `assets[].digest`（形如 `sha256:<hex>`）写入，
  该字段是 GitHub 对上传资产实算的摘要；首版（beta.56）另外用 `curl` 下载后 `shasum -a 256` 复算核对过。

## 自动 bump（跨仓 repository_dispatch）

CardMind 的 `nsh_release.yml` 在 publish job 末尾会调一次：

```bash
gh api -X POST repos/alexcdever/packages/dispatches \
  -f event_type=cardmind-release \
  -F 'client_payload[channel]=beta' \
  -F 'client_payload[tag]=beta-0.1.0-beta.56' \
  -F 'client_payload[version]=0.1.0-beta.56'
```

本仓 `.github/workflows/bump.yml` 收到后：

1. 按 `channel` 只改对应的两份清单（beta → `cardmind-beta.json` + `cardmind-beta.rb`；stable → `cardmind.json` + `cardmind.rb`）；
2. 用 `gh release view <tag> --repo alexcdever/CardMind --json assets` 取资产清单，优先用 `assets[].digest` 的 sha256；
3. 写入 `version` / `url` / `sha256`（或 `hash`）三处；
4. commit（`chore(cardmind): bump <channel> to <version>`）并 push，push 失败会 rebase 重试。

也可以手动触发验证：

```bash
gh api -X POST repos/alexcdever/packages/dispatches \
  -f event_type=cardmind-release \
  -F 'client_payload[channel]=beta' \
  -F 'client_payload[tag]=beta-0.1.0-beta.56' \
  -F 'client_payload[version]=0.1.0-beta.56' \
  -F 'client_payload[build]=10056'
```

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
└── .github/workflows/bump.yml
```
