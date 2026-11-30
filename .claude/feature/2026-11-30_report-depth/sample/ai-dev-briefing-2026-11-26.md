---
title: "AI·개발 도구 브리핑"
task: ai-dev-briefing
date: 2026-11-26
generated_at: 2026-11-26T08:50:00+09:00
level: urgent
summary: "NestJS Fastify 어댑터는 12.6.0과 11.2.12부터 Node 20.19 또는 22.12 이상이 필요합니다. Node 버전을 확인한 뒤 12.x는 12.6.1을 건너뛰고 12.6.2로 올려야 합니다."
headline: "NestJS Fastify Node 요구 버전, Claude Code 2.1.332"
description: "NestJS 12.6.x·11.2.12의 Fastify Node.js 요구 버전, Claude Code 2.1.332의 MCP 서버 스킬과 새 훅, Copilot CLI 1.0.116과 코드 리뷰 과금 변경을 정리했습니다. AI가 쓴 수학 논문 공개 소식도 실었습니다."
tags: ["NestJS", "Fastify", "Claude Code", "GitHub Copilot", "MCP", "Agent Skills", "Mastra", "Vercel AI SDK"]
---
[2026-11-26 AI·개발 도구 브리핑]
기준 시각: 2026-11-26 08:50 KST

## 한눈에 보기

| 소식 | 할 일 |
|---|---|
| NestJS 12.6.2·11.2.12 — Fastify 어댑터 Node.js 20.19·22.12 이상 필요 | Node 버전 확인 후 12.6.2로 올리기 |
| Claude Code 2.1.332 — MCP 서버 스킬, `PreSkillShellCommand` 훅 | 팀 버전을 맞춘 뒤 훅 추가 |
| Copilot CLI 1.0.116 — 하위 프로세스 공통 환경 변수 `env` | 급하지 않음 |
| Copilot 코드 리뷰 — 12월 30일부터 조직 과금이 기본값 | 12월 30일 전에 과금 설정 저장 |

## 소식

### NestJS 12.6.1·12.6.2·11.2.12 — Fastify 어댑터 Node.js 요구 버전, 파이프 검증 강화

12.6.1 릴리스 노트가 `@nestjs/platform-fastify` 12.6.0부터 Node.js 20.19 또는 22.12 이상이 필요하다고 밝혔습니다. 12.6.0이 고정한 `@fastify/middie` 9.3.7이 ES 모듈인 `path-to-regexp` 9를 `require()`로 불러오기 때문입니다. 11.x에서는 11.2.12가 middie를 9.3.6에서 9.3.9로 올리면서 같은 조건이 생겼습니다.

middie 9.3.7은 경로 미들웨어 우회 취약점 3건을 고친 보안 릴리스입니다. 11.x는 11.2.12부터 이 수정이 들어옵니다.

| 버전 | 바뀐 동작 |
|---|---|
| 12.6.1·12.6.2 | `ParseDatePipe`가 다음 달로 넘어가던 날짜(`2/30/2024`, `Feb 30, 2024`, 연도 없는 `Feb 29`)를 거부 |
| 12.6.1 | `ParseEnumPipe`가 숫자 변환보다 정확히 같은 값을 먼저 반환(`'0'`은 `0`이 아니라 `'0'`) |
| 12.6.1 | `applyDecorators()`가 합성 데코레이터의 반환값을 사용 |
| 12.6.1 | RabbitMQ 서버에 내부 오류 메시지를 재대기 없이 nack하는 `nackOnInternalError` 추가(기본 `false`) |
| 12.6.1 | RabbitMQ `exchangeType: 'fanout'`을 `exchange` 없이 쓰면 큐 이름으로 fanout 교환기를 만들어 바인딩 |
| 12.6.1 | 업로드 한도를 `NaN`으로 주면 기본값 적용. 전에는 Express·Node에서 한도가 꺼짐 |

Fastify 어댑터를 쓰는 서비스는 Node.js 20.0 ~ 20.18이나 22.0 ~ 22.11에서 시작할 때 `ERR_REQUIRE_ESM`으로 실패합니다. `@nestjs/core`의 `engines`는 아직 `>= 20`이라 `npm install` 단계에서는 경고가 나오지 않습니다. 날짜를 `ParseDatePipe`로 받는 API는 이전에 통과하던 잘못된 날짜에 400을 돌려줍니다.

```dockerfile
# 전: Fastify 어댑터를 불러올 때 ERR_REQUIRE_ESM
FROM node:22.11-alpine
# 후
FROM node:22.12-alpine
```

올리기 전에 아래를 확인해야 합니다.

