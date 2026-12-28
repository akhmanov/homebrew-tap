class Noxlet < Formula
  desc "Orchestrate local teams of AI workers from the terminal"
  homepage "https://github.com/akhmanov/noxlet"
  license "MIT"
  head "https://github.com/akhmanov/noxlet.git", branch: "main"

  depends_on "rust" => :build

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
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
