#!/bin/sh
set -eu

if [ "$#" -lt 1 ] || [ "$#" -gt 2 ]; then
    printf 'Usage: %s <owner/repo> [github-token]\n' "${0##*/}" >&2
    exit 2
fi

repo=$1

case "$repo" in
    Jovanny02/resume-site)
        site_dir=/var/www/resume-site
        ;;
    Jovanny02/hollister-massage-website)
        site_dir=/var/www/hollister-massage-website
        ;;
    *)
        printf 'Unsupported repository: %s\n' "$repo" >&2
        exit 2
        ;;
esac

printf 'Starting deployment for %s\n' "$repo"

docker run \
    --rm \
    --init \
    --pull=never \
    --mount "type=bind,source=$site_dir,target=$site_dir" \
    website-deploy:local \
    "$@"

printf 'Completed deployment for %s\n' "$repo"

