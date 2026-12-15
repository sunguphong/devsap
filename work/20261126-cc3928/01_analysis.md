# 01. 요구사항 분석 - ZRMM0285 국내고철 지원금 적용 입고리스트 "실상차지명" 열 추가

- 요청 ID: 20261126-cc3928
- 대상 시스템: srd-abap (클라이언트 250, ECC / SAP_BASIS 7.40)
- 근거 자료: `request.md`(요청 원문), `attachments/붙여넣은 화면 오후 24232.png`(현행 ALV 화면 캡처, 이하 "첨부 캡처"), `ref/`(PL이 2026-11-27 srd-abap에서 조회해 저장한 소스 원문 10개)
- 작성일: 2026-11-26 / 수정일: 2026-11-27 (v1.1)
- 시스템 확인 수준: **소스 확인** — ZRMM0285 프로그램·인클루드 4개, 관련 함수 2개, 형제 프로그램 F01 3개를 원문으로 읽고 확인. DDIC(테이블 필드 길이·데이터엘리먼트)는 GetTable이 이 시스템에서 실패해 **미확인**(7절).
- 표기 규칙: **[확인]** = ref 소스 원문에서 직접 본 사실(오브젝트·행 번호 병기), **[추정]** = 소스 정황으로 판단했지만 데이터·현업으로 검증이 필요한 것.

---

## 1. 요약

| 항목 | 내용 |
|---|---|
| 요청 유형 | 기존 Z 리포트 **변경**(ALV 출력 열 1개 추가). 신규 개발·권한 부여 아님 |
| 대상 | T-code `ZRMM0285` / 프로그램 `ZRMM0285` (패키지 ZMMD). 프로그램 헤더 설명 "국내고철 지원금 적용 입고 리스트" [확인: ZRMM0285.abap 9행] |
| 요청 내용 | 조회 후 리스트(ALV)에 **"실상차지명"** 열 추가. 기본 표시가 아니라 "표시 > 레이아웃 열 설정"에서 꺼내 쓰는 숨김 열이어도 됨 |
| 사유 | 업체별 계약내용 조회 및 수정 시 작업시간 단축 (request.md 2.) |
| 위치 | 첨부 캡처에서 **실공급업체명 열 바로 오른쪽**에 빨간 박스와 "실상차지명" 표기 → 그 위치에 넣기를 원하는 것으로 해석 |
| **실상차지명 원천(v1.1 소스 조사 결과)** | **1순위: 계근실적 `ZTMM0017-ZBDMNO_LO`(실상차지 건물관리번호=주소코드) → 상차지관리 마스터 `ZTMM0219-ZULDPNM`(상차지명)**. 연결 키 `ZTMM0219-ZBDMNO = ZBDMNO_LO`, `WERKS`, `LIFNR1 = 공급업체(LIFNR)`, `LIFNR2 = 실공급업체(LIFNR2)`. 같은 연결을 단가 함수 `Z_MM_GET_SCRAP_EXTRA_DANGA`가 "계근실적에 들어온 주소코드에 해당하는 상차지" 판정에 이미 쓰고 있음 [확인]. 2순위(대체): 주소마스터 `ZTDKADR`(키 ZBDMNO) — 명칭이 아니라 주소 |
| 원천에서 제외 | ZRMM0286/0287/0283의 "상차지명1~8"은 단가조건(ZTMM0269)의 **계약상 상차지**라 실상차지가 아님. `Z_OMS_ORDER_ASSIGN_SANGCHA`는 판매 출하 상차지시 함수라 무관(v1.0의 OMS 후보 제외) |
| 남은 확인 | 명칭(ZULDPNM)이 맞는지·주소가 필요한지, 같은 키에 상차지 복수 시 선택 규칙, ZGUBUN='O' 조건, 미등록·공란 시 표시(Q1·Q2·Q4) |

배경 메모
- request.md 본문은 "사용권한 부여 요청" 양식 문구로 시작하지만, 실제 요청 항목(1.~3.)은 화면 열 추가입니다. 권한 변경은 범위에 넣지 않았습니다(Q7).
- 요청 제목 "국내고철 **지원급**"은 프로그램 헤더 "국내고철 **지원금** 적용 입고 리스트"[확인: ZRMM0285.abap 9행]의 오타로 판단합니다. 첨부 캡처 제목줄은 "…스크랩 **추가단가** 적용 입고 리스트"로 보이며 GUI 제목(타이틀) 텍스트는 이번 ref에 없어 미확인입니다(Q6, 우선순위 낮춤).

---

## 분석 다이어그램

### 1) 업무 흐름도

```mermaid
flowchart LR
  U1["사용자 T-code ZRMM0285 실행"] --> AU{"T-code 실행 권한"}
  AU -->|"없음"| X1["권한 오류 - 기존 동작 유지 FR-05"]
  AU -->|"있음"| S1["조회조건 입력 플랜트 전기일 공급업체 계근번호 - 기존 그대로 FR-05"]
  S1 --> D1{"조회 데이터 있음?"}
  D1 -->|"없음"| X2["조건에 맞는 데이터가 없습니다 - 기존 동작 FR-05"]
  D1 -->|"있음"| R1["입고 리스트 ALV 화면 100 출력"]
  R1 --> R2["계근 ZBDMNO_LO 기준 상차지관리에서 실상차지명 조회 FR-07"]
  R2 --> R4["실공급업체명 옆 실상차지명 표시 FR-01 FR-02"]
  R2 --> N1["상차지 미등록 또는 주소코드 공란은 공란 FR-06 Q4"]
  R4 --> L1{"기본 레이아웃에 보임?"}
  L1 -->|"숨김 열로 결정 시"| L2["표시 - 레이아웃 열 설정에서 추가 FR-03"]
  L1 -->|"기본 표시로 결정 시"| R3["바로 확인"]
  L2 --> R3
  R3 --> F1["정렬 필터 엑셀 다운로드에 포함 FR-04"]
  R3 --> F2["업체별 계약내용 조회 수정 업무 - 다른 화면"]
```

