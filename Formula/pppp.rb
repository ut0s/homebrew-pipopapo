class Pppp < Formula
  desc "Standalone T1K8 notification and audio CLI"
  homepage "https://github.com/ut0s/homebrew-pipopapo"
  version "0.1.3"

  on_macos do
    url "https://github.com/ut0s/homebrew-pipopapo/releases/download/v#{version}/pppp-v#{version}-macos-universal.tar.gz"
    sha256 "b16f3374f69d7f9111f9b42c7d641eaad59474645939a722dcb2723fdaea7319"

    depends_on macos: :ventura
  end

  def install
    if OS.linux?
      # Resolve ALSA from this installation, including non-default Homebrew prefixes.
      system Formula["patchelf"].opt_bin/"patchelf", "--set-rpath",
             Formula["alsa-lib"].opt_lib.to_s, "pppp"
    end
    bin.install "pppp"
    pkgshare.install "licenses", "README.txt"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pppp --version")
    system bin/"pppp", "render", "Homebrew test", "--seed", "42", "-o", testpath/"test.wav"
    assert_equal "RIFF", (testpath/"test.wav").binread(4)
  end
end
