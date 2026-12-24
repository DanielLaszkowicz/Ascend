set -eu
cd "$(dirname "$0")/.."
bin=$(mktemp -d)
trap 'rm -rf "$bin"' EXIT
swiftc App/Learning.swift App/Planner.swift Shared/Plan.swift Tests/LearningTests.swift -o "$bin/test"
"$bin/test" "$@"
