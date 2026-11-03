class PragmaAi < Formula
  desc "Pragma AI CLI — sync AI assistant configuration for Pragma projects"
  homepage "https://github.com/somospragma/pragma-ai-cli-formula"
  version "2.1.0-dev"

  on_macos do
    on_arm do
      url "https://registry-dev.pragma.com.co/repository/pragma-raw-dev-releases/pragma-ai-cli/2.1.0-dev/pragma-ai-cli_2.1.0-dev_darwin_arm64.tar.gz"
      sha256 "c90b2d8824073d7440d9d11cfe48e663a97c57e54c9d9b6955588784888300e1"
    end
    on_intel do
      url "https://registry-dev.pragma.com.co/repository/pragma-raw-dev-releases/pragma-ai-cli/2.1.0-dev/pragma-ai-cli_2.1.0-dev_darwin_amd64.tar.gz"
      sha256 "1aa0e016be85c2c9abd1c869e67e6ee6756536fd65c05749e261828352fee43b"
    end
  end

  on_linux do
    on_arm do
      url "https://registry-dev.pragma.com.co/repository/pragma-raw-dev-releases/pragma-ai-cli/2.1.0-dev/pragma-ai-cli_2.1.0-dev_linux_arm64.tar.gz"
      sha256 "dcbcca5106e7ad8abddbfb82adc671f01cdaaa6c39b6d75373e8b97023c387e6"
    end
    on_intel do
      url "https://registry-dev.pragma.com.co/repository/pragma-raw-dev-releases/pragma-ai-cli/2.1.0-dev/pragma-ai-cli_2.1.0-dev_linux_amd64.tar.gz"
      sha256 "6578dc0012e50d167d181558700ac915b37c60b42fb768a96693ab4c311b37fd"
    end
  end

  def install
    bin.install "pragma-ai"
    bin.install "pragma-ai-gui"
    bin.install "pragma-ai-telemetry"
  end

  def post_install
    # Install background services (launchd agent for periodic sync)
    system "#{bin}/pragma-ai", "agent", "install"
    # Run one sync cycle immediately so every known project's IDE hooks and
    # assets pick up this version right away, instead of waiting for the
    # next scheduled run or IDE session.
    system "#{bin}/pragma-ai", "agent", "run"
  end

  def caveats
    <<~EOS
      Pragma AI has been installed successfully.

      Background services have been configured to sync your assets every 24 hours.

      Available commands:
        pragma-ai       — CLI (terminal)
        pragma-ai-gui   — GUI (interfaz gráfica)

      To get started, open a terminal and run:
        pragma-ai

      Or launch the graphical interface:
        pragma-ai-gui
    EOS
  end

  test do
    system "\#{bin}/pragma-ai", "version"
  end
end
