# 02. 설계 - ZRMM0285 국내고철 지원금 적용 입고리스트 "실상차지명" 열 추가

- 요청 ID: 20261126-cc3928
- 설계 기준선: `01_analysis.md` v1.1(팀장 승인), `request.md`, 첨부 `attachments/붙여넣은 화면 오후 24232.png`, `ref/` 소스 원문(srd-abap, 2026-11-27 조회)
- 대상 시스템: **srd-abap (클라이언트 250, ECC / SAP_BASIS 7.40)**. SP는 미확인 → 7.40 문법 중 **기존 소스가 이미 쓰는 수준(클래식 Open SQL, 헤더라인 테이블, FORM)** 만 사용 (위키 [ECC 7.40 시스템 ABAP 개발 제약])
- 작성일: 2026-11-27 / 버전 1.0
- 표기: **[확인]** = ref 원문·시스템 조회로 확인(파일·행 병기), **[가정]** = 현업 답 없이 설계가 정한 기본안, **[확인 필요]** = 반영 전 시스템·현업 확인 항목(13절)

---

## 1. 개요

| 항목 | 내용 |
|---|---|
| 변경 유형 | 기존 리포트 **ZRMM0285 변경**(ALV 출력 열 1개 추가). 신규 오브젝트·DDIC·메시지·T-code 없음 |
| 무엇을 | 화면 100 ALV(`gt_main`)에 **"실상차지명"** 열(`ZULDPNM_LO`) 추가 |
| 값의 원천 | 계근실적 `ZTMM0017-ZBDMNO_LO`(실상차지 건물관리번호) → 상차지관리 `ZTMM0219-ZULDPNM`(상차지명). 연결 키 `ZBDMNO = ZBDMNO_LO`, `WERKS`, `LIFNR1 = LIFNR`, `LIFNR2 = LIFNR2`, `ZGUBUN = 'O'` [가정: Q1·Q2] |
| 위치·표시 | 필드카탈로그 기본 순서에서 **실공급업체명(NAME2) 바로 오른쪽**, **기본 표시**(NO_OUT 미지정) [가정: Q3]. 저장된 사용자 레이아웃에서는 "레이아웃 변경"으로 추가 |
| 못 찾은 행 | 공란 표시, 행은 그대로 출력(건수 불변) [가정: Q4] |
| 조회 방식 | LOOP 전에 ZTMM0219를 **FOR ALL ENTRIES로 한 번에 읽고**(빈 테이블 가드), LOOP 안에서는 내부 테이블 `BINARY SEARCH` (5절 결정 D-03) |
| 클래스 분리 | **하지 않음.** 기존 FORM 기반 리포트에 열 1개를 붙이는 변경이라 CLAS로 빼면 변경 범위만 커짐. 새 로직은 FORM 3개로 분리해 파일 끝에 붙이고, 검증은 통합 테스트(12절)로 함 |
| 변경 방식 | 위키 [기존 모듈풀 ALV 화면에 기능 추가하는 방법]: 인클루드 **원문 전체 + `*-- U14 START/END` 블록**. 새 FORM·선언은 파일 끝, 원문 중간 삽입은 피할 수 없는 4곳만(7절 표) |

### 1.1 설계 결정 요약

| ID | 결정 | 근거 |
|---|---|---|
| D-01 | 원천은 ZTMM0219-ZULDPNM. ZGUBUN = 'O' 조건 포함, **'O'가 없으면 다른 구분 값으로 대체하지 않고 공란** | 같은 키 조합의 기존 조회 Z_MM_GET_SCRAP_EXTRA_DANGA 1234~1242행·1552~1561행, ZRMM0283F01 25457~25462행 등이 모두 `zgubun = 'O'`를 붙임 [확인]. 'O' 조건을 뺀 곳은 함수 430~442행 1곳뿐이고, 그 조회는 계약 상차지코드(ZULDPCD 1~5)로 이미 범위를 좁혀서 목적이 다름 [확인]. 미사용(비'O') 상차지명을 보여주면 계약 비교 업무에서 잘못 읽을 위험이 공란보다 큼. 상수 `C_ZGUBUN_USE` 1곳에서만 쓰므로 Q2 답에 따라 바꾸기 쉬움 |
| D-02 | 같은 키에 상차지가 여럿이면 **상차지코드(ZULDPCD)가 가장 작은 1건**, 상차지명이 빈 행은 후보에서 제외 | 기존 `SELECT SINGLE`은 DB가 고르는 임의 1건이라 실행마다 달라질 수 있음. 정렬 후 첫 건으로 하면 결과가 항상 같음 [가정: Q2] |
| D-03 | 조회는 **LOOP 전 일괄 읽기(FOR ALL ENTRIES) + LOOP 안 BINARY SEARCH** | 5절 성능 판단 참고. LIFNR 저장 형식 차이를 ABAP에서 맞출 수 있다는 점도 이유(D-05) |
| D-04 | gt_main 신규 필드명은 `ZULDPNM_LO`, **구조 맨 끝(`END OF gt_main` 바로 앞)** 에 둠 | ① ZTMM0017(INCLUDE STRUCTURE)의 필드 목록을 DDIC으로 확인하지 못해 `ZULDPNM` 이름이 겹칠 수 있음. `_LO`(= ZBDMNO_LO의 실상차지 표기)를 붙여 충돌과 `INTO CORRESPONDING FIELDS`에 의한 덮어쓰기를 피함 ② BW 내보내기 클러스터와의 호환은 끝에 붙이는 편이 유리함(6절). 선례: `dmbtr_iv`(230720)도 끝에 추가됨 [확인: TOP 147행] |
| D-05 | ZTMM0219의 LIFNR1·LIFNR2와 조회 키를 모두 `CONVERSION_EXIT_ALPHA_INPUT`으로 **내부 형식으로 맞춘 뒤** 비교 | ZRMM0283F01 15957~15998행은 두 값을 ALPHA_INPUT해서 조회하는데 [확인], 함수 1554~1559행은 LIFNR2를 ALPHA_OUTPUT 값으로 조회함 [확인] → 저장 형식이 섞였을 가능성을 배제할 수 없음. DB WHERE에는 LIFNR을 넣지 않고(ZBDMNO+WERKS+ZGUBUN) ABAP에서 맞춤 |
| D-06 | 열 위치는 필드카탈로그 생성 직후 **COL_POS ≥ 10 인 열을 모두 +1** 하고 신규 열을 COL_POS 10에 넣음 | 원문 카탈로그는 이미 COL_POS가 겹침(22·34·38~41 중복) [확인: O01 112·213·316·327·400·411·469행 등]. 같은 번호(9)를 또 쓰면 NAME2와의 앞뒤 순서를 보장할 수 없음. 원문 78개 행 번호를 손으로 고치는 것보다 FORM 하나로 밀어내는 편이 원문 변경이 적고 상대 순서도 그대로 유지됨 |
| D-07 | 기본 표시(NO_OUT 미지정) | 요청 사유가 "작업시간 단축". 요청서도 "레이아웃 열 설정에 있어도 됨"이라 허용 범위이고, 저장 레이아웃 사용자는 어차피 레이아웃에서 추가해야 하므로 두 경우를 모두 만족함. Q3 답이 "숨김"이면 카탈로그 1행(`'NO_OUT' 'X'`)만 추가 |

