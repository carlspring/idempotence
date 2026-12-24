#!/usr/bin/env bash
#
# Checks that the version in docs/zensical.toml ([project.extra] version)
# matches the project version in the root pom.xml.
#
# Usage: docs/check-version.sh [expected-version]
#
# If expected-version is given (e.g. a release tag), both files must match it.

set -euo pipefail

docs_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

pom_version=$(python3 - "$docs_dir/../pom.xml" <<'PY'
import sys
import xml.etree.ElementTree as ET

root = ET.parse(sys.argv[1]).getroot()
print(root.findtext("{http://maven.apache.org/POM/4.0.0}version", "").strip())
PY
)

docs_version=$(python3 - "$docs_dir/zensical.toml" <<'PY'
import sys
import tomllib

with open(sys.argv[1], "rb") as f:
    print(tomllib.load(f)["project"]["extra"]["version"])
PY
)

expected="${1:-$pom_version}"

echo "pom.xml version:       $pom_version"
echo "zensical.toml version: $docs_version"

if [[ "$pom_version" != "$expected" || "$docs_version" != "$expected" ]]; then
  echo "::error file=docs/zensical.toml::The docs version ($docs_version) and the pom.xml version ($pom_version) must both be '$expected'."
  exit 1
fi
