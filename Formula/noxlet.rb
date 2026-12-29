class Noxlet < Formula
  desc "Orchestrate local teams of AI workers from the terminal"
  homepage "https://github.com/akhmanov/noxlet"
  license "MIT"

  stable do
    version "0.2.0"
    base = "https://github.com/akhmanov/noxlet/releases/download/v#{version}/noxlet-#{version}"

    on_macos do
      depends_on arch: :arm64
      url "#{base}-aarch64-apple-darwin.tar.gz"
      sha256 "a690b68c2da2489ea4cc9d146a7c96de60cfb65c306c69d66d64da805aacd919"
    end

    on_linux do
      on_arm do
        url "#{base}-aarch64-alpine-linux-musl.tar.gz"
        sha256 "2ab6873d9df28b593bdceab59682213c641d7c8db0428e869c8944ae2e97ad88"
      end

      on_intel do
        url "#{base}-x86_64-alpine-linux-musl.tar.gz"
        sha256 "653b7c1cc67b1282ae701917f502173c6ba013295e9fd5168c9a0f485df19ee2"
      end
    end
  end

  head do
    url "https://github.com/akhmanov/noxlet.git", branch: "main"
    depends_on "rust" => :build
  end

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args if build.head?
  end

  def install
    if build.head?
      system "cargo", "install", *std_cargo_args
    else
      bin.install "noxlet"
      doc.install "LICENSE", "THIRD-PARTY.txt", "INSTALL.md"
    end
  end

  test do
    ENV["NOXLET_HOME"] = testpath/"state"
    assert_match "Noxlet operator guide", shell_output("#{bin}/noxlet guide")
    (testpath/"noxlet.yaml").write "team: {writer: {instructions: Draft an invitation}}\n"
    system bin/"noxlet", "task", "Announce the book swap"
    task = JSON.parse(shell_output("#{bin}/noxlet task show t1 --json"))
    assert_equal "writer", task.fetch("member")
    assert_equal "queued", task.fetch("state")
  end
end
