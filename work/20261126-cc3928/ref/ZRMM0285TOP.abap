* 조회일 2026-11-27 srd-abap
*&---------------------------------------------------------------------*
*&  Include           ZRMM0621TOP
*&---------------------------------------------------------------------*
* ---------------------------------------------------------------------*
*     TABLES
* ---------------------------------------------------------------------*
TABLES : pa0001, ztmm0166, ztmm0228, lfa1, ekpo, ekko, ekbe, ekab,
         ztmm0229, ztmm0230, ztmm0231, ztmm0232, ztmm0233, ztmm0017,
         ztmm0268, ztmm0269.

TYPE-POOLS: icon,
            slis.

*********
* Predefine a local class for event handling to allow the
* declaration of a reference variable before the class is defined.
CLASS lcl_event_handler DEFINITION DEFERRED.
*********

*--- Name of the custom container added on the screen
DATA : g_custom_control_name_100 TYPE scrfname VALUE 'CUSTOM_100',
       g_custom_control_name_200 TYPE scrfname VALUE 'CUSTOM_200'.

*--- Custom container instance reference
DATA : g_container_100 TYPE REF TO cl_gui_custom_container,
       g_container_200 TYPE REF TO cl_gui_custom_container.

*--- ALV Grid instance reference
DATA : g_alvgrid_100 TYPE REF TO cl_gui_alv_grid,
       g_alvgrid_200 TYPE REF TO cl_gui_alv_grid.

*--- ALV event handler reference
DATA : g_event_handler_100 TYPE REF TO lcl_event_handler,
       g_event_handler_200 TYPE REF TO lcl_event_handler.

*--- Field catalog table
DATA : gt_fieldcat_100 TYPE lvc_t_fcat,
       gs_fieldcat_100 TYPE lvc_s_fcat,      "필드 속성 Set
       gt_fieldcat_200 TYPE lvc_t_fcat,
       gs_fieldcat_200 TYPE lvc_s_fcat.      "필드 속성 Set

*--- Layout structure
DATA : gs_layout  TYPE lvc_s_layo,
       gs_variant TYPE disvariant.

DATA : gt_row        TYPE lvc_t_row  WITH HEADER LINE.

*--- Definition of Control Framework
CLASS cl_gui_cfw DEFINITION LOAD.

*--- Definition of sort table
DATA : gt_sort TYPE lvc_t_sort,
       gs_sort TYPE lvc_s_sort.


