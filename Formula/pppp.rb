class Pppp < Formula
  desc "Standalone T1K8 notification and audio CLI"
  homepage "https://github.com/ut0s/homebrew-pipopapo"
  version "0.1.2"

  on_macos do
    url "https://github.com/ut0s/homebrew-pipopapo/releases/download/v#{version}/pppp-v#{version}-macos-universal.tar.gz"
    sha256 "d7e464d6a894c45c7839eccca21f69e9195a562b9a691c3f3395fbe528411b61"

    depends_on macos: :ventura
  end

  def install
    bin.install "pppp"
    pkgshare.install "licenses", "README.txt"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pppp --version")
    system bin/"pppp", "render", "Homebrew test", "--seed", "42", "-o", testpath/"test.wav"
    assert_equal "RIFF", (testpath/"test.wav").binread(4)
  end
end