### 2) 요구사항 구성도

```mermaid
mindmap
  root((ZRMM0285 실상차지명 추가))
    출력
      FR-01 실상차지명 열 추가 - 확정
      FR-02 실공급업체명 오른쪽 배치 - 확인 대기 Q3
      FR-06 미등록 공란 표시 - 확인 대기 Q4
      FR-08 상차지코드 숨김 열 - 선택 Q8
    데이터
      FR-07 원천 ZTMM0219 ZULDPNM by ZBDMNO_LO - 소스 특정 현업 확인 Q1 Q2
      NFR-01 조회 성능 유지 - 설계 판단
      NFR-07 BW 내보내기 구조 영향 - 설계 확인
    부가기능
      FR-03 레이아웃 열 설정으로 표시 허용 - 확인 대기 Q3
      FR-04 정렬 필터 엑셀에 포함 - 확정
    통제
      FR-05 조회조건 권한 기존 유지 - 확정
      NFR-03 기존 사용자 레이아웃 보존 - 확정
```

### 3) 데이터 범위도

```mermaid
flowchart LR
  T17["ZTMM0017 계근실적 - 확인"] -->|"ZGNO"| T228["ZTMM0228 계근 입고 - 확인"]
  T17 --> P1["ZRMM0285 select_data - gt_main"]
  T228 --> P1
  T17 -->|"LIFNR2"| LF2["LFA1-NAME1 실공급업체명 NAME2 - 확인"]
  T17 -->|"LIFNR"| LF1["LFA1-NAME1 공급업체명 NAME1 - 확인"]
  LF1 --> P1
  LF2 --> P1
  T17 -->|"ZBDMNO_LO = ZBDMNO, WERKS, LIFNR = LIFNR1, LIFNR2 = LIFNR2"| T219["ZTMM0219 상차지관리 ZULDPNM - 1순위 Q1 Q2"]
  T219 --> C1["신규 열 실상차지명"]
  T17 -.->|"ZBDMNO_LO = ZBDMNO"| ADR["ZTDKADR 주소마스터 - 2순위 대체 주소 Q1"]
  ADR -.-> C1
  T269["ZTMM0269 단가조건 계약 상차지코드 1~8 - 원천 아님"] -.->|"ZULDPCD 계약상 상차지"| T219
  OMS["Z_OMS_ORDER_ASSIGN_SANGCHA 판매 출하 상차지시 - 제외"]
  P1 --> A1["ALV 화면 100 출력 gt_main"]
  C1 --> A1
  P1 -.->|"p_bw = X"| BW["INDX MM0285OUT 내보내기 - 구조 영향 확인 NFR-07"]
```

---

## 2. 첨부 캡처에서 읽은 현행 화면 (근거: 붙여넣은 화면 오후 24232.png)

### 2.1 화면 형태
- 제목줄: "(앞부분 잘림)…스크랩 추가단가 적용 입고 리스트"
- ALV Grid 표준 툴바(상세, 정렬, 찾기, 필터, 합계, 내보내기, 레이아웃)가 보입니다. [확인] 화면 100 + 커스텀 컨테이너 `CUSTOM_100` + `CL_GUI_ALV_GRID` (ZRMM0285TOP 22~31행), 출력 테이블은 `gt_main[]` (ZRMM0285F01 544행 `it_outtab = gt_main[]`).
- [확인] 캡처의 열 순서(전기일, 플랜트, 계근번호, 구매오더번호, 공급업체명, 실공급업체명, …)는 소스의 필드카탈로그 기본 순서(EBELN 1, MBLNR 2, ZGNO 3, WERKS 4, MATNR 5, LIFNR 6, NAME1 7, LIFNR2 8, NAME2 9, MENGE 10 …, BUDAT 19; ZRMM0285O01 24~186행)와 다릅니다 → 캡처는 **사용자가 저장한 레이아웃(변형)이 적용된 화면**입니다. `first_display`가 `is_variant`(report/username) + `i_save = 'A'`로 호출됨(ZRMM0285F01 532~540행).
- 구매오더번호 열 머리에 정렬 표시(▲)가 있고 공급업체명은 첫 행만 값이 보임 → 정렬 열의 같은 값 병합 표시로 보입니다.

### 2.2 조회조건
- 캡처에는 선택화면이 없지만 소스로 확인했습니다 [확인: ZRMM0285TOP 339~385행]: 플랜트(필수), 전기일(필수), 공급업체, 계근번호, 전체/육송/해송 라디오, 전체·스크랩샵만·스크랩샵 제외 체크박스, 확정전/확정후 라디오, 숨김 `p_bw`(BW 호출용). 이번 요청은 조회조건 변경을 요구하지 않습니다(FR-05).

### 2.3 출력 항목(현행, 캡처 왼쪽→오른쪽)

| 순서 | 열 머리(캡처) | 예시 값 | 소스 필드(ZRMM0285O01) |
|---|---|---|---|
| 1 | 전기일 | 2026.11.10 | BUDAT (COL_POS 19) |
| 2 | 플랜트 | 3000 | WERKS (4) |
| 3 | 계근번호 | 261110NT3173 | ZGNO (3) |
| 4 | 구매오더번호 | 4520570698 | EBELN (1), 정렬 기준(▲) |
| 5 | 공급업체명 | 이스트원산업(주) | NAME1 (7) |
| 6 | 실공급업체명 | 현일산업(주), 동일자원, 다원철강(남양주) 등 | NAME2 (9) |
| **신규** | **실상차지명** | (미정) | **빨간 박스 위치. 이번 요청 대상** |
| 7 | (머리 일부 가림, "자?코드") | RD3, RD2 | MATNR "자재코드"(5)로 추정 |
| 8 | 판정등급 | 중량B, 계약A 등 | ZLEVEL (12) |
| 9 | 판정등급명 | 중량B, 길로틴A 등 | ZLEVEL_TXT(ZTMM0014-BTEXT) |
| 10 | 입고량 | 24,120 | MENGE (10), 단위 KG |
| 11 | 감량 | 0.000, 300.000 | ZMWGT (11) |
| 12 | 차량번호 | 충남80바6616 | (ref에서 필드명 미대조) |
| 13 | 회송여부 | N | (ref에서 필드명 미대조) |