* ---------------------------------------------------------------------*
*     DATA
* ---------------------------------------------------------------------*
*** 입력용 Internal table.
DATA: BEGIN OF gt_main OCCURS 0.
DATA: sort1(2) TYPE c.
DATA: name1 LIKE lfa1-name1.         "공급업체명
*DATA: lifnr2 LIKE ztmm0221-lifnr2.   "실공급업체코드
DATA: name2 LIKE lfa1-name1.         "실공급업체명
DATA: zlevel_txt LIKE ztmm0014-btext.     "고철등급코드명.
DATA: ztype_txt LIKE ztmm0014-btext.     "고철등급코드명.
DATA: netpr LIKE ekpo-netpr.         "기본단가.
DATA: dmbtr LIKE ekbe-dmbtr.         "입고금액.
DATA: meins LIKE ekpo-meins.         "단위.
*** Flexible 추가 단가.
DATA: danga_a01 LIKE ztmm0269-danga.     "Flex a01.
DATA: danga_a02 LIKE ztmm0269-danga.     "Flex a02.
DATA: danga_a03 LIKE ztmm0269-danga.     "Flex a03.
DATA: danga_a04 LIKE ztmm0269-danga.     "Flex a04.
DATA: danga_a05 LIKE ztmm0269-danga.     "Flex a05.
DATA: danga_a06 LIKE ztmm0269-danga.     "Flex a06.
DATA: danga_a07 LIKE ztmm0269-danga.     "Flex a07.
DATA: danga_a08 LIKE ztmm0269-danga.     "Flex a08.
*DATA: danga_a09 LIKE ztmm0269-danga.     "Flex a09.
DATA: danga_a09 type p DECIMALS 4.     "Flex a09.
DATA: danga_a10 LIKE ztmm0269-danga.     "Flex a10.
DATA: danga_a11 LIKE ztmm0269-danga.     "Flex a11.
DATA: danga_a12 LIKE ztmm0269-danga.     "Flex a12.
*DATA: danga_a13 LIKE ztmm0269-danga.     "Flex a13.
DATA: danga_a13  type p DECIMALS 4. "Flex a13.
DATA: danga_a14 LIKE ztmm0269-danga.     "Flex a14.      "200611_신규품질 단가
DATA: danga_a15 LIKE ztmm0269-danga.     "Flex a15
DATA: danga_a16 LIKE ztmm0269-danga.     "Flex a16
DATA: danga_win LIKE ztmm0269-danga.     "Flex a14.      "200415_상생지원금 단가
*** 지원금 부분.
DATA: danga_0229 LIKE ztmm0229-danga1.     ".등급비율입고.
DATA: danga_0230 LIKE ztmm0230-danga.     ".현금월말조건.
DATA: danga_0231 LIKE ztmm0231-danga.     ".품질보증달성..
DATA: danga_0232 LIKE ztmm0232-danga.     ".하치장지원..
DATA: danga_0233 LIKE ztmm0233-danga.     ".기간목표달성..
DATA: danga_0166 LIKE ztmm0166-danga.     ".원거리할증..
DATA: danga_sum LIKE ekpo-netpr.     "마감단가.
DATA: danga_0234 LIKE ztmm0234-danga1.     ".수량인센티브.
DATA: danga_0235 LIKE ztmm0235-danga.     ".금융지원비. => 명칭변경: 기간목표3
DATA: danga_0236 LIKE ztmm0236-danga1.     ".수량인센티브 추정.
DATA: danga_dsme LIKE ztmm0241-danga.     ".DSME 고철 단가.
*** 지원금 외 계산 단가 부분.
DATA: danga_gr LIKE ekpo-netpr.     "입고 시 단가.
DATA: danga_cal LIKE ekpo-netpr.   "입고 단가 검증 단가.
DATA: danga_con LIKE ekpo-netpr.   "계약등급의 계약 단가.
DATA: danga_con_cal LIKE ekpo-netpr.  "기본단가 - 계약단가.
DATA: danga_inc LIKE ekpo-netpr.    "추가금 단가 합.
DATA: danga_iv LIKE ekpo-netpr.      "송장처리 단가.
*DATA: dmbtr_sum LIKE ekbe-dmbtr.     "입고금액+운송적용단가.
DATA: region_txt(4) TYPE c.               "U1. 지역코드 추가.
DATA: ebeln_cont LIKE ztmm0228-ebeln_cont.      "계약번호
DATA: ebelp_cont LIKE ztmm0228-ebelp_cont.      "계약번호
*** U2. 지원금 별 금액 표시.
DATA: dmbtr_0229 LIKE ekbe-dmbtr.   "등급비율입고 금액.
DATA: dmbtr_0230 LIKE ekbe-dmbtr.   "현금월말조건 금액.
DATA: dmbtr_0231 LIKE ekbe-dmbtr.   "품질보증달성 금액.
DATA: dmbtr_0232 LIKE ekbe-dmbtr.   "하치장지원 금액.
DATA: dmbtr_0233 LIKE ekbe-dmbtr.   "기간목표달성 금액.
DATA: dmbtr_0166 LIKE ekbe-dmbtr.   "원거리할증 금액.
DATA: dmbtr_0234 LIKE ekbe-dmbtr.   "수량인센티브 금액.
DATA: dmbtr_0235 LIKE ekbe-dmbtr.   "금융지원비 금액.=>명칭변경: 기간목표3
DATA: dmbtr_0236 LIKE ekbe-dmbtr.   "수량인센티브 추정 금액.
DATA: dmbtr_a01 LIKE ekbe-dmbtr.   "
DATA: dmbtr_a02 LIKE ekbe-dmbtr.   "
DATA: dmbtr_a03 LIKE ekbe-dmbtr.   "
DATA: dmbtr_a04 LIKE ekbe-dmbtr.   "
DATA: dmbtr_a05 LIKE ekbe-dmbtr.   "
DATA: dmbtr_a06 LIKE ekbe-dmbtr.   "
DATA: dmbtr_a07 LIKE ekbe-dmbtr.   "
DATA: dmbtr_a08 LIKE ekbe-dmbtr.   "
DATA: dmbtr_a09 LIKE ekbe-dmbtr.   "
DATA: dmbtr_a10 LIKE ekbe-dmbtr.   "
DATA: dmbtr_a11 LIKE ekbe-dmbtr.   "
DATA: dmbtr_a12 LIKE ekbe-dmbtr.   "
DATA: dmbtr_a13 LIKE ekbe-dmbtr.   "
DATA: dmbtr_a14 LIKE ekbe-dmbtr.   "200611_신규품질단가 금액
DATA: dmbtr_a15 LIKE ekbe-dmbtr.   "
DATA: dmbtr_a16 LIKE ekbe-dmbtr.   "
DATA: dmbtr_win LIKE ekbe-dmbtr.   "210415_상생지원금
DATA: dmbtr_dsme LIKE ekbe-dmbtr.  "DSME 고철 단가.
DATA: flag_ship  TYPE c.           "해상스크랩 Flag
      INCLUDE STRUCTURE ztmm0017.
      DATA: cellcolors TYPE lvc_t_scol.
