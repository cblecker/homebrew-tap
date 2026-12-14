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
    system "go", "build", *std_go_args(ldflags:, output: bin/"gcphcpctl"), "./cmd/gcphcpctl"
    generate_completions_from_executable(bin/"gcphcpctl", "completion")
  end

  test do
    assert_match "gcphcpctl #{version}", shell_output("#{bin}/gcphcpctl version")
  end
end