---

## 설계 다이어그램

### 1) 프로그램 구조도

```mermaid
classDiagram
  class ZRMM0285 {
    <<report>>
    INCLUDE TOP O01 I01 F01
  }
  class ZRMM0285TOP {
    <<include>>
    +gt_main ZULDPNM_LO 신규 필드
    +ty_uldp_key 신규
    +ty_uldp 신규
    +gt_uldp 신규
    +gs_uldp 신규
    +C_ZGUBUN_USE 신규
    +START_OF_SELECTION()
  }
  class ZRMM0285F01 {
    <<include>>
    +select_data() 변경
    +read_uldp_master() 신규
    +set_zuldpnm_lo() 신규
    +consist_control_100()
    +first_display()
    +fill_field_catalogs_100()
  }
  class ZRMM0285O01 {
    <<include>>
    +prepare_field_catalog() 변경
    +add_fcat_zuldpnm_lo() 신규
  }
  class ZRMM0285I01 {
    <<include>>
    변경 없음
  }
  ZRMM0285 --> ZRMM0285TOP
  ZRMM0285 --> ZRMM0285O01
  ZRMM0285 --> ZRMM0285I01
  ZRMM0285 --> ZRMM0285F01
  ZRMM0285TOP ..> ZRMM0285F01 : select_data 호출
  ZRMM0285F01 ..> ZRMM0285O01 : prepare_field_catalog 호출
  ZRMM0285O01 ..> ZRMM0285F01 : fill_field_catalogs_100 호출
```

### 2) 처리 흐름도

```mermaid
flowchart TD
  S1["1 선택화면 입력 - 기존 그대로"] --> S2{"2 체크박스 조합 검증 - 기존"}
  S2 -->|"오류"| E1["기존 메시지 후 종료"]
  S2 -->|"정상"| S3["3 ZTMM0017 JOIN ZTMM0228 조회 - 기존"]
  S3 --> S4{"4 gt_main 비었음?"}
  S4 -->|"예"| S4A["gv_empty = X"]
  S4 -->|"아니오"| S5
  S4A --> S5["5 read_uldp_master - 신규"]
  S5 --> S5A{"ZBDMNO_LO 키 있음?"}
  S5A -->|"없음"| S6
  S5A -->|"있음"| S5B["ZTMM0219 FOR ALL ENTRIES - ZGUBUN O"]
  S5B --> S5C["LIFNR1 LIFNR2 ALPHA_INPUT, 정렬"]
  S5C --> S6["6 LOOP gt_main - 기존 가공"]
  S6 --> S7["7 set_zuldpnm_lo - 신규"]
  S7 --> S7A{"주소코드 실공급업체 있고 마스터 일치?"}
  S7A -->|"예"| S7B["ZULDPNM_LO = ZULDPNM"]
  S7A -->|"아니오"| S7C["공란 유지"]
  S7B --> S8["8 ALPHA_OUTPUT, MODIFY gt_main - 기존"]
  S7C --> S8
  S8 --> S9{"9 p_bw = X?"}
  S9 -->|"예"| BW["EXPORT gt_main TO INDX MM0285OUT - 구조 1필드 증가"]
  S9 -->|"아니오"| S10{"10 gv_empty = X?"}
  S10 -->|"예"| E2["조건에 맞는 데이터가 없습니다 - 기존"]
  S10 -->|"아니오"| S11["11 화면 100 필드카탈로그 - add_fcat_zuldpnm_lo"]
  S11 --> S12["12 ALV 출력 - 실공급업체명 오른쪽 실상차지명"]
```

### 3) 데이터 관계도

```mermaid
erDiagram
  ZTMM0017 ||--|| ZTMM0228 : "ZGNO = ZGNO"
  ZTMM0017 }o--o| LFA1 : "LIFNR = LIFNR, 공급업체명"
  ZTMM0017 }o--o| LFA1 : "LIFNR2 = LIFNR, 실공급업체명"
  ZTMM0017 }o--o{ ZTMM0219 : "ZBDMNO_LO = ZBDMNO, WERKS = WERKS, LIFNR = LIFNR1, LIFNR2 = LIFNR2, ZGUBUN O"
  ZTMM0017 {
    char ZGNO
    char WERKS
    char LIFNR
    char LIFNR2
    char ZBDMNO_LO
  }
  ZTMM0219 {
    char ZBDMNO
    char WERKS
    char LIFNR1
    char LIFNR2
    char ZULDPCD
    char ZULDPNM
    char ZGUBUN
  }
```

---

## 예상 화면

### 화면 1. 선택화면 (변경 없음)

```sapscreen
{"type":"selection","title":"국내고철 지원금 적용 입고 리스트","tcode":"ZRMM0285","blocks":[{"title":"조회 조건","fields":[{"label":"플랜트","kind":"select","required":true,"value":"","to":""},{"label":"전기일","kind":"select","required":true,"value":"","to":""},{"label":"공급업체","kind":"select","required":false,"value":"","to":""},{"label":"계근번호","kind":"select","required":false,"value":"","to":""},{"label":"전체","kind":"radio","checked":true},{"label":"육송","kind":"radio","checked":false},{"label":"해송","kind":"radio","checked":false},{"label":"전체 조회","kind":"check","checked":true},{"label":"스크랩샵 입고분만","kind":"check","checked":false},{"label":"스크랩샵 입고분 제외","kind":"check","checked":false}]},{"title":"확정 구분","fields":[{"label":"확정전","kind":"radio","checked":true},{"label":"확정 후","kind":"radio","checked":false}]}]}
```
- 대응: 8절 '선택화면'과 같음(이번 변경 없음). 블록 제목·체크박스 문구는 Text Symbol/선택 텍스트(text-001, text-015 등)를 ref에서 볼 수 없어 소스 주석 기준으로 적은 표시용 이름입니다. 플랜트는 `NO INTERVALS`라 실제 화면에는 To 칸이 없습니다.

### 화면 2. 결과 ALV (화면 100, 기본 레이아웃 = 저장 레이아웃 없는 사용자)