- 빨간 박스 안 실공급업체명과 자재코드 사이에 **폭이 좁은 빈 열**이 보입니다. 사용자 레이아웃에서 폭이 줄어든 기존 열인지(예: 실공급업체 코드 LIFNR2), 캡처 편집으로 그린 자리 표시인지 알 수 없어 Q5로 확인합니다.
- 참고: [확인] 시도명 ZSDNM(COL_POS 74)·시군구명 ZSGGNM(75)이 이미 필드카탈로그에 있습니다(ZRMM0285O01 750~758행). 이 값은 ZTMM0017의 지역(주소) 정보로, 실상차지 "주소"의 일부가 이미 화면에 나온다는 뜻입니다(Q1 판단 자료).

---

## 3. 기능 요구사항

| ID | 설명 | 우선순위 | 상태 | 근거 |
|---|---|---|---|---|
| FR-01 | ZRMM0285 조회 결과 ALV(화면 100, gt_main)에 **"실상차지명"** 열을 추가한다. 행 단위는 계근실적 1건(ZTMM0017, ZGNO)이며 그 계근의 실제 상차지 명칭을 보여준다. | 필수 | 확정 | request.md 3.1)①, 붙여넣은 화면 오후 24232.png, ZRMM0285F01 934~937행 |
| FR-02 | 열 위치는 **실공급업체명(NAME2, COL_POS 9) 바로 오른쪽**으로 한다. 필드카탈로그 기본 순서 기준이며, 사용자가 저장한 레이아웃에는 자동 반영되지 않을 수 있다(NFR-03). | 권장 | 확인 대기 Q3 | 붙여넣은 화면 오후 24232.png(빨간 박스), ZRMM0285O01 74~80행 |
| FR-03 | 기본 표시 여부: 요청상 "표시 > 레이아웃 열 설정에 추가되어 있어도 됨"이므로 **숨김 열(NO_OUT = 'X')도 허용**. 이 프로그램에는 이미 NO_OUT 열 선례가 있다(ZMWGT_DSME·DANGA_DSME, ZRMM0285O01 735·744행). 분석 권고는 **기본 표시**(조회 시간 단축 목적). | 필수 | 확인 대기 Q3 | request.md 3.1)① 괄호 문구 |
| FR-04 | 신규 열은 ALV 표준 기능(정렬, 필터, 찾기, 엑셀 내보내기, 레이아웃 저장)에 다른 열과 똑같이 포함된다. 열 머리 COLTEXT는 "실상차지명"(기존 열도 COLTEXT만 지정하는 방식). | 필수 | 확정 | request.md 3.1)①, ZRMM0285O01 필드카탈로그 방식 |
| FR-05 | 기존 조회조건, 기존 출력 열의 값·순서, 단가·지원금 계산, 권한 체크, 메시지(데이터 없음 등)는 변경하지 않는다. | 필수 | 확정 | request.md(변경 내용이 열 추가 1건뿐) |
| FR-06 | 실상차지명을 찾지 못한 행(ZBDMNO_LO 공란, ZTMM0219 미등록, 실공급업체 LIFNR2 공란)은 **공란**으로 표시하고 행을 빼지 않는다(기존 결과 건수 유지). 주소(ZTDKADR)로 대체 표시할지는 Q4. | 필수 | 확인 대기 Q4 | 가정 A-03, Z_MM_GET_SCRAP_EXTRA_DANGA 1553행 주석 |
| FR-07 | **실상차지명 원천**: 계근실적 `ZTMM0017-ZBDMNO_LO`로 상차지관리 마스터 `ZTMM0219`를 읽어 `ZULDPNM`(상차지명)을 표시한다. 조회 키: `ZBDMNO = gt_main-zbdmno_lo`, `WERKS = gt_main-werks`, `LIFNR1 = gt_main-lifnr`, `LIFNR2 = gt_main-lifnr2`. 같은 키에 상차지코드(ZULDPCD)가 여럿일 때의 선택 규칙과 `ZGUBUN = 'O'` 조건 포함 여부는 Q2로 확정한다. 근거는 6.2절. | 필수 | 소스로 원천 특정 [확인], 현업 의미 확인 대기 Q1 Q2 | ZRMM0285F01 3890·3920행, Z_MM_GET_SCRAP_EXTRA_DANGA 430~442·1234~1242·1552~1561행, ZRMM0283F01 33985~34031행 |
| FR-08 | (선택) 실상차지 **코드**(ZTMM0219-ZULDPCD) 또는 주소코드(ZBDMNO_LO) 열을 명칭 옆에 숨김 열로 함께 둔다. 현업이 요청하지 않았으므로 기본은 미포함. | 선택 | 확인 대기 Q8 | 분석 제안 |

---

## 4. 비기능 요구사항

