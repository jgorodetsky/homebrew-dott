class Dott < Formula
  desc "Fuzzy picker for your dotfiles: what is fine, what needs you, and the fixes"
  homepage "https://github.com/jgorodetsky/dott"
  url "https://github.com/jgorodetsky/dott/archive/refs/tags/v0.4.0.tar.gz"
  sha256 "46ce853c767554f9d8ec869654a29b0d0d1a24da746ed8cf1afc6cff27cb5018"
  license "MIT"
  head "https://github.com/jgorodetsky/dott.git", branch: "main"

  depends_on "go" => :build

  def install
    system "go", "build", *std_go_args(ldflags: "-s -w -X main.version=#{version}"), "./cmd/dott"
  end

  test do
    assert_match "dott #{version}", shell_output("#{bin}/dott --version")
    (testpath/"repo/hello").write "hi\n"
    (testpath/"repo/dott.toml").write <<~TOML
      schema = 1

      [[item]]
      id = "hello"
      kind = "link"
      link = "~/.hello"
      to = "hello"
    TOML
    ENV["HOME"] = testpath
    ENV["DOTT_REPO"] = testpath/"repo"
    assert_match '"state": "drift"', shell_output("#{bin}/dott --json")
    refute_path_exists testpath/".hello"
  end
end
