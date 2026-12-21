#!/usr/bin/env bash
set -e

install_protobuf() {
  # Install the protoc compiler "manually" from the official prebuilt
  # release, verifying the SHA256 checksum of the zip. protoc is needed to
  # build the cargo-based leech2 dependency.
  #
  # The release archives do not ship .sha256 files, so the checksums below are
  # computed by us (and refreshed by the dependency update script).
  cd /opt
  version=37.1
  baseurl="https://github.com/protocolbuffers/protobuf/releases/download/v${version}"

  if uname -m | grep aarch64; then
    arch=linux-aarch_64
    # sha256sum of protoc-${version}-linux-aarch_64.zip
    sha=9a7af4dd2e1fbfd72d84cf8c98733198d0aae28966871e57dca5e90236cc7462
  else
    arch=linux-x86_64
    # sha256sum of protoc-${version}-linux-x86_64.zip
    sha=46f17ec11a31c78aee697c1e588924b8a3c85d72ffbd10690f6b617a331e4bd8
  fi

  zipfile="protoc-${version}-${arch}.zip"

  # Retry in case of transient errors.
  tries=3
  while [ $tries -gt 0 ]; do
    # -O keeps every attempt writing to the same file rather than adding a .1 suffix.
    status=0
    wget --quiet -O "$zipfile" "$baseurl/$zipfile" || status=$?
    if [ $status -eq 0 ]; then
      break
    fi
    tries=$((tries - 1))
    sleep 10
  done
  if [ $tries -eq 0 ]; then
    echo "wget failed with status $status: $baseurl/$zipfile" >&2
    exit 1
  fi

  echo "$sha  $zipfile" | sha256sum --check -
  # Installs bin/protoc and include/ under /usr/local.
  unzip -o "$zipfile" -d /usr/local
  rm "$zipfile"

  chmod a+rx /usr/local/bin/protoc
  cd -
}

# Re-exec under sudo when not root (e.g. when sourced from fix-buildhost.sh as
# the build user).
if [ "$(id -u)" -ne 0 ]; then
  exec sudo bash "$0"
fi
install_protobuf