| ID | 내용 | 근거 |
|---|---|---|
| NFR-01 | 조회 응답 시간이 현행 대비 눈에 띄게 늘지 않아야 한다. [확인] 현행 select_data는 gt_main LOOP 안에서 행마다 `SELECT SINGLE`로 실공급업체명(LFA1, F01 1050~1053행)·공급업체명(1060~1063행)·등급명(ZTMM0014, 1066~1077행)·계약번호(ZTMM0228, 1080~1083행)를 채우는 스타일이고, 지원금 계산 FORM들도 행별 SELECT가 많다. **설계에서 판단할 것**: (a) 기존 스타일대로 같은 LOOP에 `SELECT SINGLE zuldpnm FROM ztmm0219` 1건 추가(변경 최소, 행당 1회 추가 접근) vs (b) LOOP 전에 `FOR ALL ENTRIES`(빈 테이블 가드 포함)로 ZTMM0219를 한 번에 읽어 내부 테이블 READ. 추가 비용은 기존 행당 SELECT 수에 비해 작으므로 (a)도 허용 범위로 보이나, ZTMM0219 접근 키(ZBDMNO+WERKS+LIFNR1+LIFNR2)에 맞는 인덱스 여부는 미확인. | ZRMM0285F01 995~1083행 |
| NFR-02 | 기존 소스 변경은 최소화한다. 위키 [기존 모듈풀 ALV 화면에 기능 추가하는 방법] 기준대로 인클루드 **원문 전체 + 변경 블록**으로 제출하고, 원문 행 번호를 가능한 한 유지한다(TOP gt_main 필드 1개, O01 필드카탈로그 1건, F01 값 채우는 로직만). | wiki |
| NFR-03 | 사용자가 저장해 둔 기존 ALV 레이아웃(i_save='A')은 그대로 열려야 한다. [확인] 첨부 캡처가 이미 사용자 레이아웃 화면이므로, 신규 열은 해당 사용자의 저장 레이아웃에 자동으로 나타나지 않을 수 있고 "레이아웃 변경"에서 추가해야 함을 현업에 안내한다(요청서의 "레이아웃 열 설정에 추가되어도 됨"과 부합). | ZRMM0285F01 532~540행 |
| NFR-04 | ECC, SAP_BASIS 7.40 문법 제약을 따른다. [확인] 기존 소스가 `SELECT ztmm0017~*, ztmm0228~contkey … INTO CORRESPONDING FIELDS OF TABLE @gt_main`(F01 934~942행)을 쓰고 활성 상태이므로 이 수준의 Open SQL은 동작한다. 그 밖의 신 구문은 위키 기준대로 피하고, 기존 스타일(헤더라인 테이블, `LIKE` 선언)을 따른다. 정확한 SP는 미확인. | wiki [ECC 7.40 시스템 ABAP 개발 제약], ZRMM0285F01 934행 |
| NFR-05 | DDIC 변경 불필요. [확인] gt_main은 프로그램 내부 `DATA: BEGIN OF gt_main OCCURS 0 … INCLUDE STRUCTURE ztmm0017 … END OF gt_main`(TOP 61~149행)이므로 필드는 TOP에 `DATA: zuldpnm LIKE ztmm0219-zuldpnm.` 형태로 추가하면 된다(SE11 수작업 없음). 단, 필드명이 ZTMM0017 포함 필드와 겹치지 않는지 설계에서 확인(ZTMM0017에 ZULDPNM이 있는지는 DDIC 미확인). | ZRMM0285TOP 61~149행, CLAUDE.md |
| NFR-06 | 변경은 개발계(srd-abap)에서만 하고 이송요청으로 품질·운영에 반영한다(운영 직접 반영 없음). | 팀 규칙 |
| NFR-07 | **BW 내보내기 영향**: [확인] `p_bw = 'X'`이면 `EXPORT gt_main TO DATABASE indx(mm) … ID 'MM0285OUT'`(TOP 461~466행)로 gt_main 전체를 INDX에 내보낸다. gt_main에 필드를 추가하면 이 클러스터를 IMPORT하는 쪽(BW 연계 프로그램, 미확인)의 구조와 달라져 IMPORT 오류가 날 수 있다. 설계에서 IMPORT 측 프로그램을 찾아 영향 여부를 확인하거나, 영향이 있으면 출력 전용 필드를 gt_main 밖에 두는 방안 등을 판단한다. | ZRMM0285TOP 461~466행 |

---

## 5. 관련 모듈
- **MM**(국내 고철 구매 입고 — 계근실적 ZTMM0017, 계근 입고 ZTMM0228, 구매오더 EBELN, 플랜트 3000 등)
- 고철 업체·상차지관리 마스터(ZTMM0219), 주소마스터(ZTDKADR), 통합단가 조건(ZTMM0268/ZTMM0269) — MM 국내스크랩 Z 영역
- ~~OMS~~: v1.0에서 후보로 둔 `Z_OMS_ORDER_ASSIGN_SANGCHA`는 판매 출하(LIPS 납품요청, ZTLE0033 상차지시번호) 함수로 확인되어 **범위 제외**(6.4절)

---

## 6. 관련 SAP 오브젝트·테이블·필드

### 6.1 대상 프로그램 구조 (ref 소스로 확인)

