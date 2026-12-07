FROM node:24-bookworm-slim

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates git rsync util-linux \
    && rm -rf /var/lib/apt/lists/*

COPY --chmod=0755 deploy.sh /usr/local/bin/deploy-site

ENTRYPOINT ["/usr/local/bin/deploy-site"]
