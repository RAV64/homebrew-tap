cask "flectar-mail" do
  arch arm: "arm64", intel: "x64"

  version "0.1.0-beta.2"
  sha256 arm:   "ca80791a798d38ac5fdbd873afa88eb45fb40ba91da8f4c6416cbdf583d4d110",
         intel: "933c10991488ff29b4abba883541d7f115c1099c66cd8e39ff95cf52ef11cd21"

  url "https://github.com/flectar/mail/releases/download/v#{version}/flectar-mail-#{version}-macos-#{arch}.dmg"
  name "Flectar Mail"
  desc "Email client with calendar and contacts"
  homepage "https://flectar.com/mail/"

  livecheck do
    url :url
    regex(/^v?(\d+(?:\.\d+)+(?:-(?:alpha|beta|rc)\.\d+)?)$/i)
    strategy :github_latest
  end

  depends_on macos: :sonoma

  app "Flectar Mail.app"

  zap trash: [
    "~/Library/Application Support/flectar-mail",
    "~/Library/Caches/flectar-mail",
    "~/Library/Preferences/com.flectar.mail.plist",
  ]
end