| 오브젝트 | 확인 내용 | 근거(ref 파일 · 행) |
|---|---|---|
| ZRMM0285 (PROG, 패키지 ZMMD) | REPORT, 인클루드 TOP/O01/I01/F01 | ZRMM0285.abap 30~37행 |
| ZRMM0285TOP | 출력 테이블 `gt_main`: `DATA: BEGIN OF gt_main OCCURS 0.` (헤더라인) … `DATA: name2 LIKE lfa1-name1. "실공급업체명"` … `INCLUDE STRUCTURE ztmm0017.` … `END OF gt_main` | TOP 61·65·143·149행 |
| ZRMM0285TOP | BW 내보내기 `EXPORT gt_main TO DATABASE indx(mm) CLIENT sy-mandt ID 'MM0285OUT'` | TOP 461~466행 |
| ZRMM0285F01 `select_data` | `SELECT ztmm0017~*, ztmm0228~contkey FROM ztmm0017 INNER JOIN ztmm0228 ON ztmm0017~zgno = ztmm0228~zgno INTO CORRESPONDING FIELDS OF TABLE @gt_main` (체크박스별 3개 분기) | F01 932~984행 |
| ZRMM0285F01 `select_data` | LOOP에서 `CONVERSION_EXIT_ALPHA_INPUT`으로 lifnr2를 내부 형식화(1043~1047행) → `SELECT SINGLE name1 FROM lfa1 INTO gt_main-name2 WHERE lifnr EQ gt_main-lifnr2.`(1050~1053행), `IF gt_main-lifnr2 = '0000109529'. gt_main-name2 = '(구)하나건철'.`(1055~1057행) → … 끝에서 lifnr·lifnr2를 `CONVERSION_EXIT_ALPHA_OUTPUT`(1421~1431행) → `MODIFY gt_main`(1470행) | F01 995~1476행 |
| ZRMM0285F01 `get_flexible_extra` | 단가 함수 호출 시 `i_zbdmno_lo = gt_main-zbdmno_lo`, `i_lifnr = gt_main-lifnr`, `i_lifnr2 = gt_main-lifnr2` | F01 3885·3889·3890행(3915·3919·3920행 동일) |
| ZRMM0285O01 `prepare_field_catalog` | 화면 100 필드카탈로그 수작업(`fill_field_catalogs_100`, 정의는 F01 1489행). `'S' 'FIELDNAME' 'LIFNR2'` COL_POS 8, `'S' 'FIELDNAME' 'NAME2' / 'COLTEXT' '실공급업체명' / 'COL_POS' '9'`, 마지막 `ZFLAG_SC` COL_POS 78, ZSDNM 74·ZSGGNM 75 | O01 63~80행, 750~776행 |
| ZRMM0285F01 `first_display` | `is_variant = lt_variant`(report=sy-repid, username=sy-uname), `i_save = 'A'`, `it_outtab = gt_main[]` | F01 528~571행 |
| 화면 200 / gt_list | 선언·필드카탈로그는 있으나 호출부(`p_list`)가 주석 처리되어 사용 안 함 | TOP 457~489행 |

### 6.2 실상차지명 원천 — 1순위: ZTMM0017-ZBDMNO_LO → ZTMM0219-ZULDPNM

| # | 근거 | 소스 원문(한 줄) | 판단 |
|---|---|---|---|
| 1 | Z_MM_GET_SCRAP_EXTRA_DANGA 430~442행 | `*** (계근실적에 들어온 주소코드에 해당하는 상차지가 등록되어있는지 확인` / `WHERE zbdmno  EQ i_zbdmno_lo   "계근실적의 주소값` | [확인] 계근실적 주소코드(ZBDMNO_LO)로 ZTMM0219의 상차지(ZULDPCD)를 찾는 로직. 이 블록은 `*        AND zgubun  EQ 'O'.`로 ZGUBUN 조건이 주석 처리됨 |
| 2 | 같은 함수 1234~1242행 | `SELECT SINGLE zuldpcd INTO lv_zuldpcd FROM ztmm0219 WHERE zbdmno EQ i_zbdmno_lo AND lifnr1 EQ i_lifnr AND lifnr2 EQ i_lifnr2 AND werks EQ i_werks AND zgubun EQ 'O'.` | [확인] 같은 키에 ZGUBUN='O' 조건이 붙은 사용처 |
| 3 | 같은 함수 1552~1561행 | `IF lv_lifnr IS NOT INITIAL. "실공급업체 有(참고:상차지관리는 무조건 실공급업체 존재함)` / `AND zbdmno = i_zbdmno_lo "건물관리번호` | [확인] ZBDMNO = 건물관리번호. 상차지관리는 실공급업체가 있어야 등록됨 → LIFNR2 공란 건은 원천에서 못 찾을 가능성 높음 [추정] |
| 4 | 같은 함수 109~110행 | `DATA: lv_lifnr TYPE lifnr. "실공급업체(LIFNR)` / `DATA: lv_lifnr_bigo TYPE lifnr. "공급업체(LIFNR_BIGO)` | [확인] 3번 조회는 LIFNR1 = 공급업체, LIFNR2 = 실공급업체. (1558~1559행 줄 끝 주석은 두 이름이 뒤바뀌어 적혀 있으나 선언 주석 기준으로 판단) |
| 5 | 같은 함수 18행 | `I_ZBDMNO_LO TYPE ZEBDMNO` | [확인] ZBDMNO_LO의 호환 타입은 데이터엘리먼트 ZEBDMNO |
| 6 | ZRMM0285F01 3890행 | `i_zbdmno_lo = gt_main-zbdmno_lo` | [확인] ZRMM0285가 이 함수에 gt_main-zbdmno_lo(= ZTMM0017 포함 필드)를 넘김. 즉 ZRMM0285는 지원금 계산에서 이미 "실상차지 = ZBDMNO_LO" 기준을 쓰고 있음 |
| 7 | ZRMM0285F01 2945~2972행(get_incentive_0166 원거리할증) | `IF gt_0166-zbdmno EQ gt_main-zbdmno_lo.` | [확인] 원거리할증 단가도 상차지 주소코드 ZBDMNO_LO로 판정 |
| 8 | ZRMM0283F01 33985~34031행(set_bdmno) | `SELECT SINGLE zbdmno INTO p_temp-low FROM ztmm0219 WHERE werks = pa_werks AND lifnr1 = gw_0268-lifnr AND lifnr2 = gw_0268-lifnr2 AND zuldpcd = p_0269-zuldpcd AND zgubun = 'O'.` → 24777행 `AND zbdmno_lo IN ra_temp` (FROM ztmm0017) | [확인] ZTMM0219-ZBDMNO와 ZTMM0017-ZBDMNO_LO가 같은 값 체계(주소코드)로 서로 연결됨 |
| 9 | ZRMM0283F01 15963~15973행(주소코드 F4) | `SELECT zbdmno werks lifnr1 lifnr2 zuldpcd zuldpnm FROM ztmm0219 … WHERE werks = gw_0166-werks AND lifnr1 = lv_lifnr1.` | [확인] ZTMM0219에 ZBDMNO·WERKS·LIFNR1·LIFNR2·ZULDPCD·ZULDPNM 필드가 있음. ZULDPNM이 상차지명(같은 파일 5655~5656행 `'ZULDPCD' '상차지코드'`, `'ZULDPNM' '상차지명'`) |

