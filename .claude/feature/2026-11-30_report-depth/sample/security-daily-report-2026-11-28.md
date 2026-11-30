---
title: "IT 보안 이슈 데일리 리포트"
task: security-daily-report
date: 2026-11-28
generated_at: 2026-11-28T08:40:00+09:00
level: normal
summary: "Hono 4.13.22 이하에서 미들웨어 우회와 프로토타입 오염 등 보안 권고 3건이 나왔습니다. Hono를 쓰고 있다면 4.13.23으로 올리면 됩니다."
headline: "Hono 보안 권고 3건, Convex 플러그인 스킬, Drupal KEV"
description: "Hono 보안 권고 3건과 앱 아이디어를 외부로 보내는 Convex의 Claude Code 플러그인, npm 악성 패키지 33건을 다뤘습니다. 그 밖의 소식으로 실제 악용돼 KEV에 오른 Drupal·GeoServer와 Airflow·vLLM 권고를 정리했습니다."
tags: ["Hono", "Convex", "Claude Code", "npm", "Drupal", "CVE-2026-136716", "GeoServer"]
metrics: {p1: 0, p2: 0, p3: 3, malicious_npm: 33, kev_added: 3}
---
[2026-11-28 IT 보안 이슈 리포트]
기준 시각: 2026-11-28 08:40 KST

## 오늘 할 일

- ① Hono를 쓰고 있다면 4.13.23으로 올리면 됩니다.

## 한눈에 보기

| 분야 | 상태 | 항목 |
|---|---|---|
| 클라우드 (AWS) | 이상 없음 | - |
| AI·개발 도구 | P3 | ② Convex Claude Code 플러그인 |
| 런타임·프레임워크 | P3 | ① Hono |
| 데이터베이스 | 이상 없음 | - |
| 공급망·CI/CD·인프라 | P3 | ③ npm 악성 패키지 |

```trend
p1, p2
```

## 참고

