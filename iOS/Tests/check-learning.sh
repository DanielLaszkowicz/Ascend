set -eu
cd "$(dirname "$0")/.."
bin=$(mktemp -d)
trap 'rm -rf "$bin"' EXIT
swiftc App/Learning.swift Tests/LearningTests.swift -o "$bin/test"
"$bin/test" "$@"