```sapscreen
{"type":"alv","title":"국내고철 지원금 적용 입고 리스트","tcode":"ZRMM0285","toolbar":["상세","정렬","찾기","필터","합계","내보내기","레이아웃"],"columns":[{"label":"구매오더번호","key":true},{"label":"입고문서번호","key":true},{"label":"계근번호","key":true},{"label":"플랜트","key":true},{"label":"자재코드","key":true},{"label":"공급업체","key":true},{"label":"공급업체명","key":true},{"label":"실공급업체"},{"label":"실공급업체명"},{"label":"실상차지명"},{"label":"입고량","key":true,"align":"right"},{"label":"감량","align":"right"},{"label":"판정등급"},{"label":"판정등급명"}],"rows":[["4500000001","5000000001","YYMMDDAA0001","P001","RD3","100001","가나상사(주)","200001","다라자원","다라자원 제1야드","24,000","0.000","중량B","중량B"],["4500000002","5000000002","YYMMDDAA0002","P001","RD2","100001","가나상사(주)","200002","마바철강","마바철강 본사","23,500","300.000","계약A","길로틴A"],["4500000003","5000000003","YYMMDDAA0003","P001","RD3","100003","사아산업","","","","21,000","0.000","중량B","중량B"]]}
```
- 예시 값은 형식만 보여주는 가상 값입니다(실제 시스템 데이터 아님). 3행은 실공급업체가 없어 실상차지명이 공란인 경우(FR-06)입니다.
- 대응: 9절 '출력(ALV 필드카탈로그)' 표의 COL_POS 1~14 순서·헤더와 같습니다. 15번 이후 기존 열(검수등급 ~ 스크랩샵입고분)은 생략했습니다. 정렬(계근번호 기준 소계)·툴바 구성은 기존 그대로입니다.
- 저장 레이아웃 사용자(첨부 캡처처럼 열 순서가 다른 화면): 실상차지명이 자동으로 나타나지 않을 수 있으며, 툴바 "레이아웃 변경"의 열 목록(숨김 열)에서 "실상차지명"을 골라 실공급업체명 오른쪽에 두고 레이아웃을 다시 저장하면 됩니다(NFR-03, 현업 안내 사항).

### 화면 3. 메시지 (모두 기존 그대로, 신규 메시지 없음)

| 상황 | 유형 | 문구 | 근거 |
|---|---|---|---|
| 전체·스크랩샵만 동시 선택 | S (DISPLAY LIKE E) | 전체입고건과 스크랩샵입고건 조회중 하나만 선택하세요. | TOP 430~434행 |
| 체크박스 2개 이상 / 0개 | S (DISPLAY LIKE E) | 조회조건 체크박스는 하나만 선택하세요. / 조회조건 체크박스중 하나 선택하세요. | TOP 447~455행 |
| 데이터 없음 | S | 조건에 맞는 데이터가 없습니다! | TOP 478~482행 |
| 실상차지 못 찾음 | (메시지 없음) | 해당 셀 공란 | 10절 |

---

## 2. 오브젝트 목록

| 유형 | 이름 | 신규/변경 | 목적 | 반영 방식 |
|---|---|---|---|---|
| PROG/P | ZRMM0285 | 변경 없음 | 메인(INCLUDE 4개). 헤더 변경 이력 주석도 고치지 않음(각 U14 블록 주석으로 대신, 위키 3차 방식) | — |
| PROG/I | ZRMM0285TOP | **변경** | gt_main 필드 1개 + 끝에 TYPES/DATA/CONSTANTS 블록 | 개발계 자동(ADT) |
| PROG/I | ZRMM0285O01 | **변경** | prepare_field_catalog에 PERFORM 1줄 + 끝에 FORM `add_fcat_zuldpnm_lo` | 개발계 자동(ADT) |
| PROG/I | ZRMM0285F01 | **변경** | select_data에 PERFORM 2줄 + 끝에 FORM `read_uldp_master`, `set_zuldpnm_lo` | 개발계 자동(ADT) |
| PROG/I | ZRMM0285I01 | 변경 없음 | — | 파일 만들지 않음 |
| DDIC | (없음) | — | gt_main은 프로그램 내부 구조, 신규 타입은 TOP 안 TYPES로 충분 | **SE11 수작업 없음** |
| 메시지 클래스 / T-code / 화면 / GUI 상태 | (없음) | — | 기존 ZMMM·STATUS_100·화면 100 그대로 | — |

- 오브젝트명: 신규 Repository 오브젝트가 없어 일련번호 확인 대상이 없습니다. SearchObject `Z*MM0285*`로 대상 프로그램·인클루드 4개·T-code가 패키지 ZMMD에 있음을 확인했습니다(2026-11-27).
- 내부 이름(핸드북 2장): `GT_ULDP`(내부테이블), `GS_ULDP`(워크에어리어), `C_ZGUBUN_USE`(상수), `L_LIFNR`·`L_LIFNR2`(지역 변수), `LT_KEY`/`LS_KEY`/`LS_MAIN`(지역). 핸드북에 규칙이 없는 TYPES(`TY_`)·FIELD-SYMBOLS(`<LS_...>`)·FORM 이름은 **핸드북 규칙 없음 — SAP 관례 적용**. 새 이름은 ref/ 전체 Grep으로 기존 이름과 겹치지 않음을 확인했습니다(`uldp`, `zuldpnm_lo`, `c_zgubun` 0건).
- 기존 FORM 내 변수명(lv_ 등)은 원문 스타일이지만, 신규 코드는 핸드북(L_/LT_/LS_)을 따릅니다.

---

## 3. 데이터 소스

| 테이블 | 용도 | 읽는 필드 | 조건/조인키 | 비고 |
|---|---|---|---|---|
| ZTMM0017 (계근실적) | gt_main 본체 (기존) | `*` | ZTMM0017~ZGNO = ZTMM0228~ZGNO | 기존 그대로. `ZBDMNO_LO`가 INCLUDE STRUCTURE로 이미 gt_main에 있음 [확인: F01 3890행 사용] |
| ZTMM0228 (계근 입고) | 조인 (기존) | CONTKEY 등 | ZGNO | 기존 그대로 |
| **ZTMM0219 (상차지관리)** | **실상차지명 원천 (신규 조회)** | ZBDMNO, WERKS, LIFNR1, LIFNR2, ZULDPCD, ZULDPNM | DB: `ZBDMNO = 키-ZBDMNO AND WERKS = 키-WERKS AND ZGUBUN = 'O'` (FOR ALL ENTRIES) / ABAP: `LIFNR1 = ALPHA_INPUT(gt_main-LIFNR)`, `LIFNR2 = ALPHA_INPUT(gt_main-LIFNR2)` | 필드 존재는 ZRMM0283F01 15963~15973행 SELECT 목록으로 간접 확인 [확인]. 키·인덱스·길이는 GetTable 실패로 미확인 [확인 필요 C-02] |
| LFA1 | 공급업체명·실공급업체명 (기존) | NAME1 | LIFNR | 변경 없음 |
| ZTDKADR (주소마스터) | (사용 안 함) | — | — | Q1·Q4에서 주소 대체 표시가 채택될 때만 추가(11.1 확장) |

---

## 4. 처리 로직 단계

