# llama-core-ultra

llama.cpp with a few patches to run Qwen4-35B-A3B faster on Intel Core Ultra (Meteor Lake) laptops with the built-in Arc GPU. I use it with a coding agent on a Core Ultra 7 165H. It also works on a Core Ultra 7 265H (Arrow Lake), at about the same speed.

This started with the work of [Francesco Bianco](https://github.com/francescobianco), see [yoga-ai](https://github.com/francescobianco/yoga-ai) for the originals and his very detailed notes. Two patches are his (0002, 0003), rebased onto a newer llama.cpp. The logits read (0001) and the prefill kernel (0004) are based on his, the rest is new.

## Build

On Fedora:

```sh
sudo dnf install git cmake gcc-c++ vulkan-headers vulkan-loader-devel spirv-headers-devel
make build
```

This builds in `/tmp/llama-core-ultra` and copies the binaries to `bin/`.

## Get the model

```sh
make model
```

This downloads Unsloth's Q8_0 (60 GB) and converts it to a mix of Q4_K and Q5_K. The layout is based on the one from yoga-ai as well. Token embeddings and the n-gram table stay at Q8_0. You need about 105 GB of free disk space, 60 GB of that can be deleted afterwards. The conversion takes 6 minutes on my machine.

## Run

```sh
make run
```

This starts `llama-server` on port 8080. Use `ARGS` to change or add flags, e.g. `make run ARGS="-c 32768"`.

It uses 1 draft token for MTP, more didn't make it faster. The n-gram table (the second GGUF file) stays on disk instead of in memory.

## Is it faster?

On my 165H, before is stock llama.cpp with the same model:

| | before | after |
|---|---|---|
| generation, with tools | 12 t/s | 25 t/s |
| prefill at 8k context | 156 t/s | 300 t/s |
| reading 77 new tokens at 10k context | 2.2 s | 0.8 s |
