FROM debian:12-slim
ARG ZIG_VERSION=0.17.1
RUN apt-get update && apt-get install -y --no-install-recommends curl ca-certificates xz-utils git \
 && curl -fsSL https://ziglang.org/download/${ZIG_VERSION}/zig-x86_64-linux-${ZIG_VERSION}.tar.xz | tar -xJ -C /opt \
 && ln -s /opt/zig-x86_64-linux-${ZIG_VERSION}/zig /usr/local/bin/zig \
 && rm -rf /var/lib/apt/lists/*