다이어그램 2) 처리 흐름도의 번호와 같습니다. **굵게** 표시한 단계만 신규입니다.

| 단계 | 위치 | 내용 |
|---|---|---|
| 1 | TOP 선택화면 | 기존 그대로 |
| 2 | TOP START-OF-SELECTION 430~455행 | 체크박스 조합 검증, 기존 그대로 |
| 3 | F01 select_data 932~984행 | ZTMM0017 JOIN ZTMM0228 → gt_main, 기존 그대로 |
| 4 | F01 991~993행 | 비었으면 gv_empty = 'X', 기존 그대로 |
| **5** | **F01 993행 뒤 삽입 → FORM read_uldp_master** | gt_main에서 ZBDMNO_LO가 있는 행의 (ZBDMNO_LO, WERKS)를 모아 중복 제거. 키가 없으면 종료(FAE 빈 테이블 가드). ZTMM0219를 FOR ALL ENTRIES로 읽고(ZGUBUN='O'), 상차지명 빈 행 삭제, LIFNR1·LIFNR2를 ALPHA_INPUT으로 맞춘 뒤 ZBDMNO·WERKS·LIFNR1·LIFNR2·ZULDPCD 순 정렬 |
| 6 | F01 995~1419행 | LOOP 안 기존 가공(1043행 LIFNR2 ALPHA_INPUT, 명칭·단가·지원금 계산) 그대로 |
| **7** | **F01 1419행 뒤(1421행 ALPHA_OUTPUT 앞) 삽입 → FORM set_zuldpnm_lo** | 현재 행 ZULDPNM_LO 초기화 → ZBDMNO_LO 또는 LIFNR2가 공란이면 공란으로 끝 → LIFNR·LIFNR2를 ALPHA_INPUT한 키로 GT_ULDP를 BINARY SEARCH → 찾으면 ZULDPNM 대입(정렬상 ZULDPCD 최소 건), 못 찾으면 공란 |
| 8 | F01 1421~1470행 | ALPHA_OUTPUT, 백업, MODIFY gt_main 기존 그대로(신규 필드도 함께 저장) |
| 9 | TOP 461~467행 | p_bw = 'X'면 EXPORT gt_main → INDX 'MM0285OUT' (구조에 필드 1개가 늘어남, 6절) |
| 10 | TOP 478~482행 | 데이터 없음 메시지, 기존 그대로 |
| **11** | **O01 776행 뒤 삽입 → FORM add_fcat_zuldpnm_lo** | 기존 카탈로그 생성 직후 COL_POS ≥ 10 인 열을 +1, `ZULDPNM_LO` 열을 COL_POS 10, COLTEXT '실상차지명'으로 추가 |
| 12 | F01 first_display 528~551행 | 기존 그대로(is_variant, i_save='A') |

- ALV 사용자 명령으로 `user_command_part`가 select_data를 다시 부르면(F01 268행) 5·7단계도 같이 다시 돕니다. 별도 처리 불필요.
- 7단계를 1053행(실공급업체명 직후)이 아니라 1419행 뒤에 두는 이유: LIFNR2가 내부 형식인 구간(1043~1427행) 안이면서 기존 계산이 모두 끝난 뒤라 기존 로직에 영향을 줄 여지가 가장 적고, `MODIFY gt_main`(1470행) 직전이라 헤더라인 값이 중간에 바뀔 위험도 없습니다.

---

## 5. 성능 판단 (NFR-01)

| 안 | 내용 | DB 접근 | 판단 |
|---|---|---|---|
| (a) | LOOP 안 행마다 `SELECT SINGLE zuldpnm FROM ztmm0219 …` (기존 스타일) | 행 수 N만큼 추가 | 변경은 가장 작지만 LIFNR 형식 차이(D-05)를 DB 조건으로는 흡수하지 못하고, 복수 건 선택(D-02)도 임의 1건이 됨 |
| **(b) 채택** | LOOP 전 FOR ALL ENTRIES 1회(키 = 서로 다른 ZBDMNO_LO+WERKS) + LOOP 안 `READ … BINARY SEARCH` | FAE 묶음 단위 몇 회 | 추가 DB 접근이 행 수와 무관. 형식 정규화·결정적 선택 규칙을 ABAP에서 처리 가능 |

- 근거: 현행 LOOP는 행마다 SELECT SINGLE을 10회 이상(LFA1 2, ZTMM0014 2, ZTMM0228 2, ZTMM0015, EKPO, 단가·지원금 FORM들) 실행합니다 [확인: F01 1050~1083·1101·1413·1454행]. (a)도 상대적으로는 작지만, (b)는 추가 비용을 사실상 0에 가깝게 만들면서 정확성 이점(D-02·D-05)까지 있어 채택합니다.
- 메모리: 상차지관리는 업체×상차지 마스터라 키에 해당하는 행 수가 계근 건수보다 훨씬 적을 것으로 봅니다 [가정].
- 인덱스: WHERE는 `ZBDMNO + WERKS + ZGUBUN`. ZTMM0219의 기본키·보조 인덱스가 미확인이라(GetTable 실패) ZBDMNO가 키 앞부분에 없으면 FAE 묶음마다 풀 스캔이 될 수 있습니다. 마스터 테이블 규모상 문제 가능성은 낮지만 **C-02**에서 SE11 인덱스와 ST05로 확인합니다.
- FOR ALL ENTRIES 주의: `lt_key`가 비면 WHERE가 무시되어 전체를 읽으므로 반드시 가드합니다(5단계).

---

## 6. BW 내보내기 영향 (NFR-07)

