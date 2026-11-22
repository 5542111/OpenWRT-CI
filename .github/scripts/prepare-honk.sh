#!/bin/bash
# SPDX-License-Identifier: MIT
# Copyright (C) 2026 VIKINGYFY

set -euo pipefail

test -f .config

# Use the final configuration, including manual package overrides.
if ! grep -Eq '^CONFIG_PACKAGE_honk=[ym]$' .config; then
	if grep -Eq '^CONFIG_PACKAGE_luci-app-honk=[ym]$' .config; then
		echo "honk: the LuCI app is enabled but its core is missing" >&2
		exit 1
	fi
	echo "honk is disabled in the final configuration; skipping"
	exit 0
fi

HONK_DIR="$PWD/package/luci-app-honk/honk"
for required_file in Makefile honk_toolchain.sh build_honk_core.sh; do
	if [ ! -f "$HONK_DIR/$required_file" ]; then
		echo "honk: missing upstream file $HONK_DIR/$required_file" >&2
		exit 1
	fi
done

# Check after defconfig so missing kernel support fails before compilation.
for option in HONK_USE_KERNEL_BTF KERNEL_DEBUG_INFO KERNEL_DEBUG_INFO_BTF \
	KERNEL_CGROUPS KERNEL_CGROUP_BPF KERNEL_NAMESPACES KERNEL_NET_NS \
	KERNEL_FTRACE KERNEL_FUNCTION_TRACER KERNEL_DYNAMIC_FTRACE; do
	if ! grep -Fqx "CONFIG_$option=y" .config; then
		echo "honk: CONFIG_$option=y is required" >&2
		exit 1
	fi
done
for package in kmod-sched-core kmod-sched-bpf kmod-veth kmod-nft-queue; do
	if ! grep -Eq "^CONFIG_PACKAGE_$package=[ym]$" .config; then
		echo "honk: required package $package is missing" >&2
		exit 1
	fi
done

# Configuration-only builds do not download toolchains or compile honk-core.
if [ "${WRT_TEST:-false}" = true ]; then
	echo "honk: kernel BTF and eBPF configuration validated"
	exit 0
fi

if [ "$(uname -sm)" != "Linux x86_64" ]; then
	echo "honk: this CI prebuild requires a Linux x86_64 host" >&2
	exit 1
fi

TOOLCHAIN_DIR="${RUNNER_TEMP:-/tmp}/wrt-honk-toolchain"
REPORT_DIR="${GITHUB_WORKSPACE:-$PWD}/build-reports"
mkdir -p "$TOOLCHAIN_DIR/bin" "$TOOLCHAIN_DIR/zig" "$REPORT_DIR"

# Resolve Rust/BPF/Zig pins through the checked-out upstream package recipe.
bash "$HONK_DIR/honk_toolchain.sh" > "$TOOLCHAIN_DIR/pins.env"
# shellcheck source=/dev/null
source "$TOOLCHAIN_DIR/pins.env"
cp "$TOOLCHAIN_DIR/pins.env" "$REPORT_DIR/honk-toolchain-pins.txt"

RUSTUP_BIN=$(command -v rustup || true)
if [ -z "$RUSTUP_BIN" ]; then
	RUSTUP_BIN="$HOME/.cargo/bin/rustup"
	test -x "$RUSTUP_BIN"
fi
export PATH="$(dirname "$RUSTUP_BIN"):$TOOLCHAIN_DIR/bin:$PATH"

curl -fsSL --retry 3 -o "$TOOLCHAIN_DIR/bpf-linker.tar.zst" \
	"https://github.com/aya-rs/bpf-linker/releases/download/v$BPF_LINKER_VERSION/bpf-linker-x86_64-unknown-linux-musl.tar.zst"
printf '%s  %s\n' "$BPF_LINKER_SHA256" "$TOOLCHAIN_DIR/bpf-linker.tar.zst" | sha256sum -c -
tar --zstd -xf "$TOOLCHAIN_DIR/bpf-linker.tar.zst" -C "$TOOLCHAIN_DIR/bin"

# Zig's index supplies the archive URL and checksum for the pinned version.
curl -fsSL --retry 3 -o "$TOOLCHAIN_DIR/zig-index.json" https://ziglang.org/download/index.json
ZIG_URL=$(jq -er --arg version "$ZIG_VERSION" '.[$version]["x86_64-linux"].tarball' "$TOOLCHAIN_DIR/zig-index.json")
ZIG_SHA256=$(jq -er --arg version "$ZIG_VERSION" '.[$version]["x86_64-linux"].shasum' "$TOOLCHAIN_DIR/zig-index.json")
curl -fsSL --retry 3 -o "$TOOLCHAIN_DIR/zig.tar.xz" "$ZIG_URL"
printf '%s  %s\n' "$ZIG_SHA256" "$TOOLCHAIN_DIR/zig.tar.xz" | sha256sum -c -
tar -xJf "$TOOLCHAIN_DIR/zig.tar.xz" --strip-components=1 -C "$TOOLCHAIN_DIR/zig"
ln -sfn "$TOOLCHAIN_DIR/zig/zig" "$TOOLCHAIN_DIR/bin/zig"

# Upstream installs its pinned Rust channels and embeds the eBPF object.
# Prebuild outside OpenWrt make so its host cargo/rustc cannot shadow rustup.
bash "$HONK_DIR/build_honk_core.sh" aarch64 "$HONK_DIR/files/honk-core.bin"
grep -Fqx 'aarch64-unknown-linux-musl' "$HONK_DIR/files/honk-core.bin.stamp"
readelf -h "$HONK_DIR/files/honk-core.bin" | grep -Eq 'Machine:[[:space:]]+AArch64'
RUST_STABLE=$(sed -n 's/^channel[[:space:]]*=[[:space:]]*"\([^"]*\)".*/\1/p' "$HONK_DIR/honk-src/rust-toolchain.toml")
RUST_NIGHTLY=$(sed -n 's/^channel[[:space:]]*=[[:space:]]*"\([^"]*\)".*/\1/p' "$HONK_DIR/honk-src/crates/honk-ebpf/rust-toolchain.toml")
{
	printf 'honk source: %s @ %s\n' "$HONK_SRC_URL" "$HONK_SRC_VERSION"
	rustup run "$RUST_STABLE" rustc --version
	rustup run "$RUST_NIGHTLY" rustc --version
	zig version
	bpf-linker --version
	file "$HONK_DIR/files/honk-core.bin"
} | tee "$REPORT_DIR/honk-prebuild.txt"
