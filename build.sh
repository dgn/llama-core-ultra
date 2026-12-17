#!/usr/bin/env bash
# Checks out llama.cpp in /tmp, applies patches/ and copies the binaries to bin/
set -euo pipefail

commit=77d428cd108ce44220489bd8539ee296d18db498
src=/tmp/llama-core-ultra
here=$(cd "$(dirname "$0")" && pwd)

git init -q "$src"
cd "$src"
git fetch -q --depth 1 https://github.com/ggml-org/llama.cpp "$commit"
git checkout -qf FETCH_HEAD
git clean -fdq
git apply "$here"/patches/*.patch

cmake -B build -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=OFF -DGGML_VULKAN=ON -DLLAMA_BUILD_TESTS=OFF
cmake --build build -j"$(nproc)" --target llama-server llama-cli llama-bench llama-quantize

mkdir -p "$here/bin"
cp build/bin/llama-{server,cli,bench,quantize} "$here/bin/"
echo "done, binaries are in $here/bin"