| 항목 | 내용 |
|---|---|
| 현행 | `p_bw = 'X'`(NO-DISPLAY)면 `EXPORT gt_main TO DATABASE indx(mm) CLIENT sy-mandt ID 'MM0285OUT'` 후 COMMIT, LEAVE LIST-PROCESSING [확인: TOP 371~372·461~467행] |
| 영향 | gt_main 행 구조 끝에 `ZULDPNM_LO`가 추가되므로 클러스터에 저장되는 행 구조가 바뀜. IMPORT하는 쪽이 **자체 정의한 옛 구조**로 받으면서 `ACCEPTING TRUNCATION` 없이 IMPORT하면 구조 불일치 오류(CX_SY_IMPORT_MISMATCH_ERROR 계열 덤프)가 날 수 있음 |
| IMPORT 측 탐색 결과 | SearchObject `Z*BW*0285*` 0건, `*0285*`·`Z*MM0285*`에도 BW 쪽 오브젝트 없음. `Z*BW*MM*`로 BW 추출 FM 후보 **ZBW_GETDATA_MM001~MM019**(함수 그룹 ZFGBW04, 패키지 ZBWD) 등이 확인되나, 이 세션 도구로는 FM 소스를 읽을 수 없어(GetProgram `LZFGBW04U01` → 리소스 없음) **어느 FM이 'MM0285OUT'을 IMPORT하는지 미확인** |
| 설계 대응 | ① 필드를 **구조 맨 끝**에 둠(D-04): 기존 컴포넌트 순서·오프셋이 그대로라 받는 쪽이 `ACCEPTING TRUNCATION`을 쓰거나 같은 방식으로 끝에 필드를 추가하면 호환됨 ② 이 프로그램은 2023-07 `dmbtr_iv`도 끝에 추가했고(TOP 147행), 2024-12 `zflag_sc`는 주석 처리됨(TOP 148행) — 과거 구조 변경 때 BW 쪽이 어떻게 맞췄는지는 미확인 [추정] |
| 반영 전 필수 확인 | **C-01**: SE38 `RS_ABAP_SOURCE_SCAN`(또는 CODE_SCANNER)으로 `MM0285OUT` 검색 → IMPORT 문과 대상 구조 확인. 결과별 조치: (가) 받는 쪽이 ACCEPTING TRUNCATION을 쓰는 등 끝 필드 추가를 견디는 형태면 → 그대로 진행 (나) 고정 구조 + 옵션 없음 → BW 담당과 협의해 받는 쪽 구조 끝에 `ZULDPNM_LO`(ZTMM0219-ZULDPNM 참조)를 같이 추가하거나 IMPORT에 `ACCEPTING TRUNCATION` 추가(별도 변경, 이번 범위 밖 → 팀장 결정) (다) 받는 쪽 변경이 불가하면 대안: p_bw 모드에서만 옛 구조 사본으로 옮겨 EXPORT(구조 사본 선언 추가 필요, 변경 범위 증가) |
| BW 데이터 내용 | 신규 필드는 BW 모드에서도 채워짐. BW 쪽이 쓰지 않으면 무시됨 |

---

## 7. 변경 위치 (ref 원문 행 번호 기준)

반영 후 행 번호는 밀리므로 개발 문서(03)에 "원문 범위 / 추가 범위"를 다시 적습니다. 원문 중간 삽입은 아래 ①③⑤⑥ 4곳뿐이고, 나머지는 파일 끝에 붙입니다.

| # | 인클루드 | 원문 위치 | 동작 | 내용 |
|---|---|---|---|---|
| ① | ZRMM0285TOP | 148행(`*DATA: zflag_sc …` 주석) **뒤**, 149행 `DATA: END OF gt_main.` **앞** | 삽입 (U14 주석 포함 3줄) | `DATA: zuldpnm_lo LIKE ztmm0219-zuldpnm.   "실상차지명` |
| ② | ZRMM0285TOP | 591행(`ENDCLASS.`) 뒤 = 파일 끝 | 추가 | TYPES `ty_uldp_key`, `ty_uldp` / DATA `gt_uldp`, `gs_uldp` / CONSTANTS `c_zgubun_use` |
| ③ | ZRMM0285O01 | 776행(`'E' 'OUTPUTLEN' '1'.` = ZFLAG_SC, WHEN 100 카탈로그 끝) **뒤**, 778행 `WHEN 200.` **앞** | 삽입 (U14 주석 포함 3줄) | `PERFORM add_fcat_zuldpnm_lo.` |
| ④ | ZRMM0285O01 | 1134행(`ENDFORM. " TOOLBAR_PART`) 뒤 = 파일 끝 | 추가 | FORM `add_fcat_zuldpnm_lo` |
| ⑤ | ZRMM0285F01 | 993행(`ENDIF.` gv_empty) **뒤**, 995행 `LOOP AT gt_main.` **앞** | 삽입 (U14 주석 포함 3줄) | `PERFORM read_uldp_master.` |
| ⑥ | ZRMM0285F01 | 1419행(`gt_main-danga_cal = …`) **뒤**, 1421행 `CALL FUNCTION 'CONVERSION_EXIT_ALPHA_OUTPUT'` **앞** | 삽입 (U14 주석 포함 3줄) | `PERFORM set_zuldpnm_lo.` |
| ⑦ | ZRMM0285F01 | 4469행(`ENDFORM.` danga_manual) 뒤 = 파일 끝 | 추가 | FORM `read_uldp_master`, `set_zuldpnm_lo` |

- ①을 파일 끝으로 옮길 수 없는 이유: gt_main은 `BEGIN OF … END OF` 헤더라인 구조라 필드는 그 안에만 둘 수 있습니다. `gt_main_bak`·`gt_100`·`lt_temp`(TOP 154·217·226행)는 `LIKE gt_main`이라 자동으로 같은 필드를 갖습니다.
- 이름 충돌: `ZULDPNM_LO`는 ref/ 어디에도 없음[확인]. ZTMM0017에 같은 이름 필드가 있으면 활성화 때 "컴포넌트 중복" 구문 오류로 바로 드러나므로 C-04로 확인합니다(가능성 매우 낮음).
- 변경 표기: 각 블록을 `*-- U14 START 2026.11 실상차지명 추가(20261126-cc3928)` ~ `*-- U14 END`로 감쌉니다. 메인 헤더 변경 이력은 U13(2018)까지만 있고 이후 변경은 주석 날짜로만 남아 있어[확인] 다음 번호 U14를 씁니다.

### 7.1 변경 블록 의사코드 (개발 단계 기준)

① TOP — gt_main 안 (148행 뒤)
```abap
*-- U14 START 2026.11 실상차지명 추가(20261126-cc3928)
DATA: zuldpnm_lo LIKE ztmm0219-zuldpnm.   "실상차지명(ZTMM0219, 키 ZBDMNO_LO)
*-- U14 END
DATA: END OF gt_main.                      "← 원문 149행
```

② TOP — 파일 끝
```abap
*-- U14 START 2026.11 실상차지명 추가(20261126-cc3928)
TYPES: BEGIN OF ty_uldp_key,
         zbdmno TYPE ztmm0219-zbdmno,
         werks  TYPE ztmm0219-werks,
       END OF ty_uldp_key.
TYPES: BEGIN OF ty_uldp,
         zbdmno  TYPE ztmm0219-zbdmno,
         werks   TYPE ztmm0219-werks,
         lifnr1  TYPE ztmm0219-lifnr1,
         lifnr2  TYPE ztmm0219-lifnr2,
         zuldpcd TYPE ztmm0219-zuldpcd,
         zuldpnm TYPE ztmm0219-zuldpnm,
       END OF ty_uldp.
DATA: gt_uldp TYPE STANDARD TABLE OF ty_uldp,
      gs_uldp TYPE ty_uldp.
CONSTANTS: c_zgubun_use TYPE ztmm0219-zgubun VALUE 'O'.  "사용 상차지(Q2)
*-- U14 END
```

③ O01 — 776행 뒤 (WHEN 100 안)
```abap
*-- U14 START 2026.11 실상차지명 추가(20261126-cc3928)
      PERFORM add_fcat_zuldpnm_lo.
*-- U14 END
```

