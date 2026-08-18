# Enterprise AI 파트너 아키텍트 플레이북

> Claude Enterprise · Gemini Enterprise · ChatGPT Enterprise
> 3개 제품의 도입 아키텍팅 및 구축을 위한 가이드

---

## 📁 프로젝트 구조

```
EnterpriseAI/
├── md/                          ← 마크다운 플레이북 (개념/가이드)
├── html/                        ← HTML 플레이북 (브라우저 열람)
├── implementation/              ← 파트너 엔지니어 실행 가이드
├── labs/gemini-enterprise/      ← 🆕 Gemini Enterprise 핸즈온 실습
├── terraform/gemini-enterprise/ ← Gemini Enterprise Terraform 코드
└── README.md                    ← 이 파일
```

---

## 📖 플레이북 (Markdown)

| 제품 | 마크다운 |
|------|---------|
| Claude Enterprise (Anthropic) | [Claude-Enterprise-Playbook.md](md/Claude-Enterprise-Playbook.md) |
| Gemini Enterprise (Google Cloud) | [Gemini-Enterprise-Playbook.md](md/Gemini-Enterprise-Playbook.md) |
| ChatGPT Enterprise (OpenAI) | [ChatGPT-Enterprise-Playbook.md](md/ChatGPT-Enterprise-Playbook.md) |
| **3제품 비교** | [Enterprise-AI-Comparison.md](md/Enterprise-AI-Comparison.md) |

---

## 🌐 플레이북 (HTML)

브라우저에서 바로 열어볼 수 있는 HTML 버전입니다. 상단 네비게이션으로 문서 간 이동 가능합니다.

| 제품 | HTML |
|------|------|
| Claude Enterprise | [Claude-Enterprise-Playbook.html](html/Claude-Enterprise-Playbook.html) |
| Gemini Enterprise | [Gemini-Enterprise-Playbook.html](html/Gemini-Enterprise-Playbook.html) |
| ChatGPT Enterprise | [ChatGPT-Enterprise-Playbook.html](html/ChatGPT-Enterprise-Playbook.html) |
| **3제품 비교** | [Enterprise-AI-Comparison.html](html/Enterprise-AI-Comparison.html) |

> 💡 GitHub에서 HTML 파일을 직접 렌더링하지 않으므로, 로컬에 클론 후 브라우저로 열거나 GitHub Pages를 활성화하세요.

---

## 🔬 실습 가이드 (Hands-on Labs)

GCP Free Trial($300 크레딧)로 직접 따라하는 핸즈온 랩입니다. 공식 문서 기반으로 검증된 절차만 포함.

| 제품 | 실습 가이드 | 비고 |
|------|-----------|------|
| Gemini Enterprise | [Gemini-Enterprise-Lab-Guide.md](labs/gemini-enterprise/Gemini-Enterprise-Lab-Guide.md) | HTML 버전, 아키텍처 drawio 포함 |

📂 [labs/gemini-enterprise/](labs/gemini-enterprise/)

| 파일 | 설명 |
|------|------|
| `Gemini-Enterprise-Lab-Guide.md` | 실습 가이드 (md) |
| `Gemini-Enterprise-Lab-Guide.html` | 실습 가이드 (브라우저 열람) |
| `gemini-enterprise-architecture.drawio` | 아키텍처 다이어그램 (draw.io) |

---

## 🔧 실행 가이드 (Implementation Guide)

파트너 엔지니어가 **이 문서만 보고 구축 작업을 완료**할 수 있는 실행 가이드입니다.
사전 수집 체크리스트 → 환경 구성 → 보안 설정 → 인수인계 → 트러블슈팅까지 전 과정 포함.

| 제품 | 실행 가이드 |
|------|-----------|
| Claude Enterprise | [Claude-Implementation-Guide.md](implementation/Claude-Implementation-Guide.md) |
| Gemini Enterprise | [Gemini-Implementation-Guide.md](implementation/Gemini-Implementation-Guide.md) |
| ChatGPT Enterprise | [ChatGPT-Implementation-Guide.md](implementation/ChatGPT-Implementation-Guide.md) |

---

## 🏗️ Terraform (Gemini Enterprise 배포)

Gemini Enterprise를 IaC(Infrastructure as Code)로 배포하는 Terraform 코드입니다.

📂 [terraform/gemini-enterprise/](terraform/gemini-enterprise/)

| 파일 | 역할 |
|------|------|
| `terraform.tfvars` | 👉 **이 파일만 수정하면 됩니다** (모든 설정값) |
| `main.tf` | Provider + 필수 API 활성화 |
| `wif.tf` | 직원 ID 제휴 (외부 IdP 연결) |
| `data_stores.tf` | 데이터 스토어 생성 |
| `connectors.tf` | Jira/Confluence 커넥터 (on/off) |
| `iam.tf` | 관리자/사용자 IAM 역할 |
| `outputs.tf` | 배포 결과 출력 |
| `README.md` | [상세 사용법 및 GCP CLI 로그인 가이드](terraform/gemini-enterprise/README.md) |

---

## 🚀 빠른 시작 (Terraform)

```bash
# GCP 로그인
gcloud auth login
gcloud auth application-default login
gcloud config set project YOUR_PROJECT_ID

# Terraform 배포
cd terraform/gemini-enterprise
vi terraform.tfvars        # 설정값 수정
terraform init
terraform plan
terraform apply
```

---

## 📚 각 플레이북에 포함된 내용

1. **제품 개요** — 정의, 기능, 가격 (초보자도 이해 가능하게)
2. **아키텍처** — 인증, 보안, 통합 구조
3. **배포 가이드** — 단계별 체크리스트
4. **거버넌스 & 컴플라이언스** — 데이터 보호, 감사, 인증
5. **통합** — 커넥터, 에이전트, 자동화
6. **비용 관리** — 과금 모델, 모니터링, 최적화
7. **Use Case 맵** — 부서별/산업별 활용
8. **PoC 템플릿** — 2주/4주 시범운영 계획표
9. **FAQ & 트러블슈팅** — 자주 묻는 질문, 흔한 문제 해결
10. **참고 자료** — 공식 문서 링크 모음

---

## 📝 참고

- 작성 기준: 2026년 8월, 각 사 공식 문서 기반
- 대상: 파트너 아키텍트 (도입 고객 상대 아키텍팅 및 구축)
- 문서는 IT/AI에 익숙하지 않은 분도 이해할 수 있도록 용어를 풀어서 설명합니다
