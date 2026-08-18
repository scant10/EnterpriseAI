# Gemini Enterprise 실습 가이드 (Free Trial)

> GCP Free Trial ($300 크레딧)로 Gemini Enterprise를 직접 체험하는 핸즈온 가이드
> **이 문서는 Google Cloud 공식 Quickstart 문서를 기반으로 검증된 절차만 포함합니다.**
> 참고: https://docs.cloud.google.com/gemini/enterprise/docs/quickstart-gemini-enterprise
>
> 소요 시간: 약 1~2시간
> 전제: GCP Free Trial 가입 완료, $300 크레딧 확보

---

## Lab 0: 사전 준비

### 필요한 것

- Google Cloud 계정 (Free Trial 가입 완료)
- 웹 브라우저 (Chrome 권장)
- (선택) gcloud CLI — CLI로도 실습하려면 설치

### CLI 도구 설치 (선택)

```bash
# macOS
brew install google-cloud-sdk

# 설치 확인
gcloud version

# 로그인
gcloud auth login
gcloud auth application-default login
```

### Console 접속 (필수)

- https://console.cloud.google.com 접속
- Free Trial 계정으로 로그인

---

## Lab 1: 프로젝트 및 API 활성화

### 🌐 Console 방식

1. https://console.cloud.google.com 접속
2. 상단 프로젝트 선택 드롭다운 > **"새 프로젝트"** 클릭
   - 프로젝트 이름: `Gemini Enterprise Lab`
   - "만들기" 클릭
