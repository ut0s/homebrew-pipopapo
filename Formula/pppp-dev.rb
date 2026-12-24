class PpppDev < Formula
  desc "Standalone T1K8 notification and audio CLI"
  homepage "https://github.com/ut0s/homebrew-pipopapo"
  version "20261224233506"

  conflicts_with "ut0s/pipopapo/pppp", because: "both install the pppp command"

  on_macos do
    url "https://github.com/ut0s/homebrew-pipopapo/releases/download/v0.1.3-dev.20261224233506/pppp-v0.1.3-dev.20261224233506-macos-universal.tar.gz"
    sha256 "2d976f681ed277ba350d94073abade2b8e379859daa33831e8e1fe4e9de2bb87"

    depends_on macos: :ventura
  end

  def install
    # Prefer the system ALSA: it finds the distribution's PipeWire/PulseAudio plugins.
    # Without it, use Homebrew's ALSA and the dynamic linker matching the glibc it needs.
    if OS.linux? && !quiet_system("./pppp", "--version")
      system Formula["patchelf"].opt_bin/"patchelf",
             "--set-interpreter", HOMEBREW_PREFIX/"lib/ld.so",
             "--set-rpath", Formula["alsa-lib"].opt_lib, "pppp"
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