DATA: celltab TYPE lvc_t_styl.
DATA: contkey LIKE ztmm0228-contkey.
DATA: dmbtr_iv LIKE ekbe-dmbtr.         "송장처리 금액(230720)
*DATA: zflag_sc LIKE ztmm0228-zflag_sc.   "240109_스크랩샵입고여부_241204살림
DATA: END OF gt_main.

DATA: gs_main LIKE gt_main.

*** 단가 백업용 테이블.
DATA: gt_main_bak LIKE gt_main OCCURS 0 WITH HEADER LINE.
DATA: gs_main_bak LIKE gt_main.

*** 조회용 internal table.
DATA: BEGIN OF gt_list OCCURS 0.
*DATA: comag_nm(10) TYPE c.
*DATA: eqnum(14) TYPE c.
DATA: sort1(2) TYPE c.
DATA: name1 LIKE lfa1-name1.         "공급업체
*DATA: lifnr2 LIKE ztmm0221-lifnr2.   "실공급업체코드
DATA: name2 LIKE lfa1-name1.         "실공급업체명
DATA: btext LIKE ztmm0014-btext.     "고철등급코드명.
DATA: danga LIKE ztmm0166-danga.     "운송지원단가.
DATA: wrbtr_iv LIKE ekbe-wrbtr.      "송장금액
DATA: wrbtr_gr LIKE ekbe-wrbtr.      "입고금액.
DATA: meins LIKE ekpo-meins.         "단위.
DATA: wrbtr_sup LIKE ekbe-wrbtr.     "운송지원비.
DATA: wrbtr_min LIKE ekbe-wrbtr.     "물대-운송지원비.
DATA: regr_flag(1) TYPE c.
DATA: region_txt(4) TYPE c.               "U1. 지역코드 추가.
      INCLUDE STRUCTURE ztmm0017.
      DATA: cellcolors    TYPE lvc_t_scol.
DATA: celltab TYPE lvc_t_styl.
DATA: wrbtr_iv_add LIKE ekbe-wrbtr.      "송장처리금액(230720)
DATA: END OF gt_list.

DATA: gt_0229 LIKE ztmm0229 OCCURS 0 WITH HEADER LINE,
      gs_0229 LIKE gt_0229.
DATA: gt_0230 LIKE ztmm0230 OCCURS 0 WITH HEADER LINE,
      gs_0230 LIKE gt_0230.
DATA: gt_0231 LIKE ztmm0231 OCCURS 0 WITH HEADER LINE,
      gs_0231 LIKE gt_0231.
DATA: gt_0232 LIKE ztmm0232 OCCURS 0 WITH HEADER LINE,
      gs_0232 LIKE gt_0232.
DATA: gt_0233 LIKE ztmm0233 OCCURS 0 WITH HEADER LINE,
      gs_0233 LIKE gt_0233.
