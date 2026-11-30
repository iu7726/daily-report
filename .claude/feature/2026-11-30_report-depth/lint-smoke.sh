#!/usr/bin/env bash
# 관심 분야 기획서(2026-11-30_report-depth)의 검사 기준을 확인한다. 저장소 루트에서 실행한다.
#   bash .claude/feature/2026-11-30_report-depth/lint-smoke.sh
# 1) 개편 뒤 루틴 보고서(11-28 ~ 30)와 시험 작성 샘플은 통과해야 한다.
# 2) 상한을 넘긴 가짜 보고서에는 기대한 '고칠 것'과 '참고' 줄이 나와야 한다.
set -u
shopt -s nullglob
lint="python3 -I scheduler/scripts/report_lint.py"
dir=".claude/feature/2026-11-30_report-depth"
fail=0
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

check() {
  local path="$1" expected="$2"
  $lint "$path" > "$tmp/out.txt" 2>&1
  local code=$?
  echo "$(head -n 1 "$tmp/out.txt") -> 종료 코드 $code (기대 $expected)"
  [ "$code" = "$expected" ] || fail=1
}

expect_line() {
  local path="$1" text="$2"
  if $lint "$path" 2>&1 | grep -qF -- "$text"; then
    echo "  있음: $text"
  else
    echo "  없음: $text"
    fail=1
  fi
}

for day in 28 29 30; do
  for task in security-daily-report ai-dev-briefing sp500-morning-check; do
    check "reports/$task/2026/11/$day.md" 0
  done
done
for sample in "$dir"/sample/*.md; do
  check "$sample" 0
done

python3 - "$tmp" <<'EOF'
import sys
from pathlib import Path

out = Path(sys.argv[1])
sentence = "가짜 보고서의 분량 검사를 위한 문장입니다. "  # 공백 포함 24자

def front(task, title, extra=""):
    return f"""---
title: "{title}"
task: {task}
date: 2026-11-30
generated_at: 2026-11-30T08:35:00+09:00
level: notice
summary: "검사 스크립트 시험용 가짜 보고서입니다."
headline: "검사 스크립트 시험용 가짜 보고서"
description: "검사 스크립트가 관심 분야 항목과 그 밖의 소식 절의 상한을 제대로 잡는지 확인하려고 만든 가짜 보고서입니다."
tags: ["Node.js", "npm", "TypeScript"]
{extra}---
"""

others = [f"- 제품 {i} — 그 밖의 소식 한 줄입니다. · [원문](https://example.com/{i}) (2026-11-30)" for i in range(10)]
others.append("- 긴 줄 — " + sentence * 13 + "· [원문](https://example.com/long) (2026-11-30)")
others.append("- 세 문장 — 첫 문장입니다. 둘째 문장입니다. 셋째 문장입니다. · [원문](https://example.com/three) (2026-11-30)")
others.append("- 마지막 — 열세 번째 줄입니다. · [원문](https://example.com/last) (2026-11-30)")
security = front("security-daily-report", "IT 보안 이슈 데일리 리포트", "metrics: {p1: 1, p2: 0, p3: 0}\n") + f"""[2026-11-30 IT 보안 이슈 리포트]
기준 시각: 2026-11-30 08:35 KST

## 오늘 할 일

- ① 가짜 패키지를 올려야 합니다.

## 주요 항목

### ① [P1] 가짜 패키지 — 상한을 넘는 항목

{sentence * 110}

## 그 밖의 소식

{chr(10).join(others)}

## 조사 기록

- 조사 범위: 가짜
"""
(out / "security.md").write_text(security, encoding="utf-8")

items = []
for i in range(4):
    body = sentence * (70 if i == 0 else 40)
    items.append(f"### 가짜 도구 1.{i} — 바뀐 것\n\n{body}\n\n- 발표: 2026-11-30 · [원문](https://example.com/{i})")
ai = front("ai-dev-briefing", "AI·개발 도구 브리핑") + f"""[2026-11-30 AI·개발 도구 브리핑]
기준 시각: 2026-11-30 08:43 KST

## 소식

{chr(10).join(items)}

## 조사 기록

- 확인 기간: 가짜
"""
(out / "ai.md").write_text(ai, encoding="utf-8")
EOF

check "$tmp/security.md" 1
expect_line "$tmp/security.md" "항목 분량: '주요 항목'"
expect_line "$tmp/security.md" "상한 2,500자"
expect_line "$tmp/security.md" "항목 분량: '그 밖의 소식'의 '긴 줄"
expect_line "$tmp/security.md" "그 밖의 소식이 13줄입니다(12줄까지)"
expect_line "$tmp/security.md" "그 밖의 소식에 2문장을 넘는 줄 2개"
check "$tmp/ai.md" 1
expect_line "$tmp/ai.md" "상한 10,000자"
expect_line "$tmp/ai.md" "소식 4건"
expect_line "$tmp/ai.md" "항목 분량: '소식'의 '가짜 도구 1.0"
check "$dir/sample/no-such-file.md" 2

if [ "$fail" = 0 ]; then echo "모두 기대한 결과"; else echo "기대와 다른 결과가 있음"; fi
exit "$fail"
