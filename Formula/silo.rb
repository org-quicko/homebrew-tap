# GENERATED from packaging/homebrew/silo.rb.tmpl by tools/render-formula.ts.
# Edit the template in org-quicko/silo, not this file: the release workflow
# overwrites it on every tag.
class Silo < Formula
  desc "Minimal, self-hostable headless CMS with JSON Schema collections"
  homepage "https://github.com/org-quicko/silo"
  version "1.8.0"
  license "AGPL-3.0-only"

  on_macos do
    on_arm do
      url "https://github.com/org-quicko/silo/releases/download/v1.8.0/silo-1.8.0-darwin-arm64.tar.gz"
      sha256 "049cbf2a8044013cd419b49dd89378b96f7147f10cdb87e0c23a976bc516dc4f"
    end
    on_intel do
      url "https://github.com/org-quicko/silo/releases/download/v1.8.0/silo-1.8.0-darwin-x64.tar.gz"
      sha256 "ad08454f5648d9125b6c58f24ab7e0abe91058ea3923fc8b818fb32137a0636c"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/org-quicko/silo/releases/download/v1.8.0/silo-1.8.0-linux-arm64.tar.gz"
      sha256 "2670282c65071fd640ef4be305f4b4eb49e74995073f26bc2ca0434e0d07c899"
    end
    on_intel do
      url "https://github.com/org-quicko/silo/releases/download/v1.8.0/silo-1.8.0-linux-x64.tar.gz"
      sha256 "54fc14e685bcc496d90772bc90e35d5771b47c66083a01b05171b1229f46f456"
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
