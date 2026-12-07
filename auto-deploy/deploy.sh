#!/bin/sh
set -eu

if [ "$#" -lt 1 ] || [ "$#" -gt 2 ]; then
    printf 'Usage: %s <owner/repo> [github-token]\n' "${0##*/}" >&2
    exit 2
fi

repo=$1
case "$repo" in
    Jovanny02/resume-site)
        repo_url=https://github.com/Jovanny02/resume-site.git
        site_dir=/var/www/resume-site
        build_dir=dist
        ;;
    Jovanny02/hollister-massage-website)
        repo_url=https://github.com/Jovanny02/hollister-massage-website.git
        site_dir=/var/www/hollister-massage-website
        build_dir=build/client
        ;;
    *)
        printf 'Unsupported repository: %s\n' "$repo" >&2
        exit 2
        ;;
esac

if ! mountpoint -q "$site_dir"; then
    printf 'Bind-mount the host site directory at %s for %s.\n' "$site_dir" "$repo" >&2
    exit 1
fi

# Lock the shared directory before fetching so overlapping runs deploy in sequence.
exec 9< "$site_dir"
flock --exclusive 9

work_dir=$(mktemp -d)
trap 'rm -rf -- "$work_dir"' EXIT

# Pass the positional token only to Git and its GitHub credential helper.
unset GITHUB_TOKEN
GIT_TERMINAL_PROMPT=0 GITHUB_TOKEN="${2:-}" git \
    -c credential.https://github.com.username=jovanny02 \
    -c 'credential.https://github.com.helper=!github_token() {
        if [ "$1" = get ] && [ -n "${GITHUB_TOKEN:-}" ]; then
            printf "password=%s\n" "$GITHUB_TOKEN"
        fi
    }; github_token' \
    clone --depth 1 --single-branch --branch main "$repo_url" "$work_dir/source"

cd "$work_dir/source"
revision=$(git rev-parse HEAD)

chown -hR node:node "$work_dir"
runuser -u node -- npm ci --include=dev 9<&-
runuser -u node -- npm run build 9<&-

if [ ! -s "$build_dir/index.html" ]; then
    printf 'Build did not produce %s/index.html. Deployment stopped.\n' "$build_dir" >&2
    exit 1
fi

# Copy only the built site and remove files left over from earlier deployments.
rsync -rtpog --checksum --delay-updates --delete-delay \
    --chown=1000:1000 --chmod=D755,F644 "$build_dir/" "$site_dir/"

printf 'Deployed %s at %s to %s.\n' "$repo" "$revision" "$site_dir"
