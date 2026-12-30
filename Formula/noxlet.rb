class Noxlet < Formula
  desc "Orchestrate local teams of AI workers from the terminal"
  homepage "https://github.com/akhmanov/noxlet"
  license "MIT"

  stable do
    version "0.3.0"
    base = "https://github.com/akhmanov/noxlet/releases/download/v#{version}/noxlet-#{version}"

    on_macos do
      depends_on arch: :arm64
      url "#{base}-aarch64-apple-darwin.tar.gz"
      sha256 "54a2f08f80141390fb72ff75622e9eb3d2a05cc843e2271f15566fec02cb5eed"
    end

    on_linux do
      on_arm do
        url "#{base}-aarch64-alpine-linux-musl.tar.gz"
        sha256 "ea0ed41659c9af69ff6575e32ae99f0837b00a012c8b469e8e55e7b8d42ddfe5"
      end

      on_intel do
        url "#{base}-x86_64-alpine-linux-musl.tar.gz"
        sha256 "41405e0f0a5ffc9af3053bc7109f984707657291c1da92d5f7739083fc16f914"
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
