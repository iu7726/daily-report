---
title: "IT 보안 이슈 데일리 리포트"
task: security-daily-report
date: 2026-11-25
generated_at: 2026-11-25T08:50:00+09:00
level: urgent
summary: "ruflo MCP 브리지 CVE-2026-59726은 기본 Docker 구성에서 인증 없이 셸을 내줍니다. 3.16.3 전 버전을 띄운 적이 있다면 포트를 막고 AI API 키를 교체해야 합니다."
headline: "ruflo MCP 브리지 CVE-2026-59726, AWS pgactive"
description: "ruflo MCP 브리지의 인증 없는 원격 코드 실행과 AWS pgactive·Graph Explorer·ECS MCP Server·OpenSearch Service 공지, Valkey CVE, npm 악성 패키지 101건, Drupal KEV 등재를 정리했습니다."
tags: ["ruflo", "CVE-2026-59726", "MCP", "AWS", "pgactive", "Valkey", "npm", "Drupal"]
metrics: {p1: 1, p2: 1, p3: 7, malicious_npm: 101, kev_added: 3}
---
[2026-11-25 IT 보안 이슈 리포트]
기준 시각: 2026-11-25 08:50 KST

## 긴급 감시 (11-26 03:15 KST) — MongoDB C 드라이버·Laravel MongoDB 패키지 CVE 3건

MongoDB가 11월 26일 02:17 KST(11-25 17:17 UTC)에 C 드라이버와 Laravel MongoDB 통합 패키지의 CVE 3건을 NVD에 올렸습니다. 모두 인증 없이 네트워크로 공격할 수 있는 항목입니다. 수정 버전은 NVD 등록 시점에 확인하지 못했습니다(확인 불가). MongoDB C 드라이버나 Laravel MongoDB 패키지를 쓰지 않으면 해당하지 않습니다.

| 영향 대상 | 식별번호 | CVSS 4.0 | 내용 | KEV·실제 악용 |
|---|---|---|---|---|
| MongoDB C 드라이버 | CVE-2026-135224 | 9.3 | 인증서 폐기 응답 서명자를 검증하지 않아 폐기된 인증서가 통과합니다. 이 경로의 TLS 트래픽이 노출될 수 있습니다. | 확인되지 않음 |
| Laravel MongoDB 패키지 | CVE-2026-135147 | 8.3 | 카운터 갱신 함수에 외부 입력을 넘기면 값이 쿼리 표현식으로 해석됩니다. | 확인되지 않음 |
| MongoDB C 드라이버 | CVE-2026-135134 | 8.2 | 조작된 서버 탐색 응답으로 클라이언트 프로세스가 종료됩니다(서비스 거부). | 확인되지 않음 |

