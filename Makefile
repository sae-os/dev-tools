.PHONY: check lint
check: lint
	mess --help >/dev/null
	yolo --help >/dev/null
	goose --help >/dev/null
	ratconf --help >/dev/null
ifeq ($(shell uname -m),x86_64)
	drama --help >/dev/null
endif

lint:
	reuse lint