1. 운영 이미지와 CI 러너의 Node.js 버전을 먼저 확인해야 합니다.
2. 12.x는 12.6.1을 건너뛰고 12.6.2로 올려야 합니다. 12.6.1에서는 `applyDecorators()`로 만든 데코레이터가 `skipLibCheck`를 켜도 TS1270 오류를 냅니다.
3. `ParseDatePipe`·`ParseEnumPipe`를 쓰는 경로는 연도 없는 날짜, 2월 30일, `'0'` 같은 경계 값으로 e2e 테스트를 돌려야 합니다.
4. RabbitMQ fanout 서버는 큐 이름과 같은 다른 종류의 교환기가 이미 있으면 시작에 실패하니 브로커 설정을 확인해야 합니다.

> Fastify 어댑터를 쓰는 서비스는 Node.js 버전을 먼저 올려야 합니다. 낮은 버전 그대로 12.6.x나 11.2.12를 올리면 앱이 시작하지 않습니다.

- 발표: 2026-11-25 · [v12.6.1](https://github.com/nestjs/nest/releases/tag/v12.6.1) · [v12.6.2](https://github.com/nestjs/nest/releases/tag/v12.6.2) · [v11.2.12](https://github.com/nestjs/nest/releases/tag/v11.2.12) · [middie 9.3.7](https://github.com/fastify/middie/releases/tag/v9.3.7)

### Claude Code 2.1.332 — MCP 서버 스킬(베타), `PreSkillShellCommand` 훅

MCP 서버가 제공하는 스킬을 쓸 수 있게 됐습니다. 아직 공개 베타이고, 스킬은 `/` 메뉴에 `<server>:<skill>` 이름으로 보입니다. 서버는 MCP의 Skills 확장과 2026-07-28 이후 개정을 지원해야 합니다.

스킬의 주입 명령을 막는 새 훅 이벤트 `PreSkillShellCommand`도 생겼습니다. 주입 명령은 SKILL.md에서 `!`로 표시한 셸 명령으로, 스킬을 불러오는 순간 실행되고 `PreToolUse` 훅을 거치지 않습니다.

| 변경 | 내용 |
|---|---|
| SSE MCP 서버 | 이벤트 스트림이 끊긴 뒤 멈추거나 모든 도구 호출을 거부하던 문제 수정 |
| MCP 작업 ID | 128자를 넘는 task ID에서 "malformed task handle"로 실패하던 문제 수정. 1,024자까지 허용 |
| 로컬 MCP 서버 | 표준 출력을 쏟아낼 때 터미널이 멈추고 Ctrl+C가 듣지 않던 문제 수정 |
| 파일 읽기 | 쓰는 쪽이 없는 named pipe(잠긴 시크릿 관리자가 마운트한 `.env` 등)는 20초 뒤 실패 |
| self-hosted runner | `CLAUDE_CODE_OAUTH_TOKEN` 접두사가 `oat01-`뿐 아니라 `oat02-`로도 끝남 |
| 모델 별칭 | Agent Platform·Foundry의 `sonnet`은 Sonnet 5.5. Amazon Bedrock의 `sonnet`은 Sonnet 4.5 유지 |

사내 MCP 서버가 Skills 확장을 구현하면 팀 규칙을 스킬로 나눠 줄 수 있습니다. 다만 MCP 스킬은 `claude -p`, GitHub Actions, Agent SDK에서 동작하지 않고, Team·Enterprise 플랜은 조직이 켜야 합니다. `PreToolUse` 훅만 걸어 둔 저장소는 주입 명령이 그 훅을 거치지 않으니 새 이벤트를 더해야 합니다.

```jsonc
// 전: .claude/settings.json. 스킬의 주입 명령은 이 훅을 거치지 않음
"PreToolUse": [
  { "matcher": "Bash", "hooks": [{ "type": "command", "if": "Bash(rm *)",
    "command": "${CLAUDE_PROJECT_DIR}/.claude/hooks/block-rm.sh", "args": [] }] }
]

// 후: PreToolUse는 그대로 두고 같은 스크립트를 새 이벤트에도 건다
"PreSkillShellCommand": [
  { "matcher": "Bash|PowerShell", "hooks": [{ "type": "command",
    "command": "${CLAUDE_PROJECT_DIR}/.claude/hooks/block-rm.sh", "args": [], "onFailure": "block" }] }
]
```

올리기 전에 아래를 확인해야 합니다.

1. 팀원 모두 2.1.332 이상으로 올린 뒤에 훅을 설정 파일에 넣어야 합니다. 2.1.331 이하는 대화형 세션을 열 때마다 `Unknown hook event "PreSkillShellCommand" was ignored` 경고를 띄우고 주입 명령을 훅 없이 실행합니다.
2. 관리형 설정을 쓰는 조직은 `requiredMinimumVersion`을 `"2.1.332"`로 두면 낮은 버전이 시작하지 않습니다.
3. 훅이 실패하거나 시간을 넘기면 명령이 그대로 실행되니 `onFailure: "block"`을 넣어야 합니다.
4. self-hosted runner를 쓴다면 `oat01-`만 거르는 프록시 규칙과 로그 마스킹에 `oat02-`를 더해야 합니다.

> 스킬의 주입 명령은 `PreToolUse` 훅을 거치지 않습니다. 팀 버전을 2.1.332로 맞춘 뒤 차단 스크립트를 `PreSkillShellCommand`에도 걸어야 합니다.

- 발표: 2026-11-25 · [CHANGELOG](https://github.com/anthropics/claude-code/blob/main/CHANGELOG.md) · [훅 문서](https://code.claude.com/docs/en/hooks#preskillshellcommand) · [MCP 스킬 문서](https://code.claude.com/docs/en/mcp#use-skills-from-mcp-servers)

### GitHub Copilot CLI 1.0.116 — 모든 하위 프로세스에 환경 변수 지정

`env` 설정에 적은 환경 변수가 Copilot이 띄우는 모든 프로세스에 들어갑니다. 셸 명령, 로컬 LSP·MCP 서버, 훅, 확장이 대상이고, 샌드박스를 켜든 끄든 적용됩니다.

| 변경 | 내용 |
|---|---|
| 시작 프롬프트 | `-i`로 넘긴 프롬프트가 폴더 신뢰로 시작되는 MCP 서버를 최대 30초 기다려 첫 요청에 도구를 포함 |
| MCP 중복 | 플러그인과 단독 MCP 서버가 같은 엔드포인트에 붙으면 경고하고 `/mcp`에서 끄는 방법을 보여 줌 |
| 샌드박스 차단 | 명령이 막히면 실행을 넘겨 달라고 묻지 않고 멈춤. 정책이 허용하면 세션 동안 샌드박스를 끌 수 있다고 안내 |
| 실험적 확장 | Enabled/Disabled 방식으로 바뀌고 기존 Load Only 설정은 Disabled로 옮겨짐 |
| 메모리 | 긴 세션에서 스트리밍 응답 사본이 쌓여 힙이 바닥나던 문제 수정 |

로컬 MCP 서버와 훅이 사내 인증서 경로나 프록시 주소 같은 값을 따로 받아 왔다면 `env` 한 곳에 모을 수 있습니다. 주석이나 끝 쉼표가 있는 프로젝트 `.mcp.json`, `.github/mcp.json`도 이제 Copilot CLI가 그대로 읽습니다.

올리기 전에 아래를 확인해야 합니다.

1. Load Only로 쓰던 실험적 확장이 있으면 올린 뒤 꺼졌는지 보고 다시 켜야 합니다.
2. `env`에 넣은 값이 로컬 MCP 서버와 훅에 실제로 들어가는지 한 번 확인하면 됩니다.

> 로컬 MCP 서버, 훅, 셸 명령이 함께 쓰는 환경 변수는 이제 `env` 설정 한 곳에서 관리하면 됩니다.

- 발표: 2026-11-25 · [Copilot CLI changelog](https://github.com/github/copilot-cli/blob/main/changelog.md)

### GitHub Copilot 코드 리뷰 — 12월 30일부터 과금 기본값이 조직으로

Copilot Business·Enterprise에서 과금 선택을 저장하지 않은 조직은 12월 30일부터 유료 라이선스 구성원의 코드 리뷰 비용을 저장소 소유 조직이 냅니다. 지금은 저장하지 않은 설정이 "Default (Member)"로 보이고 구성원의 Copilot 할당에서 차감됩니다. 이미 Member나 Organization을 골라 둔 곳은 바뀌지 않습니다.

코드와 CI 설정은 바뀌지 않고 조직 청구서가 달라집니다. Organization 청구는 AI Credits 유료 사용을 켜야 하고 지출이 늘 수 있습니다. AI Credits 유료 사용이 꺼져 있거나 과금 잠금이 걸린 계정은 Member로 정해집니다.

12월 30일 전에 아래를 확인해야 합니다.

1. 조직이나 엔터프라이즈의 Copilot 정책에서 코드 리뷰 과금이 "Default (Member)"로 남아 있는지 확인해야 합니다.
2. 조직이 비용을 내지 않으려면 Member를 골라 저장해야 합니다. 엔터프라이즈가 관리하는 설정은 엔터프라이즈 소유자가 정합니다.

> 12월 30일 전에 과금 설정을 저장하지 않으면 리뷰 비용이 조직으로 청구됩니다.

- 발표: 2026-11-25 · [GitHub 변경 이력](https://github.blog/changelog/2026-11-25-copilot-code-review-billing-will-default-to-the-organization)

## 짧은 소식

- Vercel AI SDK `ai` 7.0.182 — WebSocket 실시간 세션에서 사용자가 말을 끊으면 재생 중인 오디오가 아니라 마지막에 받은 항목을 엉뚱한 위치에서 자르던 문제를 고쳤습니다. 같은 날 나온 6.0.337·5.0.293은 의존성 갱신만 있습니다 · [원문](https://github.com/vercel/ai/releases/tag/ai%407.0.182) (2026-11-25)
- Mastra `@mastra/core` 1.86.0 — `mastra.shutdown()`으로 중단된 `DurableAgent` 실행이 스레드 구독에 `failed`가 아니라 최종 상태가 아닌 `interrupted`로 보입니다. 다른 사용자의 `runId`로 에이전트 신호·메시지 경로를 부르면 이제 403을 돌려줍니다 · [원문](https://github.com/mastra-ai/mastra/releases/tag/%40mastra/core%401.86.0) (2026-11-25)

## 주목할 Agent Skills

### `skill-creator` (anthropics/skills)

새 스킬을 만들거나 고치고 효과를 측정하게 돕는 스킬입니다. 테스트 프롬프트를 스킬이 있을 때와 없을 때로 나눠 돌려 비교하고, 불려야 할 질문과 불리지 말아야 할 질문 20개로 `description`을 최대 5번 고칩니다. 이 설명문 최적화는 `claude -p`를 하위 프로세스로 여러 번 실행해 사용량이 나갑니다.

| 설치 수 | 처음 등록 | 보안 감사 |
|---|---|---|
| 442.7K (2026-11-26 확인) | 2026-01-19, 신규 아님 | Gen Agent Trust Hub·Snyk Pass, Socket Warn |

> 사내 규칙을 스킬로 만들어 MCP 서버로 나눠 줄 계획이라면 배포 전에 트리거 정확도를 재는 데 쓰면 됩니다. MCP로 나눠 준 스킬에서는 `!` 주입 명령이 실행되지 않으니 그 조건으로 시험해야 합니다.

- 설치: `npx skills add https://github.com/anthropics/skills --skill skill-creator`
- 원문: [skills.sh](https://skills.sh/anthropics/skills/skill-creator) · [SKILL.md](https://github.com/anthropics/skills/blob/main/skills/skill-creator/SKILL.md)

## 그 밖의 소식

- OpenAI 수학 원고 — 이름을 밝히지 않은 내부 모델이 쓴 수학 원고 9편을 공개했습니다. 행렬 곱셈 지수가 9/4라는 결과와 선형 계획법을 강다항 시간에 푸는 알고리즘이 들어 있고, 일부 결과는 Lean으로 형식 검증했습니다 · [원문](https://github.com/openai/math/blob/main/history.md) (2026-11-24)
- Google Research Cogentic — Gemini 4 기반 수학 연구 에이전트 Cogentic이 쓴 논문 6편을 공개했습니다. 그중 정수 인수분해를 가정 없이 준지수 시간 `L_N[1/3, 105]`에 푸는 논문은 사람이 처음 지시문만 넣었다고 밝혔습니다 · [원문](https://github.com/google-research/google-research/tree/master/cogentic_research_papers) (2026-11-25)
- Anthropic GRH Lean 증명 — Anthropic의 Luke Sernau가 동료들, Claude와 함께 리만 가설과 디리클레 L-함수의 일반화 리만 가설(GRH) Lean 4 증명을 약 7만 6천 줄로 줄인 판을 공개했습니다. Levent Alpöge의 증명을 바탕으로 했고, 기계 검증만 거쳐 수학자가 끝까지 읽지는 않았다고 밝혔습니다 · [원문](https://github.com/lsernau/grh-lean) (2026-11-25)
- OpenAI ChatGPT — Work의 에이전트 기능을 기본 ChatGPT 화면에 합치는 개편을 일부 사용자부터 적용했습니다. 지원 문서는 12월부터 Plus·Pro·Business 플랜의 사용량 한도를 ChatGPT와 Codex가 함께 쓰고 Instant 대화는 한도에서 빠진다고 적었습니다 · [원문](https://help.openai.com/en/articles/20001625) (2026-11-25)
- Google DeepMind Mass Spec Skills — 질량 분석 스펙트럼에서 분자 구조를 추정하게 돕는 Google Antigravity용 도메인 스킬 묶음을 내놓았습니다. 화합물 100개 평가에서 스킬과 인터넷을 함께 쓰면 정확도가 약 97%, 둘 다 없으면 4% 미만이었다고 밝혔습니다 · [원문](https://deepmind.google/blog/interpreting-mass-spectra-with-google-antigravity/) (2026-11-25)
- 미확인 보도: Amazon·Meta Muse — Amazon이 9월부터 막아 온 Meta의 쇼핑 AI 에이전트 Muse를 Amazon 스토어에 다시 연결하는 협상을 두 회사가 하고 있다고 Fortune이 보도했습니다. 두 회사는 확인하지 않았습니다 · [원문](https://fortune.com/2026/11/25/exclusive-amazon-meta-talks-deal-muse-ai-shopping-agent-blockade/) (2026-11-25)

## 조사 기록

- 확인 기간: 2026-11-25 08:42 ~ 11-26 08:42 KST
- Claude Code 2.1.332는 어제 보고에서 npm 게시만 다뤘고, 변경 이력과 GitHub 릴리스는 이번 기간에 올라와 다시 다룸
- 새 글이 없던 출처: Anthropic 뉴스(11/20 이후), Claude Platform 릴리스 노트(11/23 이후), OpenAI 뉴스·API 변경 이력(11/24 이후), Gemini API 변경 이력(11/19 이후), MCP 블로그(11/24 이후), Mistral(11/5 이후), Meta AI 블로그
- 그대로인 버전: `@anthropic-ai/sdk` 1.14.0, `@anthropic-ai/claude-agent-sdk` 0.3.332, `openai` 7.64.0, `@openai/agents` 0.22.0, Codex CLI 0.172.0, Gemini CLI 0.71.1, `@google/genai` 3.6.1, `@modelcontextprotocol/sdk` 1.32.2, `@modelcontextprotocol/server` 2.4.0, TypeScript 7.0.2, `langchain` 1.6.8, `skills` 1.9.0, Qwen Code 0.28.4
- 사전 배포만 게시: Codex 0.174.0-alpha.5·alpha.6, Copilot CLI 1.0.117-0, Mastra 1.87.0-alpha.0, TypeScript 7.1.0-dev
- 원문에 맡긴 변경: NestJS 마이크로서비스(Redis·Kafka·gRPC·MQTT·NATS) 수정, `ConsoleLogger` 가림 범위 확대, `@nestjs/platform-node`의 `res.send()` 스트림 전송, Claude Code의 VS Code·Code Mode·음성 입력 변경, Copilot CLI 화면 표시 수정, Mastra Knowledge 가져오기(실험) 기능
- Copilot CLI `env` 설정은 공식 설정 문서에 값 형식이 없어 설정 예시를 넣지 않음
- Claude Code MCP 스킬 문서는 2.1.331 이상에서 쓸 수 있다고 적어 변경 이력(2.1.332에서 추가)과 다름
- ChatGPT 지원 문서에는 게시 날짜가 없어 날짜는 TechCrunch 보도(2026-11-25)를 따름
- skills.sh 트렌딩 24시간 값은 확인하지 못함. 스킬 후보에서 뺀 것: 상위권 `find-skills`, 영상(hyperframes)·디자인 스킬, mattpocock/skills는 이미 소개했거나 백엔드와 거리가 멂
- Hacker News: 기간 안 100점 이상 45건을 Algolia API로 조회해 AI 관련 글을 대조
- 그 밖의 소식 후보에서 뺀 것 25건: 화제성이 낮은 HN 글 3건(LLM 수학 난제 순위, Clojure Lean 검증, 재무부 CIO 바이브코딩), 기간 밖 발표 5건(뉴욕주 AI 챗봇 장난감 금지 11/24, Character.AI 대화 기록 경매에 대한 주 검찰총장 반대 11/23, Gemini 4 Neon 11/18, LessWrong 추론 서버 사이드 채널 연구 11/19, PenGPT 11/12), 1차 자료를 열지 못한 2건(뉴욕타임스의 Photoshop 업데이트 자제 권고, Dario Amodei의 X 글), 사용기·추정 글 4건(Jev 모델 추정, GPT-6.2 Astra 역사 사용기, 인수분해 다항 시간 소문, Gemini 가사 거절), 개인 실험 프로젝트 2건, Nvidia 지배구조·신용등급 기사 3건, Hugging Face 협력사 글 3건, 보안 사고 1건(1Password, 보안 리포트 대상), Scott Aaronson 논평 글 2건(위 1차 자료로 대신함)
