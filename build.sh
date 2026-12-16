#!/usr/bin/env bash

set -euxo pipefail

PARAMS=

if command -v podman >/dev/null 2>&1
then
  CMD=podman
  export BUILDAH_FORMAT=docker
  PARAMS="--jobs 2"
fi

if command -v docker >/dev/null 2>&1
then
  CMD=docker
  PARAMS=
fi

rm -rf results build
# 跳过 test-output：它依赖 documentserver 大镜像（ghcr.io/euro-office/documentserver:v9.3.2）
# 如需跑对照测试再取消下一行注释
# $CMD build $PARAMS --target test-output -o results .
# 通过代理访问 GitHub（容器内网 192.168.0.214:10808）
PROXY_ARGS="--build-arg HTTP_PROXY=http://192.168.0.214:10808 --build-arg HTTPS_PROXY=http://192.168.0.214:10808 --build-arg http_proxy=http://192.168.0.214:10808 --build-arg https_proxy=http://192.168.0.214:10808"
$CMD build $PARAMS $PROXY_ARGS --target output -o build .
