class Relay < Formula
  desc "Coordination service for coding agents across harnesses and machines"
  homepage "https://theor.net/projects/relay"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/theoryzhenkov/repo.relay/releases/download/v0.6.1/relay-v0.6.1-aarch64-apple-darwin.tar.gz"
      sha256 "55c15de10493c1c0c76899f91aad5a9eed11ae3bf3b5c55f9d58ca5091747492"
    end
    on_intel do
      url "https://github.com/theoryzhenkov/repo.relay/releases/download/v0.6.1/relay-v0.6.1-x86_64-apple-darwin.tar.gz"
      sha256 "d5a3f4eb91b535720683e26c3954d1e8aafd3da56284cea659f7019e03e8297f"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/theoryzhenkov/repo.relay/releases/download/v0.6.1/relay-v0.6.1-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "e89a8ba9fb8607a11d3ceff72c63a247f1c79fd7190889524a45d8a513d7c79f"
    end
    on_intel do
      url "https://github.com/theoryzhenkov/repo.relay/releases/download/v0.6.1/relay-v0.6.1-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "ca7d0d1d798a40465f11cb1dd6bc427857e28dc8b8f9b50f47a85d7f3e2c55a8"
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
