# shortcuts; assumes the venv is active (see README)
PYTHON ?= python

demo:
	./demo.sh

demo-fast:
	./demo.sh --fast

test:
	PYTHONPATH=src $(PYTHON) -m pytest

.PHONY: demo demo-fast test