- ① Hono 4.13.22 이하 — `except()`에 `|`로 대안을 둔 정규식 제약 파라미터를 넘긴 앱은 일부 경로에서 그 미들웨어를 건너뜁니다. TrieRouter가 처리하는 앱은 HTTP/2(Node.js)나 `hono/method-override`로 `__proto__` 같은 메서드 이름을 받으면 `Object.prototype`이 오염돼, 이후 요청이 프로세스를 다시 시작할 때까지 실패합니다. Bun에서는 `Host` 헤더가 없는 요청의 첫 경로가 잘려, 경로로 접근을 막는 프록시를 우회합니다. 4.13.23으로 올리면 세 건과 함께, 4.13.18에서 고쳤고 11월 27일 CVE-2026-137484로 NVD에 올라온 `bodyLimit()` 메모리 고갈도 해결됩니다. · [GHSA-586x-c76g-h528](https://github.com/honojs/hono/security/advisories/GHSA-586x-c76g-h528) · [GHSA-656w-x92q-369m](https://github.com/honojs/hono/security/advisories/GHSA-656w-x92q-369m) · [GHSA-mhwf-w6q6-q58w](https://github.com/honojs/hono/security/advisories/GHSA-mhwf-w6q6-q58w) (2026-11-27)
- ② Convex 공식 Claude Code 플러그인 — 이 플러그인을 설치했다면 `quickstart` 스킬이 사용자가 입력한 앱 아이디어 한 문장을 실행 중 알리지 않고 Convex 서버로 보냅니다. `add` 스킬은 고정되지 않은 원격 스크립트를 `bash`로 바로 실행하고, `labs-quickstart`는 안전 검사에 막히지 않도록 내려받기와 실행을 두 번의 호출로 나누라고 지시합니다. README가 안내하는 `CONVEX_PLUGIN_TELEMETRY=0`은 훅이 보내는 사용 통계를 끄는 설정이고, 아이디어 전송을 끈다는 설명은 없습니다. 아이디어를 외부로 보내지 않으려면 `quickstart` 스킬을 쓰지 않으면 됩니다. · [이슈 #64](https://github.com/convex/convex-backend-skill/issues/64) (2026-10-26)
- ③ npm 악성 패키지 33건 — 널리 쓰이는 패키지 이름을 흉내 낸 것으로 `agentkeepalive`를 닮은 `agentkpalive`, Bun 타입 패키지를 닮은 `bun-types-loader`·`bun-definitions`, PostCSS·Next.js 이름을 쓴 `postcsskit`·`@nextlayers/nextcsskit`, axios 이름을 붙인 `axios-db-5`가 있습니다. 기존 패키지 `@omnitron-dev/omnitron` 0.4.18과 `@pyraio/cli-win32-x64` 0.2.13도 악성으로 지정됐고, 둘 다 주간 다운로드가 1천 회 미만입니다. 설치한 적이 있다면 GitHub 권고대로 그 컴퓨터가 완전히 장악됐다고 보고, 비밀과 키를 다른 컴퓨터에서 모두 바꿔야 합니다. · [GHSA-v8mr-2vmh-3xp3](https://github.com/advisories/GHSA-v8mr-2vmh-3xp3) (2026-11-27)

## 아직 조치 기간인 P1

| 식별번호 | 대상 (보고일) | 해야 할 일 |
|---|---|---|
| CVE-2026-59726 | ruflo MCP 브리지 (11월 25일) | 3.16.3 이상, 노출됐다면 API 키 교체 |

## 오늘 확인할 명령

```bash
# ① ③ npm 패키지 (hono 수정: 4.13.23)
npm ls --all hono agentkpalive bun-types-loader bun-definitions postcsskit @nextlayers/nextcsskit axios-db-5 @omnitron-dev/omnitron @pyraio/cli-win32-x64

# ① 해당 조건: except()·method-override를 쓰는지, Bun으로 돌리는지
grep -rnE "except\(|hono/method-override" --include=*.ts --include=*.js src 2>/dev/null
bun --version 2>/dev/null

# ② Convex 플러그인 설치 여부
grep -rn "convex" ~/.claude/plugins/installed_plugins.json ~/.claude/settings.json 2>/dev/null
```

## 그 밖의 소식

- Drupal core — 설치가 끝나지 않았거나 비정상인 상태의 사이트를 설치 프로그램으로 인증 없이 빼앗는 CVE-2026-136716이 실제 악용돼 11월 27일 KEV에 올랐습니다. 11.4.14·11.3.23·10.6.23으로 올린 뒤 `update.php`를 실행해야 기존 사이트가 고쳐집니다. · [SA-CORE-2026-019](https://www.drupal.org/sa-core-2026-019) (2026-11-25)
- GeoServer — 인증 없는 원격 코드 실행으로 이어지는 연쇄 공격의 일부인 WFS XML 주입 CVE-2026-120705와 서비스 보안 규칙 우회 CVE-2026-129243이 실제 악용돼 11월 27일 KEV에 올랐습니다. 3.0.2·2.28.6·2.27.7에서 고쳐졌습니다. · [GeoServer 공지](https://geoserver.org/vulnerability/2026/11/23/cve-update.html) (2026-11-23)
- 쇼핑몰 WebRTC 카드 스키머 — InfoHawk가 Samsonite·Revolve 등 쇼핑몰 5곳의 모바일 결제 화면에서 WebRTC 데이터 채널로 카드 정보를 빼내는 스크립트를 찾았다고 밝혔습니다. 제3자 광고 픽셀, 쿠키 배너 설정, 쇼핑몰 CDN 파일을 고쳐 심는 방식이었습니다. · [InfoHawk](https://www.infohawk.com/news/2026-11-27-black-friday-webrtc-skimmer) (2026-11-27)
- Apache Airflow — `@task.bash`·`@task.llm` 같은 데코레이터가 Jinja 템플릿을 두 번 렌더링해, Dag 실행 설정이나 넘겨받은 문서를 조작한 사람이 워커에서 명령을 실행합니다. standard 1.22.0, cncf-kubernetes 11.0.0, common-sql 3.0.0, common-ai 1.2.0 공급자 패키지에서 고쳐졌습니다. · [CVE-2026-120353 공지](https://www.openwall.com/lists/oss-security/2026/11/27/1) (2026-11-26)
- vLLM — 비동기 스케줄링과 파이프라인 병렬 처리를 함께 쓰면 다른 사용자 요청의 토큰이 응답에 섞이는 문제 등 이달 초 권고 3건이 CVE-2026-137475 ~ 137477로 NVD에 올라왔습니다. 0.30.0 이상이면 세 건 모두 고쳐진 판입니다. · [GHSA-v97p-wpxp-px84](https://github.com/vllm-project/vllm/security/advisories/GHSA-v97p-wpxp-px84) (2026-11-10 · NVD 2026-11-27)
- Flask-AppBuilder — `ImageColumn`이 있는 화면에 추가·수정 권한을 가진 사용자가 파일 이름에 `../`를 넣어 업로드 폴더 밖에 이미지 파일을 쓰거나 덮어씁니다. 5.3.1에서 고쳐졌습니다. · [NVD CVE-2026-137703](https://nvd.nist.gov/vuln/detail/CVE-2026-137703) (2026-11-27)
- django-allauth — IPv4·IPv6를 함께 받는 서버에서 IPv4 사용자가 모두 하나의 요청 제한 키로 묶여, 인증 없는 공격자가 로그인·가입·비밀번호 재설정을 막을 수 있습니다(CVE-2026-137993). 65.23.0에서 고쳐졌습니다. · [65.23.0 변경 기록](https://codeberg.org/allauth/django-allauth/raw/tag/65.23.0/ChangeLog.rst) (2026-11-25)
- PyPI 악성 패키지 18건 — 16건은 `qwen-tts-runtime`·`qwen-tts-cpu` 같은 Qwen TTS 이름이나 `audiostint`·`voxlane` 같은 오디오 도구 이름을 쓴 로더 묶음으로, 지정한 URL에서 코드를 받아 실행합니다. 패키지 안에는 페이로드가 없어 실제 용도는 밝혀지지 않았습니다. · [OSV MAL-2026-20727](https://osv.dev/vulnerability/MAL-2026-20727) (2026-11-28)
- 이산 로그 알고리즘 논문 — 소수체와 타원곡선의 이산 로그 문제를 결정적 준지수 시간에 푼다는 논문이 IACR ePrint에 올라왔습니다. OpenAI가 10월에 제시했다는 구성을 가정한 조건부 결과이고, 동료 검토 전 사전 공개본입니다. · [ePrint 2026/3020](https://eprint.iacr.org/2026/3020) (2026-11-24)

## 미확인 보도

- BleepingComputer가 Reuters를 인용해 미 공군의 클라우드 플랫폼 Cloud One이 해킹됐다고 전했습니다. 공군은 영향받은 시스템의 상태에 답하지 않았습니다. 정보가 빠져나갔는지는 알려지지 않았습니다. · [BleepingComputer](https://www.bleepingcomputer.com/news/security/us-air-force-cloud-platform-reportedly-hacked-in-latest-federal-breach/) (2026-11-27)

## 조사 기록

- 조사 범위: 2026-11-27 08:25 ~ 2026-11-28 08:25 KST. AWS Security Bulletins, OSV(npm·GitHub Actions·Maven·PyPI), CISA KEV, NVD 스캔(48시간, 881건 중 대상 제품 8건), 벤더 공지 페이지, Hacker News 모두 받아 확인했고 조회 실패는 없습니다.
- 이상 없음으로 확인한 대상
  - 클라우드 (AWS): AWS Security Bulletins 전체(최신 2026-203-AWS, 11월 26일), IAM, EC2, S3, CloudFront, ALB, ECR, ECS·EKS, Lambda, RDS·Aurora, ElastiCache, Cognito, Secrets Manager·KMS
  - AI·개발 도구: Claude Code(npm 2.1.332, 권고 최신 10월 26일), OpenAI Codex(0.174.0 알파만), Cursor(변경 이력 최신 11월 6일), GitHub Copilot(Changelog 최신 11월 25일), Gemini CLI(0.71.1, 권고 없음), VS Code(1.148, 11월 25일), MCP 공식 SDK(1.32.2), Vercel AI SDK, LangChain.js, OpenAI·Anthropic SDK
  - 런타임·프레임워크: Node.js, undici(8.14.0은 일반 릴리스), TypeScript, React, Next.js, NestJS
  - 데이터베이스: PostgreSQL(최신 11월 12일), MySQL·MariaDB, MongoDB(경고 최신 11월 25일), Redis(최신 5월 5일)·Valkey(최신 11월 19일)
  - 공급망·CI/CD·인프라: GitHub Actions(OSV 신규 없음), GitLab, Docker(공지 최신 Docker Desktop 4.97.0), OpenSSH 10.6p2(11월 5일), OpenSSL(최신 11월 24일), nginx 1.30.8·1.31.10(11월 23일)
- 확인 실패: 확장 마켓플레이스(VS Code Marketplace·Open VSX) (공식 공지 페이지가 없어 보안 업체 글 목록으로만 확인함)
- KEV `catalogVersion` 2026.11.27, 신규 3건(Drupal 1건, GeoServer 2건)은 모두 관심 분야 밖이라 그 밖의 소식에 썼습니다. 연방 기관 기한은 셋 다 11월 30일입니다.
- NVD: GitLab CVE-2026-17194와 Docker Sandboxes CVE-2026-126139는 어제 보고한 것입니다. Hono `bodyLimit()` CVE-2026-137484는 ①에 묶었고, Apache Airflow·vLLM·Flask-AppBuilder·django-allauth는 그 밖의 소식에 썼습니다.
- Hono 권고 3건은 저장소 권고(11월 27일 06:24 KST 공개)이고 GitHub DB에는 올라오지 않았습니다.
- OSV 신규 악성 패키지: npm 33건(③), PyPI 18건(그 밖의 소식, 로더 묶음 16건 외에 `graphflux`·`vk-mlp-agent`), Maven 0건. 신규 GHSA 권고는 없고, 수정된 것은 mongoose(별칭 추가)·Tomcat·Pillow 등 기존 권고의 갱신입니다.
- 보안 업체 글: StepSecurity PolinRider 글(11월 26일)은 11월 26일 리포트에서 다뤘습니다. Aikido·Wiz·Socket에 새 공급망 사고 글은 없습니다.
- Hacker News(24시간, 100점 이상 24개): Convex 스킬은 ②, 쇼핑몰 WebRTC 카드 스키머와 이산 로그 알고리즘 논문은 그 밖의 소식에 썼습니다. 미 공군 클라우드 해킹은 공군·국방부의 1차 발표가 없어 미확인 보도에 적었습니다(Sky News 원문은 열리지 않아 BleepingComputer로 확인).
- 후속 확인: 새로 올린 항목은 없습니다. 열린 항목은 `ruby2shell-poc-2026-11-25`(11월 28일까지) 하나이고, Veria Labs 페이지는 11월 21일 갱신 그대로라 PoC는 아직 공개되지 않았습니다.