결론
- [확인] 소스상 "실제로 그 계근이 어디서 상차되었는가"를 나타내는 값은 계근실적 `ZTMM0017-ZBDMNO_LO`(상차지 건물관리번호)이고, 그 주소코드에 업체별로 이름을 붙여 둔 마스터가 `ZTMM0219`(상차지관리, 명칭 ZULDPNM)입니다.
- [추정] 현업이 말하는 "실상차지명" = 이 조합의 `ZTMM0219-ZULDPNM`. 실공급업체(LIFNR2)·실상차지처럼 "실-" 접두가 계근 실적 쪽 값을 뜻하는 이 프로그램의 명명 관행과도 맞습니다. 현업 확인은 Q1.
- [확인] `ZBDMNO_CA`는 단말기 GPS(차량) 주소코드(함수 1259~1261행 `"단말기GPS(차량) & 상차지 주소코드의 도로명까지 일치여부 확인`)로, 실상차지 후보가 아닙니다.

### 6.3 2순위(대체): ZTDKADR 주소마스터

| 근거 | 소스 원문 | 판단 |
|---|---|---|
| Z_MM_GET_SCRAP_EXTRA_DANGA 1268~1280행 | `SELECT SINGLE * INTO ls_ztdkadr_lo FROM ztdkadr WHERE zbdmno EQ i_zbdmno_lo.` / `IF ls_ztdkadr_lo-zsggnm EQ ls_ztdkadr_ca-zsggnm AND ls_ztdkadr_lo-zpumdnm EQ … AND ls_ztdkadr_lo-zrdnm EQ …` | [확인] 키 ZBDMNO, 필드 ZSGGNM(시군구명)·ZPUMDNM(읍면동명 추정)·ZRDNM(도로명 추정). 명칭이 아니라 **주소**. ZTMM0219 미등록 건 대체 표시 또는 현업이 주소를 원할 때 사용 |

- PL 전달: ZTDKADR에 ORT01 등 다른 주소 컬럼이 있다고 GetTableContents로 확인했다고 함 — 이 분석 세션에서는 재확인하지 못함(ref 소스에 ORT01 사용처 없음).

### 6.4 원천이 아닌 것 (제외 근거)

| 오브젝트 | 소스 원문 | 판단 |
|---|---|---|
| ZRMM0286F01 8613~8620행 | `*** 상차지명1.` / `SELECT SINGLE zuldpnm FROM ztmm0219 INTO gt_grid-zuldpnm WHERE zuldpcd EQ gt_grid-zuldpcd AND werks EQ gt_grid-werks AND lifnr1 EQ gt_grid-lifnr AND lifnr2 EQ gt_grid-lifnr2.` | [확인] 단가조건에 등록된 **계약 상차지코드(ZULDPCD~ZULDPCD8)**의 명칭. 계근 실적과 무관 → 계약상 상차지 |
| ZRMM0287F01 175~181행 | `*** 상차지명` / `SELECT SINGLE zuldpnm FROM ztmm0219 INTO gt_grid-zuldpnm WHERE lifnr1 EQ gt_grid-lifnr AND lifnr2 EQ gt_grid-lifnr2 AND zuldpcd EQ gt_grid-zuldpcd.` | [확인] 위와 같음(계약 상차지) |
| ZRMM0283F01 21782~21879행 | `'S' 'FIELDNAME' 'ZULDPNM' / 'COLTEXT' '상차지명1'` … `'ZULDPNM8' '상차지명8'` | [확인] 단가조건 화면의 상차지명1~8(계약 상차지) |
| Z_OMS_ORDER_ASSIGN_SANGCHA 2~94행 | `FROM lips AS p … WHERE p~vgbel = i_vbeln` / `FROM ztle0033 WHERE load_ordno = orde131_itab-load_ord_no "상차지시번호` | [확인] 판매오더(VBELN/POSNR)의 납품요청·상차지시번호를 RFC로 가져오는 판매 출하 함수. 고철 구매 입고와 무관 → 제외 |

