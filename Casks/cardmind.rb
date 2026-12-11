cask "cardmind" do
  version "0.0.0"
  sha256 "0000000000000000000000000000000000000000000000000000000000000000"

  # 占位：CardMind 正式版尚未发布。首个 v*.*.* tag 发布后，
  # .github/workflows/bump.yml 会把 version / sha256 / url 换成真实值。
  # 在此之前请用 cardmind-beta。
  url "https://github.com/alexcdever/CardMind/releases/download/v0.0.0/CardMind-macOS-arm64-0.0.0.dmg"
  name "CardMind"
  desc "跨设备笔记同步应用（iroh 直连 + Loro CRDT）"
  homepage "https://github.com/alexcdever/CardMind"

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
