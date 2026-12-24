set -eu
cd "$(dirname "$0")/.."
bin=$(mktemp -d)
trap 'rm -rf "$bin"' EXIT
swiftc Shared/Plan.swift App/Resolver.swift Tests/Illustrations.swift -o "$bin/check"
"$bin/check"
