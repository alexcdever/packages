cask "cardmind-beta" do
  version "0.1.3-beta.70"
  sha256 "f94ecdb0ac6277e7cdd00500431201ea0f38db038894e16bb199eb425afbfc39"

  url "https://github.com/alexcdever/packages/releases/download/beta-0.1.3-beta.70/CardMind-macOS-arm64-0.1.3-beta.70.dmg"
  name "CardMind"
  desc "跨设备笔记同步应用（NSH 前端 + Rust 内核，iroh 直连 + Loro CRDT）"
  homepage "https://github.com/alexcdever/packages"

  app "cardmind.app"

  # 产物是 ad hoc 签名、未公证，macOS 会弹「无法验证开发者」。
  # -r 递归删：brew 实测 bundle 根删了但内层文件仍留 quarantine。
  # 属性不存在时 xattr 返回非 0，用 must_succeed: false 避免安装失败。
  postflight do
    system_command "xattr",
                   args: ["-dr", "com.apple.quarantine", "#{appdir}/cardmind.app"],
                   must_succeed: false
  end

  # 当前 NSH 版应用 id 是 com.cardmind.nsh；保留旧 Go 版 com.cardmind.go 条目。
  zap trash: [
    "~/Library/Application Support/com.cardmind.nsh",
    "~/Library/Application Support/com.cardmind.go",
    "~/Library/Caches/com.cardmind.go",
    "~/Library/Logs/com.cardmind.go",
  ]
end