④ O01 — 파일 끝
```abap
*-- U14 START 2026.11 실상차지명 추가(20261126-cc3928)
FORM add_fcat_zuldpnm_lo.
  FIELD-SYMBOLS: <ls_fcat> TYPE lvc_s_fcat.
* 실공급업체명(COL_POS 9) 오른쪽 자리를 비움: 10 이상 열을 한 칸씩 뒤로
  LOOP AT gt_fieldcat_100 ASSIGNING <ls_fcat> WHERE col_pos >= 10.
    <ls_fcat>-col_pos = <ls_fcat>-col_pos + 1.
  ENDLOOP.
  PERFORM fill_field_catalogs_100 TABLES gt_fieldcat_100
    USING : 'S' 'FIELDNAME' 'ZULDPNM_LO',
            ' ' 'COLTEXT'   '실상차지명',
            ' ' 'COL_POS'   '10',
*           ' ' 'NO_OUT'    'X',          "Q3 답이 '숨김'이면 이 줄만 살림
            'E' 'OUTPUTLEN' '30'.
ENDFORM.
*-- U14 END
```

⑤ F01 — 993행 뒤
```abap
*-- U14 START 2026.11 실상차지명 추가(20261126-cc3928)
  PERFORM read_uldp_master.
*-- U14 END
```

⑥ F01 — 1419행 뒤 (LIFNR·LIFNR2 ALPHA_OUTPUT 전)
```abap
*-- U14 START 2026.11 실상차지명 추가(20261126-cc3928)
    PERFORM set_zuldpnm_lo.
*-- U14 END
```

⑦ F01 — 파일 끝
```abap
*-- U14 START 2026.11 실상차지명 추가(20261126-cc3928)
FORM read_uldp_master.
  DATA: lt_key  TYPE STANDARD TABLE OF ty_uldp_key,
        ls_key  TYPE ty_uldp_key,
        ls_main LIKE LINE OF gt_main.        "헤더라인을 건드리지 않음
  FIELD-SYMBOLS: <ls_uldp> TYPE ty_uldp.

  REFRESH gt_uldp.
  LOOP AT gt_main INTO ls_main WHERE zbdmno_lo IS NOT INITIAL.
    ls_key-zbdmno = ls_main-zbdmno_lo.
    ls_key-werks  = ls_main-werks.
    APPEND ls_key TO lt_key.
  ENDLOOP.
  SORT lt_key BY zbdmno werks.
  DELETE ADJACENT DUPLICATES FROM lt_key COMPARING zbdmno werks.
  IF lt_key IS INITIAL.                     "FAE 빈 테이블 가드
    RETURN.
  ENDIF.

  SELECT zbdmno werks lifnr1 lifnr2 zuldpcd zuldpnm
    FROM ztmm0219
    INTO TABLE gt_uldp
    FOR ALL ENTRIES IN lt_key
    WHERE zbdmno = lt_key-zbdmno
      AND werks  = lt_key-werks
      AND zgubun = c_zgubun_use.

  DELETE gt_uldp WHERE zuldpnm IS INITIAL.
  LOOP AT gt_uldp ASSIGNING <ls_uldp>.       "LIFNR 저장 형식 통일(D-05)
    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING input  = <ls_uldp>-lifnr1
      IMPORTING output = <ls_uldp>-lifnr1.
    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING input  = <ls_uldp>-lifnr2
      IMPORTING output = <ls_uldp>-lifnr2.
  ENDLOOP.
  SORT gt_uldp BY zbdmno werks lifnr1 lifnr2 zuldpcd.   "첫 건 = ZULDPCD 최소(D-02)
ENDFORM.

FORM set_zuldpnm_lo.
  DATA: l_lifnr  LIKE gt_main-lifnr,
        l_lifnr2 LIKE gt_main-lifnr2.

  CLEAR gt_main-zuldpnm_lo.
  IF gt_main-zbdmno_lo IS INITIAL OR gt_main-lifnr2 IS INITIAL
     OR gt_uldp IS INITIAL.
    RETURN.                                  "공란(FR-06)
  ENDIF.

  CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
    EXPORTING input  = gt_main-lifnr
    IMPORTING output = l_lifnr.
  CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
    EXPORTING input  = gt_main-lifnr2
    IMPORTING output = l_lifnr2.

  READ TABLE gt_uldp INTO gs_uldp
       WITH KEY zbdmno = gt_main-zbdmno_lo
                werks  = gt_main-werks
                lifnr1 = l_lifnr
                lifnr2 = l_lifnr2
       BINARY SEARCH.
  IF sy-subrc = 0.
    gt_main-zuldpnm_lo = gs_uldp-zuldpnm.
  ENDIF.
ENDFORM.
*-- U14 END
```

- 문법 메모: 신규 코드는 클래식 Open SQL(쉼표·@ 없음), FORM, `LIKE LINE OF`, `FIELD-SYMBOLS`, `RETURN`만 씁니다. 인라인 선언·VALUE·생성식은 쓰지 않습니다(7.40 SP 미확인 대비, 위키 기준). 기존 select_data는 New Open SQL(`@`)을 쓰지만 신규 SELECT는 한 문장 안에서 섞지 않도록 클래식으로 통일합니다.
- `BINARY SEARCH`는 키 앞부분이 같은 행이 여럿이면 첫 행을 돌려주므로, 정렬 마지막 기준 ZULDPCD가 가장 작은 건이 선택됩니다.
- `TYPES … TYPE ztmm0219-xxx`·`LIKE ztmm0219-zuldpnm` 참조로 길이를 하드코딩하지 않습니다(필드 길이 미확인 대비). 원문도 `LIKE ztmm0219-zcode1`(F01 898행)을 TABLES 선언 없이 씁니다[확인].

---

## 8. 선택화면

변경 없음 [확인: TOP 329~389행].

| 이름 | 종류 | 내용 | 필수 |
|---|---|---|---|
| SO_WERKS | SELECT-OPTIONS (NO INTERVALS NO-EXTENSION) | 플랜트 | 예 |
| SO_BUDAT | SELECT-OPTIONS | 전기일 | 예 |
| SO_LIFNR | SELECT-OPTIONS | 공급업체 | |
| SO_ZGNO | SELECT-OPTIONS | 계근번호 | |
| PA_LINK, PA_BUDAT | PARAMETERS (MODIF ID LNK, 화면에서 숨김) | 통합단가 프로그램 연계용 | |
| RA1/RA2/RA3 | 라디오 | 전체/육송/해송 | |
| PA_ALL / PA_SCCOM / PA_SCEX | 체크박스 | 전체 / 스크랩샵만 / 스크랩샵 제외 | 1개만 |
| P_BW | PARAMETERS NO-DISPLAY | BW 호출용 | |
| P_CON / P_NOTCON | 라디오 | 확정전 / 확정 후 | |

