# syntax=docker/dockerfile:1.7

ARG RUST_IMAGE=rust:1.100.1-bookworm

FROM ${RUST_IMAGE} AS builder

ARG OODLE_RELEASE=2026-06-04-1357
ARG OODLE_ASSET=clang-x64-release.zip
ARG OODLE_SHA256=6f1faacc3064c4db4e3cd772cd9ae6ef29d65df3f36744d59555e2b8b44bb3a4

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        clang \
        cmake \
        curl \
        unzip \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /build

RUN curl --fail --location --silent --show-error \
        --output /tmp/oodle.zip \
        "https://github.com/WorkingRobot/OodleUE/releases/download/${OODLE_RELEASE}/${OODLE_ASSET}" \
    && echo "${OODLE_SHA256}  /tmp/oodle.zip" | sha256sum --check --strict \
    && unzip -q /tmp/oodle.zip -d /tmp/oodle \
    && install -D -m 0755 /tmp/oodle/lib/liboodle-network-shared.so \
        /build/oodle/liboodle-network-shared.so \
    && rm -rf /tmp/oodle /tmp/oodle.zip

COPY . .

# Game data is not available at build time; CI=1 makes Kawari skip the
# tests that need it, matching upstream's own CI.
RUN CI=1 cargo test --locked
RUN cargo build --locked --release --features oodle

FROM debian:bookworm-slim AS runtime

LABEL org.opencontainers.image.title="Kawari" \
      org.opencontainers.image.description="Local Docker deployment of Kawari for FFXIV 7.58h1" \
      org.opencontainers.image.source="https://github.com/anikatoblue/Kawari" \
      org.opencontainers.image.version="7.58.1"

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        tini \
    && rm -rf /var/lib/apt/lists/* \
    && groupadd --gid 10001 kawari \
    && useradd --uid 10001 --gid 10001 --home-dir /var/lib/kawari \
        --no-create-home --shell /usr/sbin/nologin kawari \
    && install -d -o kawari -g kawari /opt/kawari /var/lib/kawari

COPY --from=builder --chown=kawari:kawari /build/target/release/kawari-admin /opt/kawari/
COPY --from=builder --chown=kawari:kawari /build/target/release/kawari-frontier /opt/kawari/
COPY --from=builder --chown=kawari:kawari /build/target/release/kawari-lobby /opt/kawari/
COPY --from=builder --chown=kawari:kawari /build/target/release/kawari-login /opt/kawari/
COPY --from=builder --chown=kawari:kawari /build/target/release/kawari-navimesh /opt/kawari/
COPY --from=builder --chown=kawari:kawari /build/target/release/kawari-patch /opt/kawari/
COPY --from=builder --chown=kawari:kawari /build/target/release/kawari-run /opt/kawari/
COPY --from=builder --chown=kawari:kawari /build/target/release/kawari-web /opt/kawari/
COPY --from=builder --chown=kawari:kawari /build/target/release/kawari-world /opt/kawari/
COPY --from=builder --chown=kawari:kawari /build/resources /opt/kawari/resources
COPY --from=builder --chown=kawari:kawari /build/oodle/liboodle-network-shared.so /opt/kawari/
COPY --chown=kawari:kawari docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh

RUN chmod 0755 /usr/local/bin/docker-entrypoint.sh /opt/kawari/kawari-*

USER kawari:kawari
WORKDIR /var/lib/kawari

EXPOSE 21057 21058 21059 21060 21061 21062 21063 21064

ENTRYPOINT ["/usr/bin/tini", "--", "/usr/local/bin/docker-entrypoint.sh"]