DATA: gt_0166 LIKE ztmm0166 OCCURS 0 WITH HEADER LINE,
      gs_0166 LIKE gt_0166.
DATA: gt_0234 LIKE ztmm0234 OCCURS 0 WITH HEADER LINE,
      gs_0234 LIKE gt_0234.
DATA: gt_0235 LIKE ztmm0235 OCCURS 0 WITH HEADER LINE,
      gs_0235 LIKE gt_0235.
DATA: gt_0236 LIKE ztmm0236 OCCURS 0 WITH HEADER LINE,
      gs_0236 LIKE gt_0236.
DATA: gt_0241 LIKE ztmm0241 OCCURS 0 WITH HEADER LINE,
      gs_0241 LIKE gt_0241.
*** U11 통합단가관리 적용.
DATA: gt_0268 LIKE ztmm0268 OCCURS 0 WITH HEADER LINE,
      gs_0268 LIKE gt_0268.
DATA: gt_0269 LIKE ztmm0269 OCCURS 0 WITH HEADER LINE,
      gs_0269 LIKE gt_0269.


DATA: BEGIN OF lt_danga OCCURS 0,
        datab  LIKE ztmm0166-datab,
        datai  LIKE ztmm0166-datai,
        danga  LIKE ztmm0166-danga,
        region LIKE ztmm0166-region,
        lvorm  LIKE ztmm0166-lvorm,
      END OF lt_danga.

DATA: lv_cnt_temp(1) TYPE n.

DATA: lt_temp LIKE gt_main OCCURS 0 WITH HEADER LINE.

*** EKAB Insert 용 Internal table.
DATA: gt_ekab LIKE ekab OCCURS 0 WITH HEADER LINE,
      gs_ekab LIKE gt_ekab.

DATA: gt_ztmm0228 LIKE ztmm0228 OCCURS 0 WITH HEADER LINE.

* Data보관용 internal table
DATA : gt_100 LIKE gt_main OCCURS 0 WITH HEADER LINE,
       gt_200 LIKE gt_list OCCURS 0 WITH HEADER LINE.

DATA: gt_message LIKE bdcmsgcoll OCCURS 0 WITH HEADER LINE.

DATA: gv_message LIKE rm08m-xmsel.                   "MESSAGE

FIELD-SYMBOLS: <alv_grid> TYPE REF TO cl_gui_alv_grid.

DATA: ok_code         LIKE sy-ucomm,
      save_ok         LIKE sy-ucomm,
      gv_err_flag(1)  TYPE c,
      gv_edit_flag(1) TYPE c VALUE 'X',
      gv_zwkname(10)  TYPE c,
      gv_answer(1)    TYPE c,
      gv_check(2),

      gt_exclude_100  TYPE ui_functions,  "alv toolbar control
      gs_exclude_100  TYPE ui_func,       "alv toolbar control
      gt_exclude_200  TYPE ui_functions,  "alv toolbar control
      gs_exclude_200  TYPE ui_func,       "alv toolbar control
      gs_stable       TYPE lvc_s_stbl,    "
      gv_save,

      gs_toolbar      TYPE stb_button,
      gv_comm         TYPE sy-ucomm VALUE 'CHK',
      gv_con(1)       TYPE c,

      gv_obkey(14)    TYPE c,
      gv_objtyp(10),
      gv_objtype      LIKE swotobjid-objtype VALUE 'ZMMEVAL',

      gv_ztype        LIKE ztmm0149-ztype,
      gv_ctype(8)     TYPE c.

DATA: gv_empty(1) TYPE c.


*** MES GR 관련 DATA.
DATA: gv_seq         LIKE ztmm0001-seq,
      gv_eai_code    LIKE ztmm0001-eai_code,
      gv_eai_message LIKE ztmm0001-eai_message,
      gv_date        LIKE sy-datum.

DATA : gv_make_po LIKE ekko-ebeln.
DATA : gv_del_po LIKE ekko-ebeln.

DATA: gv_lgort LIKE mseg-lgort.

