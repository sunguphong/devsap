* 조회일 2026-11-27 srd-abap
FUNCTION Z_MM_GET_SCRAP_EXTRA_DANGA
  IMPORTING
    I_ZSCEXNO TYPE ZESCEXNO
    I_ZSCEXTT TYPE ZESCEXTT
    I_WERKS TYPE WERKS_D
    I_ZLVUSE TYPE ZELVUSE
    I_ZGRUSE TYPE ZEGRUSE
    I_ZSPOP TYPE ZESPOP
    I_LOCK_IN TYPE CHAR1 OPTIONAL
    I_MENGE TYPE ZEMANGE
    I_ZLEVEL TYPE ZELEVEL_MM
    I_LIFNR TYPE LIFNR OPTIONAL
    I_BUDAT TYPE BUDAT OPTIONAL
    I_ZSDNM TYPE ZESDNM
    I_ZSGGNM TYPE ZESGGNM
    I_LIFNR2 TYPE LIFNR OPTIONAL
    I_ZBDMNO_LO TYPE ZEBDMNO
    I_ZBDMNO_CA TYPE ZEBDMNO
    I_ZCRSSFG TYPE ZECRSSFG OPTIONAL
    I_EMPT_TM TYPE ZEEMPTTM OPTIONAL
    I_LOAD_TM TYPE ZELOADTM OPTIONAL
    I_ZMWGT TYPE ZEMWGT OPTIONAL
    I_RTFG TYPE CHAR01 OPTIONAL
    I_ZMENGE TYPE ZBMENGE OPTIONAL
    I_BMENGE TYPE ZBMENGE OPTIONAL
    I_FR TYPE ZESCSTFR OPTIONAL
    I_TO TYPE ZESCSTTO OPTIONAL
    I_LIFNR3 TYPE LIFNR OPTIONAL
    I_ZCHK TYPE CHAR1 OPTIONAL
    I_ZCHK2 TYPE CHAR1 OPTIONAL
    I_ZCUT_TYPE TYPE CHAR1 OPTIONAL
    I_LOCK_IN2 TYPE CHAR1 OPTIONAL
    I_LOCK_IN3 TYPE CHAR1 OPTIONAL
    I_LOCK_IN4 TYPE CHAR1 OPTIONAL
  EXPORTING
    E_ZSCEXNP TYPE ZESCEXNP
    E_DANGA TYPE ZESDANGA
    E_GPS_CMPR TYPE CHAR1
    E_TIME_GAP TYPE SWL_PM_W
    E_NETPR TYPE NETPR
    E_GUBUN TYPE CHAR1.



************************************************************************
* 모듈/서브모듈  : MM / Purchase                                       *
* TYPE           : FUNCTION                                            *
* PROGRAM ID     : Z_MM_GET_SCRAP_EXTRA_DANGA                          *
* T_CODE         : none                                                *
* 작성자         : K.J.M.                                              *
* 작성일자       : 2017.09.05                                          *
* Description    : 국내스크랩 추가단가 판정.                           *
************************************************************************
*                        << 변경 이력 >>                               *
* --------- ---------- ---------- ------------------------------------ *
* 변경번호   변경일자   변경자명               변경내용                *
* --------- ---------- ---------- ------------------------------------ *
*    N      2017.09.05   K.J.M.   최초 작성                            *
*    .                                                                 *
*    .                                                                 *
*    U1     2019.09.30   J.D.H    '하치장구매' 결정 로직 수정          *
************************************************************************

  TABLES: ztmm0269.

  DATA: BEGIN OF gt_0269 OCCURS 0.
          INCLUDE STRUCTURE ztmm0269.
          DATA: del(1) TYPE c,
        END OF gt_0269.
  DATA: lv_ttmp(1).
  DATA: lt_0269 LIKE gt_0269 OCCURS 0 WITH HEADER LINE.
  DATA: ls_0269 LIKE gt_0269.
  DATA: lt_0268 LIKE ztmm0268 OCCURS 0 WITH HEADER LINE.
  DATA: lv_menge  LIKE ztmm0269-zmenge.
  DATA: lv_menge2 LIKE ztmm0269-zmenge.
  DATA: lv_cnt(2) TYPE n.
  DATA: lv_dday(2) TYPE n.
  DATA: lv_gday(2) TYPE n.
  DATA: lv_cal(6) TYPE p DECIMALS 2.
  DATA: lv_zuldpcd LIKE ztmm0219-zuldpcd.
  DATA: lv_zscexno LIKE ztmm0268-zscexno.
  DATA: lv_lmenge LIKE ztmm0269-lmenge,
        lv_zmenge LIKE ztmm0269-zmenge,
        lv_zsctol LIKE ztmm0269-zsctol.
  DATA: lv_contin(1) TYPE c.
  DATA: lv_zbdmno1 LIKE ztmm0219-zbdmno,
        lv_zbdmno2 LIKE ztmm0219-zbdmno,
        lv_zbdmno3 LIKE ztmm0219-zbdmno,
        lv_zbdmno4 LIKE ztmm0219-zbdmno,
        lv_zbdmno5 LIKE ztmm0219-zbdmno.

  DATA: lv_zbdmno1_tmp LIKE ztmm0219-zbdmno,
        lv_zbdmno2_tmp LIKE ztmm0219-zbdmno,
        lv_zbdmno3_tmp LIKE ztmm0219-zbdmno,
        lv_zbdmno4_tmp LIKE ztmm0219-zbdmno,
        lv_zbdmno5_tmp LIKE ztmm0219-zbdmno.

  DATA: ls_ztdkadr_lo LIKE ztdkadr,
        ls_ztdkadr_ca LIKE ztdkadr.

  DATA: lv_diff TYPE i.
  DATA: lv_empt_tm LIKE ccupeaka-timestamp,
        lv_load_tm LIKE ccupeaka-timestamp.

  DATA: lv_gps_time_ok TYPE c.             "GPS+공사상차시간90분이내 Flag(200410)

  DATA: lv_level(1). " 전략구매 Lock-in
  DATA: lv_lifnr       TYPE lifnr.    "실공급업체(LIFNR) ALPHA OUTPUT용
  DATA: lv_lifnr_bigo TYPE lifnr.    "공급업체(LIFNR_BIGO) ALPHA OUTPUT용

  DATA: lv_fr     LIKE ztmm0268-zmenge,
        lv_to     LIKE ztmm0268-zmenge,
        lv_netpr  LIKE ztmm0269-zfixed,
        lv_fix(1).


  DATA: lv_lock_in3 TYPE ztmm0219-lock_in3,
        lv_lock_in4 TYPE ztmm0219-lock_in4.

  DATA:  lv_datab TYPE ztmm0268-datab.

*** Item Select.
  SELECT *
    INTO CORRESPONDING FIELDS OF TABLE gt_0269
    FROM ztmm0269
   WHERE zscexno = i_zscexno.

  SORT gt_0269 ASCENDING BY zscexno zscexnp.

*** Logic Start.

*** 등급 사용 체크 *******************************************************
  IF i_zlvuse IS NOT INITIAL.
    LOOP AT gt_0269.
      IF gt_0269-zlevel EQ i_zlevel.
        IF i_zlvuse EQ 'B03'.   "제한 등급.
          gt_0269-del = 'X'.
        ENDIF.
      ELSEIF gt_0269-zlevel2 EQ i_zlevel.
        IF i_zlvuse EQ 'B03'.   "제한 등급.
          gt_0269-del = 'X'.
        ENDIF.
      ELSEIF gt_0269-zlevel3 EQ i_zlevel.
        IF i_zlvuse EQ 'B03'.   "제한 등급.
          gt_0269-del = 'X'.
        ENDIF.
      ELSEIF gt_0269-zlevel4 EQ i_zlevel.
        IF i_zlvuse EQ 'B03'.   "제한 등급.
          gt_0269-del = 'X'.
        ENDIF.
      ELSEIF gt_0269-zlevel5 EQ i_zlevel.
        IF i_zlvuse EQ 'B03'.   "제한 등급.
          gt_0269-del = 'X'.
        ENDIF.
      ELSEIF gt_0269-zlevel6 EQ i_zlevel.
        IF i_zlvuse EQ 'B03'.   "제한 등급.
          gt_0269-del = 'X'.
        ENDIF.
      ELSEIF gt_0269-zlevel7 EQ i_zlevel.
        IF i_zlvuse EQ 'B03'.   "제한 등급.
          gt_0269-del = 'X'.
        ENDIF.
      ELSEIF gt_0269-zlevel8 EQ i_zlevel.
        IF i_zlvuse EQ 'B03'.   "제한 등급.
          gt_0269-del = 'X'.
        ENDIF.
      ELSEIF gt_0269-zlevel9 EQ i_zlevel.
        IF i_zlvuse EQ 'B03'.   "제한 등급.
          gt_0269-del = 'X'.
        ENDIF.
      ELSEIF gt_0269-zlevel10 EQ i_zlevel.
        IF i_zlvuse EQ 'B03'.   "제한 등급.
          gt_0269-del = 'X'.
        ENDIF.
      ELSE.   "동일한 등급이 없다면, 적용 등급 상에서는 삭제.
        IF i_zlvuse EQ 'B02'.   "적용 등급.
          gt_0269-del = 'X'.
        ENDIF.
      ENDIF.
      MODIFY gt_0269.
      CLEAR gt_0269.
    ENDLOOP.
  ENDIF.

*** 우선 등급으로 체크된 건들 삭제.
*  DELETE gt_0269 WHERE del = 'X'.

  LOOP AT gt_0269.
    IF gt_0269-del EQ 'X'.
      DELETE gt_0269 INDEX sy-tabix.
      CLEAR gt_0269.
    ENDIF.
