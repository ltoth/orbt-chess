#!/bin/sh
# Uploads website/public to Cloudflare Pages (project "orbtchess").
#   website/deploy.sh production  orbtchess.org, from committed files only
#   website/deploy.sh preview     a preview URL (preview.orbtchess.pages.dev), production untouched
# First time: see website/README.md (wrangler login, create the project).
set -eu

# One exact wrangler, not whatever version 4 is today. To move it: read its release notes, change
# the number here and in README.md.
wrangler=wrangler@4.177.0

cd "$(dirname "$0")"
case "${1:-}" in
    production)
        branch=main
        # Production is what a commit holds: a file edited or left behind here is not uploaded.
        if [ -n "$(git status --porcelain -- .)" ]; then
            echo "website/ has changes that are not committed; commit them, or deploy a preview:" >&2
            git status --short -- . >&2
            exit 1
        fi
        dirty=false
        ;;
    preview)
        branch=preview
        dirty=true
        ;;
    *)
        echo "usage: website/deploy.sh production|preview" >&2
        exit 2
        ;;
esac

npx --yes "$wrangler" pages deploy public \
    --project-name=orbtchess \
    --branch="$branch" \
    --commit-hash="$(git rev-parse HEAD)" \
    --commit-dirty="$dirty"
