cask "cardmind-beta" do
  version "0.1.0-beta.2"
  sha256 "79c512ee60dde0f2913a476589eb65dc923198f65ea83a07d316e9f8aeab5d7f"

  url "https://github.com/alexcdever/packages/releases/download/beta-0.1.0-beta.2/CardMind-macOS-arm64-0.1.0-beta.2.dmg"
  name "CardMind"
  desc "跨设备笔记同步应用（Go + NSGo；SQLCipher 加密，libp2p 同步）"
  homepage "https://github.com/alexcdever/packages"

  # Go/NSGo 产物挂载后卷根是 CardMind.app（大写），与正式版的 cardmind.app 不同；
  # 默认的大小写不敏感 APFS 上两者仍是同一个应用位置。
  app "CardMind.app"

  # 产物是 ad hoc 签名、未公证，macOS 会弹「无法验证开发者」。
  # -r 递归删：brew 实测 bundle 根删了但内层文件仍留 quarantine。
  # 属性不存在时 xattr 返回非 0，用 must_succeed: false 避免安装失败。
  postflight do
    system_command "xattr",
                   args: ["-dr", "com.apple.quarantine", "#{appdir}/CardMind.app"],
                   must_succeed: false
  end

  # Go 版应用 id 是 com.cardmind.go（数据、缓存、日志分三处）。
  zap trash: [
    "~/Library/Application Support/com.cardmind.go",
    "~/Library/Caches/com.cardmind.go",
    "~/Library/Logs/com.cardmind.go",
  ]
end
