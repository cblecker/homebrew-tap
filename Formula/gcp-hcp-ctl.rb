class GcpHcpCtl < Formula
  desc "CLI for managing GCP Hosted Control Plane clusters"
  homepage "https://github.com/openshift-online/gcp-hcp-ctl/"
  url "https://github.com/openshift-online/gcp-hcp-ctl.git",
      tag:      "v0.0.12",
      revision: "c663207970572f44248ac947ac51bff2749ae0d0"
  license "Apache-2.0"
  head "https://github.com/openshift-online/gcp-hcp-ctl.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  depends_on "go" => :build

  def install
    pkg = "github.com/openshift-online/gcp-hcp-ctl/pkg/cli"
    ldflags = %W[
      -s -w
      -X #{pkg}.version=#{version}
      -X #{pkg}.commit=#{Utils.git_short_head}
      -X #{pkg}.date=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:, output: bin/"osd"), "./cmd/osd"
    system "go", "build", *std_go_args(ldflags:, output: bin/"osd-ops"), "./cmd/ops"
    # Kubeconfigs written by older releases exec gcphcpctl until the user re-runs `osd cluster login`
    bin.install_symlink "osd" => "gcphcpctl"
    generate_completions_from_executable(bin/"osd", "completion")
    generate_completions_from_executable(bin/"osd-ops", "completion")
  end

  test do
    assert_match "osd #{version}", shell_output("#{bin}/osd version")
    assert_match "osd #{version}", shell_output("#{bin}/gcphcpctl version")
    assert_match "osd-ops", shell_output("#{bin}/osd-ops --help")
  end
end
