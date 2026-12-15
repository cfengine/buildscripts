# default environment values for the build target
# set them with export or include in the command line like:
# PROJECT=community BUILD_TYPE=debug make build

export PROJECT = community
export BUILD_TYPE = DEBUG
export EXPLICIT_ROLE = agent

.PHONY: format build
build:
	build-scripts/build.sh 2>&1 | tee build.log

format:
	./user-scripts/format-shell-scripts.sh
