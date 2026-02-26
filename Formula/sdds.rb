class Sdds < Formula
  desc "Spec-Driven Development System (SDDS) CLI"
  homepage "https://github.com/yourusername/homebrew-sdds"
  url "https://github.com/yourusername/homebrew-sdds/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "REPLACE_WITH_SHA256_OF_ARCHIVE_WHEN_PUBLISHED"
  version "1.0.0"

  depends_on "glow"
  depends_on "node"

  def install
    bin.install "sdds.sh" => "sdds"
  end

  test do
    system "#{bin}/sdds", "--help"
  end
end