- 기존 선택화면 변수명(so_, pa_, ra, p_)은 원문이므로 핸드북에 맞춰 바꾸지 않습니다(이번 범위 밖).

---

## 9. 출력 (ALV 필드카탈로그, 화면 100)

신규 1건 + 위치 이동. 그 밖의 속성(COLTEXT·KEY·CURRENCY·NO_OUT 등)은 원문 그대로입니다.

| COL_POS(변경 후) | FIELDNAME | COLTEXT | 비고 |
|---|---|---|---|
| 1 | EBELN | 구매오더번호 | KEY, 원문 1 |
| 2 | MBLNR | 입고문서번호 | KEY, 원문 2 |
| 3 | ZGNO | 계근번호 | KEY, 원문 3 |
| 4 | WERKS | 플랜트 | KEY, 원문 4 |
| 5 | MATNR | 자재코드 | KEY, 원문 5 |
| 6 | LIFNR | 공급업체 | KEY, 원문 6 |
| 7 | NAME1 | 공급업체명 | KEY, 원문 7 |
| 8 | LIFNR2 | 실공급업체 | 원문 8 |
| 9 | NAME2 | 실공급업체명 | 원문 9 |
| **10** | **ZULDPNM_LO** | **실상차지명** | **신규**. KEY 아님, NO_OUT 없음(기본 표시, D-07), OUTPUTLEN 30(레이아웃이 `cwidth_opt = 'X'`라 실제 폭은 자동 최적화, O01 927행) |
| 11 | MENGE | 입고량 | KEY, QUANTITY KG, 원문 10 → 11 |
| 12 | ZMWGT | 감량 | 원문 11 → 12 |
| 13 | ZLEVEL | 판정등급 | 원문 12 → 13 |
| 14 | ZLEVEL_TXT | 판정등급명 | 원문 13 → 14 |
| 15 ~ 79 | (기존 열) | (기존) | 원문 COL_POS 14~78 전부 +1. 원문의 중복 번호(22·34·38~41)도 같이 +1되어 상대 순서 유지 |

- 정렬(gt_sort: ZGNO 오름차순·소계), 툴바 제외 목록, 레이아웃(cwidth_opt, sel_mode A), 변형(is_variant report/username, i_save 'A')은 변경 없음.
- 화면 200(gt_list) 카탈로그는 호출부가 주석 처리되어 쓰지 않으므로 변경하지 않습니다[확인: TOP 457·483~489행].

---

## 10. 오류 처리

| 상황 | 처리 | 사용자에게 보이는 것 |
|---|---|---|
| ZBDMNO_LO 공란 | 7단계에서 바로 종료 | 실상차지명 공란 |
| LIFNR2(실공급업체) 공란 | 7단계에서 바로 종료(상차지관리는 실공급업체가 있어야 등록됨, 함수 1553행 주석) | 공란 |
| ZTMM0219 미등록 / ZGUBUN ≠ 'O'만 있음 / 상차지명 공란 | 일괄 읽기 결과에 없음 → READ 실패 | 공란 |
| 조회 결과 전체에 ZBDMNO_LO가 하나도 없음 | 5단계 가드로 SELECT 생략 | 전 행 공란 |
| ZTMM0219 SELECT 0건 | gt_uldp 비어 있음, 7단계 즉시 종료 | 전 행 공란 |
| ALPHA_INPUT | 예외 없음(표준 FM, EXCEPTIONS 미정의) | — |
| 신규 메시지 | 없음. 기존 메시지(화면 3 표) 그대로 | — |

- 행 삭제·건수 변경 없음(FR-06). 단가·지원금 계산 필드는 읽기만 하는 신규 FORM과 무관합니다.

---

## 11. 권한 체크

- 변경 없음. 프로그램 안에 AUTHORITY-CHECK가 없고(ref 4개 인클루드 Grep 0건 [확인]) T-code ZRMM0285 실행 권한(S_TCODE)으로만 통제됩니다. 실상차지명은 같은 화면의 기존 업체·주소 정보 수준이라 추가 권한을 두지 않습니다.
- 요청서의 "사용권한 부여 요청" 문구(Q7)는 이번 설계 범위에 넣지 않았습니다.

### 11.1 확장 여지 (현업 답에 따라)

| 답 | 바뀌는 곳 |
|---|---|
| Q1 = 주소가 필요 / Q4 = 미등록 시 주소 대체 | `read_uldp_master`에 ZTDKADR(키 ZBDMNO) 일괄 읽기 추가, `set_zuldpnm_lo`에서 미발견 시 ZSGGNM·ZPUMDNM·ZRDNM 조합 대입. 구조 변경 없음 |
| Q2 = 'O' 외 구분도 표시 | SELECT의 `zgubun` 조건 제거 후 정렬 기준에 "'O' 우선" 추가 |
| Q2 = 여러 건 이어 붙이기 | `set_zuldpnm_lo`에서 BINARY SEARCH 후 같은 키 LOOP로 CONCATENATE (필드 길이 초과 주의) |
| Q3 = 숨김 열 | ④의 `'NO_OUT' 'X'` 주석 해제 1줄 |
| Q8 = 코드도 필요 | gt_main 끝에 `zuldpcd_lo` 추가 + 카탈로그 1건(NO_OUT) |

---

## 12. 테스트 포인트

| ID | 관점 | 조건 / 데이터 | 기대 결과 |
|---|---|---|---|
| TP-01 | 정상 | ZBDMNO_LO·LIFNR2가 있고 ZTMM0219에 같은 ZBDMNO·WERKS·LIFNR1·LIFNR2·ZGUBUN 'O' 1건 | 실상차지명 = 해당 ZULDPNM. SE16 ZTMM0219 값과 일치 |
| TP-02 | 공란 | ZBDMNO_LO 공란인 계근 | 공란, 행은 출력 |
| TP-03 | 공란 | LIFNR2 공란인 계근 | 공란 |
| TP-04 | 미등록 | ZBDMNO_LO는 있으나 ZTMM0219에 해당 업체 조합 없음 | 공란 |
| TP-05 | 구분 | 같은 키에 ZGUBUN ≠ 'O' 행만 있음 | 공란(D-01) |
| TP-06 | 복수 | 같은 키에 'O' 상차지 2건 이상 | ZULDPCD가 가장 작은 건의 이름. 여러 번 조회해도 같은 값 |
| TP-07 | 형식 | ZTMM0219 LIFNR1/LIFNR2가 앞자리 0 없는 형식으로 저장된 행(있다면) | 내부 형식 행과 똑같이 찾아짐(D-05) |
| TP-08 | 회귀 | 변경 전후 같은 조건 조회 | 건수, 기존 열 값(단가·지원금·금액·합계) 모두 동일. 엑셀 내보내기로 비교 |
| TP-09 | 레이아웃 | 저장 레이아웃 없는 사용자 | 실공급업체명 바로 오른쪽에 실상차지명 표시, 이후 열 순서 기존과 같음 |
| TP-10 | 레이아웃 | 기존 저장 레이아웃(첨부 캡처 같은 화면) 사용자 | 기존 레이아웃 그대로 열림(오류 없음). 레이아웃 변경에서 실상차지명을 추가·저장할 수 있음 |
| TP-11 | ALV 기능 | 실상차지명으로 정렬·필터·찾기, 엑셀 내보내기 | 다른 열과 같게 동작, 내보낸 파일에 열 포함(FR-04) |
| TP-12 | 재조회 | 화면 100에서 select_data를 다시 부르는 사용자 명령 실행(F01 268행 경로) | 실상차지명 다시 채워짐 |
| TP-13 | 체크박스 분기 | 전체 / 스크랩샵만 / 스크랩샵 제외 각각 | 세 경우 모두 값 채워짐 |
| TP-14 | 성능 | 1개월 이상 전기일 범위 조회, ST05 | ZTMM0219 접근이 FAE 묶음 단위 몇 회뿐, 응답 시간 변경 전과 큰 차이 없음 |
| TP-15 | BW | C-01에서 찾은 IMPORT 측으로 p_bw = 'X' 실행 경로 테스트 | IMPORT 덤프 없음(ST22 확인) |
| TP-16 | 활성화 | TOP/O01/F01 반영 후 전체 활성화 | 구문 오류 없음(ZULDPNM_LO 중복 컴포넌트 없음 = C-04 확인) |