- 참고: 계약 상차지(ZTMM0269)와 실상차지(ZBDMNO_LO)는 ZTMM0219의 ZULDPCD↔ZBDMNO로 연결됩니다(6.2 #1·#8). 요청 사유가 "업체별 계약내용 조회 및 수정"이므로, 현업이 실상차지명을 보고 계약 상차지와 비교하려는 용도로 보입니다 [추정].

### 6.5 관련 테이블·필드 요약

| 테이블 | 필드(소스에서 사용 확인) | 용도 | DDIC 확인 |
|---|---|---|---|
| ZTMM0017 (계근실적) | ZGNO, BUDAT, WERKS, LIFNR, LIFNR2, MATNR, ZLEVEL, ZTYPE, MENGE, ZMWGT, REGION, ZSDNM, ZSGGNM, **ZBDMNO_LO**, ZBDMNO_CA, EBELN, MBLNR, RTFG, ZCUT_TYPE | gt_main 본체(INCLUDE STRUCTURE) | 필드 길이·DE 미확인 |
| ZTMM0228 (계근 입고) | ZGNO, CONTKEY, ZFLAG_SC, EBELN_CONT, EBELP_CONT, ZEXFLAG | 조인·계약번호 | 미확인 |
| **ZTMM0219 (상차지관리/고철 업체관리 마스터)** | **ZBDMNO, WERKS, LIFNR1, LIFNR2, ZULDPCD, ZULDPNM, ZGUBUN**, LOCK_IN3, LOCK_IN4, ZCODE1, ZCODE2 | **실상차지명 원천(1순위)** | 미확인(키 구성·ZULDPNM 길이 미확인) |
| ZTDKADR (주소마스터) | ZBDMNO, ZSGGNM, ZPUMDNM, ZRDNM | 대체(주소) | 미확인 |
| ZTMM0269 (통합단가 조건) | ZULDPCD~ZULDPCD8 | 계약 상차지(원천 아님) | 미확인 |
| LFA1 (표준) | LIFNR, NAME1 | 공급업체명·실공급업체명 | 표준 |
| ZTMM0014 | ZLEVEL, MATNR, BTEXT | 등급명 | 미확인 |
| 데이터엘리먼트 | ZEBDMNO(ZBDMNO_LO 호환), ZESDNM, ZESGGNM | 함수 인터페이스 | 함수 시그니처로만 확인 |

---

## 7. SAP 조회 이력

| 일자 | 수행 | 도구/방법 | 대상 | 결과 |
|---|---|---|---|---|
| 2026-11-26 | 분석 v1.0 | GetTransaction | ZRMM0285 | 실패 "No suitable resource found" |
| 2026-11-26 | 분석 v1.0 | SearchObject | `*ZRMM0285*`, `ZRMM028*`, `*SANGCHA*`, `ZSMM0285*`, `ZTMM028*` | 프로그램·인클루드·T-code 존재 확인, Z_OMS_ORDER_ASSIGN_SANGCHA 1건, ZSMM0285 0건 |
| 2026-11-26 | 분석 v1.0 | GetTable / GetStructure | ZTMM0285, ZTMM0280, ZSMM0285 | 실패(`/ddic/structures/.../source/main does not exist`) |
| 2026-11-27 | PL | 소스 원문 조회 → ref/ 저장 | ZRMM0285, ZRMM0285TOP/O01/I01/F01, Z_MM_GET_SCRAP_EXTRA_DANGA, Z_OMS_ORDER_ASSIGN_SANGCHA, ZRMM0283F01, ZRMM0286F01, ZRMM0287F01 | 성공(각 파일 1행 "조회일 2026-11-27 srd-abap") |
| 2026-11-27 | PL | GetTableContents(PL 전달) | ZTMM0219, ZTDKADR 등 | 컬럼명만 확인했다고 전달됨 — 이 세션 미재확인 |
| 2026-11-27 | 분석 v1.1 | Read/Grep(ref) | 위 소스 전체 | 6.1~6.4절 근거 확인 |
| 2026-11-27 | 분석 v1.1 | GetTable | ZTMM0219, ZTMM0017 | 실패(같은 사유) → 필드 길이·DE·키 구성 미확인 |

- 형제 프로그램 ZRMM0280~0289 중 ref에 없는 프로그램(0280~0282, 0284, 0288, 0289)은 이번에 읽지 않았습니다. 실상차지명을 이미 출력하는 다른 프로그램이 있으면 설계에서 재사용 근거로 쓸 수 있습니다.

---

## 8. 가정

| ID | 가정 | 상태 |
|---|---|---|
| A-01 | 대상은 T-code ZRMM0285 → 프로그램 ZRMM0285 하나이며, 인클루드 TOP/O01/I01/F01로 구성된다. | [확인] ZRMM0285.abap 33~37행 |
| A-02 | ALV는 CL_GUI_ALV_GRID(화면 100 + 커스텀 컨테이너), 필드카탈로그 수작업. | [확인] TOP 22~31행, O01 12~776행 |
| A-03 | 실상차지를 찾지 못한 입고 건도 기존처럼 출력하고 실상차지명만 공란으로 둔다. | 가정(Q4) |
| A-04 | 실상차지명은 계근 1건당 1개 값이다. ZTMM0219에서 같은 ZBDMNO+WERKS+LIFNR1+LIFNR2에 상차지코드가 여럿이면 하나를 고르는 규칙이 필요하며, 기본안은 기존 함수와 같은 `SELECT SINGLE`(임의 1건) + ZGUBUN='O' 우선. | [추정] Q2 |
| A-05 | 조회조건·권한·기존 열·단가 계산 로직은 그대로 둔다. | 가정 |
| A-06 | 첨부 캡처의 화면("…스크랩 추가단가 적용 입고 리스트")이 ZRMM0285 화면이다(열 구성이 필드카탈로그와 일치). | [추정 강함] Q6 |
| A-07 | 문법 기준은 기존 소스 수준(ECC, SAP_BASIS 7.40)을 넘지 않는다. | 가정 |
| A-08 | ZTMM0219 조회 시 LIFNR1/LIFNR2는 내부 형식(앞자리 0)으로 비교해야 한다. select_data LOOP에서 lifnr2는 1043행에서 ALPHA_INPUT, 1427행에서 ALPHA_OUTPUT되므로, 신규 조회는 그 사이(예: 1053행 실공급업체명 조회 직후)에 둬야 한다. | [확인] F01 1043~1047·1421~1431행 |
| A-09 | ZTMM0219-ZGUBUN='O'는 "유효(사용) 상차지" 표시로 보인다. | [추정] 의미 미확인, Q2 |

---

## 9. 현업 확인 필요 사항

| Q | 질문 | 관련 FR | 확인 대상 |
|---|---|---|---|
| Q1 | SAP 소스를 확인한 결과, 계근실적에 들어오는 **실상차지 주소코드(건물관리번호, ZTMM0017-ZBDMNO_LO)**로 **상차지관리 마스터(ZTMM0219)에 등록된 상차지명(ZULDPNM)**을 찾아 보여주는 것이 "실상차지명"으로 보입니다. 지원금·원거리할증 계산에서 "실상차지"를 판정할 때도 같은 값을 씁니다. **이 상차지명이 원하시는 값이 맞습니까?** 혹시 명칭이 아니라 **주소(시군구·읍면동·도로명)**가 필요하신 것은 아닙니까? (참고: 시도명·시군구명 열은 이미 화면에 있습니다.) | FR-07 | 현업(스크랩구매) |
| Q2 | 상차지관리(ZTMM0219)에서 같은 업체(공급업체+실공급업체+플랜트)·같은 주소코드에 **상차지코드가 2개 이상** 등록될 수 있습니까? 그런 경우 어느 상차지명을 보여줄까요(예: 사용 구분 'O'인 것만, 코드가 가장 작은 것, 이어 붙여 표시)? 또 사용 구분(ZGUBUN)이 'O'가 아닌(미사용) 상차지도 표시해야 합니까? | FR-07, A-04, A-09 | 현업 / 마스터 관리 담당 |
| Q3 | 열을 **기본으로 보이게** 할까요, 아니면 요청서대로 **레이아웃 열 설정에서 꺼내 쓰는 숨김 열**로 둘까요? 위치는 캡처대로 실공급업체명 오른쪽이 맞습니까? (저장해 둔 개인 레이아웃에는 어느 경우든 직접 추가해야 할 수 있습니다.) | FR-02, FR-03, NFR-03 | 현업 |
| Q4 | 다음 경우 실상차지명을 **공란**으로 두면 됩니까, 아니면 **주소(ZTDKADR)로 대체** 표시할까요? ① 계근에 실상차지 주소코드가 없는 건, ② 주소코드는 있으나 상차지관리에 등록되지 않은 건, ③ 실공급업체가 없는 건(상차지관리는 실공급업체가 있어야 등록되는 것으로 보임) | FR-06 | 현업 |
| Q5 | 캡처의 빨간 박스 안 좁은 빈 열은 현재 화면에 실제로 있는 열입니까(예: 실공급업체 코드)? 아니면 표시 위치를 그린 것입니까? | FR-02 | 현업 |
| Q6 | 요청 제목 "국내고철 지원급(→지원금) 적용 입고리스트"와 캡처 제목 "…스크랩 추가단가 적용 입고 리스트"가 같은 ZRMM0285 화면이 맞습니까? (열 구성은 일치하여 같은 화면으로 진행합니다.) | A-06 | 현업 |
| Q7 | 요청서 양식에 "사용권한 부여 요청" 문구가 있는데, 권한 추가가 필요한 사용자가 있습니까? 없으면 이번 범위는 열 추가만으로 확정합니다. | FR-05 | 현업 / 권한 담당 |
| Q8 | 실상차지 **코드**(상차지코드 또는 주소코드)도 함께 필요합니까(명칭만 요청됨)? | FR-08 | 현업 |
| Q9 | 엑셀 다운로드 후 계약 수정에 쓰는 화면이 단가조건 관리(ZRMM0283/0286/0287 계열의 상차지1~8)입니까? 이번 범위는 아니지만, 실상차지명과 계약 상차지명을 비교하는 용도인지 확인용입니다. | 배경 | 현업 |

---

## 10. 다음 단계(설계) 전달 사항

1. **원천 확정안(설계 기준선)**: `ZTMM0219-ZULDPNM` WHERE `zbdmno = gt_main-zbdmno_lo AND werks = gt_main-werks AND lifnr1 = gt_main-lifnr AND lifnr2 = gt_main-lifnr2`(내부 형식). ZGUBUN='O' 조건과 복수 건 선택 규칙은 Q2 답에 따르되, 답이 없으면 기존 함수 1234~1242행과 같이 `zgubun = 'O'` 포함 `SELECT SINGLE`을 기본안으로 하고 설계서에 가정으로 남긴다.
2. **변경 위치(ref 행 번호 기준)**:
   - TOP: gt_main에 `zuldpnm LIKE ztmm0219-zuldpnm` 추가(65행 NAME2 근처 또는 148행 `END OF gt_main` 앞). ZTMM0017 포함 필드와 이름 충돌 여부 확인.
   - F01 select_data: 1049~1057행 실공급업체명 처리 직후, 1421행 ALPHA_OUTPUT 전에 조회(A-08).
   - O01: NAME2(74~80행) 다음에 필드카탈로그 1건 추가. COL_POS는 9와 MENGE(10) 사이 배치 방식(기존 번호 재부여 vs 중복 허용)을 설계에서 결정. NO_OUT 여부는 Q3.
3. **NFR-01 성능 판단**: 기존 행별 SELECT SINGLE 스타일 유지 vs LOOP 전 FOR ALL ENTRIES(빈 테이블 가드) 중 선택하고 근거를 설계서에 적는다.
4. **NFR-07 BW 영향 확인**: `EXPORT gt_main TO DATABASE indx(mm) ID 'MM0285OUT'`(TOP 461~466행)을 IMPORT하는 프로그램(BW 연계, `SUBMIT zrmm0285 … p_bw = 'X'` 호출부)을 찾아 구조 변경 영향을 판단한다. 찾지 못하면 확인 필요 사항으로 남긴다.
5. **DDIC 미확인 항목**: ZTMM0219 키 구성·ZULDPNM 길이·데이터엘리먼트, ZTMM0017에 ZULDPNM 동명 필드 존재 여부. GetTable이 실패하므로 `LIKE ztmm0219-zuldpnm` 참조 선언으로 길이 의존을 피하고, 필요 시 SE11 화면 확인을 팀장에게 요청한다.
6. 대체안(주소)이 채택되면(Q1·Q4) ZTDKADR(키 ZBDMNO) 필드 ZSGGNM/ZPUMDNM/ZRDNM 조합 표시를 설계에 추가한다.
7. 변경 방식은 위키 [기존 모듈풀 ALV 화면에 기능 추가하는 방법]의 "원문 전체 + 변경 블록" 규칙을 따른다.

## 변경 이력
| 일자 | 버전 | 내용 |
|---|---|---|
| 2026-11-26 | 1.0 | 최초 작성 |
| 2026-11-27 | 1.1 | 팀장 수정 지시 반영: 소스 조사로 실상차지명 원천 특정(ZTMM0017-ZBDMNO_LO → ZTMM0219-ZULDPNM, 대체 ZTDKADR), OMS·계약 상차지 후보 제외 근거 추가. 요약·FR-07·6절·데이터 범위도·7~10절 갱신, Q1/Q2를 확인형 질문으로 변경, NFR-01(기존 행별 SELECT SINGLE 스타일) 보강, NFR-05(DDIC 불필요) 확정, NFR-07(BW INDX 내보내기 영향) 신설, A-08(ALPHA 변환 위치)·A-09 추가 |
