class Relay < Formula
  desc "Coordination service for coding agents across harnesses and machines"
  homepage "https://theor.net/projects/relay"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/theoryzhenkov/repo.relay/releases/download/v0.3.0/relay-v0.3.0-aarch64-apple-darwin.tar.gz"
      sha256 "d8228a2111d9db669b921e33bec84d7c10b22469a9660db85fb472c51ce0659e"
    end
    on_intel do
      url "https://github.com/theoryzhenkov/repo.relay/releases/download/v0.3.0/relay-v0.3.0-x86_64-apple-darwin.tar.gz"
      sha256 "94cdccb5b0b5baf9a6e9e5f39605783bf969d59fe083106bcb104ba78a79f75f"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/theoryzhenkov/repo.relay/releases/download/v0.3.0/relay-v0.3.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "ae136ed1bdbb3b7b40d98e8f0dacbecbcef6b83b0e31fa58f0bdca3421c9605f"
    end
    on_intel do
      url "https://github.com/theoryzhenkov/repo.relay/releases/download/v0.3.0/relay-v0.3.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "e8a89d5bf1f8ee10889afc7f5df6556cf6bac6957fcfeb67118e9d866a0d1a21"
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
