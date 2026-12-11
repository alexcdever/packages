cask "cardmind-beta" do
  version "0.1.0-beta.55"
  sha256 "0000000000000000000000000000000000000000000000000000000000000000"

  url "https://github.com/alexcdever/CardMind/releases/download/beta-0.1.0-beta.55/CardMind-macOS-arm64-0.1.0-beta.55.dmg"
  name "CardMind"
  desc "跨设备笔记同步应用（iroh 直连 + Loro CRDT）"
  homepage "https://github.com/alexcdever/CardMind"

  # DMG 由 `hdiutil create -srcfolder .nsh/out/cardmind.app` 生成，
  # 挂载后卷根就是小写的 cardmind.app（不是 CardMind.app）。
  app "cardmind.app"

  # CI 产物是 ad hoc 签名、未公证，macOS 会弹「无法验证开发者」。
  # 属性不存在时 xattr 返回非 0，用 must_succeed: false 避免安装失败。
  postflight do
    system_command "xattr",
                   args: ["-d", "com.apple.quarantine", "#{appdir}/cardmind.app"],
                   must_succeed: false
  end

  zap trash: [
    "~/Library/Application Support/com.cardmind.nsh",
    "~/Library/Application Support/com.cardmind",
  ]
end
