class Relay < Formula
  desc "Coordination service for coding agents across harnesses and machines"
  homepage "https://theor.net/projects/relay"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/theoryzhenkov/repo.relay/releases/download/v0.6.0/relay-v0.6.0-aarch64-apple-darwin.tar.gz"
      sha256 "d1e13649ec0f612dfc62324e5205da49aa2f606fc118cf43d69312a3efca40eb"
    end
    on_intel do
      url "https://github.com/theoryzhenkov/repo.relay/releases/download/v0.6.0/relay-v0.6.0-x86_64-apple-darwin.tar.gz"
      sha256 "28cc8bd25ecb81bda2428ca12505e62ef92eab7b61128bb135982df177f2729e"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/theoryzhenkov/repo.relay/releases/download/v0.6.0/relay-v0.6.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "df41a6c10f72594a4a8f9519000b0ea13753d11529b56bbb644627df1bcb317d"
    end
    on_intel do
      url "https://github.com/theoryzhenkov/repo.relay/releases/download/v0.6.0/relay-v0.6.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "9c0bc3e64ecd891ef1c13c34027ffc8c6268c7c2cf4d8dfa1b52d8d2023f7d1d"
    end
  end

  def install
    bin.install "relay"
  end

  # `brew services start relay` runs the node for this machine.
  service do
    run [opt_bin/"relay", "node"]
    keep_alive true
    log_path var/"log/relay.log"
    error_log_path var/"log/relay.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/relay --version")
    port = free_port
    node = spawn bin/"relay", "--state-dir", testpath/"state", "node", "--bind", "127.0.0.1:#{port}"
    begin
      sleep 2
      client = "#{bin}/relay --url http://127.0.0.1:#{port} --state-dir #{testpath}/state"
      assert_match "\"session\"", shell_output("#{client} join --summary test")
    ensure
      Process.kill("TERM", node)
      Process.wait(node)
    end
  end
end
