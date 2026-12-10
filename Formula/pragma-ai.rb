# A 401 from the private registry means the user's Nexus User Token in
# ~/.netrc is stale; replace curl's bare error with actionable steps.
class PragmaNexusDownloadStrategy < CurlDownloadStrategy
  NEXUS_UNAUTHORIZED_MESSAGE = <<~MSG.freeze
    El registro de Pragma (registry-dev.pragma.com.co) respondió 401 (no autorizado): tu User Token probablemente expiró o fue regenerado.
    1. Regenera tu User Token en el registro de Pragma (Nexus → User Token).
    2. Actualiza login y password de "machine registry-dev.pragma.com.co" en ~/.netrc.
    3. Verifica que HOMEBREW_CURLRC=1 esté exportada y que ~/.curlrc contenga --netrc.
    4. Reintenta: brew upgrade pragma-ai (guía: docs/nexus-credentials.md)
  MSG

  def fetch(timeout: nil)
    super
  rescue CurlDownloadStrategyError, ErrorDuringExecution => e
    raise unless e.message.match?(/\b401\b/)

    raise CurlDownloadStrategyError.new(url, NEXUS_UNAUTHORIZED_MESSAGE)
  end
end

class PragmaAi < Formula
  desc "Pragma AI CLI — sync AI assistant configuration for Pragma projects"
  homepage "https://github.com/somospragma/pragma-ai-cli-formula"
  version "2.5.3-dev"

  on_macos do
    on_arm do
      url "https://registry-dev.pragma.com.co/repository/pragma-raw-dev-releases/pragma-ai-cli/2.5.3-dev/pragma-ai-cli_2.5.3-dev_darwin_arm64.tar.gz", using: PragmaNexusDownloadStrategy
      sha256 "2089924b50228011437203de98da8df0588198218c682fa5035919b50b00cd4b"
    end
    on_intel do
      url "https://registry-dev.pragma.com.co/repository/pragma-raw-dev-releases/pragma-ai-cli/2.5.3-dev/pragma-ai-cli_2.5.3-dev_darwin_amd64.tar.gz", using: PragmaNexusDownloadStrategy
      sha256 "316a97f193a494e748ca028a9dc37e03ab4b4670503514afe985c13e93f72c62"
    end
  end

  on_linux do
    on_arm do
      url "https://registry-dev.pragma.com.co/repository/pragma-raw-dev-releases/pragma-ai-cli/2.5.3-dev/pragma-ai-cli_2.5.3-dev_linux_arm64.tar.gz", using: PragmaNexusDownloadStrategy
      sha256 "8634027a170b1baab252b5243e89b969896ad53f4744d8286ffbf929ebe1d3c4"
    end
    on_intel do
      url "https://registry-dev.pragma.com.co/repository/pragma-raw-dev-releases/pragma-ai-cli/2.5.3-dev/pragma-ai-cli_2.5.3-dev_linux_amd64.tar.gz", using: PragmaNexusDownloadStrategy
      sha256 "25db8dc11c9bab3cfa081f81e74ffb725499c0710820e6d9d39818f56aebea7f"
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

      Background services have been configured to sync your assets every 4 hours.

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
    system "#{bin}/pragma-ai", "version"
  end
end
