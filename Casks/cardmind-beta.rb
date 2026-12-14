cask "cardmind-beta" do
  version "0.1.0-beta.56"
  sha256 "a15060d7bb381d3825a71d9add89ee428b1bb331edf9c5642fa08e4e2468bb60"

  # 等待首个 beta release（包名/版本/hash 发布时再填）：以下 url 已按 packages 仓域名格式改写，
  # 但对应的 beta 资产尚未在本仓 release 发布，当前不可安装。
  url "https://github.com/alexcdever/packages/releases/download/beta-0.1.0-beta.56/CardMind-macOS-arm64-0.1.0-beta.56.dmg"
  name "CardMind"
  desc "跨设备笔记同步应用（iroh 直连 + Loro CRDT）"
  homepage "https://github.com/alexcdever/packages"

  # DMG 由 `hdiutil create -srcfolder .nsh/out/cardmind.app` 生成，
  # 挂载后卷根就是小写的 cardmind.app（不是 CardMind.app）。
  app "cardmind.app"

  # CI 产物是 ad hoc 签名、未公证，macOS 会弹「无法验证开发者」。
  # -r 递归删：brew 实测 bundle 根删了但内层文件仍留 quarantine。
  # 属性不存在时 xattr 返回非 0，用 must_succeed: false 避免安装失败。
  postflight do
    system_command "xattr",
                   args: ["-dr", "com.apple.quarantine", "#{appdir}/cardmind.app"],
                   must_succeed: false
  end

  zap trash: [
    "~/Library/Application Support/com.cardmind.nsh",
    "~/Library/Application Support/com.cardmind",
  ]
end
