# 저장소 보안 권고 감지 — 기획서

> 상태: **구현 중 (2026-11-30)**. 작업 파일 수정, WebFetch 확인, 시험 작성 완료
> 남은 것: 배포 다음 날(12-01) 아침 보안 리포트 확인
>
> 구현 변경점 (계획 대비, 시험 작성 결과로 바꿈):
> - R3: 늦게 찾은 권고를 무조건 '참고' 한 줄로 쓰지 않고 우선순위 기준대로 쓴다. 시험에서 `@fastify/middie` Critical(CVSS 9.1, 기본 구성)과 NestJS 기본 Express 어댑터의 프로세스 종료가 '참고'로 내려가 P3로 세어졌다. 같은 저장소의 여러 건은 공개일과 관계없이 한 항목으로 묶는다.
> - R3: 이미 다룬 권고 확인을 GHSA 번호 grep 하나에서 두 단계로 바꿨다. 리포트가 CVE 번호나 설명으로만 다룬 권고 12건이 GHSA grep에 걸리지 않았다. 패키지 이름으로 최근 30일 리포트를 찾고, 나오면 상세 페이지의 CVE 번호와 수정 버전을 대조한다.
> - R5: 다룬 권고의 GHSA 번호를 저장소별로 모두 조사 기록에 적는다. 묶은 '참고' 줄은 원문이 목록 페이지라 번호가 남지 않는다.
> - 목록이 공개일 순서가 아니다(`sidorares/node-mysql2`, `anthropics/claude-code`). `?sort=published`를 붙여도 순서가 같았다. 첫 쪽에 30일 안 권고가 하나라도 있으면 2쪽도 연다.

## 0. TL;DR

보안 리포트는 npm 권고를 OSV(GitHub 보안 DB 미러)로만 찾는다. 그런데 관심 분야 핵심 패키지의 저장소 보안 권고 상당수가 GitHub 보안 DB에 올라오지 않아, 11월에만 40건 넘게 리포트에서 빠졌다. NestJS 9건, axios 10건, undici 5건, `@fastify/middie` 5건, MongoDB Node.js 드라이버 5건, mongoose 4건이 그렇다.

조사 절차 7번('목록에 없는 사건 찾기')에 관심 분야 핵심 저장소 23곳의 보안 권고 페이지를 WebFetch로 여는 단계를 더한다. 공개 48시간 안의 권고는 우선순위 기준대로 쓰고, 그보다 오래됐지만 리포트에 없던 권고(최근 30일)는 저장소마다 '참고' 한 줄로 묶는다. 함께, 사용자가 쓰지 않는 Hono를 관심 분야에서 뺀다.

## 1. 범위

- 포함: `scheduler/03-security-daily-report.md`의 조사 절차 2번(이미 다룬 GHSA 확인)과 7번(저장소 권고), 점검 대상 표(Hono 제외), 조사 기록 목록
- 제외
  - 04 긴급 감시: 3시간마다 저장소 23곳을 WebFetch로 열기에는 무겁다. 아침 리포트만 본다.
  - 스크립트: 루틴 환경에서 `github.com`은 `curl`이 막혀 있다(2026-11-03 기획서 기록). Python 스크립트도 같은 이유로 쓸 수 없어 WebFetch 지시로만 쓴다.

## 2. 현재 (사실 확인, 2026-11-30)

로컬에서 저장소 보안 권고 페이지(`https://github.com/<owner>/<repo>/security/advisories`)를 받아 2026-10-01 뒤 공개된 권고를 뽑고, `https://api.osv.dev/v1/vulns/<GHSA>` 응답과 `reports/security-daily-report/` 검색으로 대조했다.