DATA: BEGIN OF gt_rbkp OCCURS 0,
        belnr LIKE rbkp-belnr,     "송장문서의 문서번호
        gjahr LIKE rbkp-gjahr,     "회계 년도   (=송장문서의 회계 년도)
        buzei LIKE rseg-buzei,     "송장품목.
        lfbnr LIKE rseg-lfbnr,      "참조전표번호.
        wrbtr LIKE rseg-wrbtr,     "금액.
        vgart LIKE rbkp-vgart,     "AG08의 트랜잭션 유형  (cf.'RS':물류송장,취소)
        stblg LIKE rbkp-stblg,     "역분개(逆分介) 문서번호
        stjah LIKE rbkp-stjah,     "역분개(逆分介) 문서 회계년도
      END OF gt_rbkp.
DATA: gw_rbkp     LIKE gt_rbkp,
      gw_rbkp_tmp LIKE gt_rbkp.

DATA: BEGIN OF gt_result OCCURS 0,
        type(1)      TYPE c,
        message(255) TYPE c,
      END OF gt_result.

DATA: gv_valid(1) TYPE c.     "U1 지역코드 체크.

DATA: gv_ebeln_ref LIKE ekko-ebeln.

DATA: event_container LIKE swcont OCCURS 0 WITH HEADER LINE.
*            gv_objtype LIKE swotobjid-objtype.

*DATA : gv_tasid LIKE ztwf0004-tasid VALUE '90000051'.

CONSTANTS : co_krw LIKE tcurr-tcurr VALUE 'KRW'.

DATA: lv_chk_cnt  TYPE i.

* Exclud 관련 ---------------------------------------------------------*
DATA: BEGIN OF i_exclud OCCURS 0,
        func LIKE sy-ucomm,
      END OF i_exclud.

DEFINE __exclud.
  move &1 to i_exclud-func.

  append i_exclud.
  clear i_exclud.
END-OF-DEFINITION.

* -------------------------------------------------------------------*
* RANGES                                                             *
* -------------------------------------------------------------------*
RANGES :
  r_werks           FOR t001w-werks,       "플랜트
  ra_zputp FOR ekpo-zzpurtyp.

* ---------------------------------------------------------------------*
*     SELECTION-SCREEN
* ---------------------------------------------------------------------*

SELECTION-SCREEN BEGIN OF BLOCK b2 WITH FRAME TITLE text-001.
*
*SELECTION-SCREEN BEGIN OF LINE.
*SELECTION-SCREEN COMMENT 1(31) text-002.
*PARAMETERS  p_main   RADIOBUTTON GROUP gp1 DEFAULT 'X'..
*SELECTION-SCREEN COMMENT (15)  text-003  FOR FIELD p_main.
*PARAMETERS  p_list   RADIOBUTTON GROUP gp1.
*SELECTION-SCREEN COMMENT (15)  text-004  FOR FIELD p_list.
*SELECTION-SCREEN END OF LINE.

SELECT-OPTIONS: so_werks FOR ekpo-werks OBLIGATORY NO INTERVALS NO-EXTENSION
                                MEMORY ID werks,
                              so_budat FOR ztmm0228-budat OBLIGATORY MEMORY ID budat,

                              so_lifnr  FOR ztmm0228-lifnr MEMORY ID lifnr,
*                              so_ebeln  FOR ekpo-ebeln,
                              so_zgno FOR ztmm0228-zgno.


*SELECTION-SCREEN SKIP 1.
PARAMETERS: pa_link AS CHECKBOX MEMORY ID link MODIF ID lnk.
PARAMETERS: pa_budat LIKE mkpf-budat MEMORY ID budat_high MODIF ID lnk.

SELECTION-SCREEN BEGIN OF LINE.
SELECTION-SCREEN COMMENT (31) text-008  MODIF ID r1.

PARAMETERS: ra1 RADIOBUTTON GROUP r1 DEFAULT 'X' MODIF ID r1.
SELECTION-SCREEN COMMENT (9) text-005  FOR FIELD ra1. "전체

PARAMETERS: ra2 RADIOBUTTON GROUP r1 MODIF ID r1.
SELECTION-SCREEN COMMENT (9) text-006  FOR FIELD ra2. "육송