3. 생성된 프로젝트 선택
4. 아래 링크를 클릭하여 필수 API 4개를 한 번에 활성화:

   👉 [API 활성화 링크](https://console.cloud.google.com/apis/enableflow?apiid=aiplatform.googleapis.com,discoveryengine.googleapis.com,storage.googleapis.com,iam.googleapis.com)

   > 이 링크는 Google 공식 Quickstart에서 제공하는 것과 동일합니다.
   > Agent Platform(구 Vertex AI), Discovery Engine, Cloud Storage, IAM 4개가 동시에 활성화됩니다.

5. "사용 설정" 또는 "Enable" 클릭

### 🖥️ CLI 방식

```bash
# 프로젝트 생성
gcloud projects create gemini-lab-001 --name="Gemini Enterprise Lab"
gcloud config set project gemini-lab-001

# 결제 연결
gcloud billing accounts list
gcloud billing projects link gemini-lab-001 --billing-account=YOUR_BILLING_ID

# API 4개 활성화
gcloud services enable \
  aiplatform.googleapis.com \
  discoveryengine.googleapis.com \
  storage.googleapis.com \
  iam.googleapis.com
```

### ✅ 확인

- Console: API 및 서비스 > 사용 설정된 API에서 4개 확인
- CLI: `gcloud services list --enabled | grep -E "aiplatform|discovery|storage|iam"`

---

## Lab 2: Gemini Enterprise 앱 만들기

> 📖 공식 문서: https://docs.cloud.google.com/gemini/enterprise/docs/create-app

### 🌐 Console 방식

1. [Gemini Enterprise 페이지](https://console.cloud.google.com/gemini-enterprise/) 이동
2. **"앱 만들기"** 클릭
3. 설정:
   - **앱 이름**: `My Lab App` (자유 입력)
   - **앱 ID**: 자동 생성됨 (수정하려면 "수정" 클릭)
   - **앱 위치**: `전역(전 세계)` 선택
   - **회사 이름** (선택): `Lab Company`
4. **"만들기"** 클릭

> 앱이 생성되면 앱의 **개요 페이지**로 자동 이동됩니다.

### ✅ 확인

Console > Gemini Enterprise에서 생성한 앱이 목록에 표시

---

## Lab 3: 자체 데이터로 데이터 스토어 만들기

### Step 1: Cloud Storage 버킷 생성 + 파일 업로드

#### 🌐 Console 방식

1. Console > **Cloud Storage** > **버킷** > **"만들기"**
2. 설정:
   - 버킷 이름: `YOUR_PROJECT_ID-lab-docs` (프로젝트 ID 기반으로 고유하게)
   - 위치 유형: "리전" > `us-central1`
   - 나머지 기본값 유지
3. **"만들기"** 클릭
4. 생성된 버킷 클릭 > **"파일 업로드"** 또는 **"폴더 업로드"**
5. 아래 샘플 파일 3개를 로컬에 만들어 업로드:

**파일 1: `vacation-policy.txt`**
```
[회사 휴가 정책]
1. 연차: 입사 1년차 15일, 2년차 이상 20일
2. 병가: 연간 10일 (진단서 필요)
3. 특별휴가: 결혼 5일, 출산 10일, 가족상 3일
4. 휴가 신청: 3일 전 팀장 승인 필요
5. 미사용 연차: 최대 5일까지 이월 가능
```

**파일 2: `it-security-policy.txt`**
```
[IT 보안 정책]
1. 비밀번호: 최소 12자, 대소문자+숫자+특수문자 포함, 90일마다 변경
2. 2FA(이중 인증): 모든 시스템에 필수 적용
3. VPN: 사외에서 사내 시스템 접근 시 반드시 VPN 사용
4. USB: 승인되지 않은 외부 저장장치 사용 금지
5. 화면잠금: 5분 미사용 시 자동 잠금
6. 소프트웨어: IT팀 승인 없이 설치 금지
7. 보안 교육: 연 2회 필수 이수
```

**파일 3: `onboarding-guide.txt`**
```
[신입사원 온보딩 가이드]
Day 1: HR 오리엔테이션, 계정 발급, 보안 교육, 사무용품 수령
Day 2: 팀 소개, 업무 도구(Slack, Jira, Gmail) 설정, 멘토 배정
Week 1: 팀 프로젝트 참관, 사내 시스템 학습, 점심 미팅
Week 2: 첫 업무 배정, 멘토와 1:1 미팅, 질문 정리
Month 1: 수습 중간 평가, 피드백 세션, 목표 설정
```

#### 🖥️ CLI 방식

```bash
# 버킷 생성
gcloud storage buckets create gs://YOUR_PROJECT_ID-lab-docs \
  --location=us-central1 \
  --project=YOUR_PROJECT_ID

# 샘플 파일 생성
mkdir -p /tmp/lab-docs

cat > /tmp/lab-docs/vacation-policy.txt << 'EOF'
[회사 휴가 정책]
1. 연차: 입사 1년차 15일, 2년차 이상 20일
2. 병가: 연간 10일 (진단서 필요)
3. 특별휴가: 결혼 5일, 출산 10일, 가족상 3일
4. 휴가 신청: 3일 전 팀장 승인 필요
5. 미사용 연차: 최대 5일까지 이월 가능
EOF

cat > /tmp/lab-docs/it-security-policy.txt << 'EOF'
[IT 보안 정책]
1. 비밀번호: 최소 12자, 대소문자+숫자+특수문자 포함, 90일마다 변경
2. 2FA(이중 인증): 모든 시스템에 필수 적용
3. VPN: 사외에서 사내 시스템 접근 시 반드시 VPN 사용
4. USB: 승인되지 않은 외부 저장장치 사용 금지
5. 화면잠금: 5분 미사용 시 자동 잠금
6. 소프트웨어: IT팀 승인 없이 설치 금지
7. 보안 교육: 연 2회 필수 이수
EOF

cat > /tmp/lab-docs/onboarding-guide.txt << 'EOF'
[신입사원 온보딩 가이드]
Day 1: HR 오리엔테이션, 계정 발급, 보안 교육, 사무용품 수령
Day 2: 팀 소개, 업무 도구(Slack, Jira, Gmail) 설정, 멘토 배정
Week 1: 팀 프로젝트 참관, 사내 시스템 학습, 점심 미팅
Week 2: 첫 업무 배정, 멘토와 1:1 미팅, 질문 정리
Month 1: 수습 중간 평가, 피드백 세션, 목표 설정
EOF

# 업로드
gcloud storage cp /tmp/lab-docs/* gs://YOUR_PROJECT_ID-lab-docs/
```

**✅ 확인:**
```bash
gcloud storage ls gs://YOUR_PROJECT_ID-lab-docs/
# 3개 파일이 표시되면 성공
```

---

### Step 2: 데이터 스토어 생성 (Console)

1. [Gemini Enterprise 페이지](https://console.cloud.google.com/gemini-enterprise/) 이동
2. 앱 선택 > **"설정 완료"** 또는 좌측 메뉴 **"데이터 스토어"** 클릭
3. **"데이터 스토어 만들기"** 클릭
4. 데이터 소스: **Cloud Storage** > **"선택"** 클릭
5. 설정:
   - **비정형 데이터 가져오기**: "문서" 선택 확인
   - **동기화 빈도**: "일회성" 선택
   - **가져올 폴더 또는 파일**: "폴더" 선택
   - **경로 입력**: **"찾아보기"** 버튼 클릭 → 내 버킷(`YOUR_PROJECT_ID-lab-docs`) 선택 → **"선택"** 클릭
6. **"계속"** 클릭
7. **데이터 스토어 이름**: `company-docs` (자유 입력)
8. **"만들기"** 클릭

> ⏳ 색인 생성에 수 분~십수 분 소요. "연결된 데이터 스토어" 페이지에서 상태 확인.
>
> 💡 **"찾아보기" 버튼을 쓰면** 경로 포맷 에러가 발생하지 않습니다. 직접 타이핑하면 `gs://` 포함 여부에 따라 에러 가능.

### ✅ 확인

Console > Gemini Enterprise > 앱 > 연결된 데이터 스토어에서 `company-docs`가 표시되고, 문서 3개가 색인됨

---

## Lab 4: 앱 미리보기 (검색 테스트)

> ⚠️ 색인 생성이 완료될 때까지 수 분 대기 후 진행하세요.

### 🌐 Console 방식

1. Console > Gemini Enterprise > 앱 선택 > 좌측 메뉴 **"개요"** 클릭
2. **"Gemini Enterprise 웹 앱이 준비되었습니다"** 아래 링크 클릭 → 새 탭에서 웹 앱 열림
3. **커넥터** 버튼 클릭 → "Google 검색"이 **선택되지 않았는지** 확인 (내부 데이터만 검색하기 위해)
4. 검색창에 질문 입력:
   - `연차가 몇 일이야?`
   - `비밀번호 규칙이 뭐야?`
   - `신입사원 첫 주에 뭘 해?`

> 💡 업로드한 문서(휴가정책, 보안정책, 온보딩) 기반으로 답변이 와야 합니다.
> 답변이 "잘 모르겠습니다"로 나오면 색인이 아직 안 끝난 것. 몇 분 더 기다리고 재시도.

### ✅ 확인

- 자체 문서 내용 기반으로 답변 생성됨
- 답변에 출처(citation)가 표시됨 (예: vacation-policy.txt)

---

## Lab 5: 검색 웹 앱 구성 (커스터마이징)

> 📖 공식 문서: https://docs.cloud.google.com/gemini/enterprise/docs/configure-assistant

### 🌐 Console 방식

1. Console > Gemini Enterprise > 앱 선택 > 좌측 메뉴 **"구성"** 클릭

#### 5-1. 검색 UI 탭

2. **"검색 UI"** 탭 선택
3. 디자인 및 브랜딩 > 로고 URL 변경 (선택):
   ```
   https://storage.googleapis.com/cloud-samples-data/gen-app-builder/search/cymbal-bank-logo.png
   ```
4. 변경 시 **"저장 및 게시"** 클릭

#### 5-2. 어시스턴트 탭 (Plus 버전 필요)

5. **"어시스턴트"** 탭으로 이동
6. **"추가 LLM 시스템 요청 사항"** 섹션 > "맞춤설정" 선택
7. 시스템 요청 입력:
   ```
   한국어로 답변하세요.
   답변은 간결하게 요약하세요.
   출처를 항상 인용하세요.
   ```
8. **"웹 그라운딩 사용 설정"** — 토글로 활성화/비활성화 선택
9. **"차단된 문구"** — 금지할 단어 추가 (선택)
10. **"채팅 기록 보관 기간"** — 1일~180일 중 선택 (기본 60일)
11. **"저장 및 게시"** 클릭

> ⚠️ 어시스턴트 구성은 **Plus 버전**이 필요합니다. Free Trial 에디션에서 이 탭이 비활성이면 건너뛰세요.

### ✅ 확인

웹 앱에서 질문 → 설정한 스타일(한국어, 간결)로 답변이 오면 성공

---

## Lab 6: 웹 앱 기능 관리

> 📖 공식 문서: https://docs.cloud.google.com/gemini/enterprise/docs/manage-web-app-features

### 🌐 Console 방식

1. Console > Gemini Enterprise > 앱 선택
2. 좌측 메뉴 **"구성"** 클릭
3. **"기능 관리"** 탭 클릭
4. 토글로 사용자에게 제공할 기능을 켜고 끌 수 있습니다:

| 기능 | 설명 |
|------|------|
| 에이전트 갤러리 | 사전 빌드 에이전트 목록 표시 |
| Agent Designer | 사용자가 직접 에이전트 생성 가능 |
| 모델 선택기 | 사용자가 Gemini 모델을 직접 선택 |
| 이미지 생성 | 이미지 생성 기능 사용 |
| 세션 공유 | 대화를 다른 사용자와 공유 |
| Canvas | 대화 옆에서 문서/슬라이드 편집 |
| Google Drive 업로드 | Drive 파일을 대화에 첨부 |

5. 원하는 기능 토글 활성화/비활성화
6. (변경 시) **"저장"** 클릭

> 💡 웹 앱 URL 확인은 Lab 4에서 사용한 것처럼 **"개요"** 페이지 > "Gemini Enterprise 웹 앱이 준비되었습니다" 링크에서 가능합니다.

### ✅ 확인

웹 앱에서 활성화한 기능(예: 모델 선택기)이 보이고, 비활성화한 기능이 보이지 않으면 성공

---

## Lab 7: Terraform으로 데이터 스토어 생성

> 📖 공식 문서: https://docs.cloud.google.com/gemini/enterprise/docs/connectors/connect-terraform

### 🖥️ CLI 방식 (Terraform)

```bash
cd /path/to/EnterpriseAI/terraform/gemini-enterprise

# terraform.tfvars에서 project_id를 실제 값으로 수정
vi terraform.tfvars

# WIF는 개인 계정에서 불가 → 비활성화
mv wif.tf wif.tf.disabled
# outputs.tf에서 wif 관련 output도 주석 처리

# 배포
terraform init
terraform plan
terraform apply   # "yes" 입력
```

### ✅ 확인

```bash
terraform output
# data_store_ids에 생성된 스토어 ID 표시
```

Console > Gemini Enterprise > 데이터 스토어에서도 확인 가능

### 정리

```bash
terraform destroy   # "yes" 입력
mv wif.tf.disabled wif.tf
```

---

## Lab 8: 감사 로그 확인

> 📖 공식 문서: https://docs.cloud.google.com/gemini/enterprise/docs/audit-logging

### 🌐 Console 방식

1. Console > **Logging** > **로그 탐색기**
2. 쿼리 입력:
   ```
   protoPayload.serviceName="discoveryengine.googleapis.com"
   ```
3. **"쿼리 실행"** 클릭
4. Lab 4에서 검색한 기록이 로그로 표시되는지 확인

### 🖥️ CLI 방식

```bash
gcloud logging read \
  'protoPayload.serviceName="discoveryengine.googleapis.com"' \
  --project=YOUR_PROJECT_ID \
  --limit=10 \
  --format="table(timestamp, protoPayload.methodName, protoPayload.authenticationInfo.principalEmail)"
```

### ✅ 확인

- `methodName`: 어떤 API가 호출됐는지
- `principalEmail`: 누가 호출했는지 (본인 이메일)
- 검색 API 호출 이력이 보이면 성공

---

## Lab 9: 리소스 정리 (크레딧 절약)

> 📖 공식 문서: https://docs.cloud.google.com/gemini/enterprise/docs/delete-app

### 🌐 Console 방식

1. Console > Gemini Enterprise > 앱 선택 > **"삭제"**
2. Console > Gemini Enterprise > 데이터 스토어 선택 > **"삭제"**
3. (선택) Console > IAM 및 관리 > 설정 > **"프로젝트 종료"**

### 🖥️ CLI 방식

```bash
# 프로젝트 삭제 (가장 깔끔, 30일 내 복구 가능)
gcloud projects delete YOUR_PROJECT_ID
```

---

## 실습 완료 체크리스트

| # | Lab | 내용 | CLI | Console | 완료 |
|---|-----|------|:---:|:---:|:---:|
| 0 | 사전 준비 | 로그인, (선택) gcloud 설치 | ✓ | ✓ | ☐ |
| 1 | 프로젝트 + API | 프로젝트 생성, API 4개 활성화 | ✓ | ✓ | ☐ |
| 2 | 앱 만들기 | Gemini Enterprise 앱 생성 | - | ✓ | ☐ |
| 3 | 데이터 스토어 | Cloud Storage에서 샘플 데이터 연결 | △ | ✓ | ☐ |
| 4 | 검색 테스트 | 웹 앱에서 질문하여 답변 확인 | - | ✓ | ☐ |
| 5 | 커스터마이징 | UI, 어시스턴트, 차단 문구 설정 | - | ✓ | ☐ |
| 6 | 웹 앱 공유 | URL 복사하여 외부에서 접근 확인 | - | ✓ | ☐ |
| 7 | Terraform | IaC로 데이터 스토어 생성 | ✓ | 확인 | ☐ |
| 8 | 감사 로그 | Cloud Logging에서 활동 기록 확인 | ✓ | ✓ | ☐ |
| 9 | 리소스 정리 | 앱/스토어/프로젝트 삭제 | ✓ | ✓ | ☐ |

---

## Free Trial로 못 하는 것 (Organization 필요)

| 기능 | 이유 |
|------|------|
| 직원 ID 제휴 (WIF) | Organization 필수 |
| VPC 서비스 제어 | Organization Policy 필수 |
| CMEK (고객 관리 암호화) | Organization 권장 |
| 액세스 투명성 | Organization 필수 |

> 이 기능들은 고객사 환경(Organization 있는)에서 실제 구축 시 적용합니다.
> 절차는 `implementation/Gemini-Implementation-Guide.md`의 보안 섹션 참고.

---

## 참고 자료

| 자료 | URL |
|------|-----|
| 공식 Quickstart | https://docs.cloud.google.com/gemini/enterprise/docs/quickstart-gemini-enterprise |
| 앱 만들기 | https://docs.cloud.google.com/gemini/enterprise/docs/create-app |
| 어시스턴트 구성 | https://docs.cloud.google.com/gemini/enterprise/docs/configure-assistant |
| 프롬프트 칩 구성 | https://docs.cloud.google.com/gemini/enterprise/docs/configure-prompt-chips |
| Terraform 데이터 스토어 | https://docs.cloud.google.com/gemini/enterprise/docs/connectors/connect-terraform |
| 감사 로그 | https://docs.cloud.google.com/gemini/enterprise/docs/audit-logging |
| Colab 노트북 (API 실습) | https://colab.research.google.com/github/GoogleCloudPlatform/generative-ai/blob/main/search/gemini-enterprise/intro_gemini_enterprise.ipynb |
