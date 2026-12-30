cask "squirrel-ipc" do
  release_tag = "v1.1.2"

  version "1.1.2"
  sha256 "5eeeb9d79e78994d24f1469f4864bcd35fb74597764e376b59de98ad1711c179"

  url "https://github.com/ringawho/squirrel-ipc-build/releases/download/#{release_tag}/Squirrel-#{version}.pkg"
  name "Squirrel (IPC patched)"
  desc "Rime input method engine for macOS with CFMessagePort IPC support"
  homepage "https://github.com/ringawho/squirrel-ipc-build"

  livecheck do
    skip "Cask is updated by the release workflow"
  end

  conflicts_with cask: "squirrel-app"
  depends_on macos: :ventura

  pkg "Squirrel-#{version}.pkg"

  uninstall pkgutil: "im.rime.inputmethod.Squirrel",
            delete:  "/Library/Input Methods/Squirrel.app"

  zap trash: [
    "~/Library/Caches/im.rime.inputmethod.Squirrel",
    "~/Library/Preferences/im.rime.inputmethod.Squirrel.plist",
  ]

  caveats do
    <<~EOS
      This build is ad-hoc signed. If macOS blocks Squirrel from running, run:
        sudo xattr -dr com.apple.quarantine "/Library/Input Methods/Squirrel.app"

      If you previously installed the official Squirrel cask, uninstall it first:
        brew uninstall --cask squirrel-app

      After upgrading, log out and log back in (or restart Squirrel) if input
      sources do not immediately pick up the new binary.
    EOS
  end
end