PARAMETERS: ra3 RADIOBUTTON GROUP r1 MODIF ID r1.
SELECTION-SCREEN COMMENT (9) text-007  FOR FIELD ra3. "해송

SELECTION-SCREEN END OF LINE.

PARAMETERS: pa_all       AS CHECKBOX DEFAULT 'X'.    "231228_전체조회(기존+스크랩샵 입고분)
PARAMETERS: pa_sccom AS CHECKBOX.    "231128_스크랩닷컴 Olny 조회 체크 박스

PARAMETERS: pa_scex AS CHECKBOX.    "231128_스크랩닷컴  제외

* BW프로그램 호출을 위한 CHECK 필드
PARAMETERS: p_bw TYPE c DEFAULT ' ' NO-DISPLAY.

SELECTION-SCREEN  END OF BLOCK b2.


*22.09.19 조회조건 추가(확정전/확정후)
SELECTION-SCREEN BEGIN OF BLOCK b3 WITH FRAME TITLE text-015.

SELECTION-SCREEN BEGIN OF LINE.
PARAMETERS: p_con RADIOBUTTON GROUP radi DEFAULT 'X' .
SELECTION-SCREEN COMMENT (9) text-016  FOR FIELD ra1. "확정전(Default)

PARAMETERS: p_notcon RADIOBUTTON GROUP radi.
SELECTION-SCREEN COMMENT (9) text-017  FOR FIELD ra2. "확정 후
SELECTION-SCREEN END OF LINE.


SELECTION-SCREEN END OF BLOCK b3.




* ---------------------------------------------------------------------*
*     AT SELECTION-SCREEN
* ---------------------------------------------------------------------*
AT SELECTION-SCREEN.


* ---------------------------------------------------------------------*
*     INITIALIZATION
* ---------------------------------------------------------------------*
INITIALIZATION.

*  DATA: budat_high LIKE lfa1-lifnr.
*  DATA: budat_low LIKE lfa1-lifnr.

  LOOP AT SCREEN.
    IF screen-group1 = 'LNK'.
      screen-active = 0.
    ENDIF.
    MODIFY SCREEN.
  ENDLOOP.

*  DATA zspmon LIKE sy-datum.
*  CLEAR zspmon.
*
*  CONCATENATE sy-datum(6) '01' INTO zspmon.
*  zspmon = zspmon - 1.
*  pa_spmon = zspmon(6).




* ---------------------------------------------------------------------*
*     START-OF-SELECTION
* ---------------------------------------------------------------------*
START-OF-SELECTION.

  IF pa_all = 'X' AND pa_sccom = 'X'.
    MESSAGE s000 WITH '전체입고건과 스크랩샵입고건 조회중 하나만 선택하세요. '
                  DISPLAY LIKE 'E'.
    EXIT.
  ENDIF.

  "Checkbox 조건 체크
  CLEAR: lv_chk_cnt.
  IF pa_all = 'X'.
    lv_chk_cnt = lv_chk_cnt + 1.
  ENDIF.
  IF pa_sccom = 'X'.
    lv_chk_cnt = lv_chk_cnt + 1.
  ENDIF.
  IF pa_scex = 'X'.
    lv_chk_cnt = lv_chk_cnt + 1.
  ENDIF.
  IF lv_chk_cnt > 1.
    MESSAGE s000 WITH '조회조건 체크박스는 하나만 선택하세요. '
                   DISPLAY LIKE 'E'.
    EXIT.
  ELSEIF lv_chk_cnt = 0.
    MESSAGE s000 WITH '조회조건 체크박스중 하나 선택하세요. '
               DISPLAY LIKE 'E'.
    EXIT.
  ENDIF.

*  IF p_main = 'X'.
  PERFORM select_data.

* BW로 데이터 전송
  IF p_bw = 'X'.
    EXPORT gt_main TO DATABASE indx(mm)
                    CLIENT sy-mandt
                    ID 'MM0285OUT'.
    COMMIT WORK.
    LEAVE LIST-PROCESSING.
  ENDIF.
*  ELSE.
*    PERFORM select_data_view.
*  ENDIF.

* ---------------------------------------------------------------------*
*     END-OF-SELECTION
* ---------------------------------------------------------------------*
END-OF-SELECTION.

