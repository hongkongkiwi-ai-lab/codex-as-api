# syntax=docker/dockerfile:1

FROM rust:1.95-bookworm AS builder
RUN apt-get update \
 && apt-get install -y --no-install-recommends pkg-config libssl-dev \
 && rm -rf /var/lib/apt/lists/*
WORKDIR /build
COPY rust/Cargo.toml rust/Cargo.lock ./rust/
COPY rust/src ./rust/src
COPY config ./config
RUN cargo build --release --locked --manifest-path rust/Cargo.toml --bin codex-as-api

FROM debian:bookworm-slim
RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates libssl3 \
 && rm -rf /var/lib/apt/lists/* \
 && useradd --system --uid 10001 --home-dir /data --create-home codex
COPY --from=builder /build/rust/target/release/codex-as-api /usr/local/bin/codex-as-api
USER codex
ENV CODEX_AS_API_HOST=0.0.0.0 \
    CODEX_AS_API_PORT=18080 \
    CODEX_AS_API_HOME=/data
EXPOSE 18080
VOLUME ["/data"]
ENTRYPOINT ["codex-as-api"]