| 저장소 | 11월 권고 | OSV에 없음 | 리포트에 없음 |
|---|---|---|---|
| `nestjs/nest` | 9 (11-12) | 9 | 9 |
| `axios/axios` | 17 (11-24, 11-28) | 17 | 17 |
| `nodejs/undici` | 6 (11-05) | 5 | 5 |
| `fastify/middie` | 5 (11-18 ~ 26) | 5 | 5 |
| `fastify/fastify` | 1 (11-02) | 1 | 1 |
| `mongodb/node-mongodb-native` | 5 (11-03 ~ 20) | 5 | 5 |
| `Automattic/mongoose` | 9 (11-02, 11-23) | 4 | 6 |
| `sidorares/node-mysql2` | 2 (11-26, 11-30) | 2 | 2 |
| `vercel/next.js` | 7 (11-03) | 0 | 1 |

- NestJS 권고 9건은 Fastify 어댑터의 경로 미들웨어 우회 2건과 프로세스 종료 7건이다. axios 10건에는 공격자가 고른 하위 도메인으로 자격 증명이 넘어가는 문제, 프로토타입 오염으로 요청 주소가 바뀌는 문제가 있다.
- OSV에 있는 권고(Next.js 등)는 대부분 리포트가 다뤘다. 빠진 것은 거의 모두 OSV에 없는 권고다.
- `prisma/prisma`, `brianc/node-postgres`, `redis/ioredis`는 공개 권고가 없고, `typeorm/typeorm`은 2건뿐이다.
- R1의 23곳을 포함해 확인한 저장소의 권고 페이지는 모두 응답 200이었다. 권고가 있는 페이지는 최신 공개순이고, 권고마다 GHSA 번호, 제목, 공개일이 보인다.

## 3. 결정 사항

### 확정 (사용자 2026-11-30)

- D1. 저장소 보안 권고 페이지를 매일 보는 단계를 추가한다("추가하면 좋을 것 같아").
- D2. Hono는 관심 분야에서 뺀다. 사용자가 "Hono는 왜 들어가 있냐"고 물었고, 관심 분야 기획서(2026-11-30_report-depth)에서 11-28 리포트를 보고 넣었을 뿐 사용자 스택을 보고 넣은 것이 아니었다.

### 구현 방향

- R1. **볼 저장소 (23곳)**

  | 분야 | 저장소 |
  |---|---|
  | 런타임·프레임워크 | `nestjs/nest`, `expressjs/express`, `expressjs/body-parser`, `expressjs/multer`, `fastify/fastify`, `fastify/middie`, `nodejs/undici`, `vercel/next.js`, `facebook/react`, `axios/axios` |
  | 데이터베이스 | `mongodb/node-mongodb-native`, `Automattic/mongoose`, `sidorares/node-mysql2`, `brianc/node-postgres`, `redis/ioredis`, `typeorm/typeorm`, `prisma/prisma` |
  | AI·개발 도구 | `anthropics/claude-code`, `openai/codex`, `google-gemini/gemini-cli`, `modelcontextprotocol/typescript-sdk`, `vercel/ai`, `langchain-ai/langchainjs` |

  `expressjs/multer`와 `fastify/middie`는 NestJS 어댑터(`@nestjs/platform-express`, `@nestjs/platform-fastify`)가 쓰는 패키지라 넣었다.
- R2. **여는 법**: 페이지마다 WebFetch로 열어 권고의 GHSA 번호, 제목, 심각도, 공개일을 받는다. 열지 못한 저장소는 조사 기록의 '확인 실패'에 적는다.
- R3. **고르는 법**: 공개일이 최근 30일 안이고 `grep -rl <GHSA> reports/security-daily-report/`로 찾아 리포트에 없는 권고만 다룬다.
  - 공개 48시간 안: 권고 상세 페이지를 WebFetch로 열고 우선순위 기준대로 '주요 항목'이나 '참고'에 쓴다. 같은 저장소의 여러 건은 한 항목으로 묶는다.
  - 48시간보다 오래됨(GitHub 보안 DB에 늦게 올라오거나 안 올라와 놓친 것): 저장소마다 '참고' 한 줄로 묶는다. 건수, 공개일, 가장 심각한 내용, 수정 버전을 쓰고 원문은 권고 목록 페이지로 둔다. P1 기준(실제 악용, KEV, 인증 없는 원격 코드 실행)에 맞으면 '주요 항목'에 쓴다.
