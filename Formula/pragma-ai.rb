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
  version "1.9.1-dev"

  on_macos do
    on_arm do
      url "https://registry-dev.pragma.com.co/repository/pragma-raw-dev-releases/pragma-ai-cli/1.9.1-dev/pragma-ai-cli_1.9.1-dev_darwin_arm64.tar.gz", using: PragmaNexusDownloadStrategy
      sha256 "ce26be2a3fdde89dbd755ce23f900997a236df3c16209d6e1b4ddf9a74db8996"
    end
    on_intel do
      url "https://registry-dev.pragma.com.co/repository/pragma-raw-dev-releases/pragma-ai-cli/1.9.1-dev/pragma-ai-cli_1.9.1-dev_darwin_amd64.tar.gz", using: PragmaNexusDownloadStrategy
      sha256 "f0fa0ebbf3b693afef7c8e02989f6f8d6b17d62c5dc48c571087a2fe8fb6a93d"
    end
  end

  on_linux do
    on_arm do
      url "https://registry-dev.pragma.com.co/repository/pragma-raw-dev-releases/pragma-ai-cli/1.9.1-dev/pragma-ai-cli_1.9.1-dev_linux_arm64.tar.gz", using: PragmaNexusDownloadStrategy
      sha256 "9669129865c42fbbe69a1c5327f7b78ea2dfae6dbbe64ce8c6394703365e9633"
    end
    on_intel do
      url "https://registry-dev.pragma.com.co/repository/pragma-raw-dev-releases/pragma-ai-cli/1.9.1-dev/pragma-ai-cli_1.9.1-dev_linux_amd64.tar.gz", using: PragmaNexusDownloadStrategy
      sha256 "98edfb5a0c87a1990cfec8c5ab0e660b5face3790e4889ba1576c0dedd0596db"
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
