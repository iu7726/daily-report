# AI·개발 도구 브리핑

- 작업 ID: `ai-dev-briefing`
- 유형: 보고서형
- 일정: 매일 08:42 KST (Cron `42 8 * * *`)

## 실행 프롬프트

첫 줄은 `[YYYY-MM-DD AI·개발 도구 브리핑]`으로 작성해. 날짜는 실행일의 KST 날짜야.

직전 24시간 동안 나온 다음 분야의 소식을 조사해. 이 분야가 **관심 분야**다.

- OpenAI / GPT / Codex
- Google Gemini
- Anthropic Claude / Claude Code
- Agent Skills 및 MCP 생태계
- 그 밖의 AI 에이전트 및 개발 도구
- Node.js, NestJS, TypeScript와 JS·TS AI 프레임워크(Vercel AI SDK, LangChain.js, Mastra 등)

공식 블로그, 공식 계정, 릴리스 노트, GitHub 릴리스·체인지로그를 우선 검색해 소식을 모아. 중요한 3~5건은 '소식'에, 의존성 갱신처럼 할 일이 거의 없는 것은 '짧은 소식'에 써.
Node.js, NestJS, TypeScript 백엔드 개발에 영향을 주는 소식을 우선해.

### 그 밖의 소식

관심 분야 밖의 AI 소식은 걸러 내지 말고 '그 밖의 소식'에 한두 문장씩 써. 독자가 AI 업계의 큰 흐름도 알아 두게 하려는 것이다.

- 쓰는 것: Anthropic·OpenAI·Google의 발표 중 개발 도구나 API가 아닌 것(소비자 앱 기능, 정책, 회사 소식), 그 밖의 회사(Meta, Mistral, DeepSeek, xAI, Alibaba 등)의 모델·제품 발표, Python 전용 SDK·프레임워크 변경, 화제가 된 AI 연구
- 찾는 법: 아래 '우선 참조 출처'의 '업계·커뮤니티' 행을 훑고, 저장소 루트에서 `python3 -I scheduler/scripts/hn_top.py --hours 24 --points 100`을 실행해 Hacker News에서 화제가 된 AI 글을 대조해. Hacker News 글 자체는 출처로 쓰지 말고, 글이 가리키는 1차 자료(회사 발표, 논문, 릴리스)를 원문으로 써. 종료 코드가 2면 건너뛰고 조사 기록에 적어.
- 1차 자료로 확인되지 않으면 줄 앞에 "미확인 보도:"를 붙여.
- 보안 사고와 취약점은 보안 리포트가 다루니 여기서는 쓰지 마.
- 8줄까지 써. 넘으면 독자가 알아 둘 만한 것부터 남기고 나머지는 조사 기록에 건수로 적어.
- 그 밖의 소식은 `level`, `summary`, '한눈에 보기'에 넣지 않는다. `description`과 `tags`에는 넣어도 돼.

### 보고서 구성

1. **한눈에 보기**: '소식' 절의 항목마다 한 행인 표 `| 소식 | 할 일 |`. 소식 칸은 "제품 버전 — 바뀐 것", 할 일 칸은 독자가 할 일을 짧게 써(예: "부팅·e2e 테스트 후 올리기", "급하지 않음"). 새 소식이 없으면 표 대신 "직전 24시간 동안 확인된 주요 신규 소식이 없습니다." 한 줄을 써. 휴일처럼 그날 사정이 있으면 표 아래 한 줄로 적어도 돼.
2. **소식**: 관심 분야의 중요한 소식을 항목마다 아래 순서로 써. 독자가 이 항목만 읽고 올릴지, 무엇을 바꿔야 하는지 판단할 수 있게 자세히 써. 원문(릴리스 노트, 변경 이력, 문서)에 없는 내용은 채우지 마.
   - 제목: `### 제품 버전 — 바뀐 것`
   - 무엇이 바뀌었는지 2~4문장. 발표·게시 시각은 쓰지 마.
   - 바뀐 동작이 여러 개면 표 하나(8행 이내). 호환성을 깨거나 동작이 바뀌는 것 위주로 고르고, 나머지는 원문 링크에 맡겨.
   - 요청 처리 순서처럼 단계로 바뀐 동작은 `flow` 블록으로 보여 줘도 돼(공통 규칙 '그림').
   - 내 프로젝트에 미치는 영향: Node.js·NestJS·TypeScript 백엔드에서 달라지는 점을 2~3문장으로 써. 설정 파일이나 코드를 바꿔야 하면 바꾸기 전과 뒤를 짧은 코드 블록으로 보여 줘. 제품의 설정 이름과 API는 원문에 나온 것만 쓰고, Dockerfile이나 `package.json` 같은 일반 문법은 써도 돼.
   - 올리기 전 확인: "올리기 전에 아래를 확인해야 합니다."처럼 한 문장을 두고 번호 목록 1~4개를 써. 올리는 순서, 깨질 수 있는 곳과 확인 방법을 "~해야 합니다"나 "~하면 됩니다"로 써. 과금 변경처럼 기한이 있는 소식이면 "12월 30일 전에 아래를 확인해야 합니다."처럼 기한을 앞에 써. 할 일이 없으면 이 목록을 빼.
   - '내 프로젝트에 미치는 영향', '올리기 전 확인' 같은 이름을 소제목이나 굵은 라벨로 달지 마. 위 순서대로 쓰면 문단과 목록만으로 읽힌다.
   - 인용 블록(`>`) 한두 문장: 독자가 꼭 가져가야 할 한 가지. "적용점" 같은 라벨은 붙이지 마.
   - 원문 줄: `- 발표: YYYY-MM-DD · [원문](URL)`
   - 항목 하나는 1,500자 안으로 써.
