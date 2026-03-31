#!/bin/bash
set -euo pipefail

echo "Turbo version: $(pnpm turbo --version)"
echo ""

# Warm cache first
pnpm turbo run build > /dev/null 2>&1

echo "=== Test 1: Change app source WITH affectedUsingTaskInputs ==="
echo "// changed" >> apps/web/src/index.ts
TURBO_SCM_BASE=HEAD TURBO_SCM_HEAD="" pnpm turbo run build --affected --dry-run 2>&1 | grep -E "Packages in scope|Running build|#build"
git checkout apps/web/src/index.ts
echo ""
echo "Expected: @repro/common#build AND @repro/web#build (^build dependency)"
echo "Actual:   @repro/web#build only -- @repro/common#build is missing"

echo ""
echo "=== Test 2: Same change WITHOUT affectedUsingTaskInputs ==="
cp turbo.json turbo.json.bak
jq 'del(.futureFlags)' turbo.json > /tmp/t.json && mv /tmp/t.json turbo.json
echo "// changed" >> apps/web/src/index.ts
TURBO_SCM_BASE=HEAD TURBO_SCM_HEAD="" pnpm turbo run build --affected --dry-run 2>&1 | grep -E "Packages in scope|Running build|#build"
git checkout apps/web/src/index.ts
mv turbo.json.bak turbo.json
echo ""
echo "Expected: @repro/common#build AND @repro/web#build"
echo "Actual:   Both present (correct)"
