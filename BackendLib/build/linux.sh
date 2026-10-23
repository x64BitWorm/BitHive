#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

GOARCH="${1:-amd64}"
mkdir -p out

CGO_ENABLED=1 \
GOOS=linux \
GOARCH="$GOARCH" \
CC=musl-gcc \
    go build \
        -trimpath \
        -tags "netgo osusergo sqlite_omit_load_extension" \
        -ldflags="-s -w -linkmode external -extldflags '-static'" \
        -o "build/out/hivetool-$GOARCH" \
        ./cmd/daemontool

echo "Built: hivetool-$GOARCH"