- R4. **중복 방지**: 조사 절차 2번(OSV)에도 같은 GHSA를 리포트 전체에서 찾게 한다. 저장소에서 먼저 다룬 권고가 몇 주 뒤 OSV에 올라와도 다시 쓰지 않으려는 것이다. 심각도 상향, 실제 악용 같은 새 변화가 있으면 다룬다.
- R5. **조사 기록**: 연 저장소 수, 열지 못한 저장소, 새 권고가 없던 저장소를 적는다.

## 4. 구조

| 파일 | 바뀌는 것 |
|---|---|
| `scheduler/03-security-daily-report.md` | 조사 절차 2번(R4)과 7번(R1 ~ R3), 점검 대상 표에서 Hono 제외(D2), 조사 기록 목록(R5) |

## 5. 케이스

- C1. 12-01 첫 실행: 최근 30일의 놓친 권고가 한꺼번에 나온다. 저장소마다 한 항목으로 묶고 우선순위대로 '주요 항목'이나 '참고'에 쓴다. 시험 작성(11-30 기준)에서는 axios가 P2 주요 항목, mysql2·NestJS·middie·Fastify·mongoose·MongoDB 드라이버가 '참고'였다. 바꾼 규칙으로는 NestJS와 middie도 P2 주요 항목이 될 수 있다.
- C2. 둘째 날부터: 새로 공개된 권고만 나온다. 이미 다룬 GHSA는 grep으로 걸러진다.
- C3. 몇 주 뒤 같은 GHSA가 OSV에 올라옴: 2번에서 grep으로 찾아 건너뛴다(R4).
- C4. WebFetch가 페이지를 못 엶: 조사 기록 '확인 실패'에 저장소 이름을 적는다. "새 권고 없음"으로 쓰지 않는다.

## 6. 작업 순서

1. 기획서 작성(D1이 사용자 확인)
2. `scheduler/03-security-daily-report.md` 수정
3. WebFetch로 권고 목록 페이지에서 GHSA 번호와 공개일을 읽을 수 있는지 확인
4. 시험 작성: 하위 에이전트가 새 단계만 오늘 날짜로 실행해 '참고' 줄 초안과 조사 기록 줄을 만든다
5. 기획서 갱신, 커밋, dev·main 병합

## 7. 검증

- [x] WebFetch(하위 에이전트, 2026-11-30): `nestjs/nest`, `axios/axios` 권고 목록에서 GHSA 번호, 제목, 심각도, 공개일을 모두 읽었다. NestJS 11-12 권고 9건은 모두 High였다. 목록은 한 쪽에 10건이고 CVE 번호와 CVSS는 상세 페이지에만 있다.
- [x] 시험 작성(하위 에이전트, 2026-11-30 11:24 KST 기준, 바꾸기 전 규칙): 23곳을 모두 WebFetch로 열었고 실패는 없었다. 30일 안 권고는 9곳 61건, 이미 다룬 22건을 빼고 39건을 7개 항목으로 썼다(axios 17건 P2 주요 항목 2,179자, 나머지 6곳은 '참고' 247 ~ 343자). 모의 리포트에 `report_lint.py`를 돌려 통과했다.
- [x] 시험 작성으로 읽은 수정 버전: NestJS 12.5.0·11.2.10, `@fastify/middie` 9.3.10, axios 1.21.0·0.35.0, mysql2 3.25.0, fastify 5.12.8, mongoose 9.12.2·8.24.10·7.8.14·6.13.14
- [x] 시험 작성에서 판단이 갈린 곳은 위 '구현 변경점'대로 규칙에 반영했다.
- [ ] 12-01 아침 보안 리포트: 저장소 권고 항목, 조사 기록의 GHSA 번호, 분량 검사 통과 여부
