class Noxlet < Formula
  desc "Orchestrate local teams of AI workers from the terminal"
  homepage "https://github.com/akhmanov/noxlet"
  license "MIT"

  stable do
    version "0.1.0"
    base = "https://github.com/akhmanov/noxlet/releases/download/v#{version}/noxlet-#{version}"

    on_macos do
      depends_on arch: :arm64
      url "#{base}-aarch64-apple-darwin.tar.gz"
      sha256 "06d60a561ba7aa989ec0278243ef5f7b1bd5dfa0bf1027131b83000b868e09ce"
    end

    on_linux do
      on_arm do
        url "#{base}-aarch64-alpine-linux-musl.tar.gz"
        sha256 "29c64d5a0e02346fa000932108c6d7a46dd9927cf41bb7cce56af9906556b808"
      end

      on_intel do
        url "#{base}-x86_64-alpine-linux-musl.tar.gz"
        sha256 "36f62aa744306c63087c219387deaf7e8de2d16b467c4d59782bdcaad3b9d505"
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