- ABAP Unit: 신규 로직이 FORM이고 DB를 읽어 이 시스템(OSQL 테스트 더블 없음)에서는 단위 테스트 대상이 아닙니다. 위 TP를 개발계·QAS 통합 테스트로 수행합니다(위키 [ECC 7.40 시스템 ABAP 개발 제약]).
- 테스트 데이터는 SE16으로 ZTMM0017(ZBDMNO_LO 있음/없음)과 ZTMM0219(복수·비'O' 건)를 먼저 찾아 둡니다.

---

## 13. 확인 필요 사항

### 13.1 시스템 확인 (개발·반영 전)

| ID | 항목 | 방법 | 시점 | 영향 |
|---|---|---|---|---|
| C-01 | **'MM0285OUT' IMPORT 측 프로그램과 대상 구조** | SE38 RS_ABAP_SOURCE_SCAN(문자열 MM0285OUT, 패키지 ZBWD·Z*) 또는 SE37로 ZBW_GETDATA_MM001~019 확인 | **개발계 반영 승인 전 필수** | 6절 (가)(나)(다) 중 조치 결정 |
| C-02 | ZTMM0219 DDIC: 키 구성, ZBDMNO 인덱스, ZULDPNM 길이, LIFNR1/2·ZBDMNO 데이터엘리먼트 | SE11 (GetTable은 `/ddic/structures/ZTMM0219/source/main does not exist`로 실패, 2026-11-27) | 개발 중 | 성능(5절), OUTPUTLEN |
| C-03 | ZTMM0219 LIFNR1·LIFNR2 실제 저장 형식, ZGUBUN 값 분포 | SE16 | 테스트 데이터 준비 시 | D-05·D-01 근거 보강, TP-05·07 데이터 |
| C-04 | ZTMM0017에 ZULDPNM_LO 동명 필드 없음 | 활성화 결과 또는 SE11 | 활성화 시 | 있으면 이름만 변경 |
| C-05 | 반영 직전 현행 소스 = ref/(2026-11-27) | SE38 버전 비교 | 반영 직전 | 다르면 원문 재조회 후 블록 재적용 |

### 13.2 현업 확인 (미해결만, 설계 기본안으로 진행)

| Q | 질문 요지 | 설계 기본안 |
|---|---|---|
| Q1 | "실상차지명" = 상차지관리(ZTMM0219)의 상차지명이 맞는지, 주소가 필요한지 | 상차지명(ZULDPNM) |
| Q2 | 같은 업체·주소코드에 상차지가 여럿일 때 선택 규칙, 미사용(ZGUBUN ≠ 'O') 표시 여부 | 'O'만, 상차지코드 최소 1건, 'O' 없으면 공란 |
| Q3 | 기본 표시 vs 숨김 열, 위치 | 기본 표시, 실공급업체명 오른쪽 |
| Q4 | 주소코드 없음·미등록·실공급업체 없음일 때 공란 vs 주소 대체 | 공란 |
| Q5 | 캡처 빨간 박스 안 좁은 빈 열의 정체 | 영향 없음으로 보고 진행(신규 열은 NAME2 바로 뒤) |
| Q6 | 캡처 제목(…추가단가 적용 입고 리스트)과 ZRMM0285가 같은 화면인지 | 같은 화면(열 구성 일치) |
| Q7 | 권한 부여가 필요한 사용자 여부 | 범위 제외 |
| Q8 | 실상차지 코드도 필요한지 | 미포함 |

- 현업 답이 기본안과 다르면 11.1 표 범위 안에서 바뀌며, 구조·위치 설계(7절)는 그대로 유지됩니다.

---

## 14. SAP 조회 이력 (설계 단계)

| 일자 | 도구 | 대상 | 결과 |
|---|---|---|---|
| 2026-11-27 | GetTable | ZTMM0219 | 실패 `Resource /sap/bc/adt/ddic/structures/ZTMM0219/source/main does not exist` |
| 2026-11-27 | SearchObject | `*0285*` | ZRMM0285 관련 외 표준 오브젝트만, BW 측 없음 |
| 2026-11-27 | SearchObject | `Z*MM0285*` | ZRMM0285(PROG, T-code), ZRMM0285TOP/O01/I01/F01 — 패키지 ZMMD |
| 2026-11-27 | SearchObject | `Z*BW*0285*` | 0건 |
| 2026-11-27 | SearchObject | `Z*BW*MM*`, `LZFGBW04*` | ZBW_GETDATA_MM001~019(FUGR ZFGBW04, ZBWD) 등 BW 추출 FM 후보 확인 |
| 2026-11-27 | GetProgram | LZFGBW04U01 | 실패 `Resource PROGRAM LZFGBW04U01 does not exist` (FM 인클루드는 이 도구로 못 읽음) |
| 2026-11-27 | Read/Grep | ref/ 10개 파일 | 4·7절 행 번호, ZTMM0219 조회 사례(ZRMM0283F01 15957~15998·24960~25111·25457~25815행, 함수 430~442·1234~1242·1552~1561행) 확인 |

---

## 변경 이력

| 일자 | 버전 | 내용 |
|---|---|---|
| 2026-11-27 | 1.0 | 최초 작성 (분석서 v1.1 기준). 원천·선택 규칙(D-01·D-02), 일괄 읽기(D-03), 필드명·위치(D-04), LIFNR 형식 정규화(D-05), COL_POS 밀어내기(D-06), 기본 표시(D-07) 결정. BW IMPORT 측 미확인 → C-01 |