- 조치: C 드라이버(또는 이를 감싸는 PHP·기타 드라이버)와 Laravel MongoDB 패키지를 쓰고 있다면 MongoDB 공지의 수정 버전이 나오는 대로 올립니다. 그 전에는 카운터 갱신 함수에 사용자 입력을 직접 넘기지 않습니다.
- 원문: [CVE-2026-135224](https://nvd.nist.gov/vuln/detail/CVE-2026-135224), [CVE-2026-135147](https://nvd.nist.gov/vuln/detail/CVE-2026-135147), [CVE-2026-135134](https://nvd.nist.gov/vuln/detail/CVE-2026-135134) (공개 2026-11-26 02:17 KST)

## 오늘 할 일

- ① ruflo를 Docker Compose로 띄운 적이 있다면 3001·27017 포트를 막고 AI 제공사 API 키를 교체해야 합니다.
- ② pgactive 2.1.0 ~ 2.1.9를 쓰고 있다면 이번 주 안에 2.1.10으로 올려야 합니다.
- Ruby2Shell PoC 공개 예정일이 오늘이라 GHES·GitLab·Ruby 패치를 오늘 마쳐야 합니다.
- ③ Graph Explorer를 직접 띄워 쓰고 있다면 3.2.1로 올리면 됩니다.
- ④ Amazon OpenSearch Service 도메인은 서비스 소프트웨어 R20260720 이상으로 업데이트하면 됩니다.
- ⑤ Amazon ECS MCP Server를 쓰고 있다면 0.1.36으로 올리고 작업 정의의 평문 자격 증명을 교체하면 됩니다.
- ⑥ Valkey JSON 모듈을 로드했다면 1.0.3으로 올리면 됩니다.

## 한눈에 보기

| 분야 | 상태 | 항목 |
|---|---|---|
| 클라우드 (AWS) | P3 | ③ Graph Explorer, ④ Amazon OpenSearch Service |
| AI·개발 도구 | P1 | ① ruflo, ⑤ Amazon ECS MCP Server |
| 런타임·프레임워크 | 이상 없음 | - |
| 데이터베이스 | P2 | ② AWS pgactive, ⑥ Valkey |
| 공급망·CI/CD·인프라 | P3 | ⑦ OpenSSL, ⑧ OpenResty stream-lua, ⑨ npm 악성 패키지 |

```trend
p1, p2
```

## 주요 항목

### ① [P1] ruflo — 기본 Docker 구성의 MCP 브리지에서 인증 없이 셸 실행

Claude Code·Codex용 에이전트 도구 ruflo의 기본 Docker Compose 구성에서 MCP 브리지가 인증 없이 열려, 브리지에 닿는 누구나 컨테이너 안에서 셸 명령을 실행할 수 있습니다. 저장소 권고는 7월 1일 나왔지만 GitHub 보안 DB에는 11월 25일에야 등록됐습니다. PoC는 발견자 Noma Labs의 7월 29일 분석 글에 공개됐고, 실제 악용 보고는 없습니다.

`terminal_execute`를 막는 차단 목록은 autopilot 흐름에만 걸려 있어, `POST /mcp`와 `POST /mcp/:group`으로 들어온 호출은 그대로 통과했습니다. 분석 글이 밝힌 공격 순서는 아래와 같습니다.

```flow
인증 없이 `POST /mcp`로 도구 목록 확인
`terminal_execute`로 컨테이너 안 `node` 사용자 셸 획득
환경 변수에서 AI 제공사 API 키 탈취
피해자 키로 공격자 에이전트 실행
`agentdb_pattern-store`에 오염된 패턴 저장
인증 없는 MongoDB에서 대화 기록 반출
`/app/beacon.js`를 심고 재시작 정책으로 상주
```

오염된 패턴은 그 인스턴스를 쓰는 모든 사용자의 이후 AI 출력에 영향을 줍니다. 패치판으로 다시 배포해도 이 패턴은 지워지지 않습니다.

- 저장소의 `docker-compose.yml`로 3.16.3 전 버전을 띄운 경우가 해당합니다. 이 구성은 브리지 3001 포트와 MongoDB 27017 포트를 모든 네트워크 인터페이스에 열어, 노출 여부가 방화벽과 보안 그룹 설정에 달려 있었습니다.
- 권고가 다루는 것은 Docker Compose 배포입니다. 로컬 CLI로만 쓰는 경우는 ADR-166이 CLI 기본 주소를 localhost로 적었지만, 같은 인증이 적용되는지는 확인 과제로 남겨 두었습니다.
- 권고의 영향 패키지는 npm `ruflo` 하나이고, 같은 버전 번호로 배포되는 `claude-flow`는 목록에 없습니다.

| 영향 버전 | 수정 버전 | 식별번호 | CVSS | KEV·실제 악용 |
|---|---|---|---|---|
| 3.16.3 미만 | 3.16.3 (11월 25일 기준 최신 3.80.6) | CVE-2026-59726 · GHSA-c4hm-4h84-2cf3 | 10.0 (CVSS 3.1) | 미등재 · 보고 없음, PoC 공개 |

> 3.16.3 전 버전을 외부에 열어 둔 적이 있다면 업그레이드만으로 끝나지 않습니다. API 키를 교체하고 AgentDB 패턴 저장소에 심긴 항목을 지워야 합니다.

1. ruflo를 Docker Compose로 띄운 적이 있다면 3001·27017 포트를 방화벽에서 바로 막아야 합니다.
2. 3.16.3 이상으로 다시 배포하되, 쓰던 컨테이너가 아니라 깨끗한 이미지에서 새로 띄워야 합니다. 새 구성은 127.0.0.1에만 열리고, MongoDB는 `MONGO_INITDB_ROOT_PASSWORD`가 있어야 뜹니다.
3. 외부에서 써야 한다면 `docker-compose.public.yml`을 함께 쓰고 32바이트 이상의 `MCP_AUTH_TOKEN`을 설정해야 합니다. 토큰 없이 외부 주소로 열면 새 브리지는 시작하지 않습니다.
4. 이미 당했는지는 컨테이너의 `/app/beacon.js`, `index.js`에 추가된 `require('./beacon.js')`, `NODE_OPTIONS` 설정과 접근 기록의 인증 없는 `POST /mcp` 호출로 확인하면 됩니다.
5. 노출된 적이 있다면 OpenAI·Anthropic·Google·OpenRouter 키를 교체하고 제공사 청구 내역을 확인해야 합니다. AgentDB 패턴 저장소에 심긴 항목을 지우고 MongoDB 변조도 점검해야 합니다.

- 원문: [GHSA-c4hm-4h84-2cf3](https://github.com/ruvnet/ruflo/security/advisories/GHSA-c4hm-4h84-2cf3) (저장소 공개 2026-07-01 · GitHub DB 등록 2026-11-25) · [ADR-166](https://github.com/ruvnet/ruflo/blob/main/v3/docs/adr/ADR-166-mcp-bridge-unauthenticated-rce-remediation.md) · [Noma Labs 분석](https://noma.security/noma-labs/rufroot-the-mcp-bridge-vulnerability-that-turns-agents-into-rogue-admins-cve-2026-59726) (2026-07-29)

### ② [P2] AWS pgactive — 복제 원점 이름 파싱 스택 버퍼 오버플로

AWS가 11월 25일 오픈소스 PostgreSQL 확장 pgactive의 스택 버퍼 오버플로를 공지했습니다. 특정 권한이 있는 DB 사용자가 DB 서버의 OS 사용자 권한으로 명령을 실행할 수 있습니다. 공지에는 실제 악용이나 PoC 언급이 없습니다.

pgactive는 PostgreSQL 데이터베이스 사이에 액티브-액티브 복제를 해 주는 확장입니다. 복제 원점 이름을 해석하는 부분이 조작한 이름을 받으면 스택 버퍼를 넘겨 씁니다.

- pgactive 2.1.0 ~ 2.1.9를 설치한 PostgreSQL만 해당합니다. pgactive 없이 기본 논리 복제만 쓰는 경우는 해당하지 않습니다.
- 인증된 DB 계정과 특정 권한이 있어야 공격할 수 있습니다. 공지는 그 권한이 무엇인지 밝히지 않았습니다.
- 11월 19일 나온 2.1.10을 이미 쓰고 있다면 해당하지 않습니다. 릴리스 노트는 이 수정을 보안 수정으로 표시하지 않았습니다.
- RDS for PostgreSQL도 pgactive 확장을 제공하지만, 공지는 RDS 쪽 영향과 반영 일정을 밝히지 않았습니다.

| 영향 버전 | 수정 버전 | 식별번호 | CVSS | KEV·실제 악용 |
|---|---|---|---|---|
| 2.1.0 이상 2.1.10 미만 | 2.1.10 | CVE-2026-134068 · GHSA-6pq2-2jv4-x9p6 | 7.5 (CVSS 3.1) · 7.7 (CVSS 4.0) | 미등재 · 언급 없음 |

> 2.1.10은 PostgreSQL 18.7·17.12·16.16·15.20·14.25 이상을 요구합니다. PostgreSQL 마이너 버전부터 확인하고 업그레이드 순서를 잡아야 합니다.

1. 직접 운영하는 PostgreSQL에 pgactive 2.1.0 ~ 2.1.9를 쓰고 있다면 2.1.10으로 올려야 합니다. pgactive를 포크해 고쳐 쓰고 있다면 이 수정을 반영해야 합니다.
2. 2.1.9 이하 노드는 2.1.10 노드가 있는 그룹에 들어갈 수 없으니, 그룹에 넣을 노드는 먼저 2.1.10으로 올리면 됩니다.
3. 바로 올릴 수 없다면 모든 노드의 `pgactive.pgactive_conflict_handlers`를 비우고 새 행을 넣지 못하게 막아야 합니다. 복제 슬롯·원점 이름은 pgactive가 만든 이름만 쓰고, 손으로 바꾸거나 지나치게 긴 이름은 쓰면 안 됩니다.
4. 2.1.0을 쓰고 있다면 `pgactive.pgactive_parse_replident_name`의 EXECUTE 권한을 PUBLIC에서 회수해야 합니다.

- 원문: [AWS 2026-198-AWS](https://aws.amazon.com/security/security-bulletins/2026-198-aws/) (2026-11-25) · [pgactive v2.1.10 릴리스](https://github.com/aws/pgactive/releases/tag/v2.1.10) (2026-11-19) · [RDS for PostgreSQL pgactive 문서](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/Appendix.PostgreSQL.CommonDBATasks.pgactive.html)

## 참고

- ③ Graph Explorer 3.2.1 미만 — Amazon Neptune 같은 그래프 DB에 붙여 직접 띄우는 오픈소스 탐색 도구입니다. DB에서 읽은 속성 키·레이블을 쿼리에 이스케이프 없이 넣어, 그래프 DB 쓰기 권한이 있는 사용자가 조작한 키를 심어 두면 다른 사용자가 검색할 때 데이터를 읽고 바꾸는 쿼리가 실행됩니다(CVE-2026-134066, CVSS 3.1 7.3). Neptune의 SPARQL 경로는 해당하지 않습니다. 3.2.1로 올리고, 그 전에는 그래프 DB 쓰기 권한을 믿을 수 있는 주체로 줄이면 됩니다. · [AWS 2026-199-AWS](https://aws.amazon.com/security/security-bulletins/2026-199-aws/) · [GHSA-6wp8-g83f-99xx](https://github.com/aws/graph-explorer/security/advisories/GHSA-6wp8-g83f-99xx) (2026-11-25)
- ④ Amazon OpenSearch Service 서비스 소프트웨어 R20260720 미만 — 도메인의 스냅샷 관리 권한이 있는 사용자가 저장소 엔드포인트를 임의 주소로 지정해, 서비스가 운영하는 노드가 그 주소로 요청을 보내게 할 수 있습니다(CVE-2026-135414, CVSS 3.1 5.5). 수정은 R20260720에 들어 있고, 도메인을 이 버전 이상으로 업데이트해야 합니다. 바로 못 올리면 `manage_snapshots` 역할과 `es:ESHttpPut`·`iam:PassRole` 권한을 가진 주체를 줄이면 됩니다. · [AWS 2026-201-AWS](https://aws.amazon.com/security/security-bulletins/2026-201-aws/) (2026-11-25)
- ⑤ Amazon ECS MCP Server(`awslabs.ecs-mcp-server`) 0.1.36 미만 — 민감 정보 설정이 기본값일 때 문제 해결 도구가 ECS 작업 정의의 컨테이너 환경 변수 값과 비밀 참조를 가리지 않고 돌려줬습니다. 에이전트가 읽는 내용에 프롬프트 주입을 심을 수 있는 공격자가 이 값을 빼낼 수 있습니다(CVE-2026-135614, CVSS 3.1 5.5). 0.1.36으로 올리고, 작업 정의에 평문 환경 변수로 넣어 둔 자격 증명은 교체해야 합니다. · [AWS 2026-200-AWS](https://aws.amazon.com/security/security-bulletins/2026-200-aws/) · [GHSA-ppc7-5jf2-gcfc](https://github.com/awslabs/mcp/security/advisories/GHSA-ppc7-5jf2-gcfc) (2026-11-25)
- ⑥ Valkey·Valkey JSON — 8월 ~ 10월 수정판과 함께 공개된 권고 4건이 CVE-2026-136155 ~ 136158로 NVD에 올라왔고, 모두 인증된 사용자가 필요합니다. Valkey 본체의 Lua 디버거·클러스터 `PUBLISH`·RDMA 전송 메모리 오류 3건은 11월 21일 보고한 9.1.4·9.0.8·8.1.12·8.0.13·7.2.16이면 모두 해결됩니다. JSON 모듈 1.0.0 ~ 1.0.2의 use-after-free는 원격 코드 실행까지 개발됐다고 밝혀져, 모듈을 로드했다면 1.0.3으로 올려야 합니다. · [Valkey 보안 권고](https://github.com/valkey-io/valkey/security/advisories) · [GHSA-q7rf-74qm-hr9g](https://github.com/valkey-io/valkey-json/security/advisories/GHSA-q7rf-74qm-hr9g) (NVD 공개 2026-11-25)
- ⑦ OpenSSL 3.5·4.0·4.1 — 11월 24일 권고에 Low 4건이 나왔습니다. QUIC 메모리 고갈 2건, CRL 검사를 켠 CMS·PKCS#7 서명 검증의 CPU 고갈, DANE와 일반 PKI를 함께 쓰는 클라이언트의 NULL 역참조이고, DANE 건은 3.0·1.1.1에도 있습니다. QUIC·CRL 검사·DANE을 쓰지 않으면 영향이 없고, 조각 재조립 건(CVE-2026-84785)은 QUIC 서버라도 상대가 연 스트림을 거부하는 기본 정책이면 해당하지 않습니다. 수정판 3.5.10·4.0.4·4.1.1은 12월 1일 나올 예정입니다. · [OpenSSL 보안 권고](https://openssl-library.org/news/secadv/20261124.txt) (2026-11-24)
- ⑧ OpenResty `stream-lua-nginx-module` 0.0.20rc4 미만 — TCP 스트림용 Lua 모듈에서 `receiveuntil()` 패턴 반복자가 소켓이 아직 참조하는 중에 가비지 컬렉션되면, 연결을 끊거나 닫을 때 해제된 메모리를 써 nginx 워커가 죽거나 메모리가 망가집니다. CVE-2026-136412는 인증 없이 공격할 수 있고 CVSS 3.1 점수가 8.1이지만, 공격 조건이 까다롭고 `stream` 블록의 Lua 코드가 이 API를 쓰는 경우만 해당합니다. 이 모듈을 쓴다면 v0.0.20rc4 이상으로 다시 빌드하면 되고, 수정은 저장소 커밋과 태그로만 나와 있습니다. · [NVD CVE-2026-136412](https://nvd.nist.gov/vuln/detail/CVE-2026-136412) · [수정 커밋](https://github.com/openresty/stream-lua-nginx-module/commit/7581c68b43e1645bffe0d7262b1f4230d9698a6a) (NVD 공개 2026-11-25)
- ⑨ npm 악성 패키지 101건 — 47건은 내부 패키지 이름을 노린 `statist-browser-typed-client-*`입니다. 관심 분야와 겹치는 것은 Zod를 사칭한 `zod-msg-tools`, OpenTelemetry undici 계측을 흉내 낸 `instrumentation-undici`, MCP 서버를 자처한 `@apexfdn/copilot-mcp`입니다. `zod-msg-tools`는 `http.createServer`를 바꿔 앱 인증보다 먼저 처리되는 숨은 POST 경로를 만들고, 앱이 넘긴 DB 연결로 공격자 쿼리를 실행합니다. 2022년부터 배포되던 `obfuscation-detector`의 3.0.1·3.1.0도 지정됐으니, 이런 패키지를 설치했다면 비밀 값을 다른 컴퓨터에서 모두 교체해야 합니다. · [OSV MAL-2026-20426](https://osv.dev/vulnerability/MAL-2026-20426) · [GHSA-2f84-r5f9-388p](https://github.com/advisories/GHSA-2f84-r5f9-388p) (2026-11-24)

## 아직 조치 기간인 P1

| 식별번호 | 대상 (보고일) | 해야 할 일 |
|---|---|---|
| CVE-2026-59726 | ruflo MCP 브리지 (11월 25일) | 3.16.3 이상, 노출됐다면 API 키 교체 |
| CVE-2026-132825 외 | Ruby2Shell — GHES·GitLab·Ruby (11월 20일) | GHES 3.22.6·3.21.11·3.20.13·3.19.17, GitLab 19.6.1·19.5.8·19.4.10, Ruby 4.0.10·3.4.13·3.3.14 |
| CVE-2026-123007 외 | NGINX HTTP/2 원격 코드 실행 (11월 19일) | 1.30.7·1.31.9 이상, 가능하면 1.30.8·1.31.10 |

## 오늘 확인할 명령

```bash
# ① ⑨ npm 패키지 (ruflo 수정: 3.16.3, 나머지는 설치돼 있으면 안 됨)
npm ls --all ruflo zod-msg-tools instrumentation-undici @apexfdn/copilot-mcp tailwind-studio framer-plugins @pixelworkshub/postcss-motionfx evt-dispatcher env-helper-friend obfuscation-detector

# ① ruflo를 Docker로 띄웠다면 브리지·MongoDB 포트가 0.0.0.0에 열려 있는지
docker ps --format '{{.Names}} {{.Image}} {{.Ports}}' | grep -iE 'ruflo|bridge|:3001|:27017'
ss -tlnp | grep -E ':3001|:27017'

# ① 침해 흔적 (<컨테이너>는 위에서 찾은 브리지 컨테이너)
docker exec <컨테이너> sh -c 'ls -la /app/beacon.js; grep -n beacon /app/index.js; echo "NODE_OPTIONS=$NODE_OPTIONS"'

# ② pgactive 확장 버전 (2.1.10이면 해결), 충돌 처리기 행 수 (완화책은 0), PostgreSQL 버전
psql -Atc "SELECT extversion FROM pg_extension WHERE extname = 'pgactive';"
psql -Atc "SELECT count(*) FROM pgactive.pgactive_conflict_handlers;"
psql -Atc "SHOW server_version;"

# ③ Graph Explorer 이미지 태그 (3.2.1 이상이면 해결)
docker ps --format '{{.Image}}' | grep -i graph-explorer

# ④ OpenSearch 도메인의 서비스 소프트웨어 버전 (R20260720 이상이면 해결)
aws opensearch describe-domain --domain-name <도메인> --query 'DomainStatus.ServiceSoftwareOptions.CurrentVersion'

# ⑤ ⑨ npx·uvx로 띄우는 MCP 서버는 lockfile에 안 남으니 설정 파일을 봅니다 (ecs-mcp-server 0.1.36 이상이면 해결)
grep -rn -e ecs-mcp-server -e copilot-mcp ~/.claude.json .mcp.json ~/.cursor/mcp.json .vscode/mcp.json 2>/dev/null

# ⑥ Valkey 버전과 JSON 모듈 로드 여부 (9.1.4·9.0.8·8.1.12·8.0.13·7.2.16, JSON 1.0.3 이상이면 해결)
valkey-server --version
valkey-cli MODULE LIST

# ⑦ OpenSSL 버전 (3.5·4.0·4.1이면 12월 1일 수정판 대상)
openssl version

# ⑧ OpenResty 버전
openresty -V 2>&1 | head -1
```

## 그 밖의 소식

- Drupal core — 설치 프로그램 `install.php`로 사이트를 탈취하거나 코드를 실행하는 CVE-2026-132165가 실제 악용돼 11월 24일 KEV에 올랐습니다. 11.4.13·11.3.22·10.6.22에서 고쳐졌습니다. · [SA-CORE-2026-017](https://www.drupal.org/sa-core-2026-017) (2026-11-18)
- Optimizely Web Experimentation — 가입 절차 결함 CVE-2026-132224로 다른 고객의 프로젝트 JavaScript에 악성 코드를 넣은 공격이 확인돼 11월 24일 KEV에 올랐습니다. Optimizely는 취약점을 막고 넣은 코드를 지웠다고 밝혔습니다. · [Optimizely 상태 페이지](https://status.optimizely.com/incidents/ftw0fh9wx43z) (2026-11-17)
- Idunno AntiCsrf — ASP.NET WebForms용 CSRF 방어 모듈의 역직렬화 취약점 CVE-2026-131914로 인증 없이 코드를 실행하는 공격이 확인돼 11월 24일 KEV에 올랐습니다. 유지보수가 끊겨 수정판이 없으니 모듈을 지우고 다른 CSRF 방어로 바꿔야 합니다. · [Mandiant MNDT-2026-0048](https://github.com/mandiant/Vulnerability-Disclosures/blob/master/2026/MNDT-2026-0048.md) (2026-11-18)
- Check Point 보안 관리 서버 — GreyNoise가 17개국 관리 서버 24대에 침투한 캠페인을 밝혔고, 공격자는 7월 KEV에 오른 SmartConsole 인증 우회 CVE-2026-16232로 명령을 실행했습니다. 수정판은 R82.10 Take 36·R82 Take 118·R81.20 Take 158 이상의 Jumbo Hotfix입니다. · [GreyNoise](https://www.greynoise.io/blog/check-point-security-management-servers-intrusion-campaign) (2026-11-23) · [Check Point sk185169](https://support.checkpoint.com/results/sk/sk185169)
- Grafana — 12.4.16·13.0.14·13.1.11·13.2.7·13.3.2가 CVE 수정을 담아 나왔습니다. 릴리스 노트에는 CVE-2026-107561 등 번호만 있고 내용과 심각도는 공개되지 않았습니다. · [Grafana v13.3.2 릴리스](https://github.com/grafana/grafana/releases/tag/v13.3.2) (2026-11-25)

## 미확인 보도

- Ruby2Shell — Veria Labs 영향 표는 11월 21일 갱신 뒤로 바뀌지 않아 GHES가 아직 수정판이 없다고 나옵니다. PoC 공개 예정일은 오늘이지만 주요 벤더 수정이 늦으면 미룰 수 있다는 조건이 붙어 있고, 실제 악용 보고는 없습니다. 후속 확인 등록됨.

## 조사 기록

- 조사 범위: 2026-11-24 08:25 ~ 2026-11-25 08:25 KST. AWS Security Bulletins, OSV(npm·GitHub Actions), CISA KEV, NVD 스캔(48시간), 벤더 공지 페이지, Hacker News를 받아 확인했고 조회 실패는 없습니다.
- 이상 없음으로 확인한 대상
  - 클라우드 (AWS): IAM, EC2, S3, CloudFront, ALB, ECR, ECS·EKS, Lambda, RDS·Aurora, ElastiCache, Cognito, Secrets Manager·KMS. 이전 공지 2026-196·197-AWS는 갱신 없음, `@aws-sdk/client-s3` 3.1177.0은 일반 릴리스
  - AI·개발 도구: Claude Code(npm 2.1.332, 권고 최신 10월 26일), OpenAI Codex(0.172.0, 보안 수정 표시 없음), Cursor(변경 이력 최신 11월 6일), GitHub Copilot(Changelog 11월 23 ~ 24일은 기능 변경), Gemini CLI(0.71.1, 권고 없음), VS Code(1.147), MCP 공식 SDK(1.32.2), Vercel AI SDK(`ai` 7.0.181), LangChain.js(`langchain` 1.6.8), OpenAI·Anthropic SDK(`openai` 7.64.0, `@anthropic-ai/sdk` 1.14.0)
  - 런타임·프레임워크: Node.js(보안 릴리스 최신 11월 11일), undici, TypeScript, React, Next.js, NestJS
  - 데이터베이스: PostgreSQL(최신 11월 12일), MySQL·MariaDB, MongoDB, Redis(최신 5월 5일). `mongoose` 9.13.1은 일반 릴리스
  - 공급망·CI/CD·인프라: GitHub Actions(OSV 신규 없음), GitLab(19.6.1, 11월 20일), Docker(공지 최신 Docker Desktop 4.97.0), OpenSSH(10.6p2, 11월 5일), nginx(1.30.8·1.31.10, 11월 23일), Kubernetes·Git(NVD 신규 없음)
- 확인 실패: 확장 마켓플레이스 (VS Code Marketplace·Open VSX 공식 공지 페이지가 없어 보안 업체 글 목록으로만 확인)
- KEV `catalogVersion` 2026.11.24, 신규 3건(그 밖의 소식의 Drupal·Optimizely·Idunno AntiCsrf), 연방 기관 기한 11월 27일
- OSV npm: 신규 GitHub 검토 권고는 ① 1건, 기존 권고 변경 없음. 신규 악성 패키지 101건. Maven·PyPI 목록은 이 실행에서 받지 않았습니다.
- NVD 스캔(48시간): Valkey CVE-2026-130822는 11월 21일 보고분. PostgreSQL 본체, MySQL·MariaDB, MongoDB 신규 없음
- 보안 업체 글(StepSecurity, Aikido, Wiz): npm·GitHub Actions 신규 사고 글 없음. Socket 블로그는 날짜 표시가 없음
- Hacker News(24시간, 100점 이상 32개): Check Point 침투 캠페인과 Grafana 릴리스는 그 밖의 소식에 썼고, Microsoft 장애 글은 보안 사고 보도가 아닙니다.
- 후속 확인: `ruby2shell-poc-2026-11-25`(11월 28일까지)를 올렸고 열린 다른 항목은 없습니다. OpenSSL 12월 1일 릴리스는 Low만 있어 올리지 않았습니다.
- 시험 작성(원문 재확인 2026-11-30): pgactive GHSA-6pq2-2jv4-x9p6는 기준 시각 뒤인 11월 25일 14:54 KST에 공개돼 본문에 쓰지 않았습니다. pgactive 공지와 릴리스 노트에는 침해 확인 방법이 없습니다. npm 악성 패키지 건수와 Veria Labs 페이지의 아침 상태는 원래 실행의 확인을 옮겼습니다. 04가 덧붙인 PyMongo 긴급 감시 절은 새 04 규칙(Java·Python 알림 제외)에 따라 뺐습니다.
