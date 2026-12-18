#!/bin/sh

#
# Runs the numbered build steps beside this script, in order, stopping at the
# first one that fails:
#
#   $ cd buildscripts/build-scripts
#   $ PROJECT=nova EXPLICIT_ROLE=hub BUILD_TYPE=DEBUG build.sh
#
# The steps are symlinks to the scripts that do the work. Those keep their names,
# because Jenkins jobs, GitHub workflows and other repositories call them.
#
# Not among the steps, because they delete things: clean-buildmachine (removes
# $BUILDPREFIX and all cfbuild packages) and unpack-tarballs (removes the
# checked out repositories).
#

if [ $# -ne 0 ]; then
    echo "$(basename "$0"): Error: Expected no arguments, got: $*" >&2
    exit 42
fi

_dir=$(cd "$(dirname "$0")" && pwd) || exit 1

# "functions" gets this wrong when a script is started from its own directory
AUTOBUILD_PATH=${AUTOBUILD_PATH:-$(dirname "$_dir")}
export AUTOBUILD_PATH

# Some scripts use paths relative to where the repositories are checked out
cd "$AUTOBUILD_PATH/.." || exit 1

for _step in "$_dir"/00*; do
    _name=$(basename "$_step")
    echo "=== Running $_name ==="
    "$_step"
    _rc=$?
    if [ $_rc -ne 0 ]; then
        echo "=== FAILED: $_name (exit code $_rc) ===" >&2
        exit $_rc
    fi
done
