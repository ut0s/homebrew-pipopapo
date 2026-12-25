class PpppDev < Formula
  desc "Standalone T1K8 notification and audio CLI"
  homepage "https://github.com/ut0s/homebrew-pipopapo"
  version "20261225131243"

  conflicts_with "ut0s/pipopapo/pppp", because: "both install the pppp command"

  on_macos do
    url "https://github.com/ut0s/homebrew-pipopapo/releases/download/v0.1.3-dev.20261225131243/pppp-v0.1.3-dev.20261225131243-macos-universal.tar.gz"
    sha256 "8d3d513a232873ca52b65d74b48ebaf4b5f70099afe3a672699095880792852f"

    depends_on macos: :ventura
  end

  on_linux do
    depends_on "alsa-lib"
    depends_on "patchelf" => :build

    on_intel do
      url "https://github.com/ut0s/homebrew-pipopapo/releases/download/v0.1.3-dev.20261225131243/pppp-v0.1.3-dev.20261225131243-linux-x86_64.tar.gz"
      sha256 "f512c219bec9c855a65af6228a9906108cc957261635dfca2ac0e90a6f70df3f"
    end
    on_arm do
      url "https://github.com/ut0s/homebrew-pipopapo/releases/download/v0.1.3-dev.20261225131243/pppp-v0.1.3-dev.20261225131243-linux-aarch64.tar.gz"
      sha256 "26c92ea3514ded1b443a15095047f46ae8464f791c6c53fac6c5dfd1bab6f6fb"
    end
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
