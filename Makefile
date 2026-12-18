MODEL := models/Qwen4-35B-A3B-icu-00001-of-00002.gguf

.PHONY: build model run
.DELETE_ON_ERROR:

build:
	./build.sh

model: $(MODEL)

run: bin/llama-server $(MODEL)
	bin/llama-server -m $(MODEL) -c 100000 -np 1 --jinja \
	  -ngl 999 -fa on -bs -ub 1024 --spec-type draft-mtp --spec-draft-n-max 1 \
	  -ot per_layer_token_embd=CPU --load-mode mmap --lazy-mode on $(ARGS)

bin/llama-server:
	./build.sh

$(MODEL): | bin/llama-server
	./convert.sh
