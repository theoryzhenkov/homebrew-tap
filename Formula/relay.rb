class Relay < Formula
  desc "Coordination service for coding agents across harnesses and machines"
  homepage "https://theor.net/projects/relay"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/theoryzhenkov/repo.relay/releases/download/v0.5.0/relay-v0.5.0-aarch64-apple-darwin.tar.gz"
      sha256 "0080b3ff9f5e1d6467663fa7dc7baf7ea473afb0387b5deb4e4080632171c76c"
    end
    on_intel do
      url "https://github.com/theoryzhenkov/repo.relay/releases/download/v0.5.0/relay-v0.5.0-x86_64-apple-darwin.tar.gz"
      sha256 "faeefcf2d0cfc27053ea3c00c7e2211267b1b2eb03e6c37dbf564fc09ea644cc"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/theoryzhenkov/repo.relay/releases/download/v0.5.0/relay-v0.5.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "d567a8a0aad2a81a6a97a3a51c62d25521c80e45f81dd60a17f2a993ba5d9b02"
    end
    on_intel do
      url "https://github.com/theoryzhenkov/repo.relay/releases/download/v0.5.0/relay-v0.5.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "351c336ef26e110018edbdbb0a47a25991bc627d1e0fdce657324988ea2b73d7"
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
