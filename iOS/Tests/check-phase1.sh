set -eu
cd "$(dirname "$0")/.."
bin=$(mktemp -d)
trap 'rm -rf "$bin"' EXIT
swiftc App/Learning.swift App/Planner.swift Shared/Plan.swift Tests/Phase1.swift -o "$bin/test"
mkdir "$bin/Academy"
cp App/Academy/*.json "$bin/Academy/"
cp Shared/base.json "$bin/"
"$bin/test"
suite=$(basename "$bin")
for action in seed verify try-write check; do
    "$bin/test" "$action" "$suite"
done
