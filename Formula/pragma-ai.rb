# A 401 from the private registry means the user's Nexus User Token in
# ~/.netrc is stale; replace curl's bare error with actionable steps.
class PragmaNexusDownloadStrategy < CurlDownloadStrategy
  NEXUS_UNAUTHORIZED_MESSAGE = <<~MSG.freeze
    El registro de Pragma (registry.pragma.com.co) respondió 401 (no autorizado): tu User Token probablemente expiró o fue regenerado.
    1. Regenera tu User Token en el registro de Pragma (Nexus → User Token).
    2. Actualiza login y password de "machine registry.pragma.com.co" en ~/.netrc.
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
  version "1.9.1"

  on_macos do
    on_arm do
      url "https://registry.pragma.com.co/repository/pragma-raw-releases/pragma-ai-cli/1.9.1/pragma-ai-cli_1.9.1_darwin_arm64.tar.gz", using: PragmaNexusDownloadStrategy
      sha256 "4365d6a243f006bc7b7e92178e17a4bac18bcc7cc2a10958d11dd631cb89c8cf"
    end
    on_intel do
      url "https://registry.pragma.com.co/repository/pragma-raw-releases/pragma-ai-cli/1.9.1/pragma-ai-cli_1.9.1_darwin_amd64.tar.gz", using: PragmaNexusDownloadStrategy
      sha256 "055759c8ffe34800671657268d36679f6eb5624a553256057ce1317a87c9949b"
    end
  end

  on_linux do
    on_arm do
      url "https://registry.pragma.com.co/repository/pragma-raw-releases/pragma-ai-cli/1.9.1/pragma-ai-cli_1.9.1_linux_arm64.tar.gz", using: PragmaNexusDownloadStrategy
      sha256 "a49961d835e7a139a26eb270234a331f551f2f72685b148f2a00032cb259980a"
    end
    on_intel do
      url "https://registry.pragma.com.co/repository/pragma-raw-releases/pragma-ai-cli/1.9.1/pragma-ai-cli_1.9.1_linux_amd64.tar.gz", using: PragmaNexusDownloadStrategy
      sha256 "51271de0309a7637c956217e84089b58df8ab9e8a9f2d96b53a6449f567ae0c6"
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
