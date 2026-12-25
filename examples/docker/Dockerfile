# Your own Foya image from a signed release, for a registry of your own or to add files. The
# published image (ghcr.io/conquext/foya) is built the same way; use it as is unless you need
# your own. The download is checked against the release's signed SHA256SUMS before it's used.
#
#   docker build --build-arg VERSION=0.1.0 -t registry.example/foya:0.1.0 .
#   docker buildx build --platform linux/amd64,linux/arm64 --build-arg VERSION=0.1.0 \
#     -t registry.example/foya:0.1.0 --push .
FROM alpine:3.21 AS fetch
ARG VERSION
ARG TARGETARCH
# Foya's release signing key (README.md).
ARG MINISIGN_KEY=RWRHcFs9KKyCcInk3ayD/XF8nxcNOnv5H9N19DxwgYdb9SsHtuxwZrjo
RUN test -n "$VERSION" || { echo "--build-arg VERSION=<x.y.z> is required"; exit 1; }
RUN apk add --no-cache curl minisign
WORKDIR /dl
RUN set -eu; \
    case "${TARGETARCH:-amd64}" in amd64) arch=x86_64 ;; arm64) arch=aarch64 ;; \
      *) echo "no build for $TARGETARCH"; exit 1 ;; esac; \
    base="https://github.com/conquext/foya-releases/releases/download/v$VERSION"; \
    for f in SHA256SUMS SHA256SUMS.minisig "foya-$VERSION-$arch-linux-musl" "foya-mail-$VERSION-$arch-linux-musl"; do \
      curl -fsSLO "$base/$f"; \
    done; \
    minisign -Vm SHA256SUMS -P "$MINISIGN_KEY"; \
    grep -E "  foya(-mail)?-$VERSION-$arch-linux-musl\$" SHA256SUMS > want; \
    [ "$(wc -l < want)" -eq 2 ] || { echo "SHA256SUMS doesn't list both binaries"; exit 1; }; \
    sha256sum -c want; \
    install -m 0755 "foya-$VERSION-$arch-linux-musl" /foya; \
    install -m 0755 "foya-mail-$VERSION-$arch-linux-musl" /foya-mail; \
    mkdir -p /data/blobs

FROM gcr.io/distroless/static-debian12:nonroot
COPY --from=fetch /foya /foya
COPY --from=fetch /foya-mail /foya-mail
# /data owned by nonroot (65532), so a new volume starts with that owner.
COPY --from=fetch --chown=65532:65532 /data /data
ENV FOYA_MODE=selfhost \
    FOYA_HTTP_ADDR=0.0.0.0:8080 \
    FOYA_HTTPS_ADDR=0.0.0.0:8443 \
    DATABASE_URL=sqlite:///data/foya.db \
    FOYA_BLOB_DIR=/data/blobs \
    FOYA_SMTP_ADDR=0.0.0.0:2525 \
    FOYA_SUBMISSION_ADDR=0.0.0.0:2587 \
    FOYA_SUBMISSIONS_ADDR=0.0.0.0:2465 \
    FOYA_IMAP_ADDR=0.0.0.0:2993 \
    FOYA_LOG_FORMAT=json
VOLUME ["/data"]
EXPOSE 8080 8443 2525 2587 2465 2993
USER nonroot:nonroot
# The mail server alone: --entrypoint /foya-mail.
ENTRYPOINT ["/foya"]
CMD ["serve"]
