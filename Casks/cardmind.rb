cask "cardmind" do
  version "0.1.1"
  sha256 "a38f45a5f8da81484d04d6958f59e947f8a9e13b1d40e48f00afc9f01198c8e1"

  # 二进制由 packages 仓 release 托管。
  url "https://github.com/alexcdever/packages/releases/download/v0.1.1/CardMind-macOS-arm64-0.1.1.dmg"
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
