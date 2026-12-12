#!/usr/bin/env bash
thisdir="$(cd "$(dirname "$0")" && pwd)"

# todo move file-line somewhere shared
function file-line() {
    file=$1
    line=$2

    touch "$file"
    if ! grep -q "$line" "$file"; then
        echo "$line" >>"$file"
    fi
}

mkdir -p ~/.ssh
chmod 700 ~/.ssh

while read line; do
  echo "line: $line"
  file-line ~/.ssh/known_hosts "$line"
done < <(grep ^build-artifacts-cache "$thisdir"/known_hosts)

chmod 600 ~/.ssh/known_hosts

# test connectivity to sftp cache - if this fails, fail the build as we really WANT sftp cache to be used/populated
result=$(ssh jenkins_sftp_cache@build-artifacts-cache.cloud.cfengine.com hostname || true)
if [ "$result" = "This service allows sftp connections only." ]; then
  echo "build-artifacts-cache connectivity is OK"
else
  echo "Problem connecting to build-artifacts-cache: response was: $result"
  exit 1
fi
