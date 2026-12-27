class Relay < Formula
  desc "Coordination service for coding agents across harnesses and machines"
  homepage "https://theor.net/projects/relay"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/theoryzhenkov/repo.relay/releases/download/v0.4.0/relay-v0.4.0-aarch64-apple-darwin.tar.gz"
      sha256 "04fae04d99e5657275cb97079785c1e141110cd7e74476ac281a6e43eeab8285"
    end
    on_intel do
      url "https://github.com/theoryzhenkov/repo.relay/releases/download/v0.4.0/relay-v0.4.0-x86_64-apple-darwin.tar.gz"
      sha256 "d477a8beec1de90795fcc4449d8b27a5dbcf440b9d574862ca4350a3e632174d"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/theoryzhenkov/repo.relay/releases/download/v0.4.0/relay-v0.4.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "512dbb09505b7f1c92ae00beb0c2e277406ff98977866a36bcb9da51ab9022a2"
    end
    on_intel do
      url "https://github.com/theoryzhenkov/repo.relay/releases/download/v0.4.0/relay-v0.4.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "6251017bb3dee40d530b1deaf98b586d86ac2554ffe2b2d51ed7bb5b6a4bfb24"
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
