cask "cardmind" do
  version "0.1.2"
  sha256 "929f63964b91a634bd4ea3120fae14e52adab7805428f4f5734b394a264c05d3"

  # 二进制由 packages 仓 release 托管。
  url "https://github.com/alexcdever/packages/releases/download/v0.1.2/CardMind-macOS-arm64-0.1.2.dmg"
  name "CardMind"
  desc "跨设备笔记同步应用（iroh 直连 + Loro CRDT）"
  homepage "https://github.com/alexcdever/packages"

  app "cardmind.app"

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
