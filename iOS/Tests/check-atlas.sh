set -eu
cd "$(dirname "$0")/.."
bin=$(mktemp -d)
trap 'rm -rf "$bin"' EXIT
swiftc App/Learning.swift App/Planner.swift Shared/Plan.swift App/Skills.swift App/SkillCamera.swift Tests/AtlasTests.swift -o "$bin/test"
mkdir "$bin/Academy"
cp App/Academy/*.json "$bin/Academy/"
cp Shared/base.json "$bin/"
"$bin/test"
