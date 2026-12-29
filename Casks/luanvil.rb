# Made by build/cask at each release.
cask "luanvil" do
  arch arm: "arm64", intel: "x86_64"

  version "5.18.1"
  sha256 arm:   "dba89eda931506e9017b08b166e960589eafaddb662ed340a9a970660552228f",
         intel: "90f295d7f1043405331eff1c5bb7d67e5b0f2b76b12e1d0bc1b54621bfa100c0"

  url "https://github.com/johnnyjoy/luanvil/releases/download/#{version}/luanti_#{version}_macos_#{arch}.zip"
  name "Luanvil"
  desc "Unofficial build of Luanti, the voxel game engine, with PostgreSQL"
  homepage "https://github.com/johnnyjoy/luanvil"

  conflicts_with cask: "luanti"
  depends_on macos: :monterey

  app "luanti.app"

  caveats <<~EOS
    This app isn't signed with Apple, so macOS stops it the first time. Allow it in
    System Settings, "Privacy & Security", "Open Anyway".
  EOS
end