*  IF p_main EQ 'X'.
  IF gv_empty NE 'X'.
    CALL SCREEN 100.
  ELSE.
    MESSAGE s000 WITH '조건에 맞는 데이터가 없습니다!'.
  ENDIF.
*  ELSEIF p_list EQ 'X'.
*    IF gv_empty NE 'X'.
*      CALL SCREEN 200.
*    ELSE.
*      MESSAGE s000 WITH '조건에 맞는 데이터가 없습니다!'.
*    ENDIF.
*  ENDIF.

*---------------------------------------------------------------------*
*       CLASS lcl_event_handler DEFINITION
*---------------------------------------------------------------------*
* 클래스 정의
*---------------------------------------------------------------------*
CLASS lcl_event_handler DEFINITION.

  PUBLIC SECTION.
*   To implement user commands
    METHODS : handle_user_command_100
                FOR EVENT user_command OF cl_gui_alv_grid
      IMPORTING e_ucomm.
    METHODS : handle_user_command_200
                FOR EVENT user_command OF cl_gui_alv_grid
      IMPORTING e_ucomm.
    METHODS : handle_data_changed_100
                FOR EVENT data_changed OF cl_gui_alv_grid
      IMPORTING er_data_changed e_onf4.
    METHODS : data_changed_finished_100
                FOR EVENT data_changed_finished OF cl_gui_alv_grid
      IMPORTING e_modified
                et_good_cells.
    METHODS : data_changed_finished_200
                FOR EVENT data_changed_finished OF cl_gui_alv_grid
      IMPORTING e_modified
                et_good_cells.

*   toolbar에 버튼 추가
    METHODS: handle_toolbar_100
                FOR EVENT toolbar OF cl_gui_alv_grid
      IMPORTING e_object
                e_interactive.
    METHODS: handle_toolbar_200
                FOR EVENT toolbar OF cl_gui_alv_grid
      IMPORTING e_object
                e_interactive.

    METHODS : handle_double_click
                FOR EVENT double_click OF cl_gui_alv_grid
      IMPORTING e_row
                e_column.

ENDCLASS.                    "lcl_event_handler DEFINITION
*&---------------------------------------------------------------------*
*&       Class (Implementation)  lcl_event_handler
*&---------------------------------------------------------------------*
* 클래스 구현
*----------------------------------------------------------------------*
CLASS lcl_event_handler IMPLEMENTATION.

* Handle user command
  METHOD handle_user_command_100.
    PERFORM user_command_part TABLES gt_100
                               USING '100' e_ucomm.
  ENDMETHOD.                    "Handle_user_command

  METHOD handle_user_command_200.
    PERFORM user_command_part TABLES gt_200
                               USING '200' e_ucomm.
  ENDMETHOD.                    "handle_user_command_105
* Handle data changed
  METHOD handle_data_changed_100.
    PERFORM data_changed TABLES gt_100
                                  USING '100'
                                        er_data_changed.
  ENDMETHOD.                    "handle_data_changed
* Data change 끝난 후
  METHOD data_changed_finished_100.
    PERFORM data_changed_finished TABLES gt_main
                                  USING '100'
                                        e_modified
                                        et_good_cells.
  ENDMETHOD.                    "HANDLE_DATA_CHANGED_FINISHED

  METHOD data_changed_finished_200.
    PERFORM data_changed_finished TABLES gt_list
                                  USING '200'
                                        e_modified
                                        et_good_cells.
  ENDMETHOD.                    "HANDLE_DATA_CHANGED_FINISHED

* Toolbar control
  METHOD handle_toolbar_100.
    PERFORM toolbar_button USING '100'
                                        e_object
                                        e_interactive.
  ENDMETHOD.                    "handle_toolbar

* Toolbar control
  METHOD handle_toolbar_200.
    PERFORM toolbar_button USING '200'
                                         e_object
                                         e_interactive.
  ENDMETHOD.                    "handle_toolbar

*& Double Click
  METHOD handle_double_click.
    PERFORM double_click  USING e_row e_column.
  ENDMETHOD.    "handle_double_click

ENDCLASS.               "lcl_event_handler
