class Relay < Formula
  desc "Coordination mesh for coding agents across repos, machines, and teams"
  homepage "https://theor.net/projects/relay"
  version "0.2.1"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/theoryzhenkov/repo.relay/releases/download/v#{version}/relay-v#{version}-aarch64-apple-darwin.tar.gz"
      sha256 "a35679109c28bdd48f6d53487bde2408752475a033a59c63fcc08b01c830812d"
    end
    on_intel do
      url "https://github.com/theoryzhenkov/repo.relay/releases/download/v#{version}/relay-v#{version}-x86_64-apple-darwin.tar.gz"
      sha256 "aec614a6215f81b1c80599995d3e80779571e6628ac465d34521e673739b954f"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/theoryzhenkov/repo.relay/releases/download/v#{version}/relay-v#{version}-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "2fbc05e88f2bff34aad9f9e9a508600b41dbfd9178e8924f23b8d5da1510927b"
    end
    on_intel do
      url "https://github.com/theoryzhenkov/repo.relay/releases/download/v#{version}/relay-v#{version}-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "a52152014c52b5a1f6507ea623f04f1f4f1880c0fa86dbe6b372dd0c5d81e4a1"
    end
  end

  def install
    bin.install "relay"
  end

  # `brew services start relay` runs a single-machine node with an embedded hub.
  service do
    run [opt_bin/"relay", "node", "--standalone"]
    keep_alive true
    log_path var/"log/relay.log"
    error_log_path var/"log/relay.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/relay --version")
    output = shell_output("#{bin}/relay gc --db #{testpath}/hub.db --dry-run")
    assert_match "\"dry_run\": true", output
  end
end