*    MODIFY gt_0269.
*    CLEAR gt_0269.
  ENDLOOP.


*** 입고량 사용 체크 *******************************************************
  IF i_zgruse EQ 'C01' AND i_zscextt NE 'A07'.   "지역단가가 아닌 제한량.
    LOOP AT gt_0269.
      lv_menge = gt_0269-zmenge.   "KG 단위로 동일 가정.
      IF lv_menge GT gt_0269-lmenge.
        IF gt_0269-zsctol EQ 'X'.
          gt_0269-del = 'X'.
        ENDIF.
      ENDIF.
      MODIFY gt_0269.
      CLEAR gt_0269.
    ENDLOOP.
  ELSEIF i_zgruse EQ 'C02' AND
        ( i_zscextt NE 'A13' AND i_zscextt NE 'A15').   ".기여도 아닌 목표량.

* 기간목표, 기간목표2 일 경우 상차지 일치여부 확인
    IF i_zscextt EQ 'A11' OR i_zscextt EQ 'A16' OR i_zscextt EQ 'A03' .
      IF i_zspop EQ 'E06'.
        CLEAR: lv_zbdmno1_tmp, lv_ttmp.
        SELECT SINGLE zbdmno
         FROM ztmm0219
         INTO lv_zbdmno1_tmp
       WHERE lifnr1 EQ i_lifnr
         AND lifnr2 EQ i_lifnr2
         AND werks  EQ i_werks
         AND zuldpcd EQ gt_0269-zuldpcd.

        IF lv_zbdmno1_tmp EQ i_zbdmno_lo.   "상차지가 같다.
          lv_ttmp = 'O'.      "상차지 같은 경우.
        ENDIF.

        SELECT SINGLE zbdmno
         FROM ztmm0219
         INTO lv_zbdmno2_tmp
       WHERE lifnr1 EQ i_lifnr
         AND lifnr2 EQ i_lifnr2
         AND werks  EQ i_werks
         AND zuldpcd EQ gt_0269-zuldpcd2.

        IF lv_zbdmno2_tmp EQ i_zbdmno_lo.   "상차지가 같다.
          lv_ttmp = 'O'.      "상차지 같은 경우.
        ENDIF.

        SELECT SINGLE zbdmno
         FROM ztmm0219
         INTO lv_zbdmno3_tmp
       WHERE lifnr1 EQ i_lifnr
         AND lifnr2 EQ i_lifnr2
         AND werks  EQ i_werks
         AND zuldpcd EQ gt_0269-zuldpcd3.

        IF lv_zbdmno3_tmp EQ i_zbdmno_lo.   "상차지가 같다.
          lv_ttmp = 'O'.      "상차지 같은 경우.
        ENDIF.

        SELECT SINGLE zbdmno
         FROM ztmm0219
         INTO lv_zbdmno4_tmp
       WHERE lifnr1 EQ i_lifnr
         AND lifnr2 EQ i_lifnr2
         AND werks  EQ i_werks
         AND zuldpcd EQ gt_0269-zuldpcd4.

        IF lv_zbdmno4_tmp EQ i_zbdmno_lo.   "상차지가 같다.
          lv_ttmp = 'O'.      "상차지 같은 경우.
        ENDIF.

        SELECT SINGLE zbdmno
         FROM ztmm0219
         INTO lv_zbdmno5_tmp
       WHERE lifnr1 EQ i_lifnr
         AND lifnr2 EQ i_lifnr2
         AND werks  EQ i_werks
         AND zuldpcd EQ gt_0269-zuldpcd5.

        IF lv_zbdmno5_tmp EQ i_zbdmno_lo.   "상차지가 같다.
          lv_ttmp = 'O'.      "상차지 같은 경우.
        ENDIF.
      ENDIF.
    ENDIF.

    LOOP AT gt_0269.
      IF ( i_zscextt = 'A11' AND i_zspop EQ 'E03') OR
         ( i_zscextt = 'A12' AND i_zspop EQ 'E03').
        "달성률로 추가단가 처리.

      ELSE.
        IF gt_0269-zmenge GE gt_0269-bmenge1.
          e_danga = gt_0269-danga.
          e_zscexnp = gt_0269-zscexnp.
        ENDIF.
        IF gt_0269-bmenge2 IS NOT INITIAL.
          IF gt_0269-zmenge GE gt_0269-bmenge2.
            e_danga = gt_0269-danga2.
            e_zscexnp = gt_0269-zscexnp.
          ENDIF.
        ENDIF.
        IF gt_0269-bmenge3 IS NOT INITIAL.
          IF gt_0269-zmenge GE gt_0269-bmenge3.
            e_danga = gt_0269-danga3.
            e_zscexnp = gt_0269-zscexnp.
          ENDIF.
        ENDIF.
        IF gt_0269-bmenge4 IS NOT INITIAL.
          IF gt_0269-zmenge GE gt_0269-bmenge4.
            e_danga = gt_0269-danga4.
            e_zscexnp = gt_0269-zscexnp.
          ENDIF.
        ENDIF.
        IF gt_0269-bmenge5 IS NOT INITIAL.
          IF gt_0269-zmenge GE gt_0269-bmenge5.
            e_danga = gt_0269-danga5.
            e_zscexnp = gt_0269-zscexnp.
          ENDIF.
        ENDIF.
        IF gt_0269-bmenge6 IS NOT INITIAL.
          IF gt_0269-zmenge GE gt_0269-bmenge6.
            e_danga = gt_0269-danga6.
            e_zscexnp = gt_0269-zscexnp.
          ENDIF.
        ENDIF.
        IF gt_0269-bmenge7 IS NOT INITIAL.
          IF gt_0269-zmenge GE gt_0269-bmenge7.
            e_danga = gt_0269-danga7.
            e_zscexnp = gt_0269-zscexnp.
          ENDIF.
        ENDIF.
        IF gt_0269-bmenge8 IS NOT INITIAL.
          IF gt_0269-zmenge GE gt_0269-bmenge8.
            e_danga = gt_0269-danga8.
            e_zscexnp = gt_0269-zscexnp.
          ENDIF.
        ENDIF.
        IF gt_0269-bmenge9 IS NOT INITIAL.
          IF gt_0269-zmenge GE gt_0269-bmenge9.
            e_danga = gt_0269-danga9.
            e_zscexnp = gt_0269-zscexnp.
          ENDIF.
        ENDIF.
        IF gt_0269-bmenge10 IS NOT INITIAL.
          IF gt_0269-zmenge GE gt_0269-bmenge10.
            e_danga = gt_0269-danga10.
            e_zscexnp = gt_0269-zscexnp.
          ENDIF.
        ENDIF.

        CASE i_zscextt.
          WHEN 'A11' OR 'A16'.
            IF i_zspop EQ 'E06' AND lv_ttmp IS INITIAL.
              CLEAR: e_danga, e_zscexnp.
              IF e_danga IS INITIAL.
                gt_0269-del = 'X'.
                MODIFY gt_0269.
                CLEAR gt_0269.
              ENDIF.
            ELSEIF i_zspop EQ 'E06' AND lv_ttmp IS NOT INITIAL.
              IF e_danga IS INITIAL.
                gt_0269-del = 'X'.
                MODIFY gt_0269.
                CLEAR gt_0269.
              ENDIF.
            ELSEIF i_zspop NE 'E06'.
              IF e_danga IS INITIAL.
                gt_0269-del = 'X'.
                MODIFY gt_0269.
                CLEAR gt_0269.
              ENDIF.
            ENDIF.
          WHEN 'A03'.
            IF i_zspop EQ 'E06' AND lv_ttmp IS INITIAL.
              CLEAR: e_danga, e_zscexnp.
            ELSEIF i_zspop NE 'E06'.
              CLEAR: e_danga, e_zscexnp.
            ENDIF.
          WHEN OTHERS.
            IF e_danga IS INITIAL.
              gt_0269-del = 'X'.
              MODIFY gt_0269.
              CLEAR gt_0269.
            ENDIF.
        ENDCASE.
      ENDIF.
    ENDLOOP.
  ENDIF.

  IF i_zscextt EQ 'A15'.
    CLEAR: lv_fix, lv_netpr, e_gubun, lv_menge, lv_menge2.

    IF i_zchk2 IS INITIAL.     "i_zchk2(계약구매인경우 '"T")
      lv_menge = i_zmenge.  "i_zmenge(누적량)
    ELSEIF i_zchk2 = 'X'. "입고시 계약구매 단가 충족 대상 플래그
      lv_menge2 = i_zmenge. "최소 입고조건 충족확인
      lv_menge  = '1'.
      e_gubun   = 'X'.
    ENDIF.

* FR(A) ~ TO(B) 가 실제 FR ~ TO 가 아니라고함.. 0 ~ A or 0 ~ B로 변경적용...
    lv_fr = i_bmenge * ( i_fr / 100 ).
    lv_to = i_bmenge * ( i_to / 100 ).
    READ TABLE gt_0269 INDEX 1.

*  고정단가는 조건에 관계 없이 적용. (Header의 연동여부를 따라감)
    IF i_zchk IS INITIAL AND ( i_zlevel EQ gt_0269-zlevel ).   "i_chk(ZTMM0268의 연동여부)
      lv_netpr = e_netpr.
      e_netpr = gt_0269-zfixed.    "A15시 ITEM에 등록한 고정단가
      lv_fix  = 'X'.
    ENDIF.

    IF i_zspop IS INITIAL.   "하치장 옵션 X

