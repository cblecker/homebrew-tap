class Osd < Formula
  desc "CLI for managing GCP Hosted Control Plane clusters"
  homepage "https://github.com/openshift-online/gcp-hcp-ctl/"
  url "https://github.com/openshift-online/gcp-hcp-ctl.git",
      tag:      "v1.0.1",
      revision: "8057042e8c10e9f62ae464a9aa07ae75a5d3ff64"
  license "Apache-2.0"
  head "https://github.com/openshift-online/gcp-hcp-ctl.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  depends_on "go" => :build

  def install
    ENV["CGO_ENABLED"] = "0"
    pkg = "github.com/openshift-online/gcp-hcp-ctl/pkg/cli"
    # pkg/update.ReleaseBuild stays unset so osd neither self-updates nor warns about new releases
    ldflags = %W[
      -X #{pkg}.version=v#{version}
      -X #{pkg}.commit=#{Utils.git_short_head}
      -X #{pkg}.date=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:, output: bin/"osd"), "./cmd/osd"
    system "go", "build", *std_go_args(ldflags:, output: bin/"osd-ops"), "./cmd/ops"
    generate_completions_from_executable(bin/"osd", "completion")
  end

  test do
    assert_match "osd v#{version}", shell_output("#{bin}/osd version")
    assert_match "osd-ops", shell_output("#{bin}/osd-ops --help")
  end
end
