#!/usr/bin/env bash
# Keep preview tools inside the checkout; never install into system directories.
set -euo pipefail
site_root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$site_root"
export GEM_HOME="${WEBSITE_GEM_HOME:-$site_root/vendor/gems}"
export GEM_PATH="$GEM_HOME"
export GEM_SPEC_CACHE="$site_root/vendor/gem-spec-cache"
export BUNDLE_USER_HOME="$site_root/vendor/bundle-user"
export BUNDLE_GEMFILE="$site_root/Gemfile"
mkdir -p "$GEM_HOME" "$GEM_SPEC_CACHE" "$BUNDLE_USER_HOME"
if [[ ! -x "$GEM_HOME/bin/bundle" ]]; then
  gem install bundler --version 2.4.22 --no-document --install-dir "$GEM_HOME"
fi
"$GEM_HOME/bin/bundle" install
if [[ "${1:-}" == "--build" ]]; then
  exec "$GEM_HOME/bin/bundle" exec jekyll build --strict_front_matter
fi
exec "$GEM_HOME/bin/bundle" exec jekyll serve --host 127.0.0.1 --port "${WEBSITE_PORT:-4000}"
