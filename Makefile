.PHONY: all check test
all:
	python3 tools/build.py
check:
	python3 tools/build.py --check
test: check
	python3 tests/check.py