3. **짧은 소식**: 관심 분야의 작은 변경(의존성 갱신, 작은 버그 수정)을 한 줄씩 `- 제품 버전 — 1~2문장 · [원문](URL) (YYYY-MM-DD)`로 써. 없으면 이 절을 빼.
4. **주목할 Agent Skills**: 직전 24시간 제한 없이, skills.sh 트렌딩·설치 수 등에서 지금 관심이 몰리는 스킬 1~3개를 골라. 항목마다 아래 순서로 써.
   - 제목: ``### `스킬 이름` (저장소)``
   - 하는 일 2~3문장
   - 값 표 `| 설치 수 | 처음 등록 | 보안 감사 |`. 설치 수는 출처에 표시된 값 그대로 쓰고 확인 날짜를 붙여. 처음 등록이 오래됐으면 "신규 아님"으로 밝혀. 보안 감사 결과를 찾지 못하면 "확인 불가".
   - 보안 감사에 Fail이 있는 스킬은 고르지 마. 화제가 커서 꼭 다뤄야 하면 인용 블록 첫 문장에 Fail 결과를 밝혀.
   - 인용 블록: Node.js·NestJS·TypeScript 백엔드 작업에서 쓸 만한지, 주의할 점(권한, 실행 범위)
   - 설치 명령(원문에 있는 그대로)과 원문 링크
   - 이전 보고서에서 소개한 스킬은 설치 수나 내용이 크게 바뀐 경우에만 다시 다뤄. 소개한 적이 있는지는 ``grep -h '^### `' reports/ai-dev-briefing/*/*/*.md``로 확인해. 스킬은 조사만 하고 직접 설치하지 마.
5. **그 밖의 소식**: 관심 분야 밖의 AI 소식을 위 '그 밖의 소식' 규칙대로 한 줄씩 `- 회사·제품 — 1~2문장 · [원문](URL) (YYYY-MM-DD)`로 써. 한 줄은 200자 안팎이야. 없으면 이 절을 빼.
6. **조사 기록**: 확인 기간, 새 소식이 없던 출처와 지금 버전, 원문에 맡기고 덜어 낸 변경, 스킬 후보에서 뺀 이유, 그 밖의 소식 후보에서 뺀 건수.

관심 분야에 새 소식이 없어도 주목할 Agent Skills, 그 밖의 소식, 조사 기록은 써.

오래된 뉴스를 신규 소식으로 재포장하지 마.

### 우선 참조 출처

| 분야 | 출처 |
|---|---|
| GPT / Codex | [OpenAI 뉴스](https://openai.com/news/), [OpenAI API 변경 이력](https://developers.openai.com/api/docs/changelog), [Codex 릴리스](https://github.com/openai/codex/releases) |
| Gemini / Google AI | [Google DeepMind 블로그](https://deepmind.google/blog/), [Gemini API 변경 이력](https://aistudio.google.com/docs/changelog), [Gemini CLI 릴리스](https://github.com/google-gemini/gemini-cli/releases) |
| Claude / Claude Code | [Anthropic 뉴스](https://www.anthropic.com/news), [Claude Platform 릴리스 노트](https://platform.claude.com/docs/en/release-notes/overview), [Claude Code 변경 이력](https://github.com/anthropics/claude-code/blob/main/CHANGELOG.md) |
| Agent Skills | [skills.sh](https://skills.sh/) (트렌딩·설치 수), [Anthropic Skills](https://github.com/anthropics/skills), [Vercel Agent Skills](https://github.com/vercel-labs/agent-skills) |
| MCP | [MCP 블로그](https://blog.modelcontextprotocol.io/), [MCP TypeScript SDK 릴리스](https://github.com/modelcontextprotocol/typescript-sdk/releases) |
| 그 밖의 AI 회사 (그 밖의 소식) | Meta AI, Mistral, DeepSeek, xAI, Alibaba Qwen, Hugging Face의 공식 블로그·뉴스 |
| 업계·커뮤니티 (그 밖의 소식) | Reuters, The Verge, TechCrunch, Hacker News(`hn_top.py`). 1차 자료로 확인되지 않으면 줄 앞에 "미확인 보도:"를 붙여. |