* 헤더의 목표입고량 범위 체크.
* 260406_A15 실공급업체 사용에 따른 목표입료량 범위 체크 로직 변경
      IF i_lifnr3 IS NOT INITIAL.
        IF ( lv_menge LE lv_to ) AND ( i_lifnr2 EQ i_lifnr3 ).  "
          e_danga   = gt_0269-danga.
          e_zscexnp = gt_0269-zscexnp.
        ENDIF.
      ELSE. "실공급업체(i_lifnr3)가 없는 경우
        IF ( lv_menge LE lv_to ).     "입고누적량이 목표율(To) 적을때까지 추가단가(a15) 반영
          e_danga   = gt_0269-danga.
          e_zscexnp = gt_0269-zscexnp.
        ENDIF.
      ENDIF.
      IF e_danga IS INITIAL.
        gt_0269-del = 'X'.
        MODIFY gt_0269 INDEX 1.
        CLEAR: gt_0269.
      ENDIF.

    ELSE. "하치장 옵션 체크.

***  1) 상차지 자체가 없으면 단가 X.
*** (계근실적에 들어온 주소코드에 해당하는 상차지가 등록되어있는지 확인
      SELECT SINGLE zuldpcd
      INTO lv_zuldpcd
      FROM ztmm0219
      WHERE zbdmno  EQ i_zbdmno_lo   "계근실적의 주소값
        AND lifnr1  EQ i_lifnr
        AND lifnr2  EQ i_lifnr2
        AND werks   EQ i_werks
        AND ( zuldpcd EQ gt_0269-zuldpcd  OR zuldpcd EQ gt_0269-zuldpcd2 OR
              zuldpcd EQ gt_0269-zuldpcd3 OR zuldpcd EQ gt_0269-zuldpcd4 OR
              zuldpcd EQ gt_0269-zuldpcd5 ).
*        AND zgubun  EQ 'O'.

      "2) 계근실적의 해당하는 상차지가 A15에 등록된 상차지코드와 일치여부 확인.
      IF lv_zuldpcd IS NOT INITIAL.            "해당 업체의 상차지가 존재할 경우.
        SELECT SINGLE zscexnp danga
          FROM ztmm0269
          INTO (e_zscexnp, e_danga)
          WHERE zscexno = i_zscexno
            AND ( zuldpcd EQ lv_zuldpcd
              OR zuldpcd2 EQ lv_zuldpcd
              OR zuldpcd3 EQ lv_zuldpcd
              OR zuldpcd4 EQ lv_zuldpcd
              OR zuldpcd4 EQ lv_zuldpcd
              OR zuldpcd5 EQ lv_zuldpcd
              OR zuldpcd6 EQ lv_zuldpcd
              OR zuldpcd7 EQ lv_zuldpcd
              OR zuldpcd8 EQ lv_zuldpcd ).

        "3) 계근실적의 상차지코드가 A15에 등록된 상차지가 아니라면
        IF sy-subrc NE 0.
          CLEAR: e_netpr.
          e_netpr = lv_netpr. "하치장 조건 충족하지 않아 고정단가 적용 X .(고정단가는 품목의 ZFIXED)
        ENDIF.

        IF e_zscexnp IS NOT INITIAL AND e_danga IS NOT INITIAL.
          CLEAR e_danga.
          IF ( lv_menge LE lv_to ) AND ( i_lifnr2 EQ i_lifnr3 ).
            e_danga   = gt_0269-danga.
            e_zscexnp = gt_0269-zscexnp.
          ENDIF.

          IF e_danga IS INITIAL.
            gt_0269-del = 'X'.
            MODIFY gt_0269 INDEX 1.
            CLEAR: gt_0269.
          ENDIF.
        ENDIF.

        "260305_계근실적에 들어온 주소코드에 해당하는 상차지 & 조건추가에 등록된 상차지가 아니라면
      ELSEIF lv_zuldpcd IS  INITIAL AND
               ( gt_0269-zuldpcd IS NOT INITIAL OR gt_0269-zuldpcd2 IS NOT INITIAL OR
                 gt_0269-zuldpcd3 IS NOT INITIAL OR gt_0269-zuldpcd4 IS NOT INITIAL OR
                 gt_0269-zuldpcd5 IS NOT INITIAL ).
        CLEAR: e_netpr.

      ELSE. "하치장 옵션이지만 아이템 내 하치장 설정 안함.

        "하치장이 설정되어 있는 항목들은 판정하지 않음
        SORT  gt_0269.
        CLEAR gt_0269.
        DELETE gt_0269 WHERE zuldpcd IS NOT INITIAL.

        READ TABLE gt_0269 INDEX 1.

        IF sy-subrc NE 0.
          CLEAR: e_netpr.
          e_netpr = lv_netpr. "하치장 조건 충족하지 않아 고정단가 적용 X .
        ENDIF.

        IF ( lv_menge LE lv_to ) AND ( i_lifnr2 EQ i_lifnr3 ).
          e_danga   = gt_0269-danga.
          e_zscexnp = gt_0269-zscexnp.
        ENDIF.

        IF e_danga IS INITIAL.
          gt_0269-del = 'X'.
          MODIFY gt_0269 INDEX 1.
          CLEAR gt_0269.
        ENDIF.

      ENDIF.
    ENDIF.

    IF i_zchk2 = 'X'.
      IF lv_menge2 LT lv_fr.
        e_gubun = 'O'. " 대상이지만 조건 충족 못해서 계약가
      ENDIF.

    ENDIF.

    "240718_절단방법 조건 추가(ITEM)
    "(절단방법 미매칭시 추가단가 Clear)
    IF gt_0269-zcut_type IS NOT INITIAL.
      IF gt_0269-zcut_type NE i_zcut_type.
        e_danga    =  0.
        e_zscexnp = ''.
      ENDIF.
    ENDIF.

  ENDIF.



*** 제한량에서 체크된 건들 삭제.
*  DELETE gt_0269 WHERE del = 'X'.

  LOOP AT gt_0269.
    IF gt_0269-del EQ 'X'.
      DELETE gt_0269 INDEX sy-tabix.
      CLEAR gt_0269.
    ENDIF.
*    MODIFY gt_0269.
*    CLEAR gt_0269.
  ENDLOOP.


  "-----------------------------------------
  "250924_목표량+월수량달성( A09)+Cross납품지시자
  "-----------------------------------------
  "예) 인천공장에 월수량달성 추가단가가 있는 상태에서
  "     포항공장에 해당업체로 입고가 될때
  "     인천공장에 월수량달성 추가단가 Cross납품이 있아면
  "     Corss누적정보롤 인천공장의 월말단가를 포항 월말단가
  "     지급시 부여해준다.
  "-----------------------------------------
  IF i_zgruse EQ 'C02' AND  i_zscextt EQ 'A09' AND i_zcrssfg = 'X'.

    LOOP AT gt_0269.

      "Cross누적량합계(계약없는 플랜트)가 목표량 구간에 해당하는 단가 적용
      IF gt_0269-zsmenge GE gt_0269-bmenge1.
        e_danga = gt_0269-danga.
        e_zscexnp = gt_0269-zscexnp.
      ENDIF.
      IF gt_0269-bmenge2 IS NOT INITIAL.
        IF gt_0269-zsmenge GE gt_0269-bmenge2.
          e_danga = gt_0269-danga2.
          e_zscexnp = gt_0269-zscexnp.
        ENDIF.
      ENDIF.
      IF gt_0269-bmenge3 IS NOT INITIAL.
        IF gt_0269-zsmenge GE gt_0269-bmenge3.
          e_danga = gt_0269-danga3.
          e_zscexnp = gt_0269-zscexnp.
        ENDIF.
      ENDIF.
      IF gt_0269-bmenge4 IS NOT INITIAL.
        IF gt_0269-zsmenge GE gt_0269-bmenge4.
          e_danga = gt_0269-danga4.
          e_zscexnp = gt_0269-zscexnp.
        ENDIF.
      ENDIF.
      IF gt_0269-bmenge5 IS NOT INITIAL.
        IF gt_0269-zsmenge GE gt_0269-bmenge5.
          e_danga = gt_0269-danga5.
          e_zscexnp = gt_0269-zscexnp.
        ENDIF.
      ENDIF.
      IF gt_0269-bmenge6 IS NOT INITIAL.
        IF gt_0269-zsmenge GE gt_0269-bmenge6.
          e_danga = gt_0269-danga6.
          e_zscexnp = gt_0269-zscexnp.
        ENDIF.
      ENDIF.
      IF gt_0269-bmenge7 IS NOT INITIAL.
        IF gt_0269-zsmenge GE gt_0269-bmenge7.
          e_danga = gt_0269-danga7.
          e_zscexnp = gt_0269-zscexnp.
        ENDIF.
      ENDIF.
      IF gt_0269-bmenge8 IS NOT INITIAL.
        IF gt_0269-zsmenge GE gt_0269-bmenge8.
          e_danga = gt_0269-danga8.
          e_zscexnp = gt_0269-zscexnp.
        ENDIF.
      ENDIF.
      IF gt_0269-bmenge9 IS NOT INITIAL.
        IF gt_0269-zsmenge GE gt_0269-bmenge9.
          e_danga = gt_0269-danga9.
          e_zscexnp = gt_0269-zscexnp.
        ENDIF.
      ENDIF.
      IF gt_0269-bmenge10 IS NOT INITIAL.
        IF gt_0269-zsmenge GE gt_0269-bmenge10.
          e_danga = gt_0269-danga10.
          e_zscexnp = gt_0269-zscexnp.
        ENDIF.
      ENDIF.

    ENDLOOP.
  ENDIF.
  "-----------------------------------------


  "---------------------------------------------------------
  "250924_목표량+납품지속기여주간(A13)+해당입고일구간+Cross납품지시자
  "--------------------------------------------------------
  IF i_zgruse EQ 'C02' AND  i_zscextt EQ 'A13' AND i_zcrssfg = 'X'.

    LOOP AT gt_0269.

      "Cross달성률(계약없는 플랜트)가 입고율기준 구간에 해당하는 단가 적용
      IF gt_0269-zscrtpc_c GE gt_0269-zscstpc1.
        e_danga = gt_0269-danga.
        e_zscexnp = gt_0269-zscexnp.
      ENDIF.
      IF gt_0269-zscstpc2 IS NOT INITIAL.
        IF gt_0269-zscrtpc_c GE gt_0269-zscstpc2.
          e_danga = gt_0269-danga2.
          e_zscexnp = gt_0269-zscexnp.
        ENDIF.
      ENDIF.
      IF gt_0269-zscstpc3 IS NOT INITIAL.
        IF gt_0269-zscrtpc_c GE gt_0269-zscstpc3.
          e_danga = gt_0269-danga3.
          e_zscexnp = gt_0269-zscexnp.
        ENDIF.
      ENDIF.
      IF gt_0269-zscstpc4 IS NOT INITIAL.
        IF gt_0269-zscrtpc_c GE gt_0269-zscstpc4.
          e_danga = gt_0269-danga4.
          e_zscexnp = gt_0269-zscexnp.
        ENDIF.
      ENDIF.
      IF gt_0269-zscstpc5 IS NOT INITIAL.
        IF gt_0269-zscrtpc_c GE gt_0269-zscstpc5.
          e_danga = gt_0269-danga5.
          e_zscexnp = gt_0269-zscexnp.
        ENDIF.
      ENDIF.
      IF gt_0269-zscstpc6 IS NOT INITIAL.                   "260410
        IF gt_0269-zscrtpc_c GE gt_0269-zscstpc6.
          e_danga = gt_0269-danga6.
          e_zscexnp = gt_0269-zscexnp.
        ENDIF.
      ENDIF.
    ENDLOOP.
    IF gt_0269-zscstpc7 IS NOT INITIAL.
      IF gt_0269-zscrtpc_c GE gt_0269-zscstpc7.
        e_danga = gt_0269-danga7.
        e_zscexnp = gt_0269-zscexnp.
      ENDIF.
    ENDIF.
    IF gt_0269-zscstpc8 IS NOT INITIAL.
      IF gt_0269-zscrtpc_c GE gt_0269-zscstpc8.
        e_danga = gt_0269-danga8.
        e_zscexnp = gt_0269-zscexnp.
      ENDIF.
    ENDIF.

  ENDIF.
  "---------------------------------------------------------




*** 특수 옵션 체크 *******************************************************
  IF i_zspop EQ 'E01'. "납품지속기여.
    LOOP AT gt_0269.
      CLEAR: lv_gday, lv_dday, lv_cal, lt_0269, lt_0269[].
*** 납품지속 기여는 기여도 적용 기준을 select.
      SELECT
       b~zscexno
       b~zscexnp
       b~budat
       b~zscstfr
       b~zscrtpc
      INTO CORRESPONDING FIELDS OF TABLE lt_0269
      FROM ztmm0268 AS a
      INNER JOIN ztmm0269 AS b
      ON a~zscexno = b~zscexno
      WHERE a~lifnr = i_lifnr
           AND a~werks = i_werks
           AND a~datab LE i_budat
           AND a~datbi GE i_budat
           AND a~zgubun EQ ''
           AND a~lvorm EQ ''
           AND a~zscextt EQ 'A05'.

*** 납품 기여한 날 계산.
      LOOP AT lt_0269.
        lv_gday = lv_gday + 1.
        IF lt_0269-zscrtpc GE lt_0269-zscstfr.
          lv_dday = lv_dday + 1.
        ENDIF.
        CLEAR lt_0269.
      ENDLOOP.

*** 납품 기여 날짜로 납품 지속률을 계산.
      IF lv_gday IS NOT INITIAL AND lv_dday IS NOT INITIAL.
        lv_cal = ( lv_dday / lv_gday ) * 100.
      ENDIF.

      IF ( lv_cal GT gt_0269-zscstfr ) AND ( lv_cal LE gt_0269-zscstto ).
        IF i_zgruse NE 'C02'.
          e_danga = gt_0269-danga.
          e_zscexnp = gt_0269-zscexnp.
        ENDIF.
      ENDIF.
    ENDLOOP.

  ELSEIF i_zspop EQ 'E03'.   "달성률.
*** Cross 납품이 아닐 경우
    IF i_zcrssfg IS INITIAL.
      LOOP AT gt_0269.
*** 육성 증대(납품계획) 구간은 구간에 들어갈 때 단가 지급.
*** 단, 목표량 함께 사용 시 목표량에 따른 Field명이 다르므로 목표량 체크 후 맞는 필드로.
        IF gt_0269-zscrtpc GT gt_0269-zscstfr
          AND gt_0269-zscrtpc LE gt_0269-zscstto.
*          IF i_zgruse NE 'C02'.
          e_danga = gt_0269-danga.
          e_zscexnp = gt_0269-zscexnp.
*          ENDIF.
        ENDIF.

        IF i_zscextt = 'A03' OR i_zscextt = 'A11' OR i_zscextt = 'A12'.
          IF e_danga IS INITIAL.
            gt_0269-del = 'X'.
            MODIFY gt_0269.
            CLEAR gt_0269.
          ENDIF.
        ENDIF.

      ENDLOOP.
*** Cross 납품일 경우
    ELSE.
      LOOP AT gt_0269.
*** Cross 달성률이 없을 경우
        IF gt_0269-zscrtpc_c IS INITIAL.
          IF gt_0269-zscrtpc GT gt_0269-zscstfr
            AND gt_0269-zscrtpc LE gt_0269-zscstto.
            e_danga = gt_0269-danga.
            e_zscexnp = gt_0269-zscexnp.
          ENDIF.
*** Cross 달성률이 있을 경우
        ELSE.
          IF gt_0269-zscrtpc_c GT gt_0269-zscstfr
            AND gt_0269-zscrtpc_c LE gt_0269-zscstto.
            e_danga = gt_0269-danga.
            e_zscexnp = gt_0269-zscexnp.
          ENDIF.
        ENDIF.

        IF i_zscextt = 'A03'.
          IF e_danga IS INITIAL.
            gt_0269-del = 'X'.
            MODIFY gt_0269.
            CLEAR gt_0269.
          ENDIF.
        ENDIF.
      ENDLOOP.
    ENDIF.
************************************************************지역 단가 로직**************
  ELSEIF i_zspop EQ 'E05'.   "지역적용.
    DATA: lv_ld_cnt(1) TYPE n.
    CLEAR: lv_cnt, lt_0269, lt_0269[].
*** 지역 단가는 우선 적용되는 지역인지 확인 후
*** 1차적으로 실공급업체가 있으면 실공급업체 확인.
*** 2차적으로 상차지 있으면 상차지 동일 여부 확인.
*** 3차적으로 제한 여부를 확인.
*** 4차적으로 등급 여부를 확인. (위에서 이미 등급을 분별함).
*** 모두 통과하면 해당 지역의 단가를 select 해서 적용.
    LOOP AT gt_0269 WHERE zsdnm = i_zsdnm.
      CLEAR: lv_contin, lv_zbdmno1, lv_zbdmno2, lv_zbdmno3, lv_zbdmno4, lv_zbdmno5.
      CLEAR: lv_ld_cnt.
      IF gt_0269-zsggnm IS NOT INITIAL.   "지역단가 적용에 시군구명이 있을 경우.
        IF gt_0269-zsggnm EQ i_zsggnm.   "시군구명이 같아야 단가 지급.
          "실공급업체 존재 유무.
          IF gt_0269-lifnr_rg IS NOT INITIAL.   "실공급업체가 있을 경우.
            IF gt_0269-lifnr_rg NE i_lifnr2.    "실공급업체가 다르다.
              gt_0269-del = 'X'.   "삭제.
            ELSE.                               "실공급업체 같다.
              "상차지 체크
              IF gt_0269-zuldpcd IS NOT INITIAL.   "상차지1이 있으면.
                SELECT SINGLE zbdmno
                FROM ztmm0219
                INTO lv_zbdmno1
                WHERE lifnr1 EQ i_lifnr
                     AND lifnr2 EQ i_lifnr2
                     AND zuldpcd EQ gt_0269-zuldpcd.
                IF lv_zbdmno1 EQ i_zbdmno_lo.   "상차지가 같다.
                  lv_contin = 'O'.      "상차지 같은 경우.
                ELSE.
                  lv_contin = 'X'.      "상차지 다르다.
                ENDIF.
              ELSE.   "실공급업체가 있는데 상차지 1이 없다.
                lv_ld_cnt = lv_ld_cnt + 1.
              ENDIF.

              IF lv_contin NE 'O'. "상차지1 조건이 맞지 않았을때 상차지2 체크
                IF gt_0269-zuldpcd2 IS NOT INITIAL.   "상차지2가 있으면.
                  SELECT SINGLE zbdmno
                  FROM ztmm0219
                  INTO lv_zbdmno2
                  WHERE lifnr1 EQ i_lifnr
                       AND lifnr2 EQ i_lifnr2
                       AND zuldpcd EQ gt_0269-zuldpcd2.
                  IF lv_zbdmno2 EQ i_zbdmno_lo.   "상차지가 같다.
                    lv_contin = 'O'.      "상차지 같은 경우.
                  ELSE.
                    lv_contin = 'X'.      "상차지 다르다.
                  ENDIF.
                ELSE.   "실공급업체가 있는데 상차지 2가 없다.
                  lv_ld_cnt = lv_ld_cnt + 1.
                ENDIF.
              ENDIF.

              IF lv_contin NE 'O'. "상차지2 조건이 맞지 않았을때 상차지3 체크
                IF gt_0269-zuldpcd3 IS NOT INITIAL.   "상차지3이 있으면.
                  SELECT SINGLE zbdmno
                  FROM ztmm0219
                  INTO lv_zbdmno3
                  WHERE lifnr1 EQ i_lifnr
                       AND lifnr2 EQ i_lifnr2
                       AND zuldpcd EQ gt_0269-zuldpcd3.
                  IF lv_zbdmno3 EQ i_zbdmno_lo.   "상차지가 같다.
                    lv_contin = 'O'.      "상차지 같은 경우.
                  ELSE.
                    lv_contin = 'X'.      "상차지 다르다.
                  ENDIF.
                ELSE.   "실공급업체가 있는데 상차지 3이 없다.
                  lv_ld_cnt = lv_ld_cnt + 1.
                ENDIF.
              ENDIF.

              IF lv_contin NE 'O'. "상차지3 조건이 맞지 않았을때 상차지4 체크
                IF gt_0269-zuldpcd4 IS NOT INITIAL.   "상차지4가 있으면.
                  SELECT SINGLE zbdmno
                  FROM ztmm0219
                  INTO lv_zbdmno4
                  WHERE lifnr1 EQ i_lifnr
                       AND lifnr2 EQ i_lifnr2
                       AND zuldpcd EQ gt_0269-zuldpcd4.
                  IF lv_zbdmno4 EQ i_zbdmno_lo.   "상차지가 같다.
                    lv_contin = 'O'.      "상차지 같은 경우.
                  ELSE.
                    lv_contin = 'X'.      "상차지 다르다.
                  ENDIF.
                ELSE.   "실공급업체가 있는데 상차지 4가 없다.
                  lv_ld_cnt = lv_ld_cnt + 1.
                ENDIF.
              ENDIF.

              IF lv_contin NE 'O'. "상차지4 조건이 맞지 않았을때 상차지5 체크
                IF gt_0269-zuldpcd5 IS NOT INITIAL.   "상차지5가 있으면.
                  SELECT SINGLE zbdmno
                  FROM ztmm0219
                  INTO lv_zbdmno5
                  WHERE lifnr1 EQ i_lifnr
                       AND lifnr2 EQ i_lifnr2
                       AND zuldpcd EQ gt_0269-zuldpcd5.
                  IF lv_zbdmno5 EQ i_zbdmno_lo.   "상차지가 같다.
                    lv_contin = 'O'.      "상차지 같은 경우.
                  ELSE.
                    lv_contin = 'X'.      "상차지 다르다.
                  ENDIF.
                ELSE.   "실공급업체가 있는데 상차지 5가 없다.
                  lv_ld_cnt = lv_ld_cnt + 1.
                ENDIF.
              ENDIF.
*** lv_contin이 X면 상차지가 존재하면서 상차지가 같다는 의미.
*** 제한량 확인 절차로 넘어가도 됨.
              IF lv_contin NE 'X'.
                IF gt_0269-lmenge > 0.  "제한량이 있으면.
                  lv_menge = gt_0269-zmenge.
                  IF lv_menge GT gt_0269-lmenge.   "누적량이 제한량보다 크면.
                    IF gt_0269-zsctol EQ 'X'.   "tolerance 확인해서 넘어선 것이면.
                      gt_0269-del = 'X'.   "삭제.
                    ENDIF.
                  ENDIF.
                ENDIF. "gt_0269-lmenge > 0.
              ELSE.   "상차지가 달라서 단가 X.
                gt_0269-del = 'X'.   "삭제.
              ENDIF.   "lv_contin EQ 'X'.
            ENDIF.   "gt_0269-lifnr_rg NE i_lifnr2
          ELSE.                                          "실공급업체가 존재하지 않는 경우.
            IF gt_0269-lmenge > 0.  "제한량이 있으면.
              lv_menge = gt_0269-zmenge.
              IF lv_menge GT gt_0269-lmenge.   "누적량이 제한량보다 크면.
                IF gt_0269-zsctol EQ 'X'.   "tolerance 확인해서 넘어선 것이면.
                  gt_0269-del = 'X'.   "삭제.
                ENDIF.
              ENDIF.
            ENDIF. "gt_0269-lmenge > 0.
          ENDIF.   "gt_0269-lifnr_rg IS NOT INITIAL.
        ELSE.   "시군구명이 다르면.
          gt_0269-del = 'X'.
        ENDIF.
      ELSE.   "지역단가에 시군구명이 존재하지 않음.
        "실공급업체 존재 유무.
        IF gt_0269-lifnr_rg IS NOT INITIAL.   "실공급업체가 있을 경우.
          IF gt_0269-lifnr_rg NE i_lifnr2.    "실공급업체가 다르다.
            gt_0269-del = 'X'.   "삭제.
          ELSE.                               "실공급업체 같다.
            "상차지 체크
            IF gt_0269-zuldpcd IS NOT INITIAL.   "상차지1이 있으면.
              SELECT SINGLE zbdmno
              FROM ztmm0219
              INTO lv_zbdmno1
              WHERE lifnr1 EQ i_lifnr
                   AND lifnr2 EQ i_lifnr2
                   AND zuldpcd EQ gt_0269-zuldpcd.
              IF lv_zbdmno1 EQ i_zbdmno_lo.   "상차지가 같다.
                lv_contin = 'O'.      "상차지 같은 경우.
              ELSE.
                lv_contin = 'X'.      "상차지 다르다.
              ENDIF.
            ENDIF.

            IF lv_contin NE 'O'. "상차지1 조건이 맞지 않았을때 상차지2 체크
              IF gt_0269-zuldpcd2 IS NOT INITIAL.   "상차지2가 있으면.
                SELECT SINGLE zbdmno
                FROM ztmm0219
                INTO lv_zbdmno2
                WHERE lifnr1 EQ i_lifnr
                     AND lifnr2 EQ i_lifnr2
                     AND zuldpcd EQ gt_0269-zuldpcd2.
                IF lv_zbdmno2 EQ i_zbdmno_lo.   "상차지가 같다.
                  lv_contin = 'O'.      "상차지 같은 경우.
                ELSE.
                  lv_contin = 'X'.      "상차지 다르다.
                ENDIF.
              ENDIF.
            ENDIF.

            IF lv_contin NE 'O'. "상차지2 조건이 맞지 않았을때 상차지3 체크
              IF gt_0269-zuldpcd3 IS NOT INITIAL.   "상차지3이 있으면.
                SELECT SINGLE zbdmno
                FROM ztmm0219
                INTO lv_zbdmno3
                WHERE lifnr1 EQ i_lifnr
                     AND lifnr2 EQ i_lifnr2
                     AND zuldpcd EQ gt_0269-zuldpcd3.
                IF lv_zbdmno3 EQ i_zbdmno_lo.   "상차지가 같다.
                  lv_contin = 'O'.      "상차지 같은 경우.
                ELSE.
                  lv_contin = 'X'.      "상차지 다르다.
                ENDIF.
              ENDIF.
            ENDIF.

            IF lv_contin NE 'O'. "상차지3 조건이 맞지 않았을때 상차지4 체크
              IF gt_0269-zuldpcd4 IS NOT INITIAL.   "상차지4가 있으면.
                SELECT SINGLE zbdmno
                FROM ztmm0219
                INTO lv_zbdmno4
                WHERE lifnr1 EQ i_lifnr
                     AND lifnr2 EQ i_lifnr2
                     AND zuldpcd EQ gt_0269-zuldpcd4.
                IF lv_zbdmno4 EQ i_zbdmno_lo.   "상차지가 같다.
                  lv_contin = 'O'.      "상차지 같은 경우.
                ELSE.
                  lv_contin = 'X'.      "상차지 다르다.
                ENDIF.
              ENDIF.
            ENDIF.

            IF lv_contin NE 'O'. "상차지34 조건이 맞지 않았을때 상차지5 체크
              IF gt_0269-zuldpcd5 IS NOT INITIAL.   "상차지5가 있으면.
                SELECT SINGLE zbdmno
                FROM ztmm0219
                INTO lv_zbdmno5
                WHERE lifnr1 EQ i_lifnr
                     AND lifnr2 EQ i_lifnr2
                     AND zuldpcd EQ gt_0269-zuldpcd5.
                IF lv_zbdmno5 EQ i_zbdmno_lo.   "상차지가 같다.
                  lv_contin = 'O'.      "상차지 같은 경우.
                ELSE.
                  lv_contin = 'X'.      "상차지 다르다.
                ENDIF.
              ENDIF.
            ENDIF.

*** lv_contin이 X면 상차지가 존재하면서 상차지가 같다는 의미.
*** 제한량 확인 절차로 넘어가도 됨.
            IF lv_contin NE 'X'.
              IF gt_0269-lmenge > 0.  "제한량이 있으면.
                lv_menge = gt_0269-zmenge.
                IF lv_menge GT gt_0269-lmenge.   "누적량이 제한량보다 크면.
                  IF gt_0269-zsctol EQ 'X'.   "tolerance 확인해서 넘어선 것이면.
                    gt_0269-del = 'X'.   "삭제.
                  ENDIF.
                ENDIF.
              ENDIF. "gt_0269-lmenge > 0.
            ELSE.   "상차지가 달라서 단가 X.
              gt_0269-del = 'X'.   "삭제.
            ENDIF.   "lv_contin EQ 'X'.
          ENDIF.   "gt_0269-lifnr_rg NE i_lifnr2
        ELSE.                                          "실공급업체가 존재하지 않는 경우.
          IF gt_0269-lmenge > 0.  "제한량이 있으면.
            lv_menge = gt_0269-zmenge.
            IF lv_menge GT gt_0269-lmenge.   "누적량이 제한량보다 크면.
              IF gt_0269-zsctol EQ 'X'.   "tolerance 확인해서 넘어선 것이면.
                gt_0269-del = 'X'.   "삭제.
              ENDIF.
            ENDIF.
          ENDIF. "gt_0269-lmenge > 0.
        ENDIF.   "gt_0269-lifnr_rg IS NOT INITIAL.
      ENDIF.   "gt_0269-zsggnm IS NOT INITIAL

*** 제한에 걸리지 않으면 단가 적용.
      IF gt_0269-del NE 'X'.
        IF gt_0269-zsggnm IS INITIAL.
          SELECT SINGLE b~danga
          FROM ztmm0269 AS b
          INNER JOIN ztmm0268 AS a
          ON a~zscexno = b~zscexno
          INTO e_danga
          WHERE b~zsdnm = i_zsdnm
               AND b~zsggnm = i_zsggnm
               AND a~lifnr  = i_lifnr
               AND a~datab  LE i_budat
               AND a~datbi  GE i_budat
               AND a~zscextt = 'A06'
               AND a~lvorm  EQ ''
               AND a~zgubun EQ ''
              AND a~werks  EQ i_werks.     "230525_Plant추가(예) 인터지스)(첫케이스)
          IF e_danga IS INITIAL.
            SELECT SINGLE b~danga
            FROM ztmm0269 AS b
            INNER JOIN ztmm0268 AS a
            ON a~zscexno = b~zscexno
            INTO e_danga
            WHERE b~zsdnm = i_zsdnm
                 AND b~zsggnm = ''
                 AND a~lifnr  = i_lifnr
                 AND a~datab  LE i_budat
                 AND a~datbi  GE i_budat
                 AND a~zscextt = 'A06'
                 AND a~lvorm  EQ ''
                 AND a~zgubun EQ ''
                 AND a~werks  EQ i_werks.     "230525_Plant추가(예) 인터지스)(첫케이스)
          ENDIF.
        ELSE.
          IF i_zscextt EQ 'A01' AND i_werks = '2000'.    "포항공장만 적용
            SELECT SINGLE b~danga
              FROM ztmm0269 AS b
              INNER JOIN ztmm0268 AS a
              ON a~zscexno = b~zscexno
              INTO e_danga
              WHERE b~zsdnm = i_zsdnm
                   AND b~zsggnm = i_zsggnm
                   AND a~lifnr = i_lifnr
                   AND a~datab LE i_budat
                   AND a~datbi GE i_budat
                   AND a~zscextt = 'A01'
                   AND a~lvorm  EQ ''
                   AND a~zgubun EQ ''.
          ELSE.
            SELECT SINGLE b~danga
            FROM ztmm0269 AS b
            INNER JOIN ztmm0268 AS a
            ON a~zscexno = b~zscexno
            INTO e_danga
            WHERE b~zsdnm = i_zsdnm
                 AND b~zsggnm = i_zsggnm
                 AND a~lifnr = i_lifnr
                 AND a~datab LE i_budat
                 AND a~datbi GE i_budat
                 AND a~zscextt = 'A06'
                 AND a~lvorm  EQ ''
                 AND a~zgubun EQ ''.
          ENDIF.
        ENDIF.
        e_zscexnp = gt_0269-zscexnp.
      ENDIF.
    ENDLOOP.

    "200410_GPS+공사상차시간90분이내 조건 만족시 지급(포항)
    "============================================
*    IF i_werks = '2000'. "0413추가
*      IF i_zbdmno_ca IS NOT INITIAL.                  "건물관리번호
*        CLEAR: ls_ztdkadr_lo, ls_ztdkadr_ca.
*
*        SELECT SINGLE *
*             INTO ls_ztdkadr_lo
*           FROM ztdkadr
*         WHERE zbdmno EQ i_zbdmno_lo.
*
*        SELECT SINGLE *
*          INTO ls_ztdkadr_ca
*          FROM ztdkadr
*         WHERE zbdmno EQ i_zbdmno_ca.
*
*        IF ls_ztdkadr_lo-zsggnm  EQ ls_ztdkadr_ca-zsggnm  AND
*           ls_ztdkadr_lo-zpumdnm EQ ls_ztdkadr_ca-zpumdnm AND
*           ls_ztdkadr_lo-zrdnm   EQ ls_ztdkadr_ca-zrdnm.
*          e_gps_cmpr = 'Y'.
*        ELSE.
*          CLEAR: e_zscexnp, e_danga.
*          e_gps_cmpr = 'N'.
*        ENDIF.
*      ELSE.
*        e_gps_cmpr = 'Y'.
*      ENDIF.
*    ENDIF.

    IF i_werks = '2000' AND i_zscextt NE 'A01'.
*      IF e_gps_cmpr = 'Y'.
      CLEAR: lv_diff, lv_empt_tm, lv_load_tm.

      MOVE i_empt_tm TO lv_empt_tm.
      MOVE i_load_tm TO lv_load_tm.

      "시간차이 초 단위로 계산
      CALL FUNCTION 'CCU_TIMESTAMP_DIFFERENCE'
        EXPORTING
          timestamp1 = lv_load_tm
          timestamp2 = lv_empt_tm
        IMPORTING
          difference = lv_diff.

      "초 차이를 00:00:00 형식으로 변환
      CALL FUNCTION 'MONI_TIME_CONVERT'
        EXPORTING
          ld_duration        = lv_diff
        IMPORTING
          lt_output_duration = e_time_gap.

      "200410_지역단가도 하치장추가단가와 같은 기준적용(포항)
      IF lv_diff > 5400.
        CLEAR: e_zscexnp, e_danga.
        lv_gps_time_ok = ''.                "GPS+공사상차시간90분이내 Flag
        e_gps_cmpr     = 'N'.
      ELSE.
        lv_gps_time_ok = 'X'.
        e_gps_cmpr     = 'Y'.
      ENDIF.
*                IF lv_diff > 5400.
*                  CLEAR: e_zscexnp, e_danga.
*                ENDIF.
*      ENDIF.
    ENDIF.
    CLEAR: e_gps_cmpr, lv_diff.

    "CLEAR: e_gps_cmpr , lv_diff.   "zrmm0284에서 사용
    "============================================


  ELSEIF i_zspop EQ 'E07'.   "입고율 복수
    LOOP AT gt_0269.
***   입고일이 포함되는 구간 먼저 찾고
      IF gt_0269-budat  LE i_budat AND
         gt_0269-budat2 GE i_budat.

***     입고율실적이 포함되는 구간에 단가 지급
        IF gt_0269-zscrtpc GE gt_0269-zscstpc1.
          e_danga = gt_0269-danga.
          e_zscexnp = gt_0269-zscexnp.
        ENDIF.
        IF gt_0269-zscstpc2 IS NOT INITIAL.
          IF gt_0269-zscrtpc GE gt_0269-zscstpc2.
            e_danga = gt_0269-danga2.
            e_zscexnp = gt_0269-zscexnp.
          ENDIF.
        ENDIF.
        IF gt_0269-zscstpc3 IS NOT INITIAL.
          IF gt_0269-zscrtpc GE gt_0269-zscstpc3.
            e_danga = gt_0269-danga3.
            e_zscexnp = gt_0269-zscexnp.
          ENDIF.
        ENDIF.
        IF gt_0269-zscstpc4 IS NOT INITIAL.
          IF gt_0269-zscrtpc GE gt_0269-zscstpc4.
            e_danga = gt_0269-danga4.
            e_zscexnp = gt_0269-zscexnp.
          ENDIF.
        ENDIF.
        IF gt_0269-zscstpc5 IS NOT INITIAL.
          IF gt_0269-zscrtpc GE gt_0269-zscstpc5.
            e_danga = gt_0269-danga5.
            e_zscexnp = gt_0269-zscexnp.
          ENDIF.
        ENDIF.
        IF gt_0269-zscstpc6 IS NOT INITIAL.                 "260410추가
          IF gt_0269-zscrtpc GE gt_0269-zscstpc6.
            e_danga = gt_0269-danga6.
            e_zscexnp = gt_0269-zscexnp.
          ENDIF.
        ENDIF.
        IF gt_0269-zscstpc7 IS NOT INITIAL.
          IF gt_0269-zscrtpc GE gt_0269-zscstpc7.
            e_danga = gt_0269-danga7.
            e_zscexnp = gt_0269-zscexnp.
          ENDIF.
        ENDIF.
        IF gt_0269-zscstpc8 IS NOT INITIAL.
          IF gt_0269-zscrtpc GE gt_0269-zscstpc8.
            e_danga = gt_0269-danga8.
            e_zscexnp = gt_0269-zscexnp.
          ENDIF.
        ENDIF.

      ENDIF.
    ENDLOOP.
************************************************************지역 단가 로직**************
*  ELSEIF i_zscextt EQ 'A10' AND " "경합지역단가(지역단가2로 변경) 추가에 따른 주석처리
    "하치장구매 OR 지역단가2(경합지역단가) OR 하치장 가공지원(중소업체 육성비)
  ELSEIF ( i_zscextt EQ 'A10' OR i_zscextt EQ 'A01' OR i_zscextt EQ 'A12' ) AND
         gt_0269[] IS NOT INITIAL.   "하치장.
    IF i_zspop EQ 'E06'.   "하치장 옵션이 있을 경우.

*** 상차지 자체가 없으면 단가 X.
      SELECT SINGLE zuldpcd
      INTO lv_zuldpcd
      FROM ztmm0219
      WHERE zbdmno EQ i_zbdmno_lo
           AND lifnr1 EQ i_lifnr
           AND lifnr2 EQ i_lifnr2
           AND werks  EQ i_werks
           AND zgubun EQ 'O'.

      IF lv_zuldpcd IS NOT INITIAL.   "해당 업체의 상차지가 존재할 경우.
        SELECT SINGLE zscexnp danga
        FROM ztmm0269
        INTO (e_zscexnp, e_danga)
        WHERE zscexno = i_zscexno
             AND zscexnp = gt_0269-zscexnp    "250110_추가(현업)
             AND ( zuldpcd EQ lv_zuldpcd
              OR zuldpcd2 EQ lv_zuldpcd
              OR zuldpcd3 EQ lv_zuldpcd
              OR zuldpcd4 EQ lv_zuldpcd
              OR zuldpcd5 EQ lv_zuldpcd
              OR zuldpcd6 EQ lv_zuldpcd
              OR zuldpcd7 EQ lv_zuldpcd
              OR zuldpcd8 EQ lv_zuldpcd ).

        "단가가 있는데 하치장구매일경우
        "단말기GPS(차량) & 상차지 주소코드의 도로명까지 일치여부 확인
        "GPS 주소코드 없으면, 일치로 판단
        "포항(2000) 일때만
        IF e_zscexnp IS NOT INITIAL AND e_danga IS NOT INITIAL.
          IF i_zscextt EQ 'A10' AND i_werks EQ '2000'.
            IF i_zbdmno_ca IS NOT INITIAL.
              CLEAR: ls_ztdkadr_lo, ls_ztdkadr_ca.

              SELECT SINGLE *
                INTO ls_ztdkadr_lo
                FROM ztdkadr
               WHERE zbdmno EQ i_zbdmno_lo.

              SELECT SINGLE *
                INTO ls_ztdkadr_ca
                FROM ztdkadr
               WHERE zbdmno EQ i_zbdmno_ca.

              IF ls_ztdkadr_lo-zsggnm  EQ ls_ztdkadr_ca-zsggnm  AND
                 ls_ztdkadr_lo-zpumdnm EQ ls_ztdkadr_ca-zpumdnm AND
                 ls_ztdkadr_lo-zrdnm   EQ ls_ztdkadr_ca-zrdnm.
                e_gps_cmpr = 'Y'.
              ELSE.
                CLEAR: e_zscexnp, e_danga.
                e_gps_cmpr = 'N'.
              ENDIF.
            ELSE.
              e_gps_cmpr = 'Y'.
            ENDIF.

            "주소코드 비교 결과가 Y 인경우
            "공차-상차 시간차이도 90분(5400초) 이내여야 하치장구매 단가 지급
            IF e_gps_cmpr = 'Y'.
              CLEAR: lv_diff, lv_empt_tm, lv_load_tm.

              MOVE i_empt_tm TO lv_empt_tm.
              MOVE i_load_tm TO lv_load_tm.

              "시간차이 초 단위로 계산
              CALL FUNCTION 'CCU_TIMESTAMP_DIFFERENCE'
                EXPORTING
                  timestamp1 = lv_load_tm
                  timestamp2 = lv_empt_tm
                IMPORTING
                  difference = lv_diff.

              "초 차이를 00:00:00 형식으로 변환
              CALL FUNCTION 'MONI_TIME_CONVERT'
                EXPORTING
                  ld_duration        = lv_diff
                IMPORTING
                  lt_output_duration = e_time_gap.

              "200410_지역단가도 하치장추가단가와 같은 기준적용(포항)
              IF lv_diff > 5400.
                CLEAR: e_zscexnp, e_danga.
                lv_gps_time_ok = ''.              "GPS+공사상차시간90분이내 Flag
              ELSE.
                lv_gps_time_ok = 'X'.              "GPS+공사상차시간90분이내 Flag
              ENDIF.
*                IF lv_diff > 5400.
*                  CLEAR: e_zscexnp, e_danga.
*                ENDIF.
            ENDIF.
          ENDIF.
        ENDIF.

        IF e_danga IS INITIAL.
          CLEAR: gt_0269, gt_0269[].
        ENDIF.
      ELSE.
        CLEAR: gt_0269[].
      ENDIF.
    ELSEIF ( i_zscextt EQ 'A12' AND i_zspop EQ 'E03' ).

    ELSE.    "하치장 옵션이 없을 경우.
      IF i_zscextt NE 'A01'.      "지역단가2(경합지역단가)는 제일 하단 로직타도록
        IF i_lifnr EQ i_lifnr2.   "공급업체와 실공급업체가 같다면.
          READ TABLE gt_0269 INDEX 1.
          e_danga = gt_0269-danga.
          e_zscexnp = gt_0269-zscexnp.
        ELSE.  "다르면 해당 건은 삭제.
          CLEAR: gt_0269, gt_0269[].
        ENDIF.
      ENDIF.
    ENDIF.
*************************************************200611_품질  단가 로직**************
  ELSEIF   i_zscextt EQ 'A14'.
    IF i_zspop EQ 'E08'.         "감량량 옵션이 있을 경우.

      LOOP AT gt_0269.

        IF gt_0269-zmwgtfr <= i_zmwgt  AND  gt_0269-zmwgtto >= i_zmwgt.
          IF  gt_0269-rftg = 'Y'  AND i_rtfg = 'Y'.      "퇴송시 미지급
          ELSE.
            e_danga     = gt_0269-danga.
            e_zscexnp = gt_0269-zscexnp.
          ENDIF.
        ENDIF.

      ENDLOOP.

    ENDIF.
  ENDIF.

*** 단가 적용.
  IF e_danga IS INITIAL.   "목표량 또는 육성증대(납품계획), 지속기여를 통해 입력된 단가가 없을 떄.

    IF i_zscextt EQ 'A02'.
      CALL FUNCTION 'CONVERSION_EXIT_ALPHA_OUTPUT'
        EXPORTING
          input  = i_lifnr2    "실공급업체
        IMPORTING
          output = lv_lifnr.

      "251215_실공급업체(LIFNR)에 해당하는 등록된 Levle 조회에 추가개선
      "           (공급업체(LIFNR_BIGO)도 추가해서 검색되게 변경)
      CALL FUNCTION 'CONVERSION_EXIT_ALPHA_OUTPUT'
        EXPORTING
          input  = i_lifnr            "공급업체
        IMPORTING
          output = lv_lifnr_bigo.

      IF i_lock_in EQ '4'.
        e_danga   = gt_0269-danga.
        e_zscexnp = gt_0269-zscexnp.
      ELSE.

        "---------------------------------------------------------------------
        "---------------------------------------------------------------------
        " 기존: A02 단가 적용 결정시_실공급업체의 레벨관리랑 비교해서 결정하는 로직
        "---------------------------------------------------------------------
*   -> 실공급업체가 ZTMM0179 어느 레벨에 들어가는지 체크
        CLEAR lv_level.
        SELECT SINGLE ( zlevel )
          FROM ztmm0179
          INTO lv_level
         WHERE werks EQ i_werks
           AND lifnr EQ lv_lifnr                           "실공급업체(Lifnr)  0000+
           AND zconf EQ 'O'
           AND ( zdel EQ '' OR zdel EQ 'B' )
***             AND lifnr_bigo EQ lv_lifnr_bigo              "251215_개선(공급업체도 추가)   0000+
           AND erdat <= i_budat.                       "레벨관리 등록일 적용 대상은 전기일 비교 후 처리
        "삭제 상신했으나 반려되면 삭제되지 않은 것으로 판단.

*   -> 지정된 레벨보다 상위 레벨은 모두 적용되도록(기존로직->신로직교체_250206)
        IF sy-subrc EQ 0.
*250206_(기존로직)A02레벨관리 1개로 관리할때
*          IF lv_level =< i_lock_in.                      "계근실적에 해당하는 Level값 =< 추가단가의 Level값
*            e_danga   = gt_0269-danga.
*            e_zscexnp = gt_0269-zscexnp.
*          ENDIF.
*250206_(신로직)A02레벨관리 4개로 관리할때(1,2,3,4)
*-------------------------------------------------------------------------------
          IF lv_level = i_lock_in.                      "계근실적에 해당하는 Level값 = 추가단가의 Level값
            e_danga   = gt_0269-danga.
            e_zscexnp = gt_0269-zscexnp.
          ELSEIF lv_level = i_lock_in2.                      "계근실적에 해당하는 Level값 = 추가단가의 Level2값
            e_danga   = gt_0269-danga2.
            e_zscexnp = gt_0269-zscexnp.
          ELSEIF lv_level = i_lock_in3.                      "계근실적에 해당하는 Level값 = 추가단가의 Level3값
            e_danga   = gt_0269-danga3.
            e_zscexnp = gt_0269-zscexnp.
          ELSEIF lv_level = i_lock_in4.                      "계근실적에 해당하는 Level값 = 추가단가의 Level4값
            e_danga   = gt_0269-danga4.
            e_zscexnp = gt_0269-zscexnp.
          ENDIF.
*---------------------------------------------------------------
        ELSE.
          CONCATENATE '0000' lv_lifnr INTO lv_lifnr.
          SELECT SINGLE ( zlevel )
             FROM ztmm0179
             INTO lv_level
            WHERE werks EQ i_werks
              AND lifnr EQ lv_lifnr
              AND zconf EQ 'O'
              AND ( zdel EQ '' OR zdel EQ 'B' )
***              AND lifnr_bigo EQ lv_lifnr_bigo               "251215_개선(공급업체도 추가)   0000+
              AND erdat <= i_budat.                                           "레벨관리 등록일 적용 대상은 전기일 비교 후 처리
          lv_lifnr = lv_lifnr+4(6).
          IF sy-subrc EQ 0.
*250206_(기존로직)A02레벨관리 1개로 관리할때
*            IF lv_level =< i_lock_in.
*              e_danga   = gt_0269-danga.
*              e_zscexnp = gt_0269-zscexnp.
*            ENDIF.
*250206_(신로직)A02레벨관리 4개로 관리할때(1,2,3,4)
*-------------------------------------------------------------------------------
            IF lv_level = i_lock_in.                      "계근실적에 해당하는 Level값 = 추가단가의 Level값
              e_danga   = gt_0269-danga.
              e_zscexnp = gt_0269-zscexnp.
            ELSEIF lv_level = i_lock_in2.                      "계근실적에 해당하는 Level값 = 추가단가의 Level2값
              e_danga   = gt_0269-danga2.
              e_zscexnp = gt_0269-zscexnp.
            ELSEIF lv_level = i_lock_in3.                      "계근실적에 해당하는 Level값 = 추가단가의 Level3값
              e_danga   = gt_0269-danga3.
              e_zscexnp = gt_0269-zscexnp.
            ELSEIF lv_level = i_lock_in4.                      "계근실적에 해당하는 Level값 = 추가단가의 Level4값
              e_danga   = gt_0269-danga4.
              e_zscexnp = gt_0269-zscexnp.
            ENDIF.
*---------------------------------------------------------------
          ENDIF.
        ENDIF.



        "---------------------------------------------------------------------
        " 추가: A02 단가 적용 결정시_삭제된 레벨관리중에 삭제연동여부가 설정된것은 단가 부여 로직 추가.
        "---------------------------------------------------------------------
        CALL FUNCTION 'CONVERSION_EXIT_ALPHA_OUTPUT'
          EXPORTING
            input  = i_lifnr2    "실공급업체
          IMPORTING
            output = lv_lifnr.

        CLEAR lv_level.
        SELECT SINGLE ( zlevel )
          FROM ztmm0179
          INTO lv_level
         WHERE werks EQ i_werks
           AND lifnr EQ lv_lifnr                           "실공급업체(Lifnr)  0000+
           AND zconf EQ 'O'
           AND zdel   EQ 'X'
           AND zdel_sync_flg = 'X'                    "삭제 후 연동여부
           AND erdat <= i_budat
           AND erdat  = ( SELECT MAX( erdat )
                                FROM ztmm0179
                                WHERE werks EQ i_werks
                                    AND lifnr EQ lv_lifnr
                                    AND zconf EQ 'O'
                                    AND zdel   EQ 'X'
                                    AND zdel_sync_flg = 'X'
                                    AND erdat <= i_budat
                            ).
        IF sy-subrc EQ 0.
          IF lv_level = i_lock_in.                      "계근실적에 해당하는 Level값 = 추가단가의 Level값
            e_danga   = gt_0269-danga.
            e_zscexnp = gt_0269-zscexnp.
          ELSEIF lv_level = i_lock_in2.                      "계근실적에 해당하는 Level값 = 추가단가의 Level2값
            e_danga   = gt_0269-danga2.
            e_zscexnp = gt_0269-zscexnp.
          ELSEIF lv_level = i_lock_in3.                      "계근실적에 해당하는 Level값 = 추가단가의 Level3값
            e_danga   = gt_0269-danga3.
            e_zscexnp = gt_0269-zscexnp.
          ELSEIF lv_level = i_lock_in4.                      "계근실적에 해당하는 Level값 = 추가단가의 Level4값
            e_danga   = gt_0269-danga4.
            e_zscexnp = gt_0269-zscexnp.
          ENDIF.
        ELSE.
          CONCATENATE '0000' lv_lifnr INTO lv_lifnr.
          SELECT SINGLE ( zlevel )
            FROM ztmm0179
            INTO lv_level
           WHERE werks EQ i_werks
             AND lifnr EQ lv_lifnr                           "실공급업체(Lifnr)  0000+
             AND zconf EQ 'O'
             AND zdel   EQ 'X'
             AND zdel_sync_flg = 'X'                    "삭제 후 연동여부
             AND erdat <= i_budat
             AND erdat  = ( SELECT MAX( erdat )
                                  FROM ztmm0179
                                  WHERE werks EQ i_werks
                                      AND lifnr EQ lv_lifnr
                                      AND zconf EQ 'O'
                                      AND zdel   EQ 'X'
                                      AND zdel_sync_flg = 'X'
                                      AND erdat <= i_budat
                              ).
          IF sy-subrc EQ 0.
            IF lv_level = i_lock_in.                               "계근실적에 해당하는 Level값 = 추가단가의 Level값
              e_danga   = gt_0269-danga.
              e_zscexnp = gt_0269-zscexnp.
            ELSEIF lv_level = i_lock_in2.                      "계근실적에 해당하는 Level값 = 추가단가의 Level2값
              e_danga   = gt_0269-danga2.
              e_zscexnp = gt_0269-zscexnp.
            ELSEIF lv_level = i_lock_in3.                      "계근실적에 해당하는 Level값 = 추가단가의 Level3값
              e_danga   = gt_0269-danga3.
              e_zscexnp = gt_0269-zscexnp.
            ELSEIF lv_level = i_lock_in4.                      "계근실적에 해당하는 Level값 = 추가단가의 Level4값
              e_danga   = gt_0269-danga4.
              e_zscexnp = gt_0269-zscexnp.
            ENDIF.
          ENDIF.
        ENDIF.



        "---------------------------------------------------------------------
        " 추가: A02 단가 적용 결정시_상차지관리의 레벨관리와  비교해서 결정하는 로직_260203
        "---------------------------------------------------------------------
        IF e_danga = 0.     "기존 로직으로 실공급업체의 레벨관리값으로 적용된 단가가 없을경우에만
          CLEAR: lv_lock_in3, lv_lock_in4.
          IF lv_lifnr IS NOT INITIAL.       "실공급업체 有(참고:상차지관리는 무조건 실공급업체 존재함)
            CONCATENATE '0000' lv_lifnr_bigo INTO lv_lifnr_bigo.
            SELECT SINGLE lock_in3 lock_in4
              INTO ( lv_lock_in3, lv_lock_in4 )
              FROM ztmm0219
             WHERE lifnr1 = lv_lifnr_bigo             "lv_lifnr_bigo(실공급업체)
                AND lifnr2 = lv_lifnr                    "lv_lifnr.(공급업체
                AND zbdmno = i_zbdmno_lo       "건물관리번호
                AND zgubun EQ 'O'.
            IF sy-subrc EQ 0.
              IF lv_lock_in3 EQ '3'.
                e_danga   = gt_0269-danga3.
                e_zscexnp = gt_0269-zscexnp.
              ELSEIF lv_lock_in3 EQ '4'.
                e_danga   = gt_0269-danga4.
                e_zscexnp = gt_0269-zscexnp.
              ENDIF.
            ENDIF.
          ENDIF.
        ENDIF.





        "---------------------------------------------------------------------
*   -> level 구분 없이 실공급업체를 입력 한 경우
        IF i_lifnr2 IS NOT INITIAL AND ( i_lifnr2 EQ i_lifnr3 ).  "i_lifnr2(실적의 실공급업체)  i_lifnr3(추가단가의 실공급업체)
          e_danga   = gt_0269-danga.
          e_zscexnp = gt_0269-zscexnp.
        ENDIF.
      ENDIF.
      "---------------------------------------------------------------------

    ELSEIF i_zscextt EQ 'A01' AND i_werks = '2000'.      "201023_지역단가2(경합지역)은 아래 로직 제외
    ELSEIF i_zscextt EQ 'A15'.
**  ELSEIF i_zscextt EQ 'A16'.    "220902_이것때문에 실제 발생하지 않은것이 0285에 월말단가로 계산됨.
**                                                            (0284에 a16 적용이 안됨.)
    ELSE.

      LOOP AT gt_0269.
        IF gt_0269-del EQ 'X'.
          DELETE gt_0269 INDEX sy-tabix.
          CLEAR gt_0269.
        ENDIF.
      ENDLOOP.

      CLEAR lv_cnt.
      DESCRIBE TABLE gt_0269 LINES lv_cnt.
      IF lv_cnt EQ 1.
        READ TABLE gt_0269 INDEX 1.
        e_danga = gt_0269-danga.
        e_zscexnp = gt_0269-zscexnp.
      ENDIF.
    ENDIF.
  ENDIF.

  "A09, A13 원단위 변경에 따른(26.7.21) 단가 로직 변경
  IF ( i_zscextt EQ 'A09' OR  i_zscextt EQ 'A13' )  AND e_danga > 0.

    CLEAR: lv_datab.
    SELECT SINGLE datab
      INTO lv_datab
      FROM ztmm0268
     WHERE zscexno = i_zscexno.
    IF lv_datab >= '20260801'.                 "8/1~: DB에 A09, A13은  1로 저장
      e_danga = e_danga / 100.
    ELSE.                                          "기존: DB에 A09,A13은 0.01로 저장
    ENDIF.

  ENDIF.

ENDFUNCTION.