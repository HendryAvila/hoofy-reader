class HoofyReader < Formula
  desc "Native GPU-accelerated desktop reader for PDF, EPUB, MOBI, and Manga"
  homepage "https://github.com/HendryAvila/hoofy-reader"
  version "0.2.0"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/HendryAvila/hoofy-reader/releases/download/v#{version}/hoofy-reader-#{version}-macos-arm64.tar.gz"
      sha256 "0000000000000000000000000000000000000000000000000000000000000000"
    end
    on_intel do
      odie "Hoofy Reader macOS builds require Apple Silicon (arm64)."
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/HendryAvila/hoofy-reader/releases/download/v#{version}/hoofy-reader-#{version}-linux-x86_64.tar.gz"
      sha256 "0000000000000000000000000000000000000000000000000000000000000000"
    end
    on_arm do
      url "https://github.com/HendryAvila/hoofy-reader/releases/download/v#{version}/hoofy-reader-#{version}-linux-arm64.tar.gz"
      sha256 "0000000000000000000000000000000000000000000000000000000000000000"
    end
  end

  def install
    if OS.mac?
      prefix.install "Hoofy Reader.app"
      bin.install_symlink prefix/"Hoofy Reader.app/Contents/MacOS/hoofy-reader" => "hoofy-reader"
    else
      libexec.install "bin", "lib", "share", "LICENSE"
      bin.install_symlink libexec/"bin/hoofy-reader" => "hoofy-reader"
    end
  end

  def caveats
    on_macos do
      <<~EOS
        Hoofy Reader.app was installed into #{prefix}.
        Launch it with:
          open "#{prefix}/Hoofy Reader.app"
      EOS
    end
  end
end
