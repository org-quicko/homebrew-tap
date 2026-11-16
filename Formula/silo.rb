# GENERATED from packaging/homebrew/silo.rb.tmpl by tools/render-formula.ts.
# Edit the template in org-quicko/silo, not this file: the release workflow
# overwrites it on every tag.
class Silo < Formula
  desc "Minimal, self-hostable headless CMS with JSON Schema collections"
  homepage "https://github.com/org-quicko/silo"
  version "1.6.3"
  license "AGPL-3.0-only"

  on_macos do
    on_arm do
      url "https://github.com/org-quicko/silo/releases/download/v1.6.3/silo-1.6.3-darwin-arm64.tar.gz"
      sha256 "b3a89800c01f68b0af8f148b6ec6346867e31ec317cda19354a2f5f17c9f34f3"
    end
    on_intel do
      url "https://github.com/org-quicko/silo/releases/download/v1.6.3/silo-1.6.3-darwin-x64.tar.gz"
      sha256 "c9a2dee802bd8d143d2c8b97d21916c61ca3ac634916bd737beb3dd1b229823c"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/org-quicko/silo/releases/download/v1.6.3/silo-1.6.3-linux-arm64.tar.gz"
      sha256 "4a4939d0bc59f14a7f66c588af43ffec0bdb65be073ca291e6ee1dad714f62d8"
    end
    on_intel do
      url "https://github.com/org-quicko/silo/releases/download/v1.6.3/silo-1.6.3-linux-x64.tar.gz"
      sha256 "50ce720122fbda56ecc9957b3aee325a3bc0c17597bef6639c6631ce70192972"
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
