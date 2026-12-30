# GENERATED from packaging/homebrew/silo.rb.tmpl by tools/render-formula.ts.
# Edit the template in org-quicko/silo, not this file: the release workflow
# overwrites it on every tag.
class Silo < Formula
  desc "Minimal, self-hostable headless CMS with JSON Schema collections"
  homepage "https://github.com/org-quicko/silo"
  version "1.9.1"
  license "AGPL-3.0-only"

  on_macos do
    on_arm do
      url "https://github.com/org-quicko/silo/releases/download/v1.9.1/silo-1.9.1-darwin-arm64.tar.gz"
      sha256 "e3585277dc22edaae44abd8a4027b5ff911d641b0f96b9e4e376d1ea356f385e"
    end
    on_intel do
      url "https://github.com/org-quicko/silo/releases/download/v1.9.1/silo-1.9.1-darwin-x64.tar.gz"
      sha256 "7de915bdc058ecb62dd5f4b6ba022e4002f1a4dfb4e27c33aadd85cbd207207e"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/org-quicko/silo/releases/download/v1.9.1/silo-1.9.1-linux-arm64.tar.gz"
      sha256 "4f64d791b1186205315860fbf4785ea711d5f449f218e961f2bb6821b60fcdd3"
    end
    on_intel do
      url "https://github.com/org-quicko/silo/releases/download/v1.9.1/silo-1.9.1-linux-x64.tar.gz"
      sha256 "984d0a51648c45a6a6bce21ba028e309fc795cb337bb8a582b20b62d5df9e6b7"
    end
  end

  livecheck do
    url :homepage
    strategy :github_latest
  end

  def install
    bin.install "silo"
  end

  # `brew services` starts silo with an explicit data directory, because the
  # default is `./silo_data` relative to the working directory and a service has
  # no meaningful one. Everything a run produces — database, media, log — then
  # lives under Homebrew's prefix instead of wherever the user last stood.
  def post_install
    (var/"silo").mkpath
    (var/"log").mkpath
  end

  service do
    run [opt_bin/"silo", "serve", "--data", var/"silo", "--log-file", var/"log/silo.log"]
    keep_alive true
    working_dir var/"silo"
    log_path var/"log/silo.log"
    error_log_path var/"log/silo.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/silo version")

    # Offline, and it exercises the parts a broken build breaks first: argv
    # parsing, the config writer, and the filesystem.
    system bin/"silo", "init", "--config", testpath/"silo.toml"
    assert_path_exists testpath/"silo.toml"
  end
end
