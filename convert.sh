#!/usr/bin/env bash
# Downloads Unsloth's Q8_0 of Qwen4-35B-A3B and converts it to models/Qwen4-35B-A3B-icu-*.gguf
set -euo pipefail

cd "$(dirname "$0")"
src=models/src
mkdir -p "$src"

get() {
  [ -e "$src/$2" ] && return
  curl -fL -C - -o "$src/$2.part" "https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/main/$1"
  mv "$src/$2.part" "$src/$2"
}

get imatrix_unsloth.gguf_file imatrix.gguf
get Q8_0/Qwen4-35B-A3B-Q8_0-00001-of-00002.gguf in-00001-of-00002.gguf
get Q8_0/Qwen4-35B-A3B-Q8_0-00002-of-00002.gguf in-00002-of-00002.gguf

# experts are Q4_K, embeddings and n-gram table stay Q8_0, the rest is Q5_K
bin/llama-quantize --pure --allow-requantize --keep-split --imatrix "$src/imatrix.gguf" \
  --token-embedding-type q8_0 \
  --tensor-type 'ffn_(gate|up|down)_exps=q4_k' \
  "$src/in-00001-of-00002.gguf" models/Qwen4-35B-A3B-icu Q5_K

echo "done, you can delete $src now"
