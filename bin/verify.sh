#!/bin/sh
# verify.sh -- 跑完整 fixture 套件并断言预期退出码。全通过对时退出码 0。
set -u
cd "$(dirname "$0")/.." || exit 2
pass=0
fail=0
n=0
run() { # $1 = 期望退出码, $2 = 目标文件
  exp=$1
  f=$2
  n=$((n + 1))
  out=$(sh bin/skillmd-lint "$f" 2>&1)
  rc=$?
  if [ "$rc" -eq "$exp" ]; then
    pass=$((pass + 1))
    printf 'PASS rc=%s %s\n' "$rc" "$f"
  else
    fail=$((fail + 1))
    printf 'FAIL expect=%s got=%s %s :: %s\n' "$exp" "$rc" "$f" "$out"
  fi
}
for f in tests/fixtures/good/*/SKILL.md; do run 0 "$f"; done
for f in tests/fixtures/bad/*/SKILL.md; do run 1 "$f"; done
printf -- '--- passed=%s failed=%s total=%s\n' "$pass" "$fail" "$n"
[ "$fail" -eq 0 ]
