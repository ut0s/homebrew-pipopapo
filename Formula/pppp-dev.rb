class PpppDev < Formula
  desc "Standalone T1K8 notification and audio CLI"
  homepage "https://github.com/ut0s/homebrew-pipopapo"
  version "20261225001220"

  conflicts_with "ut0s/pipopapo/pppp", because: "both install the pppp command"

  on_macos do
    url "https://github.com/ut0s/homebrew-pipopapo/releases/download/v0.1.3-dev.20261225001220/pppp-v0.1.3-dev.20261225001220-macos-universal.tar.gz"
    sha256 "28c2df9a8e649282895053886ae0a9ddf5889e9c2c1a4070dc26a1f8cfe59c6e"

    depends_on macos: :ventura
  end

  on_linux do
    depends_on "alsa-lib"
    depends_on "patchelf" => :build

    on_intel do
      url "https://github.com/ut0s/homebrew-pipopapo/releases/download/v0.1.3-dev.20261225001220/pppp-v0.1.3-dev.20261225001220-linux-x86_64.tar.gz"
      sha256 "4482d38de6693b85ce802e6d057e77ef73c176a8f4652785c4f5f2777eecadde"
    end
    on_arm do
      url "https://github.com/ut0s/homebrew-pipopapo/releases/download/v0.1.3-dev.20261225001220/pppp-v0.1.3-dev.20261225001220-linux-aarch64.tar.gz"
      sha256 "6feb7d2995d5d40be759144c73fbd655c33552e91bbb17ab2219e03a0926883c"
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
