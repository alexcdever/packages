cask "cardmind" do
  version "0.1.0"
  sha256 "7e95f29a73e963883aee5c7560d5399d3ba5af0ada0054908fd6881de5697604"

  # 首个正式版：二进制由 packages 仓 release 托管。
  url "https://github.com/alexcdever/packages/releases/download/v0.1.0/CardMind-macOS-arm64-0.1.0.dmg"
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
