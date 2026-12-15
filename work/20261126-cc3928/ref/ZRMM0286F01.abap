* 조회일 2026-11-27 srd-abap
*&---------------------------------------------------------------------*
*&  Include           ZRMM0550_JMK_F01
*&---------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*&      Form  SAVE_DATA
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM save_data .

*** 저장 전 품의서 번호 채번.
*** 품의서 번호 형식은 DKS / 조직명 / YYYY-XXXXX
  DATA: lv_orgeh LIKE pa0001-orgeh. "요청자 조직
  DATA: lv_orgtx LIKE t527x-orgtx.  "조직명.
  DATA: lv_zscrdno  LIKE ztmm0242-zscrdno,
        lv_tmp_full LIKE ztmm0242-zscrdno,
        lv_tmp      LIKE ztmm0242-zscrdno,
        lv_year(4), i TYPE i,
        tmp_no(4)   TYPE n.

  CLEAR: gt_ztmm0242, gt_ztmm0242[], gt_ztmm0243, gt_ztmm0243[].

  lv_year = sy-datlo(4).

  IF sy-uname+0(2) EQ 'DU'.
    IF pa_werks = '2000'.
      lv_orgtx = '포항스크랩구매팀'.
    ELSEIF pa_werks = '3000'.
      lv_orgtx = '인천스크랩구매팀'.
    ELSE.
      lv_orgtx = '구매기획팀'.
    ENDIF.
  ELSE.
* 요청자 조직 검색
    SELECT SINGLE orgeh FROM pa0001 INTO lv_orgeh
                       WHERE pernr = sy-uname
                         AND begda LE sy-datum
                         AND endda GE sy-datum.

    SELECT SINGLE orgtx FROM t527x INTO lv_orgtx
                       WHERE orgeh = lv_orgeh
                         AND begda LE sy-datum
                         AND endda GE sy-datum
                         AND sprsl EQ '3'.   "언어키가 한국인것만 대상으로.
  ENDIF.

  CONCATENATE 'DKS' lv_orgtx lv_year '-%' INTO lv_tmp_full.

  SELECT MAX( zscrdno )
   FROM ztmm0242
   INTO lv_tmp
   WHERE zscrdno LIKE lv_tmp_full.

  IF NOT lv_tmp IS INITIAL.
    i = strlen( lv_tmp ).
    i = i - 4.
    tmp_no = lv_tmp+i(4).
    tmp_no = tmp_no + 1.
    REPLACE '%' IN lv_tmp_full WITH ''.
    CONCATENATE lv_tmp_full tmp_no INTO lv_zscrdno.
  ELSE.
    REPLACE '%' IN lv_tmp_full WITH ''.
    CONCATENATE lv_tmp_full '0001' INTO lv_zscrdno.
  ENDIF.
  gv_zscrdno = lv_zscrdno.
*** 스크랩 품의서 번호 완성  lv_zscrdno.

  MOVE-CORRESPONDING gt_main TO gt_ztmm0242.
  MOVE lv_zscrdno TO gt_ztmm0242-zscrdno.
  MOVE gv_zobjrnr TO gt_ztmm0242-zobjrnr.
  IF ra_2000 = 'X'.
    gt_ztmm0242-werks = '2000'.
  ELSEIF ra_3000 = 'X'.
    gt_ztmm0242-werks = '3000'.
  ENDIF.
  APPEND gt_ztmm0242.

  LOOP AT gt_grid.
    MOVE-CORRESPONDING gt_grid TO gt_ztmm0243.
    APPEND gt_ztmm0243.
    CLEAR gt_grid.
  ENDLOOP.

  CLEAR: lv_zscrdno, lv_tmp_full, tmp_no, lv_tmp.

ENDFORM.                    " SAVE_DATA
*&---------------------------------------------------------------------*
*&      Form  CONFIRM_MESSAGE
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_0438   text
*      -->P_0439   text
*      -->P_0440   text
*      <--P_GV_ANSWER  text
*----------------------------------------------------------------------*
FORM confirm_message  USING    VALUE(p_text1)
                               VALUE(p_text2)
                               VALUE(p_titel)
                      CHANGING p_answer.

  CALL FUNCTION 'POPUP_TO_CONFIRM_STEP'
    EXPORTING
      textline1 = p_text1
      textline2 = p_text2
      titel     = p_titel
    IMPORTING
      answer    = p_answer.

ENDFORM.                    " CONFIRM_MESSAGE
*&---------------------------------------------------------------------*
*&      Form  INIT_SCREEN
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM init_screen .


***  LOOP AT SCREEN.

***    IF "sy-uname+0(4) = 'DUMM' OR
***      sy-uname = '11080087' OR
***      sy-uname = '11040060' .
***      IF screen-group1 EQ 'R66'.  "기본단가 사용자기준변경(suysdate)
***        screen-active = 1.
***        MODIFY SCREEN.
***      ELSE.
***        screen-active = 0.
***        MODIFY SCREEN.
***      ENDIF.
***    ENDIF.
***  ENDLOOP.



ENDFORM.                    " INIT_SCREEN
*&---------------------------------------------------------------------*
*&      Form  RADIOBUTTON_SETTING
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM radiobutton_setting .

  CASE pa_type.
    WHEN '기본단가'.
      ra_netp = 'X'.
    WHEN '계약구매'.
      ra_cont = 'X'.
    WHEN '기간목표'.
      ra_peri = 'X'.
    WHEN '하치장'.
      ra_road = 'X'.
    WHEN '품질보증'.
      ra_qual = 'X'.
    WHEN '정기마감'.
      ra_day = 'X'.
    WHEN '월마감'.
      ra_mon = 'X'.
    WHEN '지역단가2'. " 기존 경합지역 구매단가
      ra_comp = 'X'.
    WHEN '전략구매단가'.
      ra_stra = 'X'.
    WHEN '육성 증대'. " 기존 납품계획 달성
      ra_achi = 'X'.
    WHEN '납품지속기여'.
      ra_dura = 'X'.
    WHEN '지역단가 적용'.
      ra_regi = 'X'.
    WHEN '월수량달성'.
      ra_mng = 'X'.
    WHEN '기간목표3'.
  "WHEN '금융비용'.
      ra_fina = 'X'.
    WHEN '하치장 가공'. " 기존 중소업체 육성비
      ra_prom = 'X'.
    WHEN '납품지속기여(주간)'.
      ra_serv = 'X'.
    WHEN '품질단가'.                                            "201906
      ra_rtfg = 'X'.
    WHEN '계약구매(조건)'.                                        "201906
      ra_midm = 'X'.
    WHEN '기간목표2'.                                           "201906
      ra_term = 'X'.
    WHEN OTHERS.
  ENDCASE.

  IF ra_netp EQ 'X'.
    LOOP AT SCREEN.
      IF screen-group1 = 'R2'.
        screen-active = 0.
        MODIFY SCREEN.
      ENDIF.

      IF screen-name = 'RA_ALL'.
        screen-input = 0.
        MODIFY SCREEN.
      ENDIF.

      IF screen-group1 = 'R4'.
        screen-active = 0.
        MODIFY SCREEN.
      ENDIF.

      IF screen-group1 = 'R5'.
        screen-active = 0.
        MODIFY SCREEN.
      ENDIF.

      IF screen-group1 = 'R6'.
        screen-active = 0.
        MODIFY SCREEN.
      ENDIF.

      IF screen-group1 = 'R7'.
        screen-active = 0.
        MODIFY SCREEN.
      ENDIF.

    ENDLOOP.
  ELSEIF ra_cont = 'X'.
    LOOP AT SCREEN.
      IF screen-group1 = 'R3'.
        screen-active = 0.
        MODIFY SCREEN.
      ENDIF.

      IF screen-group1 = 'R4'.
        screen-active = 1.
        MODIFY SCREEN.
      ENDIF.

      IF screen-group1 = 'R5'.
        screen-active = 0.
        MODIFY SCREEN.
      ENDIF.

      IF screen-group1 = 'R6'.
        screen-active = 0.
        MODIFY SCREEN.
      ENDIF.

      IF screen-group1 = 'R7'.
        screen-active = 0.
        MODIFY SCREEN.
      ENDIF.


    ENDLOOP.
  ELSEIF ra_day = 'X'.
    LOOP AT SCREEN.
      IF screen-group1 = 'R3'.
        screen-active = 0.
        MODIFY SCREEN.
      ENDIF.

      IF screen-group1 = 'R4'.
        screen-active = 0.
        MODIFY SCREEN.
      ENDIF.

      IF screen-group1 = 'R5'.
        screen-active = 1.
        MODIFY SCREEN.
      ENDIF.

      IF screen-group1 = 'R6'.
        screen-active = 0.
        MODIFY SCREEN.
      ENDIF.
    ENDLOOP.

    IF screen-group1 = 'R7'.  "260703_변경(해상조건 추가)
      screen-active = 1.
      MODIFY SCREEN.
    ENDIF.

  ELSEIF ra_mon = 'X'.
    LOOP AT SCREEN.
      IF screen-group1 = 'R3'.
        screen-active = 0.
        MODIFY SCREEN.
      ENDIF.

      IF screen-group1 = 'R4'.
        screen-active = 0.
        MODIFY SCREEN.
      ENDIF.

      IF screen-group1 = 'R5'.
        screen-active = 0.
        MODIFY SCREEN.
      ENDIF.

      IF screen-group1 = 'R6'.
        screen-active = 1.
        MODIFY SCREEN.
      ENDIF.

      IF screen-group1 = 'R7'.
        screen-active = 0.
        MODIFY SCREEN.
      ENDIF.

    ENDLOOP.

  ELSE.
    LOOP AT SCREEN.
      IF screen-group1 = 'R3'.
        screen-active = 0.
        MODIFY SCREEN.
      ENDIF.

      IF screen-group1 = 'R4'.
        screen-active = 0.
        MODIFY SCREEN.
      ENDIF.

      IF screen-group1 = 'R5'.
        screen-active = 0.
        MODIFY SCREEN.
      ENDIF.

      IF screen-group1 = 'R6'.
        screen-active = 0.
        MODIFY SCREEN.
      ENDIF.

      IF screen-group1 = 'R7'.
        screen-active = 0.
        MODIFY SCREEN.
      ENDIF.

    ENDLOOP.
  ENDIF.

  LOOP AT SCREEN.
    IF screen-group1 EQ 'R1'.
      screen-active = 0.
      MODIFY SCREEN.
    ENDIF.
  ENDLOOP.


  LOOP AT SCREEN.
    .
    IF screen-group1 EQ 'R66'.  "기본단가 사용자기준변경(suysdate)
      IF sy-uname+0(4) = 'DUMM' OR
          sy-uname = '11180087' OR
          sy-uname = '11040060'.

        screen-active = 1.
        MODIFY SCREEN.
      ELSE.
        screen-active = 0.
        MODIFY SCREEN.
      ENDIF.
    ENDIF.

  ENDLOOP.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  DATA_SELECT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM data_select .

  IF ra_netp EQ 'X'.
    gt_main-title_txt = '국내 Scrap 단가'.
    gt_main-main_tit = '단가 내용'.

    PERFORM create_netp_grid.
  ELSEIF ra_cont EQ 'X'.
    gt_main-title_txt = '국내 Scrap 계약 구매'.
    gt_main-main_tit = '계약 내용'.

    PERFORM create_cont_grid.
  ELSEIF ra_peri EQ 'X'.
    gt_main-title_txt = '국내 Scrap 기간목표 구매'.
    gt_main-main_tit = '기간목표 내용'.

*    PERFORM create_peri_grid.
    PERFORM create_peri_grid_new.
  ELSEIF ra_road EQ 'X'.
    gt_main-title_txt = '국내 Scrap 하치장 구매'.
    gt_main-main_tit = '하치장 지원 내용'.

*    PERFORM create_load_grid.
    PERFORM create_load_grid_new.
  ELSEIF ra_qual EQ 'X'.
    gt_main-title_txt = '국내 Scrap 품질보증 달성'.
    gt_main-main_tit = '품질보증 달성 내용'.

    PERFORM create_qual_grid.
  ELSEIF ra_day EQ 'X'.
    gt_main-title_txt = '국내 Scrap 대금 집행의 건'.
    IF pa_mid = 'X'.
      CLEAR gt_main-title_txt.
      gt_main-title_txt = '국내 Scrap 월중단가 대금 집행의 건'.
    ENDIF.

    PERFORM create_day_grid.
  ELSEIF ra_mon EQ 'X'.
    gt_main-title_txt = '국내 Scrap 월말 Incentive 지급'.

    PERFORM create_mon_grid.
  ELSEIF ra_comp EQ 'X'.
    gt_main-title_txt = '국내 Scrap 지역단가2 단가'. " 기존 경합지역 구매단가
    gt_main-main_tit = '지역단가2 내용'. " 기존 경합지역 구매단가

    PERFORM create_comp_grid.
  ELSEIF ra_stra EQ 'X'.
    gt_main-title_txt = '국내 Scrap 전략구매 단가'.
    gt_main-main_tit = '전략구매 단가 내용'.

    PERFORM create_stra_grid.
  ELSEIF ra_achi EQ 'X'.
    gt_main-title_txt = '국내 Scrap 육성 증대 달성'. " 기존 납품계획 달성
    gt_main-main_tit = '육성 증대 내용'. " 기존 납품계획 달성

    PERFORM create_achi_grid.
  ELSEIF ra_dura EQ 'X'.
    gt_main-title_txt = '국내 Scrap 납품지속 기여'.
    gt_main-main_tit = '납품지속 기여 내용'.

    PERFORM create_dura_grid.
  ELSEIF ra_regi EQ 'X'.
    gt_main-title_txt = '국내 Scrap 지역단가 적용'.
    gt_main-main_tit = '지역단가 적용 내용'.

    PERFORM create_regi_grid.
  ELSEIF ra_mng EQ 'X'.
    gt_main-title_txt = '국내 Scrap 월 수량달성'.
    gt_main-main_tit = '월 수량달성 내용'.

    PERFORM create_mng_grid.
  ELSEIF ra_fina EQ 'X'.
    gt_main-title_txt = '국내 Scrap 기간목표3'.
    gt_main-main_tit = '금융비용 기간목표3'.
*    gt_main-title_txt = '국내 Scrap 금융비용'.
*    gt_main-main_tit = '금융비용 내용'.

    PERFORM create_fina_grid.
  ELSEIF ra_prom EQ 'X'.
    gt_main-title_txt = '국내 Scrap 하치장 가공'. " 기존 중소업체 육성비
    gt_main-main_tit = '하치장 가공 내용'. " 기존 중소업체 육성비

    PERFORM create_prom_grid.
  ELSEIF ra_serv EQ 'X'.
    gt_main-title_txt = '국내 Scrap 납품지속 기여(주간)'.
    gt_main-main_tit = '납품지속 기여(주간) 내용'.

    PERFORM create_serv_grid.
  ELSEIF ra_rtfg EQ 'X'.
    gt_main-title_txt = '국내 Scrap 품질단가'.
    gt_main-main_tit = '품질단가 내용'.

    PERFORM create_rtfg_grid.                           "품질단가 신규
  ELSEIF ra_midm EQ 'X'.
    gt_main-title_txt = '국내 Scrap 계약구매(조건)'.
    gt_main-main_tit = '계약구매(조건) 내용'.

    PERFORM create_midm_grid.
  ELSEIF ra_term EQ 'X'.
    gt_main-title_txt = '국내 Scrap 기간목표2'.
    gt_main-main_tit = '기간목표2 내용'.

    PERFORM create_term_grid.

  ELSEIF ra_reba EQ 'X'.
    gt_main-title_txt = '국내 Scrap 지역단가 기준'.                 "250804_추가
    gt_main-main_tit = '지역단가 기준 내용'.

    PERFORM create_reba_grid.

  ENDIF.

  IF gt_grid[] IS INITIAL.
    gv_empty = 'X'.
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  CREATE_CUST_CONTAINER
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      <--P_G_CONTAINER_300  text
*      <--P_G_CUSTOM_CONTROL_NAME  text
*----------------------------------------------------------------------*
FORM create_cust_container USING p_control_name TYPE scrfname
  CHANGING p_container TYPE REF TO cl_gui_custom_container.

  CREATE OBJECT p_container
    EXPORTING
      container_name = p_control_name.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  CONSIST_CONTROL_300
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM consist_control.

*--- Creating ALV grid instance
  PERFORM alv_grid_instance CHANGING g_alvgrid
                                     g_container.

*--- Preparing field catalog
  PERFORM prepare_field_catalog.

*--- Register events
  PERFORM register_events CHANGING g_alvgrid g_event_handler.

*--- Exclude tool bar
  PERFORM exclude_tb_functions.

*--- Preparing layout
  PERFORM prepare_layout CHANGING gs_layout.

*--- Set variant
  PERFORM set_variant CHANGING gs_variant.

*** 조회하는 화면에 따른 화면구성.
*  IF ra_netp EQ 'X'.
**--- Display ALV Grid
*    PERFORM first_display TABLES gt_grid
*                           USING gt_fieldcat
*                                 gs_layout
*                        CHANGING g_alvgrid.
*  ELSEIF ra_cont EQ 'X'.
**--- Display ALV Grid
*    PERFORM first_display TABLES gt_grid
*                           USING gt_fieldcat
*                                 gs_layout
*                        CHANGING g_alvgrid.
*  ELSEIF ra_peri EQ 'X'.
**--- Display ALV Grid
*    PERFORM first_display TABLES gt_grid
*                           USING gt_fieldcat
*                                 gs_layout
*                        CHANGING g_alvgrid.
*  ELSEIF ra_road EQ 'X'.
**--- Display ALV Grid
*    PERFORM first_display TABLES gt_grid
*                           USING gt_fieldcat
*                                 gs_layout
*                        CHANGING g_alvgrid.
*  ELSEIF ra_qual EQ 'X'.
*--- Display ALV Grid
  PERFORM first_display TABLES gt_grid
                         USING gt_fieldcat
                               gs_layout
                      CHANGING g_alvgrid.
*  ENDIF.

*--- Display ALV Grid
*  PERFORM first_display TABLES gt_300
*                         USING gt_fieldcat
*                               gs_layout
*                      CHANGING g_alvgrid.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  ALV_GRID_INSTANCE
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      <--P_G_ALVGRID_300  text
*      <--P_G_CONTAINER_300  text
*----------------------------------------------------------------------*
FORM alv_grid_instance  CHANGING p_alvgrid
                                 TYPE REF TO cl_gui_alv_grid
                                 p_container
                                 TYPE REF TO cl_gui_custom_container.

  CREATE OBJECT p_alvgrid
    EXPORTING
      i_parent          = p_container
    EXCEPTIONS
      error_cntl_create = 1
      error_cntl_init   = 2
      error_cntl_link   = 3
      error_dp_create   = 4
      OTHERS            = 5.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  PREPARE_FIELD_CATALOG_300
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM prepare_field_catalog_300 .



ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  REGISTER_EVENTS
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      <--P_G_ALVGRID_300  text
*      <--P_G_EVENT_HANDLER_300  text
*----------------------------------------------------------------------*
FORM register_events  CHANGING p_alvgrid TYPE REF TO cl_gui_alv_grid
                               p_event_handler TYPE REF TO lcl_event_handler.



ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  EXCLUDE_TB_FUNCTIONS
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM exclude_tb_functions .

  CLEAR: gt_exclude, gt_exclude[].

*** 전체제거
*  APPEND cl_gui_alv_grid=>mc_fc_excl_all        TO gt_exclude.

*>> 공통제외
  APPEND cl_gui_alv_grid=>mc_fc_graph        TO gt_exclude.
  APPEND cl_gui_alv_grid=>mc_fc_info         TO gt_exclude.
  APPEND cl_gui_alv_grid=>mc_fc_refresh      TO gt_exclude.
  APPEND cl_gui_alv_grid=>mc_fc_check        TO gt_exclude.
  APPEND cl_gui_alv_grid=>mc_fc_loc_paste    TO gt_exclude.
  APPEND cl_gui_alv_grid=>mc_fc_loc_undo     TO gt_exclude.
  APPEND cl_gui_alv_grid=>mc_fc_loc_cut      TO gt_exclude.
  APPEND cl_gui_alv_grid=>mc_fc_loc_copy     TO gt_exclude.
  APPEND cl_gui_alv_grid=>mc_fc_loc_paste_new_row
                                             TO gt_exclude.
  APPEND cl_gui_alv_grid=>mc_fc_loc_insert_row
                                             TO gt_exclude.
  APPEND cl_gui_alv_grid=>mc_fc_loc_copy_row
                                             TO gt_exclude.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  PREPARE_LAYOUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      <--P_GS_LAYOUT  text
*----------------------------------------------------------------------*
FORM prepare_layout  CHANGING p_gs_layout  TYPE lvc_s_layo.

  p_gs_layout-cwidth_opt = 'X'.
  p_gs_layout-no_rowmark = ' '.
  p_gs_layout-sel_mode   = 'D'.
  p_gs_layout-smalltitle = 'X'.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  SET_VARIANT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      <--P_GS_VARIANT  text
*----------------------------------------------------------------------*
FORM set_variant  CHANGING p_variant TYPE disvariant.

  p_variant-report      = sy-repid.
  p_variant-handle      = space.
  p_variant-log_group   = space.
  p_variant-username    = sy-uname.
* p_variant-variant     = pa_vari.
  p_variant-text        = space.
  p_variant-dependvars  = space.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  FIRST_DISPLAY
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_GT_300  text
*      -->P_GT_FIELDCAT_300  text
*      -->P_GS_LAYOUT  text
*      <--P_G_ALVGRID_300  text
*----------------------------------------------------------------------*
FORM first_display  TABLES pt_table
                     USING pt_fieldcat TYPE lvc_t_fcat
                           ps_layout TYPE lvc_s_layo
                  CHANGING p_alvgrid TYPE REF TO cl_gui_alv_grid.

  CALL METHOD p_alvgrid->set_table_for_first_display
    EXPORTING
      is_variant                    = gs_variant
      i_save                        = 'A'
      is_layout                     = ps_layout
      it_toolbar_excluding          = gt_exclude
    CHANGING
      it_outtab                     = pt_table[]
      it_fieldcatalog               = pt_fieldcat
    EXCEPTIONS
      invalid_parameter_combination = 1
      program_error                 = 2
      too_many_lines                = 3
      OTHERS                        = 4.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  REFRESH_TABLE_DISPLAY
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_G_ALVGRID_300  text
*----------------------------------------------------------------------*
FORM refresh_table_display  USING p_alvgrid
                            TYPE REF TO cl_gui_alv_grid.
  gs_stable-row = 'X'.
  gs_stable-col = 'X'.

  CALL METHOD p_alvgrid->refresh_table_display
    EXPORTING
      i_soft_refresh = 'X'
      is_stable      = gs_stable     "현재 입력한 그대로 refresh
    EXCEPTIONS
      finished       = 1
      OTHERS         = 2.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  PREPARE_FIELD_CATALOG
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM prepare_field_catalog.

  CLEAR: gt_fieldcat, gt_fieldcat.

  IF ra_netp = 'X'.
    IF ra_2000 EQ 'X'.
      PERFORM fill_field_catalogs
        TABLES gt_fieldcat
         USING : 'S'  'FIELDNAME'    'ZTYPE_TXT',
                 ' '  'COLTEXT'      '품목(등급)',
                 'E'  'OUTPUTLEN'    '8',

                 'S'  'FIELDNAME'    'DANGA_2000_BF',
                 ' '  'COLTEXT'      '종전단가_포항',
                 ' '  'CURRENCY'     'KRW',
                 'E'  'OUTPUTLEN'    '13',

                 'S'  'FIELDNAME'    'DANGA_2000',
                 ' '  'COLTEXT'      '신규단가_포항',
                 ' '  'CURRENCY'     'KRW',
                 'E'  'OUTPUTLEN'    '13',

                 'S'  'FIELDNAME'    'DANGA_2000_GA',
                 ' '  'COLTEXT'      '종전대비_포항',
                 ' '  'CURRENCY'     'KRW',
                 'E'  'OUTPUTLEN'    '13',

                 'S'  'FIELDNAME'    'DANGA_3000',
                 ' '  'COLTEXT'      '현재단가_인천(기준단가)',
                 ' '  'CURRENCY'     'KRW',
                 'E'  'OUTPUTLEN'    '23',

                 'S'  'FIELDNAME'    'DANGA_3000_GA',
                 ' '  'COLTEXT'      '인천대비(기준단가 대비)',
                 ' '  'CURRENCY'     'KRW',
                 'E'  'OUTPUTLEN'    '23',

                  'S'  'FIELDNAME'    'DATAB',              "241209_추가
                ' '  'COLTEXT'      '유효시작일',
                'E'  'OUTPUTLEN'    '12'.


    ELSEIF ra_3000 EQ 'X'.
      PERFORM fill_field_catalogs
        TABLES gt_fieldcat
         USING : 'S'  'FIELDNAME'    'ZTYPE_TXT',
                 ' '  'COLTEXT'      '품목(등급)',
                 'E'  'OUTPUTLEN'    '8',

                 'S'  'FIELDNAME'    'DANGA_3000_BF',
                 ' '  'COLTEXT'      '종전단가_인천',
                 ' '  'CURRENCY'     'KRW',
                 'E'  'OUTPUTLEN'    '13',

                 'S'  'FIELDNAME'    'DANGA_3000',
                 ' '  'COLTEXT'      '신규단가_인천(기준단가)',
                 ' '  'CURRENCY'     'KRW',
                 'E'  'OUTPUTLEN'    '23',

                 'S'  'FIELDNAME'    'DANGA_3000_GA',
                 ' '  'COLTEXT'      '종전대비_인천',
                 ' '  'CURRENCY'     'KRW',
                 'E'  'OUTPUTLEN'    '13',

                 'S'  'FIELDNAME'    'DANGA_2000',
                 ' '  'COLTEXT'      '현재단가_포항',
                 ' '  'CURRENCY'     'KRW',
                 'E'  'OUTPUTLEN'    '13',

                 'S'  'FIELDNAME'    'DANGA_2000_GA',
                 ' '  'COLTEXT'      '포항대비',
                 ' '  'CURRENCY'     'KRW',
                 'E'  'OUTPUTLEN'    '13',

                'S'  'FIELDNAME'    'DATAB',                "241209_추가
                ' '  'COLTEXT'      '유효시작일',
                'E'  'OUTPUTLEN'    '12'.

    ENDIF.

  ELSEIF ra_midm = 'X'.    "계약구매(단가)
    PERFORM fill_field_catalogs
       TABLES gt_fieldcat
        USING :

                'S'  'FIELDNAME'    'NAME1',
                ' '  'COLTEXT'      '공급업체',
*                ' '  'EMPHASIZE'    'C410',
                'E'  'OUTPUTLEN'    '8',

                'S'  'FIELDNAME'    'NAME2',
                ' '  'COLTEXT'      '실공급업체',
                'E'  'OUTPUTLEN'    '8',

                'S'  'FIELDNAME'    'DATAB',
                ' '  'COLTEXT'      '유효시작일',
                'E'  'OUTPUTLEN'    '12',

                'S'  'FIELDNAME'    'DATAI',
                ' '  'COLTEXT'      '유효종료일',
                'E'  'OUTPUTLEN'    '12',

                'S'  'FIELDNAME'    'ZLVUSE_TXT',
                ' '  'COLTEXT'      '등급사용유형',
                'E'  'OUTPUTLEN'    '8',

                'S'  'FIELDNAME'    'ZLEVEL_TXT',
                ' '  'COLTEXT'      '적용등급',
                'E'  'OUTPUTLEN'    '12',

                'S'  'FIELDNAME'    'ZGRUSE_TXT',
                ' '  'COLTEXT'      '수량사용유형',
                'E'  'OUTPUTLEN'    '8',

                'S'  'FIELDNAME'    'BMENGE',
                ' '  'COLTEXT'      '수량',
                ' '  'QUANTITY'     'KG',
                'E'  'OUTPUTLEN'    '16',

                'S'  'FIELDNAME'    'ZRATE_FR',
                ' '  'COLTEXT'      '목표율From',
                'E'  'OUTPUTLEN'    '16',

                'S'  'FIELDNAME'    'ZRATE_TO',
                ' '  'COLTEXT'      '목표율To',
                'E'  'OUTPUTLEN'    '16',

                                "240717_절단방법 추가
                'S'  'FIELDNAME'    'ZCUT_TYPE_TXT',        "240716
                ' '  'COLTEXT'      '절단방법',
                'E'  'OUTPUTLEN'    '10',

                'S'  'FIELDNAME'    'ZULDPNM',
                ' '  'COLTEXT'      '상차지명1',
                'E'  'OUTPUTLEN'    '40',

                'S'  'FIELDNAME'    'ZULDPNM2',
                ' '  'COLTEXT'      '상차지명2',
                'E'  'OUTPUTLEN'    '40',

                'S'  'FIELDNAME'    'ZULDPNM3',
                ' '  'COLTEXT'      '상차지명3',
                'E'  'OUTPUTLEN'    '40',

                'S'  'FIELDNAME'    'ZULDPNM4',
                ' '  'COLTEXT'      '상차지명4',
                'E'  'OUTPUTLEN'    '40',

                'S'  'FIELDNAME'    'ZULDPNM5',
                ' '  'COLTEXT'      '상차지명5',
                'E'  'OUTPUTLEN'    '40',

                'S'  'FIELDNAME'    'ZULDPNM6',
                ' '  'COLTEXT'      '상차지명6',
                'E'  'OUTPUTLEN'    '40',

                'S'  'FIELDNAME'    'ZULDPNM7',
                ' '  'COLTEXT'      '상차지명7',
                'E'  'OUTPUTLEN'    '40',

                'S'  'FIELDNAME'    'ZULDPNM8',
                ' '  'COLTEXT'      '상차지명8',
                'E'  'OUTPUTLEN'    '40',

                'S'  'FIELDNAME'    'DANGA',
                ' '  'COLTEXT'      '기본단가',
*                            ' '  'NO_ZERO'      'X',
                ' '  'CURRENCY'   'KRW',
                'E'  'OUTPUTLEN'    '12',

                'S'  'FIELDNAME'    'DANGA_0233',
                ' '  'COLTEXT'      '계약단가',
                ' '  'CURRENCY'   'KRW',
                'E'  'OUTPUTLEN'    '12',

                'S'  'FIELDNAME'    'DANGA_SUM',
                ' '  'COLTEXT'      '계',
*                            ' '  'NO_ZERO'      'X',
                ' '  'CURRENCY'   'KRW',
*                            ' '  'DO_SUM'       'X',
                'E'  'OUTPUTLEN'    '12'.

  ELSEIF ra_cont = 'X'.
    PERFORM fill_field_catalogs
       TABLES gt_fieldcat
        USING :

                'S'  'FIELDNAME'    'NAME1',
                ' '  'COLTEXT'      '업체',
*                ' '  'EMPHASIZE'    'C410',
                'E'  'OUTPUTLEN'    '8',

                'S'  'FIELDNAME'    'NAME2',
                ' '  'COLTEXT'      '실공급업체',
                'E'  'OUTPUTLEN'    '8',

                'S'  'FIELDNAME'    'DATAB',
                ' '  'COLTEXT'      '유효시작일',
                'E'  'OUTPUTLEN'    '12',

                'S'  'FIELDNAME'    'DATAI',
                ' '  'COLTEXT'      '유효종료일',
                'E'  'OUTPUTLEN'    '12',

                'S'  'FIELDNAME'    'ZTYPE_TXT',
                ' '  'COLTEXT'      '검수등급',
                'E'  'OUTPUTLEN'    '10',

                'S'  'FIELDNAME'    'ZLEVEL_TXT',
                ' '  'COLTEXT'      '판정등급',
*                ' '  'NO_ZERO'      'X',
*                ' '  'QFIELDNAME'   'MEINS',
                'E'  'OUTPUTLEN'    '10',

                 'S'  'FIELDNAME'    'ZCUT_TYPE_TXT',       "240716
                ' '  'COLTEXT'      '절단방법',
*                ' '  'NO_ZERO'      'X',
*                ' '  'QFIELDNAME'   'MEINS',
                'E'  'OUTPUTLEN'    '10',

            "240109_계약량 MT단위로 표시 변경
                'S'  'FIELDNAME'    'ZMENGE',    "240110_이다미원복요청
**                'S'  'FIELDNAME'    'ZMENGE_MT',
                ' '  'COLTEXT'      '계약량',
                ' '  'QUANTITY'     'KG',
                'E'  'OUTPUTLEN'    '16',

                'S'  'FIELDNAME'    'DANGA',
*                ' '  'COLTEXT'      '기본단가',
                ' '  'COLTEXT'      '기본단가(원)',
*                ' '  'NO_ZERO'      'X',
                ' '  'CURRENCY'   'KRW',
                'E'  'OUTPUTLEN'    '12',

                'S'  'FIELDNAME'    'DANGA_CONT',
                ' '  'COLTEXT'      '계약',
                ' '  'CURRENCY'   'KRW',
                'E'  'OUTPUTLEN'    '12',

                'S'  'FIELDNAME'    'DANGA_SUM',
                ' '  'COLTEXT'      '계',
*                ' '  'NO_ZERO'      'X',
                ' '  'CURRENCY'   'KRW',
*                ' '  'DO_SUM'       'X',
                'E'  'OUTPUTLEN'    '12'.
*** 하치장 지원 및 기간목표달성 품의서는 신규로 이관.
*  ELSEIF ra_peri = 'X'.
*    PERFORM fill_field_catalogs
*       TABLES gt_fieldcat
*        USING :
*
*                'S'  'FIELDNAME'    'NAME1',
*                ' '  'COLTEXT'      '업체',
**                ' '  'EMPHASIZE'    'C410',
*                'E'  'OUTPUTLEN'    '8',
*
*                'S'  'FIELDNAME'    'NAME2',
*                ' '  'COLTEXT'      '실공급업체',
*                'E'  'OUTPUTLEN'    '8',
*
*                'S'  'FIELDNAME'    'DATAB',
*                ' '  'COLTEXT'      '유효시작일',
*                'E'  'OUTPUTLEN'    '12',
*
*                'S'  'FIELDNAME'    'DATAI',
*                ' '  'COLTEXT'      '유효종료일',
*                'E'  'OUTPUTLEN'    '12',
*
*                'S'  'FIELDNAME'    'ZLEVEL_TXT',
*                ' '  'COLTEXT'      '등급',
*                'E'  'OUTPUTLEN'    '10',
*
**                'S'  'FIELDNAME'    'ZLEVEL2_TXT',
**                ' '  'COLTEXT'      '등급',
**                'E'  'OUTPUTLEN'    '10',
**
**                'S'  'FIELDNAME'    'ZLEVEL3_TXT',
**                ' '  'COLTEXT'      '등급',
**                'E'  'OUTPUTLEN'    '10',
**
**                'S'  'FIELDNAME'    'ZLEVEL4_TXT',
**                ' '  'COLTEXT'      '등급',
**                'E'  'OUTPUTLEN'    '10',
**
**                'S'  'FIELDNAME'    'ZLEVEL5_TXT',
**                ' '  'COLTEXT'      '등급',
**                'E'  'OUTPUTLEN'    '10',
**
**                'S'  'FIELDNAME'    'ZLEVEL6_TXT',
**                ' '  'COLTEXT'      '등급',
**                'E'  'OUTPUTLEN'    '10',
**
**                'S'  'FIELDNAME'    'ZLEVEL7_TXT',
**                ' '  'COLTEXT'      '등급',
**                'E'  'OUTPUTLEN'    '10',
*
*                'S'  'FIELDNAME'    'BMENGE',
*                ' '  'COLTEXT'      '제한수량',
*                ' '  'QUANTITY'     'KG',
*                'E'  'OUTPUTLEN'    '16',
*
*                'S'  'FIELDNAME'    'DANGA',
*                ' '  'COLTEXT'      '기본단가',
**                ' '  'NO_ZERO'      'X',
*                ' '  'CURRENCY'   'KRW',
*                'E'  'OUTPUTLEN'    '12',
*
*                'S'  'FIELDNAME'    'DANGA_0233',
*                ' '  'COLTEXT'      '기간목표',
*                ' '  'CURRENCY'   'KRW',
*                'E'  'OUTPUTLEN'    '12',
*
*                'S'  'FIELDNAME'    'DANGA_SUM',
*                ' '  'COLTEXT'      '계',
**                ' '  'NO_ZERO'      'X',
*                ' '  'CURRENCY'   'KRW',
**                ' '  'DO_SUM'       'X',
*                'E'  'OUTPUTLEN'    '12'.
*
*  ELSEIF ra_road = 'X'.
*    PERFORM fill_field_catalogs
*       TABLES gt_fieldcat
*        USING :
*
*                'S'  'FIELDNAME'    'NAME1',
*                ' '  'COLTEXT'      '업체',
**                ' '  'EMPHASIZE'    'C410',
*                'E'  'OUTPUTLEN'    '8',
*
*                'S'  'FIELDNAME'    'DATAB',
*                ' '  'COLTEXT'      '유효시작일',
*                'E'  'OUTPUTLEN'    '12',
*
*                'S'  'FIELDNAME'    'DATAI',
*                ' '  'COLTEXT'      '유효종료일',
*                'E'  'OUTPUTLEN'    '12',
*
*                'S'  'FIELDNAME'    'ZLEVEL_TXT',
*                ' '  'COLTEXT'      '등급',
*                'E'  'OUTPUTLEN'    '10',
*
*                'S'  'FIELDNAME'    'DANGA',
*                ' '  'COLTEXT'      '지급단가',
**                ' '  'NO_ZERO'      'X',
*                ' '  'CURRENCY'   'KRW',
*                'E'  'OUTPUTLEN'    '12'.
*** 하치장 지원 및 기간목표달성 품의서는 신규로 이관.
  ELSEIF ra_qual = 'X'.
    PERFORM fill_field_catalogs
       TABLES gt_fieldcat
        USING :

                'S'  'FIELDNAME'    'NAME1',
                ' '  'COLTEXT'      '업체',
*                ' '  'EMPHASIZE'    'C410',
                'E'  'OUTPUTLEN'    '8',

                'S'  'FIELDNAME'    'DATAB',
                ' '  'COLTEXT'      '유효시작일',
                'E'  'OUTPUTLEN'    '12',

                'S'  'FIELDNAME'    'DATAI',
                ' '  'COLTEXT'      '유효종료일',
                'E'  'OUTPUTLEN'    '12',

                'S'  'FIELDNAME'    'ZLEVEL_TXT',
                ' '  'COLTEXT'      '등급',
                'E'  'OUTPUTLEN'    '10',

                'S'  'FIELDNAME'    'ZMWGT',
                ' '  'COLTEXT'      '감량',
                ' '  'QUANTITY'     'KG',
                'E'  'OUTPUTLEN'    '16',

                'S'  'FIELDNAME'    'DANGA',
                ' '  'COLTEXT'      '지급단가',
*                ' '  'NO_ZERO'      'X',
                ' '  'CURRENCY'   'KRW',
                'E'  'OUTPUTLEN'    '12'.

  ELSEIF ra_day = 'X'.
    PERFORM fill_field_catalogs
       TABLES gt_fieldcat
        USING :

                'S'  'FIELDNAME'    'NAME1',
                ' '  'COLTEXT'      '업체',
*                ' '  'EMPHASIZE'    'C410',
                'E'  'OUTPUTLEN'    '8',

                'S'  'FIELDNAME'    'ZTERM_TXT',
                ' '  'COLTEXT'      '지급조건',
                'E'  'OUTPUTLEN'    '12',

                'S'  'FIELDNAME'    'MENGE',
                ' '  'COLTEXT'      '적용수량',
                ' '  'QUANTITY'     'KG',
                'E'  'OUTPUTLEN'    '16',

                'S'  'FIELDNAME'    'DANGA_BILL',
                ' '  'COLTEXT'      '지급단가',
                ' '  'CURRENCY'   'KRW',
                'E'  'OUTPUTLEN'    '12',

                'S'  'FIELDNAME'    'DMBTR',
                ' '  'COLTEXT'      '금액',
                ' '  'CURRENCY'   'KRW',
                'E'  'OUTPUTLEN'    '16',

                'S'  'FIELDNAME'    'WMWST1',
                ' '  'COLTEXT'      '부가세',
                ' '  'CURRENCY'   'KRW',
                'E'  'OUTPUTLEN'    '16',

                'S'  'FIELDNAME'    'RMWWR',
                ' '  'COLTEXT'      '총 금액(계)',
*                ' '  'NO_ZERO'      'X',
                ' '  'CURRENCY'   'KRW',
                'E'  'OUTPUTLEN'    '16'.

  ELSEIF ra_mon = 'X'.
    PERFORM fill_field_catalogs
       TABLES gt_fieldcat
        USING :

                'S'  'FIELDNAME'    'NAME1',
                ' '  'COLTEXT'      '업체',
*                ' '  'EMPHASIZE'    'C410',
                'E'  'OUTPUTLEN'    '8',

                'S'  'FIELDNAME'    'INTI_TXT',
                ' '  'COLTEXT'      '적용Int.',
                'E'  'OUTPUTLEN'    '12',

                'S'  'FIELDNAME'    'ZLEVEL_TXT',
                ' '  'COLTEXT'      '적용등급',
                'E'  'OUTPUTLEN'    '12',

                'S'  'FIELDNAME'    'ZTERM_TXT',
                ' '  'COLTEXT'      '지급조건',
                'E'  'OUTPUTLEN'    '12',

                'S'  'FIELDNAME'    'MENGE',
                ' '  'COLTEXT'      '적용수량',
                ' '  'QUANTITY'     'KG',
                'E'  'OUTPUTLEN'    '16',

                'S'  'FIELDNAME'    'DANGA_BILL',
                ' '  'COLTEXT'      '지급단가',
                ' '  'CURRENCY'   'KRW',
                'E'  'OUTPUTLEN'    '12',

                'S'  'FIELDNAME'    'DMBTR',
                ' '  'COLTEXT'      '금액',
                ' '  'CURRENCY'   'KRW',
                'E'  'OUTPUTLEN'    '16',

                'S'  'FIELDNAME'    'WMWST1',
                ' '  'COLTEXT'      '부가세',
                ' '  'CURRENCY'   'KRW',
                'E'  'OUTPUTLEN'    '16',

                'S'  'FIELDNAME'    'RMWWR',
                ' '  'COLTEXT'      '총 금액(계)',
*                ' '  'NO_ZERO'      'X',
                ' '  'CURRENCY'   'KRW',
                'E'  'OUTPUTLEN'    '16'.

  ELSEIF ra_comp = 'X'  OR "지역단가2  기존 경합지역 구매단가
         ra_mng  = 'X'  OR "월수량달성.
         ra_peri = 'X'  OR "기간목표.
         ra_term = 'X'  OR "기간목표2.
         ra_fina = 'X'.    "금융비용=>명칭변경(기간목표3)
    PERFORM fill_field_catalogs
       TABLES gt_fieldcat
        USING :

                'S'  'FIELDNAME'    'NAME1',
                ' '  'COLTEXT'      '공급업체',
*                ' '  'EMPHASIZE'    'C410',
                'E'  'OUTPUTLEN'    '8',

                'S'  'FIELDNAME'    'NAME2',
                ' '  'COLTEXT'      '실공급업체',
                'E'  'OUTPUTLEN'    '8',

                'S'  'FIELDNAME'    'DATAB',
                ' '  'COLTEXT'      '유효시작일',
                'E'  'OUTPUTLEN'    '12',

                'S'  'FIELDNAME'    'DATAI',
                ' '  'COLTEXT'      '유효종료일',
                'E'  'OUTPUTLEN'    '12',

                'S'  'FIELDNAME'    'ZLVUSE_TXT',
                ' '  'COLTEXT'      '등급사용유형',
                'E'  'OUTPUTLEN'    '8',

                'S'  'FIELDNAME'    'ZLEVEL_TXT',
                ' '  'COLTEXT'      '등급',
                'E'  'OUTPUTLEN'    '10',

                'S'  'FIELDNAME'    'ZGRUSE_TXT',
                ' '  'COLTEXT'      '수량사용유형',
                'E'  'OUTPUTLEN'    '8',

                'S'  'FIELDNAME'    'ZEXLIFNR1_NM', "230921_누적량제외실공급사
                 ' '  'COLTEXT'      '누적량제외실업체1',
*                ' '  'EMPHASIZE'    'C410',
                'E'  'OUTPUTLEN'    '8',

                'S'  'FIELDNAME'    'BMENGE',
                ' '  'COLTEXT'      '수량',
                ' '  'QUANTITY'     'KG',
                'E'  'OUTPUTLEN'    '16',

                  'S'  'FIELDNAME'    'DANGA',
                  ' '  'COLTEXT'      '기본단가',
*                ' '  'NO_ZERO'      'X',
                  ' '  'CURRENCY'   'KRW',
                  'E'  'OUTPUTLEN'    '12'.


    IF ra_mng NE 'X'.
      PERFORM fill_field_catalogs
           TABLES gt_fieldcat
            USING :
            'S'  'FIELDNAME'    'DANGA_0233',
            ' '  'COLTEXT'      '단가',
            ' '  'CURRENCY'   'KRW',
            'E'  'OUTPUTLEN'    '12'.
    ELSE.
      PERFORM fill_field_catalogs
          TABLES gt_fieldcat
          USING :
          'S'  'FIELDNAME'    'DANGA_0233',
          ' '  'COLTEXT'      '단가',
*              ' '  'CURRENCY'   'KRW',
          ' '  'CURRENCY'   'USD',
          'E'  'OUTPUTLEN'    '12'.
    ENDIF.

    IF ra_mng NE 'X'.
      PERFORM fill_field_catalogs
         TABLES gt_fieldcat
          USING :
          'S'  'FIELDNAME'    'DANGA_SUM',
          ' '  'COLTEXT'      '계',
*                    ' '  'NO_ZERO'      'X',
          ' '  'CURRENCY'   'KRW',
*                    ' '  'DO_SUM'       'X',
          'E'  'OUTPUTLEN'    '12'.
    ELSE.
      PERFORM fill_field_catalogs
          TABLES gt_fieldcat
           USING :
           'S'  'FIELDNAME'    'DANGA_SUM',
           ' '  'COLTEXT'      '계',
*                    ' '  'NO_ZERO'      'X',
*          ' '  'CURRENCY'   'KRW',
           ' '  'CURRENCY'   'USD',
*                    ' '  'DO_SUM'       'X',
           'E'  'OUTPUTLEN'    '12'.
    ENDIF.

    IF ra_comp = 'X'.                            "지역단가2(시도명, 시군구명 추가)
      PERFORM fill_field_catalogs
        TABLES gt_fieldcat
         USING :
        'S'  'FIELDNAME'    'ZSDNM',
        ' '  'COLTEXT'      '시도명',
        'E'  'OUTPUTLEN'    '40',

        'S'  'FIELDNAME'    'ZSGGNM',
        ' '  'COLTEXT'      '시군구명',
        'E'  'OUTPUTLEN'    '40'.
    ENDIF.

    IF ra_mng = 'X'.                            "월수량달성_추가(Cross납품지시자)_25909
      PERFORM fill_field_catalogs
        TABLES gt_fieldcat
         USING :
            'S'  'FIELDNAME'    'ZCRSSFG',
            ' '  'COLTEXT'      'Cross납품',
            ' '  'CHECKBOX'     'X',
            'E'  'OUTPUTLEN'    '10'.
    ENDIF.




  ELSEIF ra_stra = 'X'.
    PERFORM fill_field_catalogs
       TABLES gt_fieldcat
        USING :

                'S'  'FIELDNAME'    'NAME1',
                ' '  'COLTEXT'      '공급업체',
*                ' '  'EMPHASIZE'    'C410',
                'E'  'OUTPUTLEN'    '8',

                'S'  'FIELDNAME'    'LOCK_IN',
                ' '  'COLTEXT'      '전략구매 레벨',
                ' '  'JUST'         'C',
                'E'  'OUTPUTLEN'    '8',

                'S'  'FIELDNAME'    'LV_TXT',
                ' '  'COLTEXT'      '레벨명',
                'E'  'OUTPUTLEN'    '10',

                'S'  'FIELDNAME'    'DATAB',
                ' '  'COLTEXT'      '유효시작일',
                'E'  'OUTPUTLEN'    '12',

                'S'  'FIELDNAME'    'DATAI',
                ' '  'COLTEXT'      '유효종료일',
                'E'  'OUTPUTLEN'    '12',

                'S'  'FIELDNAME'    'ZLVUSE_TXT',
                ' '  'COLTEXT'      '등급사용유형',
                'E'  'OUTPUTLEN'    '8',

                'S'  'FIELDNAME'    'ZLEVEL_TXT',
                ' '  'COLTEXT'      '등급',
                'E'  'OUTPUTLEN'    '10',

                'S'  'FIELDNAME'    'ZGRUSE_TXT',
                ' '  'COLTEXT'      '수량사용유형',
                'E'  'OUTPUTLEN'    '8',

                'S'  'FIELDNAME'    'BMENGE',
                ' '  'COLTEXT'      '수량',
                ' '  'QUANTITY'     'KG',
                'E'  'OUTPUTLEN'    '16',

                'S'  'FIELDNAME'    'DANGA',
                ' '  'COLTEXT'      '기본단가',
*                ' '  'NO_ZERO'      'X',
                ' '  'CURRENCY'   'KRW',
                'E'  'OUTPUTLEN'    '12',

                'S'  'FIELDNAME'    'DANGA_0233',
                ' '  'COLTEXT'      '단가',
                ' '  'CURRENCY'   'KRW',
                'E'  'OUTPUTLEN'    '12',

                'S'  'FIELDNAME'    'DANGA_SUM',
                ' '  'COLTEXT'      '계',
*                ' '  'NO_ZERO'      'X',
                ' '  'CURRENCY'   'KRW',
*                ' '  'DO_SUM'       'X',
                'E'  'OUTPUTLEN'    '12'.

  ELSEIF ra_road = 'X' OR    "하치장.
         ra_prom = 'X'.      "하치장 가공 육성비
    PERFORM fill_field_catalogs
       TABLES gt_fieldcat
        USING :

                'S'  'FIELDNAME'    'NAME1',
                ' '  'COLTEXT'      '공급업체',
*                ' '  'EMPHASIZE'    'C410',
                'E'  'OUTPUTLEN'    '8',

                'S'  'FIELDNAME'    'NAME2',
                ' '  'COLTEXT'      '실공급업체',
                'E'  'OUTPUTLEN'    '8',

                'S'  'FIELDNAME'    'DATAB',
                ' '  'COLTEXT'      '유효시작일',
                'E'  'OUTPUTLEN'    '12',

                'S'  'FIELDNAME'    'DATAI',
                ' '  'COLTEXT'      '유효종료일',
                'E'  'OUTPUTLEN'    '12',

                'S'  'FIELDNAME'    'ZLVUSE_TXT',
                ' '  'COLTEXT'      '등급사용유형',
                'E'  'OUTPUTLEN'    '8',

                'S'  'FIELDNAME'    'ZLEVEL_TXT',
                ' '  'COLTEXT'      '등급',
                'E'  'OUTPUTLEN'    '10',

                'S'  'FIELDNAME'    'ZGRUSE_TXT',
                ' '  'COLTEXT'      '수량사용유형',
                'E'  'OUTPUTLEN'    '8',

                'S'  'FIELDNAME'    'BMENGE',
                ' '  'COLTEXT'      '수량',
                ' '  'QUANTITY'     'KG',
                'E'  'OUTPUTLEN'    '16',

            'S'  'FIELDNAME'    'ZULDPNM',
            ' '  'COLTEXT'      '상차지명1',
            'E'  'OUTPUTLEN'    '40',

            'S'  'FIELDNAME'    'ZULDPNM2',
            ' '  'COLTEXT'      '상차지명2',
            'E'  'OUTPUTLEN'    '40',

            'S'  'FIELDNAME'    'ZULDPNM3',
            ' '  'COLTEXT'      '상차지명3',
            'E'  'OUTPUTLEN'    '40',

            'S'  'FIELDNAME'    'ZULDPNM4',
            ' '  'COLTEXT'      '상차지명4',
            'E'  'OUTPUTLEN'    '40',

            'S'  'FIELDNAME'    'ZULDPNM5',
            ' '  'COLTEXT'      '상차지명5',
            'E'  'OUTPUTLEN'    '40',

                        'S'  'FIELDNAME'    'ZULDPNM6',
            ' '  'COLTEXT'      '상차지명6',
            'E'  'OUTPUTLEN'    '40',

                        'S'  'FIELDNAME'    'ZULDPNM7',
            ' '  'COLTEXT'      '상차지명7',
            'E'  'OUTPUTLEN'    '40',

                        'S'  'FIELDNAME'    'ZULDPNM8',
            ' '  'COLTEXT'      '상차지명8',
            'E'  'OUTPUTLEN'    '40',

                'S'  'FIELDNAME'    'DANGA',
                ' '  'COLTEXT'      '기본단가',
*                ' '  'NO_ZERO'      'X',
                ' '  'CURRENCY'   'KRW',
                'E'  'OUTPUTLEN'    '12',

                'S'  'FIELDNAME'    'DANGA_0233',
                ' '  'COLTEXT'      '단가',
                ' '  'CURRENCY'   'KRW',
                'E'  'OUTPUTLEN'    '12',

                'S'  'FIELDNAME'    'DANGA_SUM',
                ' '  'COLTEXT'      '계',
*                ' '  'NO_ZERO'      'X',
                ' '  'CURRENCY'   'KRW',
*                ' '  'DO_SUM'       'X',
                'E'  'OUTPUTLEN'    '12'.

  ELSEIF ra_achi = 'X' OR  "육성 증대달성 " 기존 납품계획 달성
         ra_dura = 'X' OR  "납품지속기여
         ra_regi = 'X' OR  "지역단가 적용
         ra_rtfg = 'X' OR  "품질단가.                 "2006
         ra_serv = 'X'.    "납품지속기여(주간)
    PERFORM fill_field_catalogs
       TABLES gt_fieldcat
        USING :

                'S'  'FIELDNAME'    'NAME1',
                ' '  'COLTEXT'      '공급업체',
*                ' '  'EMPHASIZE'    'C410',
                'E'  'OUTPUTLEN'    '8',

                'S'  'FIELDNAME'    'NAME2',
                ' '  'COLTEXT'      '실공급업체',
                'E'  'OUTPUTLEN'    '8',

                'S'  'FIELDNAME'    'DATAB',
                ' '  'COLTEXT'      '유효시작일',
                'E'  'OUTPUTLEN'    '12',

                'S'  'FIELDNAME'    'DATAI',
                ' '  'COLTEXT'      '유효종료일',
                'E'  'OUTPUTLEN'    '12',

                'S'  'FIELDNAME'    'ZLVUSE_TXT',
                ' '  'COLTEXT'      '등급사용유형',
                'E'  'OUTPUTLEN'    '8',

                'S'  'FIELDNAME'    'ZLEVEL_TXT',
                ' '  'COLTEXT'      '등급',
                'E'  'OUTPUTLEN'    '10',

                'S'  'FIELDNAME'    'ZGRUSE_TXT',
                ' '  'COLTEXT'      '수량사용유형',
                'E'  'OUTPUTLEN'    '8'.

    IF ra_achi = 'X'.
      PERFORM fill_field_catalogs
       TABLES gt_fieldcat
        USING :
            'S'  'FIELDNAME'    'ZCRSSFG',
            ' '  'COLTEXT'      'Cross납품',
            ' '  'CHECKBOX'     'X',
            'E'  'OUTPUTLEN'    '10'.
    ENDIF.

    PERFORM fill_field_catalogs
     TABLES gt_fieldcat
      USING :
                'S'  'FIELDNAME'    'BMENGE',
                ' '  'COLTEXT'      '수량',
                ' '  'QUANTITY'     'KG',
                'E'  'OUTPUTLEN'    '16'.

    IF ra_achi = 'X'.
      PERFORM fill_field_catalogs
       TABLES gt_fieldcat
        USING :
            'S'  'FIELDNAME'    'ZOPTION1',
            ' '  'COLTEXT'      '달성률 From',
            'E'  'OUTPUTLEN'    '10',

            'S'  'FIELDNAME'    'ZOPTION2',
            ' '  'COLTEXT'      '달성률 To',
            'E'  'OUTPUTLEN'    '10',

            'S'  'FIELDNAME'    'BMENGE',
            ' '  'COLTEXT'      '목표량',
            'E'  'OUTPUTLEN'    '16'.

    ELSEIF ra_dura = 'X'.
      PERFORM fill_field_catalogs
       TABLES gt_fieldcat
        USING :
            'S'  'FIELDNAME'    'ZOPTION1',
            ' '  'COLTEXT'      '편차율 From',
            'E'  'OUTPUTLEN'    '10',

            'S'  'FIELDNAME'    'ZOPTION2',
            ' '  'COLTEXT'      '편차율 To',
            'E'  'OUTPUTLEN'    '10'.
    ELSEIF ra_regi = 'X'.
      PERFORM fill_field_catalogs
       TABLES gt_fieldcat
        USING :
            'S'  'FIELDNAME'    'ZSDNM',
            ' '  'COLTEXT'      '시도명',
            'E'  'OUTPUTLEN'    '40',

            'S'  'FIELDNAME'    'ZSGGNM',
            ' '  'COLTEXT'      '시군구명',
            'E'  'OUTPUTLEN'    '40'.
    ELSEIF ra_serv ='X'.
      PERFORM fill_field_catalogs
       TABLES gt_fieldcat
        USING :
            'S'  'FIELDNAME'    'ZOPTION1',
            ' '  'COLTEXT'      '입고일From',
            'E'  'OUTPUTLEN'    '10',

            'S'  'FIELDNAME'    'ZOPTION2',
            ' '  'COLTEXT'      '입고일To',
            'E'  'OUTPUTLEN'    '10',

            'S'  'FIELDNAME'    'ZOPTION3',
            ' '  'COLTEXT'      '입고율',
            'E'  'OUTPUTLEN'    '6',

           'S'  'FIELDNAME'    'ZCRSSFG',                   "250910
            ' '  'COLTEXT'      'Cross납품',
            ' '  'CHECKBOX'     'X',
            'E'  'OUTPUTLEN'    '10'.

    ELSEIF ra_rtfg = 'X'.
      PERFORM fill_field_catalogs
       TABLES gt_fieldcat
        USING :
            'S'  'FIELDNAME'    'ZOPTION1',
            ' '  'COLTEXT'      '감량량 From',
            'E'  'OUTPUTLEN'    '10',

            'S'  'FIELDNAME'    'ZOPTION2',
            ' '  'COLTEXT'      '감량량 To',
            'E'  'OUTPUTLEN'    '10',

            'S'  'FIELDNAME'    'RFTG',
            ' '  'COLTEXT'      '퇴송여부',
            'E'  'OUTPUTLEN'    '10'.


      DELETE gt_fieldcat WHERE fieldname = 'ZGRUSE_TXT'.  "수량사용유형

    ENDIF.
    IF ra_regi NE 'X'.
      PERFORM fill_field_catalogs
         TABLES gt_fieldcat
          USING :
                  'S'  'FIELDNAME'    'DANGA',
                  ' '  'COLTEXT'      '기본단가',
*                ' '  'NO_ZERO'      'X',
                  ' '  'CURRENCY'   'KRW',
                  'E'  'OUTPUTLEN'    '12'.

      IF ra_serv NE'X'.
        PERFORM fill_field_catalogs
               TABLES gt_fieldcat
                USING :
                  'S'  'FIELDNAME'    'DANGA_0233',
                  ' '  'COLTEXT'      '단가',
                  ' '  'CURRENCY'   'KRW',
                  'E'  'OUTPUTLEN'    '12',

                  'S'  'FIELDNAME'    'DANGA_SUM',
                  ' '  'COLTEXT'      '계',
*                ' '  'NO_ZERO'      'X',
                  ' '  'CURRENCY'   'KRW',
*                ' '  'DO_SUM'       'X',
                  'E'  'OUTPUTLEN'    '12'.
      ELSE.
        PERFORM fill_field_catalogs
            TABLES gt_fieldcat
             USING :
               'S'  'FIELDNAME'    'DANGA_0233',
               ' '  'COLTEXT'      '단가',
               ' '  'CURRENCY'   'USD',
               'E'  'OUTPUTLEN'    '12',
               'S'  'FIELDNAME'    'DANGA_SUM',

               ' '  'COLTEXT'      '계',
*                     ' '  'NO_ZERO'      'X',
               ' '  'CURRENCY'   'USD',
*                     ' '  'DO_SUM'       'X',
               'E'  'OUTPUTLEN'    '12'.
      ENDIF.


    ELSE.   "지역단가.
      PERFORM fill_field_catalogs
         TABLES gt_fieldcat
          USING :
                  'S'  'FIELDNAME'    'NAME_RG',
                  ' '  'COLTEXT'      '실공급업체2',
                  'E'  'OUTPUTLEN'    '40',

                  'S'  'FIELDNAME'    'DANGA',
                  ' '  'COLTEXT'      '기본단가',
*                ' '  'NO_ZERO'      'X',
                  ' '  'CURRENCY'   'KRW',
                  'E'  'OUTPUTLEN'    '12'.
    ENDIF.


  ELSEIF ra_reba = 'X'. "250806_지역단가 기준 추가
    PERFORM fill_field_catalogs
          TABLES gt_fieldcat
           USING :

                   'S'  'FIELDNAME'    'NAME1',
                   ' '  'COLTEXT'      '공급업체',
                   'E'  'OUTPUTLEN'    '8',

                   'S'  'FIELDNAME'    'NAME2',
                   ' '  'COLTEXT'      '실공급업체',
                   'E'  'OUTPUTLEN'    '8',

                   'S'  'FIELDNAME'    'DATAB',
                   ' '  'COLTEXT'      '유효시작일',
                   'E'  'OUTPUTLEN'    '12',

                   'S'  'FIELDNAME'    'DATAI',
                   ' '  'COLTEXT'      '유효종료일',
                   'E'  'OUTPUTLEN'    '12',

                   'S'  'FIELDNAME'    'ZSDNM',
                    ' '  'COLTEXT'      '시도명',
                    'E'  'OUTPUTLEN'    '40',

                    'S'  'FIELDNAME'    'DANGA',
                    ' '  'COLTEXT'      '평균단가',
                    ' '  'CURRENCY'      'KRW',
                    'E'  'OUTPUTLEN'    '12'.

  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  CREATE_CONT_GRID
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM create_cont_grid.

  DATA: lv_zscrdnp LIKE ztmm0243-zscrdnp.
  DATA: lv_where TYPE string.

  CLEAR: lv_zscrdnp, gt_0221, gt_0221[].

  IF pa_chk = 'X'.
    CONCATENATE 'zshpflg' ' NE ' ' '''' ' INTO lv_where.
  ELSE.
    CONCATENATE 'zshpflg' ' EQ ' ' '''' ' INTO lv_where.
  ENDIF.

  SELECT
    werks
    ebeln
    ebelp
    matnr
    lifnr1 AS lifnr
    lifnr2
    datab
    datbi AS datai
    zlevel AS ztype  "검수등급
    zgrade AS zlevel " 계약등급
    menge_i AS zmenge
    netpr
    zcut_type
   FROM ztmm0221
   INTO CORRESPONDING FIELDS OF TABLE gt_grid
   WHERE werks      EQ pa_werks
        AND datab   GE so_datab-low
        AND datbi   LE so_datab-high
        AND lifnr1  IN so_lifnr
        AND zgubun  EQ ''   "마감상태
        AND zeloek  EQ ''   "삭제상태
        AND zdrfst  EQ ''   "품의상태가 없는 것.
        AND (lv_where).   "해송은 리스트에서 제외

*** 상태 업데이트용 테이블에 우선 삽입.
  LOOP AT gt_grid.
    MOVE-CORRESPONDING gt_grid TO gt_0221.
    gt_0221-lifnr1 = gt_grid-lifnr.
    gt_0221-datbi = gt_grid-datai.
    gt_0221-zlevel = gt_grid-ztype.
    gt_0221-zgrade = gt_grid-zlevel.
*    gt_0221-menge_i = gt_grid-zmenge.
    gt_0221-menge_i = gt_grid-zmenge. "240109_MT으로 수정
    APPEND gt_0221.
    CLEAR gt_grid.
  ENDLOOP.

  SORT gt_grid BY lifnr lifnr2.

  LOOP AT gt_grid.

    IF lv_zscrdnp IS INITIAL.
      lv_zscrdnp = '00010'.
      gt_grid-zscrdnp = lv_zscrdnp.
    ELSE.
      lv_zscrdnp = lv_zscrdnp + 10.
      gt_grid-zscrdnp = lv_zscrdnp.
    ENDIF.

*** 실공급업체 이름.
    SELECT SINGLE name1
    FROM lfa1
    INTO gt_grid-name2
    WHERE lifnr EQ gt_grid-lifnr2.

*** 공급업체명.
    SELECT SINGLE name1
    FROM lfa1
    INTO gt_grid-name1
    WHERE lifnr EQ gt_grid-lifnr.

*** 판정등급코드명.
    SELECT SINGLE btext AS zlevel_txt
    FROM ztmm0014
    INTO gt_grid-zlevel_txt
    WHERE zlevel EQ gt_grid-zlevel
         AND matnr EQ gt_grid-matnr.

*** 검수등급코드명.
    SELECT SINGLE btext AS ztype_txt
    FROM ztmm0014
    INTO gt_grid-ztype_txt
    WHERE zlevel EQ gt_grid-ztype
         AND matnr EQ gt_grid-matnr.

***  절단방법명
    PERFORM get_ddtext USING gt_grid-zcut_type
              CHANGING gt_grid-zcut_type_txt.

*** 기본단가.
*** 검수등급의 단가 구해서 계약 단가와의 차이.
    IF pa_66 NE 'X' OR pa_66 EQ ''.
      SELECT SINGLE danga
      FROM ztmm0015
      INTO gt_grid-danga
      WHERE werks EQ pa_werks
          AND matnr EQ gt_grid-matnr
          AND zlevel EQ gt_grid-ztype
          AND lvorm EQ ''
          AND datab EQ ( SELECT MAX( datab )
                                   FROM ztmm0015
                                   WHERE werks = pa_werks
                                        AND matnr EQ gt_grid-matnr
                                        AND zlevel EQ gt_grid-ztype
                                        AND lvorm EQ ''
                                        AND datab <= gt_grid-datab
                                        AND datai >= gt_grid-datai ).
*                                      AND datab <= sy-datum ).
    ELSE.
      SELECT SINGLE danga
      FROM ztmm0015
      INTO gt_grid-danga
      WHERE werks EQ pa_werks
          AND matnr EQ gt_grid-matnr
          AND zlevel EQ gt_grid-ztype
          AND lvorm EQ ''
          AND datab EQ ( SELECT MAX( datab )
                                   FROM ztmm0015
                                   WHERE werks = pa_werks
                                        AND matnr EQ gt_grid-matnr
                                        AND zlevel EQ gt_grid-ztype
                                        AND lvorm EQ ''
                                        AND datab <= gt_grid-datab
*                                        AND datai >= gt_grid-datai ).
                                       AND datab <= sy-datum ).
    ENDIF.

*** ZTMM0221 계약에서 가져온 계약단가 - 검수등급 Table 단가
    gt_grid-danga_cont = gt_grid-netpr - gt_grid-danga.
    gt_grid-danga_sum = gt_grid-netpr.

    "240109_계약수량 MT 추가
    gt_grid-zmenge_mt = gt_grid-zmenge / 1000.

    MODIFY  gt_grid.
    CLEAR gt_grid.
  ENDLOOP.
  CLEAR lv_zscrdnp.


ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  FILL_FIELD_CATALOGS
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_GT_FIELDCAT  text
*      -->P_3179   text
*      -->P_3180   text
*      -->P_3181   text
*----------------------------------------------------------------------*
FORM fill_field_catalogs  TABLES pt_fieldcat TYPE lvc_t_fcat
                           USING pv_gub
                                 pv_fname
                                 pv_value.
  DATA lv_fname(40).
  FIELD-SYMBOLS <fs> TYPE any.

*& 'S' -> Structure에 필드 속성 값 Setting을 Start 시점
*& 'E' -> Structure의 내용을 필드 카타로그 테이블에 저장 시점
  IF pv_gub EQ 'S'.
    CLEAR gs_fieldcat.
  ENDIF.

*& 출력될 Field 속성을 정의해서 필드 카타로그 테이블에 저장
  CONCATENATE 'GS_FIELDCAT-' pv_fname INTO lv_fname.

  ASSIGN (lv_fname) TO <fs>.
  <fs> = pv_value.

  IF pv_gub EQ 'E'.
    APPEND gs_fieldcat TO pt_fieldcat.
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  CHECK_DATA
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_RESULT  text
*----------------------------------------------------------------------*
FORM check_data CHANGING p_message.
  IF ra_cont = 'X' OR ra_peri = 'X' OR ra_road = 'X' OR ra_qual = 'X'
     OR ra_comp ='X' OR ra_stra = 'X' OR ra_achi = 'X' OR ra_dura = 'X'
     OR ra_prom = 'X' OR ra_serv = 'X'  OR ra_term = 'X'.
    IF gt_main-main_txt IS INITIAL.
      p_message = '품의 개괄 내용을 입력해주십시오.'.
    ENDIF.

    IF gt_main-title_txt IS INITIAL.
      p_message = '제목을 입력해주십시오.'.
    ENDIF.

    IF gt_main-purps_txt1 IS INITIAL.
      p_message = '목적을 입력해주십시오.'.
    ENDIF.

    IF gt_main-cond_txt IS INITIAL.
      p_message = '결제조건을 입력해주십시오.'.
    ENDIF.
  ELSEIF ra_netp = 'X'.
    IF gt_main-purps_txt1 IS INITIAL.
      p_message = '단가 조정 내역을 입력해주십시오.'.
      EXIT.
    ENDIF.

    IF gt_main-period_txt IS INITIAL.
      p_message = '단가 조정 시행일자 입력해주십시오.'.
    ENDIF.

    IF gt_main-payed_txt IS INITIAL.
      p_message = '단가 조정 사항을 입력해주십시오.'.
    ENDIF.

    IF gt_main-cond_txt IS INITIAL.
      p_message = '결제조건을 입력해주십시오.'.
    ENDIF.
  ELSEIF ra_day = 'X' OR ra_mon = 'X'.
    IF gt_main-title_txt IS INITIAL.
      p_message = '제목을 입력해주십시오.'.
    ENDIF.

    IF gt_main-vendor_txt IS INITIAL.
      p_message = '공급업체를 입력해주십시오.'.
    ENDIF.

*    IF gt_main-period_txt IS INITIAL.
*      p_message = '입고 기간을 입력해주십시오.'.
*    ENDIF.

    IF gt_main-budat_low IS INITIAL.
      p_message = '입고기간을 입력해주십시오.'.
    ENDIF.

    IF gt_main-budat_high IS INITIAL.
      p_message = '입고기간을 입력해주십시오.'.
    ENDIF.

    IF gt_main-payed_txt IS INITIAL.
      p_message = '지급일을 입력해주십시오.'.
    ENDIF.

    IF gt_main-charge_txt IS INITIAL.
      p_message = '총금액을 입력해주십시오.'.
    ENDIF.
  ENDIF.


ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  RELEASE_PROCESS
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM release_process USING p_comp.

  DATA: p_id  TYPE string,
        p_out TYPE string.
  DATA gt_zthr0026 LIKE zthr0026 OCCURS 0 WITH HEADER LINE.
  DATA gt_zthr0027 LIKE zthr0027 OCCURS 0 WITH HEADER LINE.
  DATA gt_zthr0029 LIKE zthr0029 OCCURS 0 WITH HEADER LINE.
*       결재선
  DATA : lv_seqno    TYPE n,
         lv_zpnr1(8) TYPE n,
         lv_zpnr2(8) TYPE n,
         lv_zpnr3(8) TYPE n,
         lv_zpnr4(8) TYPE n,
         lv_zpnr5(8) TYPE n.
  DATA: lv_name         TYPE pa0001-ename,
        l_pernr         LIKE pa0001-pernr,
        lv_approvermail LIKE pa0105-usrid_long.
  DATA: lv_title(100) TYPE c.
  DATA: lv_docty LIKE zthr0026-docty.
  DATA: lv_suc(100) TYPE c.
  DATA: lv_stp(1) TYPE c.

  DATA: BEGIN OF lt_ztmm4333 OCCURS 0,
          docty LIKE ztmm4333-docty,
          werks LIKE ztmm4333-werks,
          sabun LIKE ztmm4333-sabun,
        END OF lt_ztmm4333.

  CLEAR : lv_seqno, gt_zthr0027, gt_zthr0027[], lv_zpnr1, lv_zpnr2,
          lv_zpnr3, lv_zpnr4, lv_zpnr5, gv_answer.

  CLEAR g_docid.

  IF gt_ztmm0242[] IS INITIAL OR gt_ztmm0243[] IS INITIAL.
    MESSAGE e000 WITH '상신 데이터 생성 에러! 운영자에게 확인 요청하세요.'.
  ELSE.
    CONCATENATE '(' gv_zscrdno ')품의 결재' INTO lv_title.

*** 품의서 별 결재 유형
    IF ra_netp = 'X'.
      lv_docty = 'H130'.
    ELSEIF ra_cont = 'X'.
      lv_docty = 'H140'.
    ELSEIF ra_peri = 'X'.
      lv_docty = 'H250'.
*      lv_docty = 'H150'.  "구 기간목표,
    ELSEIF ra_road = 'X'.
      lv_docty = 'H260'.
*      lv_docty = 'H160'.  "구 하치장.
    ELSEIF ra_qual = 'X'.
      lv_docty = 'H170'.
    ELSEIF ra_day = 'X'.
      lv_docty = 'H180'.
    ELSEIF ra_mon = 'X'.
      lv_docty = 'H190'.
    ELSEIF ra_comp = 'X'.
      lv_docty = 'H200'.
    ELSEIF ra_stra = 'X'.
      lv_docty = 'H210'.
    ELSEIF ra_achi = 'X'.
      lv_docty = 'H220'.
    ELSEIF ra_dura = 'X'.
      lv_docty = 'H230'.
    ELSEIF ra_regi = 'X'.
      lv_docty = 'H240'.
    ELSEIF ra_mng = 'X'.
      lv_docty = 'H270'.
    ELSEIF ra_fina = 'X'.
      lv_docty = 'H280'.
    ELSEIF ra_prom = 'X'.
      lv_docty = 'H290'.
    ELSEIF ra_serv = 'X'.
      lv_docty = 'H300'.
    ELSEIF ra_rtfg = 'X'.   "신규추가단가 품질단가
      lv_docty = 'H310'.
    ELSEIF ra_midm = 'X'.
      lv_docty = 'H320'.
    ELSEIF ra_term = 'X'.
      lv_docty = 'H330'.
*    H340 레벨관리 상신 코드로 사용
    ELSEIF ra_reba = 'X'.
      lv_docty = 'H460'.
    ENDIF.

* HR 결재 TABLE LOCK
    CALL FUNCTION 'Z_FI_TABLELOCK'
      EXPORTING
        i_status = 'A'
      IMPORTING
        e_docid  = g_docid
        e_mtype  = g_mtype
        e_mtext  = g_mtext.

    IF g_docid IS INITIAL.
      g_mtype = 'E'.
      g_mtext = '결재문서ID가 존재하지 않습니다.'.
    ELSE.

*       결재마스터
      CLEAR gt_zthr0026.
      gt_zthr0026-docid = g_docid.                 "결재문서ID
      gt_zthr0026-title = lv_title.  "제목
      gt_zthr0026-docty = lv_docty.           "문서유형
      gt_zthr0026-statu = '0200'.     "작성중/결재요청(문서상태)
      gt_zthr0026-drfid = sy-uname.    "기안자   <- NRD 테스트를 위한 임시 입력.
      gt_zthr0026-drdat = sy-datum.               "기안일자
      MODIFY zthr0026 FROM gt_zthr0026.             "결재정보

      CALL FUNCTION 'Z_WF_SELECTION_APPROVER'
        EXPORTING
          pv_tcode            = 'ZRMM0286'
          pv_reqid            = sy-uname
          i_module            = 'MM'
        IMPORTING
          pv_answer           = gv_answer
        TABLES
          lt_tc0100           = gt_tc0100
        EXCEPTIONS
          empty_parameters    = 1
          can_not_find_person = 2
          update_error        = 3
          OTHERS              = 4.

      IF gv_answer NE 'C'.
        LOOP AT gt_tc0100.
          IF gt_tc0100-agent IS NOT INITIAL.
            lv_seqno = lv_seqno + 1.
            gt_zthr0027-docid = g_docid.               "결재문서ID
            gt_zthr0027-seqno = lv_seqno.       "순번
            IF lv_seqno EQ 1.
              gt_zthr0027-statu = '0100'.                "미확인
            ELSE.
              gt_zthr0027-statu = ''.                "미확인
            ENDIF.
            gt_zthr0027-depgu = '0100'."부서구분 (100 신청부서, 200 처리부서)
            gt_zthr0027-aptyp = '0100'."처리유형 (100 결재 200 합의)
*      gt_zthr0027-statu = '0100'.

            gt_zthr0027-aprid = gt_tc0100-agent.       "결재자
* ztfi0012에 저장할 결재자.
            IF lv_seqno = 1.
              lv_zpnr1 = gt_tc0100-agent.
              lv_stp = '1'.
            ELSEIF lv_seqno = 2.
              lv_zpnr2 = gt_tc0100-agent.
              lv_stp = '2'.
            ELSEIF lv_seqno = 3.
              lv_zpnr3 = gt_tc0100-agent.
              lv_stp = '3'.
            ELSEIF lv_seqno = 4.
              lv_zpnr4 = gt_tc0100-agent.
              lv_stp = '4'.
            ELSEIF lv_seqno = 5.
              lv_zpnr5 = gt_tc0100-agent.
            ENDIF.
            gt_zthr0027-csdat = sy-datum.
            APPEND gt_zthr0027 TO gt_zthr0027.
            CLEAR gt_zthr0027.
          ELSE.
            DELETE gt_tc0100 INDEX sy-tabix.
          ENDIF.
        ENDLOOP.
        MODIFY zthr0027 FROM TABLE gt_zthr0027.       "결재선


*-- 결재참조자 추가.(20161108)
        CLEAR: lt_ztmm4333. REFRESH: lt_ztmm4333.
        SELECT docty werks sabun
          FROM ztmm4333
          INTO TABLE lt_ztmm4333
         WHERE docty = lv_docty
              AND docty  NE ''.     "230515_상신시 빈Row문제 발생

        CLEAR: gt_zthr0029. REFRESH: gt_zthr0029.
        IF lv_docty = 'H130'.                           "기준단가
          LOOP AT lt_ztmm4333.
            CLEAR gt_zthr0029.
            gt_zthr0029-docid = g_docid.                 "결재문서ID
            gt_zthr0029-refid = lt_ztmm4333-sabun.       "결재문서sabun
            gt_zthr0029-seqno = sy-tabix.                "Sequence No.
            APPEND gt_zthr0029 TO  gt_zthr0029.          "결재정보
          ENDLOOP.
          MODIFY zthr0029 FROM TABLE gt_zthr0029.        "결재선
        ELSE. "기준단가외 품의서는 플랜트기준 필터 적용.
          LOOP AT lt_ztmm4333.
*            IF lt_ztmm4333-docty EQ 'H140' OR lt_ztmm4333-docty EQ 'H150' OR
*               lt_ztmm4333-docty EQ 'H160' OR lt_ztmm4333-docty EQ 'H170'.
*              CHECK lt_ztmm4333-werks NE pa_werks.
*              CLEAR gt_zthr0029.
*              gt_zthr0029-docid = g_docid.                 "결재문서ID
*              gt_zthr0029-refid = lt_ztmm4333-sabun.       "결재문서sabun
*              gt_zthr0029-seqno = sy-tabix.                "Sequence No.
*              APPEND gt_zthr0029 TO  gt_zthr0029.          "결재정보
*            ELSE.
            IF lt_ztmm4333-werks NE pa_werks.
              IF lt_ztmm4333-werks IS INITIAL.
                CLEAR gt_zthr0029.
                gt_zthr0029-docid = g_docid.                 "결재문서ID
                gt_zthr0029-refid = lt_ztmm4333-sabun.       "결재문서sabun
                gt_zthr0029-seqno = sy-tabix.                "Sequence No.
                APPEND gt_zthr0029 TO  gt_zthr0029.          "결재정보
              ENDIF.
            ELSE.
              CLEAR gt_zthr0029.
              gt_zthr0029-docid = g_docid.                 "결재문서ID
              gt_zthr0029-refid = lt_ztmm4333-sabun.       "결재문서sabun
              gt_zthr0029-seqno = sy-tabix.                "Sequence No.
              APPEND gt_zthr0029 TO  gt_zthr0029.          "결재정보
            ENDIF.
*            ENDIF.

*            CHECK lt_ztmm4333-werks NE pa_werks.
*            CLEAR gt_zthr0029.
*            gt_zthr0029-docid = g_docid.                 "결재문서ID
*            gt_zthr0029-refid = lt_ztmm4333-sabun.       "결재문서sabun
*            gt_zthr0029-seqno = sy-tabix.                "Sequence No.
*            APPEND gt_zthr0029 TO  gt_zthr0029.          "결재정보
          ENDLOOP.
          MODIFY zthr0029 FROM TABLE gt_zthr0029.        "결재선
        ENDIF.




        READ TABLE gt_zthr0027 INDEX 1.
*-- 상신 히스토리 관리
        IF sy-subrc = 0.
          l_pernr = lv_zpnr1.
          PERFORM search_approver_mailaddr USING l_pernr
                                        CHANGING lv_approvermail.

          SELECT SINGLE ename FROM pa0001 INTO gv_name
          WHERE pernr = sy-uname
            AND endda = '99991231'.

          SELECT SINGLE ename FROM pa0001 INTO lv_name
          WHERE pernr = l_pernr
            AND endda = '99991231'.

*** Header Table insert 구현.
          READ TABLE gt_ztmm0242 INDEX 1.
          ztmm0242-zscrdno = gv_zscrdno.
          ztmm0242-docid = g_docid.
          ztmm0242-docty = lv_docty.
          ztmm0242-initiator = sy-uname.
          ztmm0242-inidat = sy-datum.
          ztmm0242-initim = sy-uzeit.
          ztmm0242-approver1 = lv_zpnr1.
*          ztmm0242-approver2 = lv_zpnr2.
          ztmm0242-step = lv_stp. .
          ztmm0242-main_txt = gt_ztmm0242-main_txt.
          ztmm0242-title_txt = gt_ztmm0242-title_txt.
          ztmm0242-purps_txt1 = gt_ztmm0242-purps_txt1.
          ztmm0242-purps_txt2 = gt_ztmm0242-purps_txt2.
          ztmm0242-purps_txt3 = gt_ztmm0242-purps_txt3.
          ztmm0242-cont_txt1 = gt_ztmm0242-cont_txt1.
          ztmm0242-cont_txt2 = gt_ztmm0242-cont_txt2.
          ztmm0242-cont_txt3 = gt_ztmm0242-cont_txt3.
          ztmm0242-cond_txt = gt_ztmm0242-cond_txt.
          ztmm0242-etc_txt = gt_ztmm0242-etc_txt.
          ztmm0242-bigo_txt1 = gt_ztmm0242-bigo_txt1.
          ztmm0242-bigo_txt2 = gt_ztmm0242-bigo_txt2.
          ztmm0242-bigo_txt3 = gt_ztmm0242-bigo_txt3.
          ztmm0242-vendor_txt = gt_ztmm0242-vendor_txt.
          ztmm0242-period_txt = gt_ztmm0242-period_txt.
          ztmm0242-payed_txt = gt_ztmm0242-payed_txt.
          ztmm0242-charge_txt = gt_ztmm0242-charge_txt.
          ztmm0242-zobjrnr = gt_ztmm0242-zobjrnr.
          ztmm0242-werks = pa_werks.
          ztmm0242-budat_low = gt_ztmm0242-budat_low.
          ztmm0242-budat_high = gt_ztmm0242-budat_high.
          CASE lv_docty.
            WHEN 'H130'.
              IF ra_2000 = 'X'.
                ztmm0242-werks = '2000'.
              ELSEIF ra_3000 = 'X'.
                ztmm0242-werks = '3000'.
              ENDIF.
            WHEN 'H180' OR 'H190'.
              IF ztmm0242-period_txt IS INITIAL.
                CONCATENATE ztmm0242-budat_low
                            ' ~ '
                            ztmm0242-budat_high
                            INTO ztmm0242-period_txt RESPECTING BLANKS.
              ENDIF.
            WHEN OTHERS.
          ENDCASE.

          MODIFY ztmm0242.
          PERFORM set_status USING g_docid gv_zscrdno.

*** Item Table insert 구현.
          PERFORM insert_item.
*** 각 문서 별 품의상태 업데이트.
          PERFORM set_docu_status.

*** Long Text Save
          IF ra_comp = 'X' OR ra_stra = 'X' OR ra_peri = 'X' OR
             ra_road = 'X' OR ra_mng = 'X'  OR ra_fina = 'X' OR
             ra_achi = 'X' OR ra_dura = 'X' OR ra_regi = 'X' OR
             ra_prom = 'X' OR ra_serv = 'X' OR ra_rtfg = 'X' OR       "품질단가
             ra_midm = 'X' OR ra_day  = 'X' OR ra_mon  = 'X' OR
             ra_term = 'X' OR ra_reba = 'X'.

            PERFORM text_save.
          ENDIF.

*161212 모바일푸쉬서버DOWN으로 주석처리.
*          IF sy-sysid = 'NRP'.  "운영계
*            SPLIT lv_approvermail AT '@' INTO p_id p_out.
*            CALL FUNCTION 'Z_FI_URL_CALL'
*              EXPORTING
*                gv_id    = p_id
*                gv_title = '국내스크랩 품의 결재 알림'
*                gv_type  = '3'.
*          ELSE.     "테스트계
*            p_id = 'JONGMIN1.KIM'.
*            CALL FUNCTION 'Z_FI_URL_CALL'
*              EXPORTING
*                gv_id    = p_id
*                gv_title = '국내스크랩 품의 결재 알림'
*                gv_type  = '2'. "테스트용
*          ENDIF.

          CALL FUNCTION 'CIF_GEN_SLEEP'
            EXPORTING
              iv_seconds = '1'.
          COMMIT WORK AND WAIT.
          CONCATENATE gv_zscrdno '결재 상신 성공!' INTO lv_suc
          SEPARATED BY space.
          MESSAGE s000 WITH lv_suc.
          p_comp = 'X'.
          gv_docid = g_docid.


          " 첨부파일 전송
          IF gv_zobjrnr IS NOT INITIAL.   "첨부파일 존재.
            PERFORM attach_file USING gv_zobjrnr 'ZMMSCRA' gv_docid.
          ENDIF.

*          iris 3.0
          PERFORM send_iris USING gv_docid.

        ENDIF.
      ELSE.
        MESSAGE i000 WITH '상신을 취소하였습니다.'.
      ENDIF.
    ENDIF.


    CALL FUNCTION 'Z_FI_UNIDOS_COUNT'
      EXPORTING
        i_docid = g_docid
        i_pernr = lv_zpnr1. "1차 결재자 지정하여 보내 줌

* HR 결재 TABLE LOCK
    CALL FUNCTION 'Z_FI_TABLELOCK'
      EXPORTING
        i_status = 'B'
      IMPORTING
        e_docid  = g_docid
        e_mtype  = g_mtype
        e_mtext  = g_mtext.

  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  SEARCH_APPROVER_MAILADDR
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_L_PERNR  text
*      <--P_LV_APPROVERMAIL  text
*----------------------------------------------------------------------*
FORM search_approver_mailaddr  USING    p_pernr
                               CHANGING p_mailaddr.

  DATA: l_pernr TYPE hrus_d2-rep_name.

  SELECT SINGLE rep_name INTO l_pernr FROM hrus_d2
                        WHERE us_name = p_pernr
                          AND active  = 'X'
                          AND begda LT sy-datum
                          AND endda GT sy-datum.

  IF sy-subrc NE 0.
    SELECT SINGLE usrid_long FROM pa0105 INTO p_mailaddr
                            WHERE pernr = p_pernr
*                              AND ENDDA = '99991231'
                               AND begda LE sy-datum
                               AND endda GE sy-datum
                               AND subty = '0010'.
  ELSE.
    SELECT SINGLE usrid_long FROM pa0105 INTO p_mailaddr
                            WHERE pernr = l_pernr
*                             AND endda = '99991231'
                              AND begda LE sy-datum
                              AND endda GE sy-datum
                              AND subty = '0010'.
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  SET_STATUS
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_G_DOCID  text
*      -->P_P_EBELN  text
*----------------------------------------------------------------------*
FORM set_status  USING p_docid p_zscrdno.

  UPDATE ztmm0242 SET appsta  = '1'
                  WHERE zscrdno = p_zscrdno
                      AND  docid = p_docid.
  COMMIT WORK.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  INSERT_ITEM
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM insert_item .

  DATA: lt_ztmm0243 LIKE ztmm0243 OCCURS 0,
        ls_ztmm0243 LIKE ztmm0243.

  LOOP AT gt_ztmm0243 INTO ls_ztmm0243.
    ls_ztmm0243-zscrdno = gv_zscrdno.
    APPEND ls_ztmm0243 TO lt_ztmm0243.

    IF lt_ztmm0243 IS NOT INITIAL.
      MODIFY ztmm0243 FROM TABLE lt_ztmm0243.
      IF sy-dbcnt NE lines( lt_ztmm0243 ).
        MESSAGE s000 WITH 'DB 에러'.
        ROLLBACK WORK.
        RETURN.
      ENDIF.
    ENDIF.

    COMMIT WORK AND WAIT.
  ENDLOOP.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  GET_NUMBER_RANGE
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM get_number_range .

* (생성된) 첨부파일 Object Key
  CLEAR : gv_zobjrnr.

* 전자 입찰번호를 생성
* Number range: Assigns next free number
  CALL FUNCTION 'NUMBER_GET_NEXT'
    EXPORTING
      nr_range_nr             = '1'        "Number range내에서 지정한 일련번호
      object                  = 'ZMMSCRA'  "스크랩 품의서 첨부파일 key
      quantity                = '1'
*     SUBOBJECT               = ' '
*     TOYEAR                  = '0000'
*     IGNORE_BUFFER           = ' '
    IMPORTING
      number                  = gv_zobjrnr   "(생성된) number
*     QUANTITY                =
*     RETURNCODE              =
    EXCEPTIONS
      interval_not_found      = 1
      number_range_not_intern = 2
      object_not_found        = 3
      quantity_is_0           = 4
      quantity_is_not_1       = 5
      interval_overflow       = 6
      buffer_overflow         = 7
      OTHERS                  = 8.

  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  SET_SWU_OBJECT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM set_swu_object .
*   계약번호 기준 첨부파일 관리
  lv_is_object-objkey  = gv_zobjrnr.
  lv_is_object-objtype = c_objtype.            "BusinessObject

*    첨부파일 버튼 활성화 Clear
  CALL FUNCTION 'SWU_OBJECT_RESTORE'
    EXPORTING
      objtype = c_objtype
      objkey  = lv_is_object-objkey.

*    첨부파일 버튼 활성화
  CALL FUNCTION 'SWU_OBJECT_PUBLISH'
    EXPORTING
      objtype = c_objtype
      objkey  = lv_is_object-objkey.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  CREATE_NETP_GRID
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM create_netp_grid .


  DATA: lv_zscrdnp LIKE ztmm0243-zscrdnp.
*  DATA: gt_tmp1 LIKE gt_grid OCCURS 0 WITH HEADER LINE,  "종전 단가.
*        gt_tmp2 LIKE gt_grid OCCURS 0 WITH HEADER LINE.   "종전 단가.
*  DATA: gt_tmp3 LIKE gt_grid OCCURS 0 WITH HEADER LINE.

  DATA: lv_dup(1) TYPE c.

  DATA: BEGIN OF lt_grade OCCURS 0,
          werks LIKE ztmm0015-werks,
          ztype LIKE ztmm0015-zlevel,
        END OF lt_grade.

  DATA: lt_upload LIKE gt_grid OCCURS 0 WITH HEADER LINE.
  DATA: ls_upload LIKE gt_grid.
  DATA: lt_tmp LIKE gt_grid OCCURS 0 WITH HEADER LINE.

  DATA: BEGIN OF gt_tmp1 OCCURS 0,
          werks LIKE ztmm0015-werks,
          matnr LIKE mara-matnr,
          ztype LIKE ztmm0015-zlevel,
          datab LIKE ztmm0015-datab,
          datai LIKE ztmm0015-datai,
          danga LIKE ztmm0015-danga,
        END OF gt_tmp1.

  DATA: BEGIN OF gt_tmp2 OCCURS 0,
          werks LIKE ztmm0015-werks,
          matnr LIKE mara-matnr,
          ztype LIKE ztmm0015-zlevel,
          datab LIKE ztmm0015-datab,
          datai LIKE ztmm0015-datai,
          danga LIKE ztmm0015-danga,
        END OF gt_tmp2.

  DATA: BEGIN OF gt_tmp3 OCCURS 0,
          werks LIKE ztmm0015-werks,
          matnr LIKE mara-matnr,
          ztype LIKE ztmm0015-zlevel,
          datab LIKE ztmm0015-datab,
          datai LIKE ztmm0015-datai,
          danga LIKE ztmm0015-danga,
        END OF gt_tmp3.
  DATA: gt_tmp4 LIKE gt_tmp3 OCCURS 0 WITH HEADER LINE.

  CLEAR lv_zscrdnp.

*** 대상 사업장 구분.
*  IF ra_all EQ 'X'.
*    SELECT DISTINCT
*      werks
*      zlevel AS ztype  "등급
*     FROM ztmm0015
*     INTO CORRESPONDING FIELDS OF TABLE lt_grade
*     WHERE datai EQ '99991231'
**        AND datab GE so_datab-low
*          AND lvorm EQ ''
*      GROUP BY werks zlevel.
*  ELSEIF ra_2000 EQ 'X'.
*    SELECT DISTINCT
*      werks
*      zlevel AS ztype  "등급
*     FROM ztmm0015
*     INTO CORRESPONDING FIELDS OF TABLE lt_grade
*     WHERE datai EQ '99991231'
**        AND datab GE so_datab-low
*          AND werks EQ '2000'
*          AND lvorm EQ ''
*      GROUP BY werks zlevel.
*  ELSEIF ra_3000 EQ 'X'.
*    SELECT DISTINCT
*      werks
*      zlevel AS ztype  "등급
*     FROM ztmm0015
*     INTO CORRESPONDING FIELDS OF TABLE lt_grade
*     WHERE datai EQ '99991231'
**        AND datab GE so_datab-low
*          AND werks EQ '3000'
*          AND lvorm EQ ''
*      GROUP BY werks zlevel.
*  ENDIF.

*** 기준 등급을 우선 Select.
  IF ra_2000 = 'X'.
    SELECT DISTINCT
      werks
      zlevel AS ztype  "등급
     FROM ztmm0015
     INTO CORRESPONDING FIELDS OF TABLE lt_grade
     WHERE datai EQ '99991231'
          AND werks EQ '2000'
          AND zdrfst EQ ''
          AND lvorm EQ ''
      GROUP BY werks zlevel.
  ELSEIF ra_3000 = 'X'.
    SELECT DISTINCT
      werks
      zlevel AS ztype  "등급
     FROM ztmm0015
     INTO CORRESPONDING FIELDS OF TABLE lt_grade
     WHERE datai EQ '99991231'
          AND werks EQ '3000'
          AND zdrfst EQ ''
          AND lvorm EQ ''
      GROUP BY werks zlevel.
  ENDIF.

*>>긴급수정-품의 미진행건에 대한 품의 진행을 위한 추가 로직
  IF so_datab-low EQ '20190515' AND so_datab-high EQ '20190531'.
    SELECT DISTINCT
      werks
      zlevel AS ztype  "등급
     FROM ztmm0015
     INTO CORRESPONDING FIELDS OF TABLE lt_grade
     WHERE datai EQ '20190531'
*          AND datab GE so_datab-low
          AND lvorm EQ ''
      GROUP BY werks zlevel.
  ENDIF.

*** 기준 등급 중 이번에 입력된 단가를 가져옴.
**-> 이번에 입력된 단가는
***-> 1. 유효만기일이 9999.12.31.
***-> 2. 품의서상태가 없는 것(품의서 결재를 받았으면 X 임),
  LOOP AT lt_grade.
    SELECT SINGLE
      werks
      matnr
      zlevel AS ztype  "등급
      MAX( datab ) AS datab
      datai
      danga
     FROM ztmm0015
     INTO CORRESPONDING FIELDS OF ls_upload
     WHERE datai EQ '99991231'
*        AND werks EQ '3000'   "단가 기준은 인천.
          AND werks EQ lt_grade-werks
          AND zlevel EQ lt_grade-ztype
          AND datab GE so_datab-low
          AND zdrfst EQ ''
          AND lvorm EQ ''
      GROUP BY werks matnr zlevel datab datai danga.

    IF so_datab-low EQ '20190515' AND so_datab-high EQ '20190531'.
      SELECT SINGLE
        werks
        matnr
        zlevel AS ztype  "등급
        MAX( datab ) AS datab
        datai
        danga
       FROM ztmm0015
       INTO CORRESPONDING FIELDS OF ls_upload
       WHERE datai EQ '20190531'
*          AND werks EQ '3000'   "단가 기준은 인천.
            AND werks EQ lt_grade-werks
            AND zlevel EQ lt_grade-ztype
            AND datab GE so_datab-low
            AND zdrfst EQ ''
            AND lvorm EQ ''
        GROUP BY werks matnr zlevel datab datai danga.
    ENDIF.

    IF ls_upload IS NOT INITIAL.
      MOVE-CORRESPONDING ls_upload TO lt_upload.
      APPEND lt_upload.
    ENDIF.

    CLEAR: lt_grade, ls_upload.
  ENDLOOP.

*** 상태 업데이트를 위해 우선 Grid에 있는 것을 업데이트용 Internal table 삽입.
  LOOP AT lt_upload.
    IF ra_2000 = 'X'.
      IF lt_upload-werks = '2000'.
        MOVE-CORRESPONDING lt_upload TO gt_0015.
        gt_0015-zlevel = lt_upload-ztype.
        APPEND gt_0015.
      ENDIF.
    ELSEIF ra_3000 = 'X'.
      IF lt_upload-werks = '3000'.
        MOVE-CORRESPONDING lt_upload TO gt_0015.
        gt_0015-zlevel = lt_upload-ztype.
        APPEND gt_0015.
      ENDIF.
    ENDIF.

    CLEAR lt_upload.
  ENDLOOP.

*  SORT gt_grid BY ztype.
  SORT lt_upload BY ztype. "등급별로 정렬 후.

*** 상태 업데이트용 임시 테이블에는 플랜트 별로 등급이 존재하기 때문에
*** 동시에 두 등급이 존재할 수 있는데, 품의서는 한 등급 기준으로 됨
*** 그래서 일단 플랜트 별 데이터 분할.
  LOOP AT lt_upload.
    IF lt_upload-werks EQ '3000'.
      MOVE-CORRESPONDING lt_upload TO gt_grid.
      APPEND gt_grid.
    ELSEIF lt_upload-werks EQ '2000'.
      MOVE-CORRESPONDING lt_upload TO lt_tmp.
      APPEND lt_tmp.
    ENDIF.
    CLEAR lt_upload.
  ENDLOOP.

*** 2000과 3000 분할 후 3000에 있는 등급은 우선 삭제.
  LOOP AT gt_grid.
    LOOP AT lt_tmp WHERE ztype EQ gt_grid-ztype.
*                                   AND matnr EQ gt_grid-matnr.
      DELETE lt_tmp INDEX sy-tabix.
      CLEAR lt_tmp.
    ENDLOOP.
  ENDLOOP.

*** 지우고 나서 gt_grid에 2000 삽입.
  LOOP AT lt_tmp.
    CLEAR lv_dup.
    LOOP AT gt_grid WHERE ztype EQ lt_tmp-ztype.
      lv_dup = 'X'.
    ENDLOOP.
    IF lv_dup EQ 'X'.
      CONTINUE.
    ELSE.
      MOVE-CORRESPONDING lt_tmp TO gt_grid.
      APPEND gt_grid.
      CLEAR lt_tmp.
    ENDIF.
  ENDLOOP.

  SORT gt_grid BY ztype.

  LOOP AT gt_grid.

    IF lv_zscrdnp IS INITIAL.
      lv_zscrdnp = '00010'.
      gt_grid-zscrdnp = lv_zscrdnp.
    ELSE.
      lv_zscrdnp = lv_zscrdnp + 10.
      gt_grid-zscrdnp = lv_zscrdnp.
    ENDIF.

*** 종전 단가 포항.
    SELECT
      matnr
      werks
      MAX( datab ) AS datab
      datai
      zlevel AS ztype  "등급
      danga
     FROM ztmm0015
     INTO CORRESPONDING FIELDS OF TABLE gt_tmp1
     WHERE zlevel EQ gt_grid-ztype
          AND zlevel NE 'KS2'    "현재 포항은 슈레더B 사용하지 않음. emergency.
          AND werks EQ '2000'
*          AND matnr EQ gt_grid-matnr
          AND datai NE '99991231'
     GROUP BY werks matnr zlevel datab datai danga.

    IF so_datab-low EQ '20190515' AND so_datab-high EQ '20190531'.
      SELECT
        matnr
        werks
        MAX( datab ) AS datab
        datai
        zlevel AS ztype  "등급
        danga
       FROM ztmm0015
       INTO CORRESPONDING FIELDS OF TABLE gt_tmp1
       WHERE zlevel EQ gt_grid-ztype
            AND zlevel NE 'KS2'    "현재 포항은 슈레더B 사용하지 않음. emergency.
            AND werks EQ '2000'
*            AND matnr EQ gt_grid-matnr
            AND datai LT '20190531'
       GROUP BY werks matnr zlevel datab datai danga.
    ENDIF.

    SORT gt_tmp1 DESCENDING BY datab.

**** 종전 단가 인천.
    SELECT
      matnr
      werks
      MAX( datab ) AS datab
      datai
      zlevel AS ztype  "등급
      danga
     FROM ztmm0015
     INTO CORRESPONDING FIELDS OF TABLE gt_tmp2
     WHERE zlevel EQ gt_grid-ztype
          AND werks EQ '3000'
*          AND matnr EQ gt_grid-matnr
          AND datai NE '99991231'
     GROUP BY werks matnr zlevel datab datai danga.

    IF so_datab-low EQ '20190515' AND so_datab-high EQ '20190531'.
      SELECT
        matnr
        werks
        MAX( datab ) AS datab
        datai
        zlevel AS ztype  "등급
        danga
       FROM ztmm0015
       INTO CORRESPONDING FIELDS OF TABLE gt_tmp2
       WHERE zlevel EQ gt_grid-ztype
            AND werks EQ '3000'
*            AND matnr EQ gt_grid-matnr
            AND datai LT '20190531'
       GROUP BY werks matnr zlevel datab datai danga.
    ENDIF.

    SORT gt_tmp2 DESCENDING BY datab.

*** 변동 단가 포항.
    SELECT
      matnr
      zlevel AS ztype  "등급
      MAX( datab ) AS datab
      datai
      danga
     FROM ztmm0015
     INTO CORRESPONDING FIELDS OF TABLE gt_tmp3
     WHERE zlevel EQ gt_grid-ztype
*          AND datab GE so_datab-low
          AND datai EQ '99991231'
          AND werks EQ '2000'   "단가 기준은 인천.
          AND lvorm EQ ''
      GROUP BY werks matnr zlevel datab datai danga.

    IF so_datab-low EQ '20190515' AND so_datab-high EQ '20190531'.
      SELECT
        matnr
        zlevel AS ztype  "등급
        MAX( datab ) AS datab
        datai
        danga
       FROM ztmm0015
       INTO CORRESPONDING FIELDS OF TABLE gt_tmp3
       WHERE zlevel EQ gt_grid-ztype
*            AND datab GE so_datab-low
            AND datai EQ '20190531'
            AND werks EQ '2000'   "단가 기준은 인천.
            AND lvorm EQ ''
        GROUP BY werks matnr zlevel datab datai danga.
    ENDIF.

    SORT gt_tmp3 DESCENDING BY datab.

*** 변동 단가 인천.
    SELECT
      matnr
      zlevel AS ztype  "등급
      MAX( datab ) AS datab
      datai
      danga
     FROM ztmm0015
     INTO CORRESPONDING FIELDS OF TABLE gt_tmp4
     WHERE zlevel EQ gt_grid-ztype
*          AND datab GE so_datab-low
          AND datai EQ '99991231'
          AND werks EQ '3000'   "단가 기준은 인천.
          AND lvorm EQ ''
      GROUP BY werks matnr zlevel datab datai danga.

    IF so_datab-low EQ '20190515' AND so_datab-high EQ '20190531'.
      SELECT
        matnr
        zlevel AS ztype  "등급
        MAX( datab ) AS datab
        datai
        danga
       FROM ztmm0015
       INTO CORRESPONDING FIELDS OF TABLE gt_tmp4
       WHERE zlevel EQ gt_grid-ztype
*            AND datab GE so_datab-low
            AND datai EQ '20190531'
            AND werks EQ '3000'   "단가 기준은 인천.
            AND lvorm EQ ''
        GROUP BY werks matnr zlevel datab datai danga.
    ENDIF.

    SORT gt_tmp4 DESCENDING BY datab.

*** 등급코드명.
    SELECT SINGLE btext AS ztype_txt
    FROM ztmm0014
    INTO gt_grid-ztype_txt
    WHERE zlevel EQ gt_grid-ztype
         AND matnr EQ gt_grid-matnr.

**********************************************************
* 1. 전체 등록.
*  - 기준단가 = 인천의 변동단가.
* 2. 포항만 등록.
*  - 기준단가 = 인천의 종전단가.
*  - 종전단가 인천, 종전비 인천, 인천 변동단가 X.
* 3. 인천만 등록.
*  - 기준단가 = 인천의 변동단가.
*  - 종전단가 포항, 종전비 포항, 포항 변동단가 X.
**********************************************************
* gt_tmp1 : 종전단가 포항.
* gt_tmp2 : 종전단가 인천.
* gt_tmp3 : 변동단가 포항.
* gt_tmp4 : 변동단가 인천.
**********************************************************
    IF ra_2000 EQ 'X'.
*** 종전단가_포항.
      READ TABLE gt_tmp1 INDEX 1.
      gt_grid-danga_2000_bf = gt_tmp1-danga.
*** 신규단가_포항.
      READ TABLE gt_tmp3 INDEX 1.
      gt_grid-danga_2000 = gt_tmp3-danga.
*** 종전대비_포항
      gt_grid-danga_2000_ga = gt_grid-danga_2000 - gt_grid-danga_2000_bf.
*** 현재단가_인천(기준단가)
      READ TABLE gt_tmp4 INDEX 1.
      gt_grid-danga_3000 = gt_tmp4-danga.
*** 인천대비(기준단가 대비)
      IF gt_grid-danga_2000 IS NOT INITIAL AND
         gt_grid-danga_3000 IS NOT INITIAL.
        gt_grid-danga_3000_ga = gt_grid-danga_2000 - gt_grid-danga_3000.
      ENDIF.

    ELSEIF ra_3000 EQ 'X'.
*** 종전단가_인천
      READ TABLE gt_tmp2 INDEX 1.
      gt_grid-danga_3000_bf = gt_tmp2-danga.
*** 신규단가_인천(기준단가)
      READ TABLE gt_tmp4 INDEX 1.
      gt_grid-danga_3000 = gt_tmp4-danga.
*** 종전대비_인천
      gt_grid-danga_3000_ga = gt_grid-danga_3000 - gt_grid-danga_3000_bf.
*** 현재단가_포항
      READ TABLE gt_tmp3 INDEX 1.
      gt_grid-danga_2000 = gt_tmp3-danga.
*** 포항대비
      IF gt_grid-danga_3000 IS NOT INITIAL AND
         gt_grid-danga_2000 IS NOT INITIAL.
        gt_grid-danga_2000_ga = gt_grid-danga_3000 - gt_grid-danga_2000.
      ENDIF.

    ELSEIF ra_all EQ 'X'.
*** 종전단가-포항.
      READ TABLE gt_tmp1 INDEX 1.
      gt_grid-danga_2000_bf = gt_tmp1-danga.
*** 종전단가-인천.
      READ TABLE gt_tmp2 INDEX 1.
      gt_grid-danga_3000_bf = gt_tmp2-danga.
*** 기준단가 = 인천 변동 단가.
      READ TABLE gt_tmp4 INDEX 1.
      gt_grid-danga_3000 = gt_tmp4-danga.
      gt_grid-danga = gt_tmp4-danga.
*** 포항 변동단가.
      READ TABLE gt_tmp3 INDEX 1.
      gt_grid-danga_2000 = gt_tmp3-danga.
    ENDIF.

**** 기준단가 종전 비
*    gt_grid-danga_sum = gt_grid-danga_3000 - gt_grid-danga_3000_bf.


**** 변동 단가와 기준단가의 차이.
*    IF gt_grid-danga_2000_bf IS NOT INITIAL.
*      gt_grid-danga_2000_ga = gt_grid-danga_2000 - gt_grid-danga.
*    ELSEIF gt_grid-danga_3000_bf IS NOT INITIAL.
*      gt_grid-danga_3000_ga = gt_grid-danga - gt_grid-danga_3000.
*    ENDIF.

    MODIFY  gt_grid.
    CLEAR: gt_grid, gt_tmp1, gt_tmp2, gt_tmp3, gt_tmp4.
  ENDLOOP.
  CLEAR lv_zscrdnp.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  CREATE_PERI_GRID
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM create_peri_grid .

  DATA: BEGIN OF lt_temp OCCURS 0,
          werks      LIKE ztmm0233-werks,
          lifnr      LIKE lfa1-lifnr,
          lifnr2     LIKE lfa1-lifnr,
          datab      LIKE ztmm0233-datab,
          datai      LIKE ztmm0233-datai,
          zlevel     LIKE ztmm0233-zlevel1,
          zlevel2    LIKE ztmm0233-zlevel1,
          zlevel3    LIKE ztmm0233-zlevel1,
          zlevel4    LIKE ztmm0233-zlevel1,
          zlevel5    LIKE ztmm0233-zlevel1,
          zlevel6    LIKE ztmm0233-zlevel1,
          zlevel7    LIKE ztmm0233-zlevel1,
          bmenge     LIKE ztmm0233-bmenge,
          danga_0233 LIKE ztmm0233-danga,
        END OF lt_temp.

  DATA: lv_zscrdnp LIKE ztmm0243-zscrdnp.
  DATA: lv_cnt(3) TYPE n.

  CLEAR: lv_zscrdnp, gt_0233, gt_0233[].

  SELECT
    werks
    lifnr
    lifnr2
    datab
    datai
    zlevel1 AS zlevel  "검수등급
    zlevel2
    zlevel3
    zlevel4
    zlevel5
    zlevel6
    zlevel7
    bmenge
    danga AS danga_0233
   FROM ztmm0233
   INTO CORRESPONDING FIELDS OF TABLE lt_temp
   WHERE werks EQ pa_werks
        AND datab GE so_datab-low
        AND datai LE so_datab-high
        AND lifnr IN so_lifnr
        AND zgubun EQ ''
        AND lvorm EQ ''
        AND zdrfst EQ ''.

*** 상태 업데이트용 테이블에 우선 삽입.
  LOOP AT lt_temp.
    MOVE-CORRESPONDING lt_temp TO gt_0233.
    gt_0233-zlevel1 = lt_temp-zlevel.
    APPEND gt_0233.
    CLEAR lt_temp.
  ENDLOOP.

  SORT lt_temp BY lifnr lifnr2.

  DESCRIBE TABLE lt_temp LINES lv_cnt.
  lv_cnt = lv_cnt * 7.  "기간목표 최대 등록 등급은 7개.

  LOOP AT lt_temp.
*** 등급 1이 존재할 경우.
    IF lt_temp-zlevel IS NOT INITIAL.
      MOVE-CORRESPONDING lt_temp TO gt_grid.
      gt_grid-zlevel = lt_temp-zlevel.
      APPEND gt_grid.

*** 등급 2가 존재할 경우.
      IF lt_temp-zlevel2 IS NOT INITIAL.
        MOVE-CORRESPONDING lt_temp TO gt_grid.
        gt_grid-zlevel = lt_temp-zlevel2.
        APPEND gt_grid.

*** 등급 3이 존재할 경우.
        IF lt_temp-zlevel3 IS NOT INITIAL.
          MOVE-CORRESPONDING lt_temp TO gt_grid.
          gt_grid-zlevel = lt_temp-zlevel3.
          APPEND gt_grid.

*** 등급 4가 존재할 경우.
          IF lt_temp-zlevel4 IS NOT INITIAL.
            MOVE-CORRESPONDING lt_temp TO gt_grid.
            gt_grid-zlevel = lt_temp-zlevel4.
            APPEND gt_grid.

*** 등급 5가 존재할 경우.
            IF lt_temp-zlevel5 IS NOT INITIAL.
              MOVE-CORRESPONDING lt_temp TO gt_grid.
              gt_grid-zlevel = lt_temp-zlevel5.
              APPEND gt_grid.

*** 등급 6이 존재할 경우.
              IF lt_temp-zlevel6 IS NOT INITIAL.
                MOVE-CORRESPONDING lt_temp TO gt_grid.
                gt_grid-zlevel = lt_temp-zlevel6.
                APPEND gt_grid.

*** 등급 7이 존재할 경우.
                IF lt_temp-zlevel7 IS NOT INITIAL.
                  MOVE-CORRESPONDING lt_temp TO gt_grid.
                  gt_grid-zlevel = lt_temp-zlevel7.
                  APPEND gt_grid.
                ENDIF.
              ENDIF.
            ENDIF.
          ENDIF.
        ENDIF.
      ENDIF.
*    ELSEIF lt_temp-zlevel2 IS NOT INITIAL.
*      MOVE-CORRESPONDING lt_temp TO gt_grid.
*      gt_grid-zlevel = lt_temp-zlevel2.
*      APPEND gt_grid.
*
*    ELSEIF lt_temp-zlevel3 IS NOT INITIAL.
*      MOVE-CORRESPONDING lt_temp TO gt_grid.
*      gt_grid-zlevel = lt_temp-zlevel3.
*      APPEND gt_grid.
*
*    ELSEIF lt_temp-zlevel4 IS NOT INITIAL.
*      MOVE-CORRESPONDING lt_temp TO gt_grid.
*      gt_grid-zlevel = lt_temp-zlevel4.
*      APPEND gt_grid.
*
*    ELSEIF lt_temp-zlevel5 IS NOT INITIAL.
*      MOVE-CORRESPONDING lt_temp TO gt_grid.
*      gt_grid-zlevel = lt_temp-zlevel5.
*      APPEND gt_grid.
*
*    ELSEIF lt_temp-zlevel6 IS NOT INITIAL.
*      MOVE-CORRESPONDING lt_temp TO gt_grid.
*      gt_grid-zlevel = lt_temp-zlevel6.
*      APPEND gt_grid.
*
*    ELSEIF lt_temp-zlevel7 IS NOT INITIAL.
*      MOVE-CORRESPONDING lt_temp TO gt_grid.
*      gt_grid-zlevel = lt_temp-zlevel7.
*      APPEND gt_grid.
    ELSE.   "등급이 아예 등록 안된 경우.
      MOVE-CORRESPONDING lt_temp TO gt_grid.
      APPEND gt_grid.
    ENDIF.
  ENDLOOP.

  LOOP AT gt_grid.

    IF lv_zscrdnp IS INITIAL.
      lv_zscrdnp = '00010'.
      gt_grid-zscrdnp = lv_zscrdnp.
    ELSE.
      lv_zscrdnp = lv_zscrdnp + 10.
      gt_grid-zscrdnp = lv_zscrdnp.
    ENDIF.

*** 실공급업체 이름.
    SELECT SINGLE name1
    FROM lfa1
    INTO gt_grid-name2
    WHERE lifnr EQ gt_grid-lifnr2.

*** 공급업체명.
    SELECT SINGLE name1
    FROM lfa1
    INTO gt_grid-name1
    WHERE lifnr EQ gt_grid-lifnr.

*** 판정등급코드명.
    SELECT SINGLE btext AS zlevel_txt
    FROM ztmm0014
    INTO gt_grid-zlevel_txt
    WHERE zlevel EQ gt_grid-zlevel.
*
**** 판정등급코드명.
*    SELECT SINGLE btext AS zlevel2_txt
*    FROM ztmm0014
*    INTO gt_grid-zlevel2_txt
*    WHERE zlevel EQ gt_grid-zlevel2.
*
**** 판정등급코드명.
*    SELECT SINGLE btext AS zlevel3_txt
*    FROM ztmm0014
*    INTO gt_grid-zlevel3_txt
*    WHERE zlevel EQ gt_grid-zlevel3.
*
**** 판정등급코드명.
*    SELECT SINGLE btext AS zlevel4_txt
*    FROM ztmm0014
*    INTO gt_grid-zlevel4_txt
*    WHERE zlevel EQ gt_grid-zlevel4.
*
**** 판정등급코드명.
*    SELECT SINGLE btext AS zlevel4_txt
*    FROM ztmm0014
*    INTO gt_grid-zlevel4_txt
*    WHERE zlevel EQ gt_grid-zlevel4.
*
**** 등급코드명.
*    SELECT SINGLE btext AS zlevel5_txt
*    FROM ztmm0014
*    INTO gt_grid-zlevel5_txt
*    WHERE zlevel EQ gt_grid-zlevel5.
*
**** 등급코드명.
*    SELECT SINGLE btext AS zlevel6_txt
*    FROM ztmm0014
*    INTO gt_grid-zlevel6_txt
*    WHERE zlevel EQ gt_grid-zlevel6.
*
**** 등급코드명.
*    SELECT SINGLE btext AS zlevel7_txt
*    FROM ztmm0014
*    INTO gt_grid-zlevel7_txt
*    WHERE zlevel EQ gt_grid-zlevel7.

*** 기본단가.
*** 검수등급의 단가 구해서 계약 단가와의 차이.
    SELECT SINGLE danga
    FROM ztmm0015
    INTO gt_grid-danga
    WHERE werks EQ gt_grid-werks
        AND zlevel EQ gt_grid-zlevel
        AND lvorm EQ ''
        AND datab EQ ( SELECT MAX( datab )
                                 FROM ztmm0015
                                 WHERE werks = pa_werks
*                                      AND matnr EQ gt_grid-matnr
                                      AND zlevel EQ gt_grid-zlevel
                                      AND lvorm EQ '' ).

*** ZTMM0221 계약에서 가져온 계약단가 - 검수등급 Table 단가
    gt_grid-danga_sum = gt_grid-danga + gt_grid-danga_0233.

    MODIFY  gt_grid.
    CLEAR gt_grid.
  ENDLOOP.
  CLEAR lv_zscrdnp.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  CREATE_LOAD_GRID
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM create_load_grid .


  DATA: lv_zscrdnp LIKE ztmm0243-zscrdnp.

  CLEAR: lv_zscrdnp, gt_0232, gt_0232[].

  SELECT
    lifnr
    datab
    datai
    zlevel
    danga
    werks  "U1 수정.
   FROM ztmm0232
   INTO CORRESPONDING FIELDS OF TABLE gt_grid
   WHERE werks EQ pa_werks
        AND datab GE so_datab-low
        AND datai LE so_datab-high
        AND lifnr IN so_lifnr
        AND zgubun EQ ''
        AND lvorm EQ ''
        AND zdrfst EQ ''.

*** 상태 업데이트용 테이블에 우선 삽입.
  LOOP AT gt_grid.
    MOVE-CORRESPONDING gt_grid TO gt_0232.
    APPEND gt_0232.
    CLEAR gt_grid.
  ENDLOOP.

  SORT gt_grid BY lifnr.

  LOOP AT gt_grid.

    IF lv_zscrdnp IS INITIAL.
      lv_zscrdnp = '00010'.
      gt_grid-zscrdnp = lv_zscrdnp.
    ELSE.
      lv_zscrdnp = lv_zscrdnp + 10.
      gt_grid-zscrdnp = lv_zscrdnp.
    ENDIF.

*** 공급업체명.
    SELECT SINGLE name1
    FROM lfa1
    INTO gt_grid-name1
    WHERE lifnr EQ gt_grid-lifnr.

*** 등급코드명.
    SELECT SINGLE btext AS zlevel_txt
    FROM ztmm0014
    INTO gt_grid-zlevel_txt
    WHERE zlevel EQ gt_grid-zlevel.

    MODIFY  gt_grid.
    CLEAR gt_grid.
  ENDLOOP.
  CLEAR lv_zscrdnp.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  CREATE_QUAL_GRID
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM create_qual_grid .



  DATA: lv_zscrdnp LIKE ztmm0243-zscrdnp.

  CLEAR: lv_zscrdnp, gt_0231, gt_0231[].

  SELECT
    lifnr
    datab
    datai
    zlevel
    zmwgt
    danga
    werks   "U1. 수정.
   FROM ztmm0231
   INTO CORRESPONDING FIELDS OF TABLE gt_grid
   WHERE werks EQ pa_werks
        AND datab GE so_datab-low
        AND datai LE so_datab-high
        AND lifnr IN so_lifnr
        AND zgubun EQ ''
        AND lvorm EQ ''
        AND zdrfst EQ ''.

  LOOP AT gt_grid.
    MOVE-CORRESPONDING gt_grid TO gt_0231.
    APPEND gt_0231.
    CLEAR gt_grid.
  ENDLOOP.

  SORT gt_grid BY lifnr.

  LOOP AT gt_grid.

    IF lv_zscrdnp IS INITIAL.
      lv_zscrdnp = '00010'.
      gt_grid-zscrdnp = lv_zscrdnp.
    ELSE.
      lv_zscrdnp = lv_zscrdnp + 10.
      gt_grid-zscrdnp = lv_zscrdnp.
    ENDIF.

*** 공급업체명.
    SELECT SINGLE name1
    FROM lfa1
    INTO gt_grid-name1
    WHERE lifnr EQ gt_grid-lifnr.

*** 등급코드명.
    SELECT SINGLE btext AS zlevel_txt
    FROM ztmm0014
    INTO gt_grid-zlevel_txt
    WHERE zlevel EQ gt_grid-zlevel.

    MODIFY  gt_grid.
    CLEAR gt_grid.
  ENDLOOP.
  CLEAR lv_zscrdnp.


ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  CREATE_DAY_GRID
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM create_day_grid .

  DATA: lv_zscrdno LIKE ztmm0242-zscrdno.
  DATA: lv_zscrdnp LIKE ztmm0243-zscrdnp.
  DATA: lv_where TYPE string.
  DATA: lv_ebeln TYPE ekpo-ebeln.
  DATA:lv_contkey TYPE ztmm0228-contkey.

  CLEAR lv_zscrdnp.

  IF pa_chk = 'X'.
    CONCATENATE 'zshpflg' ' NE ' ' '''' ' INTO lv_where.
  ELSE.
    CONCATENATE 'zshpflg' ' EQ ' ' '''' ' INTO lv_where.
  ENDIF.

  IF pa_mid IS INITIAL.

    SELECT DISTINCT
            rbkp~belnr    "송장번호
            rbkp~gjahr    "송장연도
            rbkp~lifnr    "송장발행처
            rbkp~wmwst1  "부가새액
            rbkp~rmwwr    "총금액
            rbkp~zterm
    INTO CORRESPONDING FIELDS OF TABLE gt_grid
    FROM rbkp
      INNER JOIN rseg
         ON rbkp~belnr = rseg~belnr
        AND rbkp~gjahr = rseg~gjahr
      WHERE rbkp~blart EQ 'KI'        "MM송장
*            rbkp~blart EQ 'RA' OR       "차후차변
*            rbkp~blart EQ 'A4' )        "전자세금계산서용 송장
*            rbkp~blart EQ 'ER')         "수입송장
*      AND rbkp~vgart EQ 'RD'            "물류송장
        AND rbkp~rbstat EQ 'A'            "삭제된것 제외
        AND rbkp~bupla EQ pa_werks
        AND rbkp~bldat IN so_datab
        AND rbkp~lifnr IN so_lifnr
        AND rbkp~stblg EQ space
        AND rseg~tbtkz NE 'X'.


    "260703_해상스크랩 정기지급분 제외 로직 추가.
    "----------------------------------
    IF pa_chk2 = 'X'. "해상스크랩 미포함

      LOOP AT gt_grid.
        CLEAR: lv_ebeln.
        SELECT SINGLE ebeln
          FROM rseg
          INTO lv_ebeln
         WHERE belnr = gt_grid-belnr
            AND gjahr = gt_grid-gjahr.
        IF lv_ebeln IS NOT INITIAL.
          CLEAR: lv_contkey.
          SELECT SINGLE contkey
            INTO lv_contkey
            FROM ztmm0228
          WHERE ebeln = lv_ebeln.
          IF lv_contkey IS NOT INITIAL.   "해상스크랩PO인경우
            DELETE gt_grid.
          ENDIF.
        ENDIF.
      ENDLOOP.

    ENDIF.
    "----------------------------------


  ELSE.
    "월중
    SELECT DISTINCT
            rbkp~belnr    "송장번호
            rbkp~gjahr    "송장연도
            rbkp~lifnr    "송장발행처
            rbkp~wmwst1  "부가새액
            rbkp~rmwwr    "총금액
            rbkp~zterm
    INTO CORRESPONDING FIELDS OF TABLE gt_grid
    FROM rbkp
      INNER JOIN rseg
         ON rbkp~belnr = rseg~belnr
        AND rbkp~gjahr = rseg~gjahr
      WHERE rbkp~blart EQ 'KI'  "차후차변
        AND rbkp~rbstat EQ 'A'            "삭제된것 제외
        AND rbkp~bupla EQ pa_werks
        AND rbkp~bldat IN so_datab
        AND rbkp~lifnr IN so_lifnr
        AND rbkp~stblg EQ space
        AND rseg~tbtkz EQ 'X'
        AND rseg~sgtxt LIKE '고철%'.
  ENDIF.


  LOOP AT gt_grid.

    CLEAR lv_zscrdno.

*** 검색된 송장이 이미 품의 결재를 탄 건인지 여부 확인.
    SELECT SINGLE zscrdno
    FROM ztmm0243
    INTO lv_zscrdno
    WHERE belnr EQ gt_grid-belnr
         AND gjahr EQ gt_grid-gjahr.

    IF lv_zscrdno IS NOT INITIAL.
      DELETE gt_grid INDEX sy-tabix.
      CONTINUE.
    ENDIF.

    IF lv_zscrdnp IS INITIAL.
      lv_zscrdnp = '00010'.
      gt_grid-zscrdnp = lv_zscrdnp.
    ELSE.
      lv_zscrdnp = lv_zscrdnp + 10.
      gt_grid-zscrdnp = lv_zscrdnp.
    ENDIF.

*** 공급가액 계산.
    SELECT SUM( wrbtr ) AS dmbtr
    FROM rseg
    INTO gt_grid-dmbtr
    WHERE belnr = gt_grid-belnr
         AND gjahr = gt_grid-gjahr.

*** 적용수량 계산.
    SELECT SUM( menge )
    FROM rseg
    INTO gt_grid-menge
    WHERE belnr = gt_grid-belnr
         AND gjahr = gt_grid-gjahr.

*** 공급업체명.
    SELECT SINGLE name1
    FROM lfa1
    INTO gt_grid-name1
    WHERE lifnr EQ gt_grid-lifnr.

*** 송장에 지급조건이 없는 경우 공급업체 마스터에서.
    IF gt_grid-zterm IS INITIAL.
      SELECT SINGLE zterm
      FROM lfm1
      INTO gt_grid-zterm
      WHERE lifnr EQ gt_grid-lifnr.
    ENDIF.

    SELECT SINGLE text1 AS zterm_txt
    FROM t052u
    INTO gt_grid-zterm_txt
    WHERE zterm = gt_grid-zterm.

    gt_grid-danga_bill = gt_grid-dmbtr / gt_grid-menge.

    MODIFY  gt_grid.
    CLEAR gt_grid.
  ENDLOOP.
  CLEAR lv_zscrdnp.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  CREATE_MON_GRID
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM create_mon_grid .

  DATA : lt_ekbe      LIKE ekbe OCCURS 0 WITH HEADER LINE,
         lt_ekbe2     LIKE ekbe OCCURS 0 WITH HEADER LINE,
         lt_ekbez     LIKE ekbez OCCURS 0 WITH HEADER LINE,
         lv_duplicate LIKE sy-tabix,
         lw_xekbe     LIKE ekbe.

  DATA: lv_zscrdno LIKE ztmm0242-zscrdno.
  DATA: lv_zscrdnp LIKE ztmm0243-zscrdnp.

  DATA : BEGIN OF lt_ztmm0017 OCCURS 0.
           INCLUDE STRUCTURE ztmm0017.
           DATA :   netpr LIKE ekpo-netpr,
         END OF lt_ztmm0017.

  DATA: lv_menge_0236 LIKE ztmm0017-menge,
        lv_menge_0229 LIKE ztmm0017-menge,
        lv_menge_0231 LIKE ztmm0017-menge.

  DATA: BEGIN OF lt_tmp_po OCCURS 0,
          ebeln LIKE ekbe-ebeln,
          belnr LIKE ekbe-belnr,
          gjahr LIKE ekbe-gjahr,
          lifnr LIKE lfa1-lifnr,
          zterm LIKE rbkp-zterm,
        END OF lt_tmp_po.

  DATA: BEGIN OF lt_temp OCCURS 0,
          lifnr      LIKE lfa1-lifnr,
          menge      LIKE ztmm0017-menge,
          danga_0229 TYPE zsmm0100-danga_0229,
          danga_0230 TYPE zsmm0100-danga_0230,
          danga_0231 TYPE zsmm0100-danga_0231,
          danga_0232 TYPE zsmm0100-danga_0232,
          danga_0233 TYPE zsmm0100-danga_0233,
          danga_0234 TYPE zsmm0100-danga_0234,
          danga_0235 TYPE zsmm0100-danga_0235,
          danga_0166 TYPE zsmm0100-danga_0166,
          danga_0236 TYPE zsmm0100-danga_0236,
*** Flexible 단가 적용.
          danga_a01  TYPE zsmm0100-danga_a01,
          danga_a02  TYPE zsmm0100-danga_a02,
          danga_a03  TYPE zsmm0100-danga_a03,
          danga_a04  TYPE zsmm0100-danga_a04,
          danga_a05  TYPE zsmm0100-danga_a05,
          danga_a06  TYPE zsmm0100-danga_a06,
          danga_a07  TYPE zsmm0100-danga_a07,
          danga_a08  TYPE zsmm0100-danga_a08,
          danga_a09  TYPE zsmm0100-danga_a09,
          danga_a10  TYPE zsmm0100-danga_a10,
          danga_a11  TYPE zsmm0100-danga_a11,
          danga_a12  TYPE zsmm0100-danga_a12,
          danga_a13  TYPE zsmm0100-danga_a13,
          danga_a16  TYPE zsmm0100-danga_a16,   "220902_기간목표2 긴급 추가
          danga_win  TYPE zsmm0100-danga_win,   "상생지원금
          dmbtr_a01  TYPE zsmm0100-dmbtr_a01,
          dmbtr_a02  TYPE zsmm0100-dmbtr_a02,
          dmbtr_a03  TYPE zsmm0100-dmbtr_a03,
          dmbtr_a04  TYPE zsmm0100-dmbtr_a04,
          dmbtr_a05  TYPE zsmm0100-dmbtr_a05,
          dmbtr_a06  TYPE zsmm0100-dmbtr_a06,
          dmbtr_a07  TYPE zsmm0100-dmbtr_a07,
          dmbtr_a08  TYPE zsmm0100-dmbtr_a08,
          dmbtr_a09  TYPE zsmm0100-dmbtr_a09,
          dmbtr_a10  TYPE zsmm0100-dmbtr_a10,
          dmbtr_a11  TYPE zsmm0100-dmbtr_a11,
          dmbtr_a12  TYPE zsmm0100-dmbtr_a12,
          dmbtr_a13  TYPE zsmm0100-dmbtr_a13,
          dmbtr_a16  TYPE zsmm0100-dmbtr_a16,   "220902_기간목표2 긴급 추가
          dmbtr_win  TYPE zsmm0100-dmbtr_win,   "상생지원금
*** Flexible 단가 적용.
          dmbtr_0229 TYPE zsmm0100-dmbtr_0229,
          dmbtr_0230 TYPE zsmm0100-dmbtr_0230,
          dmbtr_0231 TYPE zsmm0100-dmbtr_0231,
          dmbtr_0232 TYPE zsmm0100-dmbtr_0232,
          dmbtr_0233 TYPE zsmm0100-dmbtr_0233,
          dmbtr_0166 TYPE zsmm0100-dmbtr_0166,
          dmbtr_0234 TYPE zsmm0100-dmbtr_0234,
          dmbtr_0235 TYPE zsmm0100-dmbtr_0235,
          dmbtr_0236 TYPE zsmm0100-dmbtr_0236,
        END OF lt_temp.

*** 인천 품질보증은 작월 지원금을 금월에 적용하기 때문에 기간 생성.
  DATA :BEGIN OF lt_date OCCURS 0,
          sign(1)   TYPE c,
          option(2) TYPE c,
          low(8)    TYPE d,
          high(8)   TYPE d,
        END OF lt_date.
  DATA: lv_sdate LIKE sy-datum,
        lv_ldate LIKE sy-datum.


  FREE: lt_ztmm0017, lt_temp.

  SELECT *
    INTO CORRESPONDING FIELDS OF TABLE lt_ztmm0017
    FROM ztmm0017 INNER JOIN ekpo
                          ON ekpo~ebeln = ztmm0017~ebeln
                         AND ekpo~ebelp = ztmm0017~ebelp
   WHERE ztmm0017~werks  EQ pa_werks
     AND ztmm0017~lifnr  IN so_lifnr
     AND ztmm0017~budat  IN so_datab
     AND ekpo~loekz      EQ space.

*-- 발췌된 고철입고 정보에서 송장처리한 PO만 골라냄
*-- 고철은 1PO -> 1GR임...
  LOOP AT lt_ztmm0017.
    CLEAR : lt_ekbez, lt_ekbe, lt_ekbe2.
    REFRESH : lt_ekbez, lt_ekbe, lt_ekbe2.

*   입고에서 수량 및 취소수량까지 계산 -> ekbez
    MOVE-CORRESPONDING lt_ztmm0017 TO lt_temp.

*** 송장번호 삽입을 위한 Internal table 생성.
    MOVE-CORRESPONDING lt_ztmm0017 TO lt_tmp_po.
    APPEND lt_tmp_po.

    CLEAR: lt_temp-menge.
    CALL FUNCTION 'ME_READ_HISTORY'
      EXPORTING
        ebeln  = lt_ztmm0017-ebeln
        ebelp  = lt_ztmm0017-ebelp
        webre  = ' '
      TABLES
        xekbe  = lt_ekbe
        xekbez = lt_ekbez. " Purchase order history totals acco

*   취소된 입고 DELETE
    CLEAR lw_xekbe.
    LOOP AT lt_ekbe INTO lw_xekbe
                   WHERE vgabe EQ '1'
                     AND bwart EQ '101'.
      READ TABLE lt_ekbe WITH KEY bwart = '102'
                                  lfgja = lw_xekbe-gjahr
                                  lfbnr = lw_xekbe-belnr
                                  lfpos = lw_xekbe-buzei.
      IF sy-subrc EQ 0. "취소된 입고 및 취소정보는 delete.
        DELETE lt_ekbe WHERE gjahr EQ lw_xekbe-gjahr
                         AND belnr EQ lw_xekbe-belnr
                         AND buzei EQ lw_xekbe-buzei.

        DELETE lt_ekbe WHERE bwart EQ '102'
                         AND lfgja EQ lw_xekbe-gjahr
                         AND lfbnr EQ lw_xekbe-belnr
                         AND lfpos EQ lw_xekbe-buzei.
        CONTINUE.
      ENDIF.
      lt_temp-menge = lt_temp-menge + lw_xekbe-menge. "송장수량
*      gt_iv-netwr = gt_iv-netwr + lw_xekbe-dmbtr. "송장금액
*      gt_iv-waers = lw_xekbe-waers.
*      gt_iv-meins = 'KG'.
*      gt_iv-mblnr = lw_xekbe-belnr.
*      gt_iv-mjahr = lw_xekbe-gjahr.
*      gt_iv-zeile = lw_xekbe-buzei.
    ENDLOOP.

*   취소된 송장 DELETE
    CLEAR lw_xekbe.
    LOOP AT lt_ekbe INTO lw_xekbe
                   WHERE vgabe EQ '3'
                     AND shkzg EQ 'S'.
      SELECT SINGLE * FROM rbkp
                     WHERE stblg EQ lw_xekbe-belnr
                       AND stjah EQ lw_xekbe-gjahr
                       AND blart EQ 'RX'.
      IF sy-subrc EQ 0.
        DELETE lt_ekbe WHERE gjahr EQ lw_xekbe-gjahr
                         AND belnr EQ lw_xekbe-belnr.

        DELETE lt_ekbe WHERE gjahr EQ rbkp-gjahr
                         AND belnr EQ rbkp-belnr.
        CONTINUE.
      ENDIF.
*      gt_iv-menge = gt_iv-menge + lt_ekbe-menge. "송장수량
*      gt_iv-netwr = gt_iv-netwr + lt_ekbe-dmbtr. "송장금액
*      gt_iv-waers = lt_ekbe-waers.
*      gt_iv-meins = 'KG'.
    ENDLOOP.

    READ TABLE lt_ekbe WITH KEY vgabe = 'P'.

*   유효한 송장처리분이 없으면.. DELETE
    IF sy-subrc EQ 4.
      DELETE lt_ztmm0017.
      CLEAR lt_temp.
      CONTINUE.
    ENDIF.

***********************************************************
*** 월말 지급 조건인 지원금만 금액 표시.
***********************************************************

    IF p_r1 EQ 'X'. "월말추가단가'
      SELECT SINGLE
        dmbtr_0166
        dmbtr_0229
        dmbtr_0230
        dmbtr_0231
        dmbtr_0232
        dmbtr_0233
        dmbtr_0234
        dmbtr_0235
        dmbtr_0236
        dmbtr_a01
        dmbtr_a02
        dmbtr_a03
        dmbtr_a04
        dmbtr_a05
        dmbtr_a06
        dmbtr_a07
        dmbtr_a08
        dmbtr_a09
        dmbtr_a10
        dmbtr_a11
        dmbtr_a12
        dmbtr_a13
        dmbtr_a16
       FROM ztmm0239
       INTO (lt_temp-dmbtr_0166,
                  lt_temp-dmbtr_0229,
                  lt_temp-dmbtr_0230,
                  lt_temp-dmbtr_0231,
                  lt_temp-dmbtr_0232,
                  lt_temp-dmbtr_0233,
                  lt_temp-dmbtr_0234,
                  lt_temp-dmbtr_0235,
                  lt_temp-dmbtr_0236,
                  lt_temp-dmbtr_a01,
                  lt_temp-dmbtr_a02,
                  lt_temp-dmbtr_a03,
                  lt_temp-dmbtr_a04,
                  lt_temp-dmbtr_a05,
                  lt_temp-dmbtr_a06,
                  lt_temp-dmbtr_a07,
                  lt_temp-dmbtr_a08,
                  lt_temp-dmbtr_a09,
                  lt_temp-dmbtr_a10,
                  lt_temp-dmbtr_a11,
                  lt_temp-dmbtr_a12,
                  lt_temp-dmbtr_a13,
                  lt_temp-dmbtr_a16)
       WHERE zgno EQ lt_ztmm0017-zgno.

    ELSEIF p_r2 EQ 'X'. "상생지원금
      SELECT SINGLE dmbtr_win
        FROM ztmm0239
        INTO lt_temp-dmbtr_win
       WHERE zgno EQ lt_ztmm0017-zgno.

    ELSEIF p_r3 EQ 'X'. "월말 + 상생
      SELECT SINGLE
        dmbtr_0166
        dmbtr_0229
        dmbtr_0230
        dmbtr_0231
        dmbtr_0232
        dmbtr_0233
        dmbtr_0234
        dmbtr_0235
        dmbtr_0236
        dmbtr_a01
        dmbtr_a02
        dmbtr_a03
        dmbtr_a04
        dmbtr_a05
        dmbtr_a06
        dmbtr_a07
        dmbtr_a08
        dmbtr_a09
        dmbtr_a10
        dmbtr_a11
        dmbtr_a12
        dmbtr_a13
        dmbtr_a16
        dmbtr_win     "상생지원금_210415
       FROM ztmm0239
       INTO (lt_temp-dmbtr_0166,
                  lt_temp-dmbtr_0229,
                  lt_temp-dmbtr_0230,
                  lt_temp-dmbtr_0231,
                  lt_temp-dmbtr_0232,
                  lt_temp-dmbtr_0233,
                  lt_temp-dmbtr_0234,
                  lt_temp-dmbtr_0235,
                  lt_temp-dmbtr_0236,
                  lt_temp-dmbtr_a01,
                  lt_temp-dmbtr_a02,
                  lt_temp-dmbtr_a03,
                  lt_temp-dmbtr_a04,
                  lt_temp-dmbtr_a05,
                  lt_temp-dmbtr_a06,
                  lt_temp-dmbtr_a07,
                  lt_temp-dmbtr_a08,
                  lt_temp-dmbtr_a09,
                  lt_temp-dmbtr_a10,
                  lt_temp-dmbtr_a11,
                  lt_temp-dmbtr_a12,
                  lt_temp-dmbtr_a13,
                  lt_temp-dmbtr_a16,
                  lt_temp-dmbtr_win)
       WHERE zgno EQ lt_ztmm0017-zgno.
    ENDIF.


*** 등급비율입고.
*    PERFORM get_incentive_0229
*    USING lt_ztmm0017-werks lt_ztmm0017-lifnr lt_ztmm0017-lifnr2
*               lt_ztmm0017-zlevel lt_ztmm0017-ztype lt_ztmm0017-budat
*               lt_ztmm0017-menge
*    CHANGING lt_temp-danga_0229.
*
**** 현금월말조건.
*    PERFORM get_incentive_0230
*    USING lt_ztmm0017-werks lt_ztmm0017-lifnr lt_ztmm0017-lifnr2
*               lt_ztmm0017-zlevel lt_ztmm0017-ztype lt_ztmm0017-budat
*               lt_ztmm0017-menge
*    CHANGING lt_temp-danga_0230.
*
**** 품질보증달성.
**** 품질보증달성은 퇴송여부가 Y면 무조건 지원금 X.
*    IF lt_ztmm0017-rtfg NE 'Y'.
*      PERFORM get_incentive_0231
*    USING lt_ztmm0017-werks lt_ztmm0017-lifnr lt_ztmm0017-lifnr2
*               lt_ztmm0017-zlevel lt_ztmm0017-ztype lt_ztmm0017-budat
*               lt_ztmm0017-menge lt_ztmm0017-zmwgt
*      CHANGING lt_temp-danga_0231.
*    ENDIF.
*
**** 하치장지원.
*    PERFORM get_incentive_0232
*    USING lt_ztmm0017-werks lt_ztmm0017-lifnr lt_ztmm0017-lifnr2
*               lt_ztmm0017-zlevel lt_ztmm0017-ztype lt_ztmm0017-budat
*               lt_ztmm0017-menge
*    CHANGING lt_temp-danga_0232.
*
**** 기간목표달성.
*    PERFORM get_incentive_0233
*    USING lt_ztmm0017-werks lt_ztmm0017-lifnr lt_ztmm0017-lifnr2
*               lt_ztmm0017-zlevel lt_ztmm0017-ztype lt_ztmm0017-budat
*               lt_ztmm0017-menge
*    CHANGING lt_temp-danga_0233.
*
**** 원거리할증.
*    PERFORM get_incentive_0166
*    USING lt_ztmm0017-werks lt_ztmm0017-lifnr lt_ztmm0017-lifnr2
*               lt_ztmm0017-zlevel lt_ztmm0017-ztype lt_ztmm0017-budat
*               lt_ztmm0017-menge
*    CHANGING lt_temp-danga_0166.
*
**** 수량인센티브..
*    PERFORM get_incentive_0234
*    USING lt_ztmm0017-werks lt_ztmm0017-lifnr lt_ztmm0017-lifnr2
*               lt_ztmm0017-zlevel lt_ztmm0017-ztype lt_ztmm0017-budat
*               lt_ztmm0017-menge
*    CHANGING lt_temp-danga_0234.
*
**** 금융지원비.
*    PERFORM get_incentive_0235
*    USING lt_ztmm0017-werks lt_ztmm0017-lifnr lt_ztmm0017-lifnr2
*               lt_ztmm0017-zlevel lt_ztmm0017-ztype lt_ztmm0017-budat
*               lt_ztmm0017-menge
*    CHANGING lt_temp-danga_0235.
*
**** 일일 수량인센티브.
*    PERFORM get_incentive_0236
*    USING lt_ztmm0017-werks lt_ztmm0017-lifnr lt_ztmm0017-lifnr2
*               lt_ztmm0017-zlevel lt_ztmm0017-ztype lt_ztmm0017-budat
*               lt_ztmm0017-menge
*    CHANGING lt_temp-danga_0236.
*
*
**** 지원금 계산이 완료되면 각 지원금 별로 금액을 계산.
*    IF lt_temp-danga_0229 IS NOT INITIAL.
*      lt_temp-dmbtr_0229 = lt_temp-danga_0229 * lt_ztmm0017-menge.
*    ENDIF.
*    IF lt_temp-danga_0230 IS NOT INITIAL.
*      lt_temp-dmbtr_0230 = lt_temp-danga_0230 * lt_ztmm0017-menge.
*    ENDIF.
*    IF lt_temp-danga_0231 IS NOT INITIAL.
*      lt_temp-dmbtr_0231 = lt_temp-danga_0231 * lt_ztmm0017-menge.
*    ENDIF.
*    IF lt_temp-danga_0232 IS NOT INITIAL.
*      lt_temp-dmbtr_0232 = lt_temp-danga_0232 * lt_ztmm0017-menge.
*    ENDIF.
*    IF lt_temp-danga_0233 IS NOT INITIAL.
*      lt_temp-dmbtr_0233 = lt_temp-danga_0233 * lt_ztmm0017-menge.
*    ENDIF.
*    IF lt_temp-danga_0166 IS NOT INITIAL.
*      lt_temp-dmbtr_0166 = lt_temp-danga_0166 * lt_ztmm0017-menge.
*    ENDIF.
*    IF lt_temp-danga_0234 IS NOT INITIAL.
*      lt_temp-dmbtr_0234 = lt_temp-danga_0234 * lt_ztmm0017-menge.
*    ENDIF.
*    IF lt_temp-danga_0235 IS NOT INITIAL.
*      lt_temp-dmbtr_0235 = lt_temp-danga_0235 * lt_ztmm0017-menge.
*    ENDIF.
*    IF lt_temp-danga_0236 IS NOT INITIAL.
*      lt_temp-dmbtr_0236 = lt_temp-danga_0236 * lt_ztmm0017-menge.
*    ENDIF.

    COLLECT lt_temp.
    CLEAR lt_temp.
  ENDLOOP.

*** 송장번호 생성.
  LOOP AT lt_tmp_po.
    SELECT SINGLE belnr gjahr
    FROM ekbe
    INTO (lt_tmp_po-belnr, lt_tmp_po-gjahr)
    WHERE ebeln = lt_tmp_po-ebeln
         AND vgabe = 'P'.

    MODIFY lt_tmp_po.
    CLEAR lt_tmp_po.
  ENDLOOP.
  SORT lt_tmp_po ASCENDING BY belnr.

*** 우선 화면 표시용 Grid 생성.
  LOOP AT lt_temp.
*** 등급비율입고 금액 존재 시 등급비율 라인 생성.
    IF lt_temp-dmbtr_0229 IS NOT INITIAL.
*      SELECT SUM( zmenge ) AS menge
*      FROM ztmm0229
*      INTO gt_grid-menge
*      WHERE werks EQ pa_werks
*             AND datab GE so_datab-low
*             AND datai LE so_datab-high
*             AND lifnr EQ lt_temp-lifnr.
      PERFORM select_menge_0229 USING lt_temp-lifnr
                                                CHANGING lv_menge_0229.

      gt_grid-lifnr = lt_temp-lifnr.
      gt_grid-menge = lv_menge_0229.
      gt_grid-dmbtr = lt_temp-dmbtr_0229.
      gt_grid-inti_txt = '등급비율입고'.
      APPEND gt_grid.
      CLEAR lv_menge_0229..
    ENDIF.

*** 현금월말조건 금액 존재 시 등급비율 라인 생성.
    IF lt_temp-dmbtr_0230 IS NOT INITIAL.
      gt_grid-lifnr = lt_temp-lifnr.
      gt_grid-menge = lt_temp-menge.
      gt_grid-dmbtr = lt_temp-dmbtr_0230.
      gt_grid-inti_txt = '현금월말조건'.
      APPEND gt_grid.
    ENDIF.

*** 품질보증달성 금액 존재 시 등급비율 라인 생성.
    IF lt_temp-dmbtr_0231 IS NOT INITIAL.
*** 인천의 경우 품질보증을 작월 기준으로 금월에 적용.
*** 형후 변경 시 로직 점검해야 함.
*** 우선 작월 기간 생성.
      CALL FUNCTION 'RP_CALC_DATE_IN_INTERVAL'
        EXPORTING
          date      = so_datab-low
          days      = '00'
          months    = '01'
          signum    = '-'
          years     = '00'
        IMPORTING
          calc_date = lv_sdate.

      CALL FUNCTION 'RP_LAST_DAY_OF_MONTHS'
        EXPORTING
          day_in            = lv_sdate "해당월의 1일.
        IMPORTING
          last_day_of_month = lv_ldate "해당월의 마지막 일자.
        EXCEPTIONS
          day_in_no_date    = 1
          OTHERS            = 2.

      lt_date-low = lv_sdate.
      lt_date-high = lv_ldate.
      lt_date-sign = 'I'.
      lt_date-option = 'BT'.
      APPEND lt_date.
******
*** 기간 내 품질보증 수량.
      SELECT SUM( menge )
      FROM ztmm0239
      INTO lv_menge_0231
      WHERE werks EQ '3000'
           AND ztype EQ 'KP4'
           AND budat IN lt_date.

      gt_grid-lifnr = lt_temp-lifnr.
      gt_grid-menge = lv_menge_0231.
      gt_grid-dmbtr = lt_temp-dmbtr_0231.
      gt_grid-inti_txt = '품질보증달성'.
      APPEND gt_grid.
      CLEAR lv_menge_0231.
    ENDIF.

*** 하치장지원 금액 존재 시 등급비율 라인 생성.
    IF lt_temp-dmbtr_0232 IS NOT INITIAL.
      gt_grid-lifnr = lt_temp-lifnr.
      gt_grid-menge = lt_temp-menge.
      gt_grid-dmbtr = lt_temp-dmbtr_0232.
      gt_grid-inti_txt = '하치장지원'.
      APPEND gt_grid.
    ENDIF.

*** 기간목표달성 금액 존재 시 등급비율 라인 생성.
    IF lt_temp-dmbtr_0233 IS NOT INITIAL.
      gt_grid-lifnr = lt_temp-lifnr.
      gt_grid-menge = lt_temp-menge.
      gt_grid-dmbtr = lt_temp-dmbtr_0233.
      gt_grid-inti_txt = '기간목표달성'.
      APPEND gt_grid.
    ENDIF.

*** 수량인센티브 금액 존재 시 등급비율 라인 생성.
    IF lt_temp-dmbtr_0234 IS NOT INITIAL.
      gt_grid-lifnr = lt_temp-lifnr.
      gt_grid-menge = lt_temp-menge.
      gt_grid-dmbtr = lt_temp-dmbtr_0234.
      gt_grid-inti_txt = '수량인센티브'.
      APPEND gt_grid.
    ENDIF.

*** 금융지원비 금액 존재 시 등급비율 라인 생성.
    IF lt_temp-dmbtr_0235 IS NOT INITIAL.
      gt_grid-lifnr = lt_temp-lifnr.
      gt_grid-menge = lt_temp-menge.
      gt_grid-dmbtr = lt_temp-dmbtr_0235.
      gt_grid-inti_txt = '금융지원비'.
      APPEND gt_grid.
    ENDIF.

*** 원거리할증 금액 존재 시 등급비율 라인 생성.
    IF lt_temp-dmbtr_0166 IS NOT INITIAL.
      gt_grid-lifnr = lt_temp-lifnr.
      gt_grid-menge = lt_temp-menge.
      gt_grid-dmbtr = lt_temp-dmbtr_0166.
      gt_grid-inti_txt = '원거리할증'.
      APPEND gt_grid.
    ENDIF.

*** 일일수량인티 금액 존재 시 등급비율 라인 생성.
    IF lt_temp-dmbtr_0236 IS NOT INITIAL.
*** 일일 수량 인센티브 수량 계산 방식 변경,
*** 일일 인티 적용 받느냐 받지 않느냐에 따른 수량 계산.
*      SELECT SUM( zmenge ) AS menge
*      FROM ztmm0236
*      INTO gt_grid-menge
*      WHERE werks EQ pa_werks
*             AND datab GE so_datab-low
*             AND datai LE so_datab-high
*             AND lifnr EQ lt_temp-lifnr.
      PERFORM select_menge_0236 USING lt_temp-lifnr
                                                CHANGING lv_menge_0236.

      gt_grid-lifnr = lt_temp-lifnr.
      gt_grid-menge = lv_menge_0236.
      gt_grid-dmbtr = lt_temp-dmbtr_0236.
      gt_grid-inti_txt = '일일수량인티'.
      APPEND gt_grid.
      CLEAR lv_menge_0236.
    ENDIF.


*** A01 금액 존재 시 등급비율 라인 생성.
    IF lt_temp-dmbtr_a01 IS NOT INITIAL.
      SELECT SINGLE zscextt_nm AS init_txt
      INTO gt_grid-inti_txt
      FROM ztmm0263
      WHERE zscextt EQ 'A01'.

      gt_grid-lifnr = lt_temp-lifnr.
      gt_grid-menge = lt_temp-menge.
      gt_grid-dmbtr = lt_temp-dmbtr_a01.
*      gt_grid-inti_txt = '기간목표달성'.
      APPEND gt_grid.
    ENDIF.

*** A02 금액 존재 시 등급비율 라인 생성.
    IF lt_temp-dmbtr_a02 IS NOT INITIAL.
      SELECT SINGLE zscextt_nm AS init_txt
      INTO gt_grid-inti_txt
      FROM ztmm0263
      WHERE zscextt EQ 'A02'.

      gt_grid-lifnr = lt_temp-lifnr.
      gt_grid-menge = lt_temp-menge.
      gt_grid-dmbtr = lt_temp-dmbtr_a02.
*      gt_grid-inti_txt = '기간목표달성'.
      APPEND gt_grid.
    ENDIF.

*** A03 금액 존재 시 등급비율 라인 생성.
    IF lt_temp-dmbtr_a03 IS NOT INITIAL.
      SELECT SINGLE zscextt_nm AS init_txt
      INTO gt_grid-inti_txt
      FROM ztmm0263
      WHERE zscextt EQ 'A03'.

      gt_grid-lifnr = lt_temp-lifnr.
      gt_grid-menge = lt_temp-menge.
      gt_grid-dmbtr = lt_temp-dmbtr_a03.
*      gt_grid-inti_txt = '기간목표달성'.
      APPEND gt_grid.
    ENDIF.

*** A04 금액 존재 시 등급비율 라인 생성.
    IF lt_temp-dmbtr_a04 IS NOT INITIAL.
      SELECT SINGLE zscextt_nm AS init_txt
      INTO gt_grid-inti_txt
      FROM ztmm0263
      WHERE zscextt EQ 'A04'.

      gt_grid-lifnr = lt_temp-lifnr.
      gt_grid-menge = lt_temp-menge.
      gt_grid-dmbtr = lt_temp-dmbtr_a04.
*      gt_grid-inti_txt = '기간목표달성'.
      APPEND gt_grid.
    ENDIF.

*** A05 금액 존재 시 등급비율 라인 생성.
    IF lt_temp-dmbtr_a05 IS NOT INITIAL.
      SELECT SINGLE zscextt_nm AS init_txt
      INTO gt_grid-inti_txt
      FROM ztmm0263
      WHERE zscextt EQ 'A05'.

      gt_grid-lifnr = lt_temp-lifnr.
      gt_grid-menge = lt_temp-menge.
      gt_grid-dmbtr = lt_temp-dmbtr_a05.
*      gt_grid-inti_txt = '기간목표달성'.
      APPEND gt_grid.
    ENDIF.

*** A06 금액 존재 시 등급비율 라인 생성.
    IF lt_temp-dmbtr_a06 IS NOT INITIAL.
      SELECT SINGLE zscextt_nm AS init_txt
      INTO gt_grid-inti_txt
      FROM ztmm0263
      WHERE zscextt EQ 'A06'.

      gt_grid-lifnr = lt_temp-lifnr.
      gt_grid-menge = lt_temp-menge.
      gt_grid-dmbtr = lt_temp-dmbtr_a06.
*      gt_grid-inti_txt = '기간목표달성'.
      APPEND gt_grid.
    ENDIF.

*** A07 금액 존재 시 등급비율 라인 생성.
    IF lt_temp-dmbtr_a07 IS NOT INITIAL.
      SELECT SINGLE zscextt_nm AS init_txt
      INTO gt_grid-inti_txt
      FROM ztmm0263
      WHERE zscextt EQ 'A01'.

      gt_grid-lifnr = lt_temp-lifnr.
      gt_grid-menge = lt_temp-menge.
      gt_grid-dmbtr = lt_temp-dmbtr_a07.
*      gt_grid-inti_txt = '기간목표달성'.
      APPEND gt_grid.
    ENDIF.

*** A08 금액 존재 시 등급비율 라인 생성.
    IF lt_temp-dmbtr_a08 IS NOT INITIAL.
      SELECT SINGLE zscextt_nm AS init_txt
      INTO gt_grid-inti_txt
      FROM ztmm0263
      WHERE zscextt EQ 'A08'.

      gt_grid-lifnr = lt_temp-lifnr.
      gt_grid-menge = lt_temp-menge.
      gt_grid-dmbtr = lt_temp-dmbtr_a08.
*      gt_grid-inti_txt = '기간목표달성'.
      APPEND gt_grid.
    ENDIF.

*** A09 금액 존재 시 등급비율 라인 생성.
    IF lt_temp-dmbtr_a09 IS NOT INITIAL.
      SELECT SINGLE zscextt_nm AS init_txt
      INTO gt_grid-inti_txt
      FROM ztmm0263
      WHERE zscextt EQ 'A09'.

      gt_grid-lifnr = lt_temp-lifnr.
      gt_grid-menge = lt_temp-menge.
      gt_grid-dmbtr = lt_temp-dmbtr_a09.
*      gt_grid-inti_txt = '기간목표달성'.
      APPEND gt_grid.
    ENDIF.

*** A10 금액 존재 시 등급비율 라인 생성.
    IF lt_temp-dmbtr_a10 IS NOT INITIAL.
      SELECT SINGLE zscextt_nm AS init_txt
      INTO gt_grid-inti_txt
      FROM ztmm0263
      WHERE zscextt EQ 'A10'.

      gt_grid-lifnr = lt_temp-lifnr.
      gt_grid-menge = lt_temp-menge.
      gt_grid-dmbtr = lt_temp-dmbtr_a10.
*      gt_grid-inti_txt = '기간목표달성'.
      APPEND gt_grid.
    ENDIF.

*** A11 금액 존재 시 등급비율 라인 생성.
    IF lt_temp-dmbtr_a11 IS NOT INITIAL.
      SELECT SINGLE zscextt_nm AS init_txt
      INTO gt_grid-inti_txt
      FROM ztmm0263
      WHERE zscextt EQ 'A11'.

      gt_grid-lifnr = lt_temp-lifnr.
      gt_grid-menge = lt_temp-menge.
      gt_grid-dmbtr = lt_temp-dmbtr_a11.
*      gt_grid-inti_txt = '기간목표달성'.
      APPEND gt_grid.
    ENDIF.

*** A12 금액 존재 시 등급비율 라인 생성.
    IF lt_temp-dmbtr_a12 IS NOT INITIAL.
      SELECT SINGLE zscextt_nm AS init_txt
      INTO gt_grid-inti_txt
      FROM ztmm0263
      WHERE zscextt EQ 'A12'.

      gt_grid-lifnr = lt_temp-lifnr.
      gt_grid-menge = lt_temp-menge.
      gt_grid-dmbtr = lt_temp-dmbtr_a12.
*      gt_grid-inti_txt = '기간목표달성'.
      APPEND gt_grid.
    ENDIF.

*** A13 금액 존재 시 등급비율 라인 생성.
    IF lt_temp-dmbtr_a13 IS NOT INITIAL.
      SELECT SINGLE zscextt_nm AS init_txt
      INTO gt_grid-inti_txt
      FROM ztmm0263
      WHERE zscextt EQ 'A13'.

      gt_grid-lifnr = lt_temp-lifnr.
      gt_grid-menge = lt_temp-menge.
      gt_grid-dmbtr = lt_temp-dmbtr_a13.
*      gt_grid-inti_txt = '기간목표달성'.
      APPEND gt_grid.
    ENDIF.


*** 상생지원금 금액 존재 시 등급비율 라인 생성.
    IF lt_temp-dmbtr_win IS NOT INITIAL.
      "gt_grid-inti_txt = '상생지원금'.
      gt_grid-inti_txt = '상생협력금'.

      gt_grid-lifnr = lt_temp-lifnr.
      gt_grid-menge = lt_temp-menge.
      gt_grid-dmbtr = lt_temp-dmbtr_win.
*      gt_grid-inti_txt = '기간목표달성'.
      APPEND gt_grid.
    ENDIF.


*** A16 금액 존재 시 기간목표2 라인 생성._220902(긴급) 해당기능이 없었다(품의서 상신시 누락(월말))
    IF lt_temp-dmbtr_a16 IS NOT INITIAL.
      SELECT SINGLE zscextt_nm AS init_txt
      INTO gt_grid-inti_txt
      FROM ztmm0263
      WHERE zscextt EQ 'A16'.

      gt_grid-lifnr = lt_temp-lifnr.
      gt_grid-menge = lt_temp-menge.
      gt_grid-dmbtr = lt_temp-dmbtr_a16.
*      gt_grid-inti_txt = '기간목표달성'.
      APPEND gt_grid.
    ENDIF.


  ENDLOOP.

  LOOP AT gt_grid.

**** 생성한 임시송장 select.
*    SELECT
*              rbkp~belnr    "송장번호
*              rbkp~gjahr    "송장연도
*              rbkp~zterm    "지급조건
*      INTO (gt_grid-belnr, gt_grid-gjahr, gt_grid-zterm )
*      FROM rbkp
*        INNER JOIN rseg
*           ON rbkp~belnr = rseg~belnr
*          AND rbkp~gjahr = rseg~gjahr
*        WHERE rbkp~blart EQ 'KI'       "MM송장
**            rbkp~blart EQ 'RA' OR       "차후차변
**                rbkp~blart EQ 'A4' )        "전자세금계산서용 송장
**            rbkp~blart EQ 'ER')         "수입송장
**      AND rbkp~vgart EQ 'RD'            "물류송장
*          AND rbkp~rbstat EQ 'A'            "삭제된것 제외
*          AND rbkp~bupla EQ pa_werks
*          AND rbkp~bldat IN so_datab
*          AND rbkp~lifnr IN so_lifnr
*          AND rbkp~stblg EQ space.
*    ENDSELECT.

    LOOP AT lt_tmp_po WHERE lifnr = gt_grid-lifnr
                        AND belnr NE '5105621252'
                        AND belnr NE '5105621253'
                        AND belnr NE '5105620046'
                        AND belnr NE '5105620041'.

      IF gt_grid-belnr IS INITIAL AND gt_grid-gjahr IS INITIAL.
        gt_grid-belnr = lt_tmp_po-belnr.
        gt_grid-gjahr = lt_tmp_po-gjahr.
      ELSE.
        IF gt_grid-belnr EQ lt_tmp_po-belnr.
          CONTINUE.
        ELSE.
          IF gt_grid-belnr2 IS INITIAL.
            gt_grid-belnr2 = lt_tmp_po-belnr.
            gt_grid-gjahr = lt_tmp_po-gjahr.
          ELSE.
            IF gt_grid-belnr2 EQ lt_tmp_po-belnr.
              CONTINUE.
            ELSE.
              IF gt_grid-belnr3 IS INITIAL.
                gt_grid-belnr3 = lt_tmp_po-belnr.
                gt_grid-gjahr = lt_tmp_po-gjahr.
              ELSE.
                IF gt_grid-belnr3 EQ lt_tmp_po-belnr.
                  CONTINUE.
                ELSE.
                  IF gt_grid-belnr4 IS INITIAL.
                    gt_grid-belnr4 = lt_tmp_po-belnr.
                    gt_grid-gjahr = lt_tmp_po-gjahr.
                  ELSE.
                    IF gt_grid-belnr4 EQ lt_tmp_po-belnr.
                      CONTINUE.
                    ELSE.
                      IF gt_grid-belnr5 IS INITIAL.
                        gt_grid-belnr5 = lt_tmp_po-belnr.
                        gt_grid-gjahr = lt_tmp_po-gjahr.
                      ELSE.
                        IF gt_grid-belnr5 EQ lt_tmp_po-belnr.
                          CONTINUE.
                        ENDIF.
                      ENDIF.
                    ENDIF.
                  ENDIF.
                ENDIF.
              ENDIF.
            ENDIF.
          ENDIF.
        ENDIF.
      ENDIF.
    ENDLOOP.

    CLEAR lv_zscrdno.

*** 검색된 송장이 이미 품의 결재를 탄 건인지 여부 확인.
    SELECT SINGLE zscrdno
    FROM ztmm0243
    INTO lv_zscrdno
    WHERE belnr EQ gt_grid-belnr
         AND gjahr EQ gt_grid-gjahr.

    IF lv_zscrdno IS NOT INITIAL.
      DELETE gt_grid INDEX sy-tabix.
      CONTINUE.
    ENDIF.


    IF lv_zscrdnp IS INITIAL.
      lv_zscrdnp = '00010'.
      gt_grid-zscrdnp = lv_zscrdnp.
    ELSE.
      lv_zscrdnp = lv_zscrdnp + 10.
      gt_grid-zscrdnp = lv_zscrdnp.
    ENDIF.

    gt_grid-wmwst1 = gt_grid-dmbtr / 10.
    gt_grid-rmwwr = gt_grid-dmbtr + gt_grid-wmwst1.
    gt_grid-danga_bill = gt_grid-dmbtr / gt_grid-menge.

*** 공급업체명.
    SELECT SINGLE name1
    FROM lfa1
    INTO gt_grid-name1
    WHERE lifnr EQ gt_grid-lifnr.

*** 지급조건 우선 검색.
    SELECT SINGLE zterm
    FROM rbkp
    INTO gt_grid-zterm
    WHERE belnr = gt_grid-belnr
         AND gjahr = gt_grid-gjahr.

*** 송장에 지급조건이 없는 경우 공급업체 마스터에서.
    IF gt_grid-zterm IS INITIAL.
      SELECT SINGLE zterm
      FROM lfm1
      INTO gt_grid-zterm
      WHERE lifnr EQ gt_grid-lifnr.
    ENDIF.

*** 지급조건 명.
    SELECT SINGLE text1 AS zterm_txt
    FROM t052u
    INTO gt_grid-zterm_txt
    WHERE zterm = gt_grid-zterm.

    MODIFY  gt_grid.
    CLEAR gt_grid.
  ENDLOOP.
  CLEAR lv_zscrdnp.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  GET_INCENTIVE_0229
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_LT_ZTMM0017_WERKS  text
*      -->P_LT_ZTMM0017_LIFNR  text
*      -->P_LT_ZTMM0017_LIFNR2  text
*      -->P_LT_ZTMM0017_ZLEVEL  text
*      -->P_LT_ZTMM0017_ZTYPE  text
*      -->P_LT_ZTMM0017_BUDAT  text
*      -->P_LT_ZTMM0017_MENGE  text
*      <--P_LT_TEMP_DANGA_0229  text
*----------------------------------------------------------------------*
FORM get_incentive_0229  USING p_werks p_lifnr p_lifnr2 p_zlevel
                                                    p_ztype p_budat p_menge
                                         CHANGING p_danga_0229.

  DATA: lv_cnt(1) TYPE n.
  DATA: lv_zmenge LIKE ztmm0229-zmenge.
  DATA: lv_loop(1) TYPE n.
  DATA: lv_zlvl LIKE ztmm0238-zlvl_0229.

*** 지원금 단가 선택 시 우선 등급선택기준을 통해 적용등급 선택.
*** 선택 기준이 1 = 검수등급. 2 = 판정등급.
  SELECT SINGLE zlvl_0229
  FROM ztmm0238
  INTO lv_zlvl
  WHERE werks EQ p_werks
      AND datab LE p_budat
      AND datai GE p_budat
      AND lvorm EQ ''
      AND zgubun EQ ''.

  IF lv_zlvl EQ '1'.   "검수등급.
    SELECT *
    FROM ztmm0229
    INTO CORRESPONDING FIELDS OF TABLE gt_0229
    WHERE werks EQ p_werks
         AND lifnr EQ p_lifnr
         AND ( zlevel1 EQ p_ztype
           OR zlevel2 EQ p_ztype
           OR zlevel3 EQ p_ztype
           OR zlevel4 EQ p_ztype
           OR zlevel5 EQ p_ztype
           OR zlevel6 EQ p_ztype
           OR zlevel7 EQ p_ztype )
          AND datab LE p_budat
          AND datai GE p_budat
          AND zgubun EQ ''   "마감되지 않은 건.
          AND lvorm EQ ''.
  ELSEIF lv_zlvl EQ '2'.    "판정등급.
    SELECT *
    FROM ztmm0229
    INTO CORRESPONDING FIELDS OF TABLE gt_0229
    WHERE werks EQ p_werks
         AND lifnr EQ p_lifnr
         AND ( zlevel1 EQ p_zlevel
           OR zlevel2 EQ p_zlevel
           OR zlevel3 EQ p_zlevel
           OR zlevel4 EQ p_zlevel
           OR zlevel5 EQ p_zlevel
           OR zlevel6 EQ p_zlevel
           OR zlevel7 EQ p_zlevel )
          AND datab LE p_budat
          AND datai GE p_budat
          AND zgubun EQ ''   "마감되지 않은 건.
          AND lvorm EQ ''.
  ENDIF.

  DESCRIBE TABLE gt_0229 LINES lv_cnt.

  IF lv_cnt GE 2.
    SORT gt_0229 DESCENDING BY datab.
    READ TABLE gt_0229 INDEX 1.
*** 정기지급이면 단가 삭제.
    IF gt_0229-zpacond EQ '2'.
      CLEAR: p_danga_0229.
    ELSE.
*** 입력된 구간 확인.
      IF gt_0229-bmenge1 > 0 AND gt_0229-bmenge2 < 1.
        lv_loop = 1.
      ELSEIF gt_0229-bmenge2 > 0 AND gt_0229-bmenge3 < 1.
        lv_loop = 2.
      ELSEIF gt_0229-bmenge3 > 0 AND gt_0229-bmenge4 < 1.
        lv_loop = 3.
      ELSEIF gt_0229-bmenge4 > 0 AND gt_0229-bmenge5 < 1.
        lv_loop = 4.
      ELSEIF gt_0229-bmenge5 > 0.
        lv_loop = 5.
      ENDIF.

*** 입고 시 주는 비용이 아니면 입고량 더할 필요 없음.
      lv_zmenge = gt_0229-zmenge." + p_menge.

      CASE lv_loop.
        WHEN 1.
          IF lv_zmenge GE gt_0229-bmenge1.
            p_danga_0229 = gt_0229-danga1.
          ENDIF.
        WHEN 2.
          IF ( lv_zmenge GE gt_0229-bmenge1 AND lv_zmenge LT gt_0229-bmenge2 ).
            p_danga_0229 = gt_0229-danga1.
          ELSEIF lv_zmenge GE gt_0229-bmenge2.
            p_danga_0229 = gt_0229-danga2.
          ENDIF.
        WHEN 3.
          IF ( lv_zmenge GE gt_0229-bmenge1 AND lv_zmenge LT gt_0229-bmenge2 ).
            p_danga_0229 = gt_0229-danga1.
          ELSEIF ( lv_zmenge GE gt_0229-bmenge2 AND lv_zmenge LT gt_0229-bmenge3 ).
            p_danga_0229 = gt_0229-danga2.
          ELSEIF lv_zmenge GE gt_0229-bmenge3.
            p_danga_0229 = gt_0229-danga3.
          ENDIF.
        WHEN 4.
          IF ( lv_zmenge GE gt_0229-bmenge1 AND lv_zmenge LT gt_0229-bmenge2 ).
            p_danga_0229 = gt_0229-danga1.
          ELSEIF ( lv_zmenge GE gt_0229-bmenge2 AND lv_zmenge LT gt_0229-bmenge3 ).
            p_danga_0229 = gt_0229-danga2.
          ELSEIF ( lv_zmenge GE gt_0229-bmenge3 AND lv_zmenge LT gt_0229-bmenge4 ).
            p_danga_0229 = gt_0229-danga3.
          ELSEIF lv_zmenge GE gt_0229-bmenge4.
            p_danga_0229 = gt_0229-danga4.
          ENDIF.
        WHEN 5.
          IF ( lv_zmenge GE gt_0229-bmenge1 AND lv_zmenge LT gt_0229-bmenge2 ).
            p_danga_0229 = gt_0229-danga1.
          ELSEIF ( lv_zmenge GE gt_0229-bmenge2 AND lv_zmenge LT gt_0229-bmenge3 ).
            p_danga_0229 = gt_0229-danga2.
          ELSEIF ( lv_zmenge GE gt_0229-bmenge3 AND lv_zmenge LT gt_0229-bmenge4 ).
            p_danga_0229 = gt_0229-danga3.
          ELSEIF ( lv_zmenge GE gt_0229-bmenge4 AND lv_zmenge LT gt_0229-bmenge5 ).
            p_danga_0229 = gt_0229-danga4.
          ELSEIF lv_zmenge GE gt_0229-bmenge5.
            p_danga_0229 = gt_0229-danga5.
          ENDIF.
      ENDCASE.
    ENDIF.
  ELSEIF lv_cnt EQ 1.
    READ TABLE gt_0229 INDEX 1.
*** U1. 정기지급이면 단가 삭제.
    IF gt_0229-zpacond EQ '2'.
      CLEAR: p_danga_0229.
    ELSE.
*** 입력된 구간 확인.
      IF gt_0229-bmenge1 > 0 AND gt_0229-bmenge2 < 1.
        lv_loop = 1.
      ELSEIF gt_0229-bmenge2 > 0 AND gt_0229-bmenge3 < 1.
        lv_loop = 2.
      ELSEIF gt_0229-bmenge3 > 0 AND gt_0229-bmenge4 < 1.
        lv_loop = 3.
      ELSEIF gt_0229-bmenge4 > 0 AND gt_0229-bmenge5 < 1.
        lv_loop = 4.
      ELSEIF gt_0229-bmenge5 > 0.
        lv_loop = 5.
      ENDIF.

*** 입고 시 주는 비용이 아니면 입고량 더할 필요 없음.
      lv_zmenge = gt_0229-zmenge." + p_menge.

      CASE lv_loop.
        WHEN 1.
          IF lv_zmenge GE gt_0229-bmenge1.
            p_danga_0229 = gt_0229-danga1.
          ENDIF.
        WHEN 2.
          IF ( lv_zmenge GE gt_0229-bmenge1 AND lv_zmenge LT gt_0229-bmenge2 ).
            p_danga_0229 = gt_0229-danga1.
          ELSEIF lv_zmenge GE gt_0229-bmenge2.
            p_danga_0229 = gt_0229-danga2.
          ENDIF.
        WHEN 3.
          IF ( lv_zmenge GE gt_0229-bmenge1 AND lv_zmenge LT gt_0229-bmenge2 ).
            p_danga_0229 = gt_0229-danga1.
          ELSEIF ( lv_zmenge GE gt_0229-bmenge2 AND lv_zmenge LT gt_0229-bmenge3 ).
            p_danga_0229 = gt_0229-danga2.
          ELSEIF lv_zmenge GE gt_0229-bmenge3.
            p_danga_0229 = gt_0229-danga3.
          ENDIF.
        WHEN 4.
          IF ( lv_zmenge GE gt_0229-bmenge1 AND lv_zmenge LT gt_0229-bmenge2 ).
            p_danga_0229 = gt_0229-danga1.
          ELSEIF ( lv_zmenge GE gt_0229-bmenge2 AND lv_zmenge LT gt_0229-bmenge3 ).
            p_danga_0229 = gt_0229-danga2.
          ELSEIF ( lv_zmenge GE gt_0229-bmenge3 AND lv_zmenge LT gt_0229-bmenge4 ).
            p_danga_0229 = gt_0229-danga3.
          ELSEIF lv_zmenge GE gt_0229-bmenge4.
            p_danga_0229 = gt_0229-danga4.
          ENDIF.
        WHEN 5.
          IF ( lv_zmenge GE gt_0229-bmenge1 AND lv_zmenge LT gt_0229-bmenge2 ).
            p_danga_0229 = gt_0229-danga1.
          ELSEIF ( lv_zmenge GE gt_0229-bmenge2 AND lv_zmenge LT gt_0229-bmenge3 ).
            p_danga_0229 = gt_0229-danga2.
          ELSEIF ( lv_zmenge GE gt_0229-bmenge3 AND lv_zmenge LT gt_0229-bmenge4 ).
            p_danga_0229 = gt_0229-danga3.
          ELSEIF ( lv_zmenge GE gt_0229-bmenge4 AND lv_zmenge LT gt_0229-bmenge5 ).
            p_danga_0229 = gt_0229-danga4.
          ELSEIF lv_zmenge GE gt_0229-bmenge5.
            p_danga_0229 = gt_0229-danga5.
          ENDIF.
      ENDCASE.
    ENDIF.
  ELSE.
    CLEAR p_danga_0229.
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  GET_INCENTIVE_0230
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_LT_ZTMM0017_WERKS  text
*      -->P_LT_ZTMM0017_LIFNR  text
*      -->P_LT_ZTMM0017_LIFNR2  text
*      -->P_LT_ZTMM0017_ZLEVEL  text
*      -->P_LT_ZTMM0017_ZTYPE  text
*      -->P_LT_ZTMM0017_BUDAT  text
*      -->P_LT_ZTMM0017_MENGE  text
*      <--P_LT_TEMP_DANGA_0230  text
*----------------------------------------------------------------------*
FORM get_incentive_0230  USING p_werks p_lifnr p_lifnr2 p_zlevel
                                                    p_ztype p_budat p_menge
                                         CHANGING p_danga_0230.
*** U2. 현금월말조건 변경.
*** 평균과 비교 아닌 제한량과 비교로 단가 표시.

  DATA: lv_cnt(1) TYPE n.

  SELECT *
  FROM ztmm0230
  INTO CORRESPONDING FIELDS OF TABLE gt_0230
  WHERE werks EQ p_werks
       AND lifnr EQ p_lifnr
        AND datab LE p_budat
        AND datai GE p_budat
        AND zgubun EQ ''
        AND lvorm EQ ''.

  DESCRIBE TABLE gt_0230 LINES lv_cnt.

*** U2. 현금월말조건 변경.
*** 평균과 비교 아닌 제한량과 비교로 단가 표시.
  IF lv_cnt GE 2.
    SORT gt_0230 DESCENDING BY datab.
    READ TABLE gt_0230 INDEX 1.
*** 정기지급이면 단가 삭제.
    IF gt_0230-zpacond EQ '2'.
      CLEAR p_danga_0230.
    ELSE.
*      IF gt_0230-amenge GE gt_0230-bmenge. U2.
      IF gt_0230-zmenge GE gt_0230-bmenge. "U2.
        p_danga_0230 = gt_0230-danga.
      ELSE.
        CLEAR p_danga_0230.
      ENDIF.
    ENDIF.
  ELSEIF lv_cnt EQ 1.
*** 정기지급이면 단가 삭제.
    READ TABLE gt_0230 INDEX 1.
    IF gt_0230-zpacond EQ '2'.
      CLEAR p_danga_0230.
    ELSE.
*      IF gt_0230-amenge GE gt_0230-bmenge. U2.
      IF gt_0230-zmenge GE gt_0230-bmenge. "U2.
        p_danga_0230 = gt_0230-danga.
      ENDIF.
    ENDIF.
  ELSE.
    CLEAR p_danga_0230.
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  GET_INCENTIVE_0231
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_LT_ZTMM0017_WERKS  text
*      -->P_LT_ZTMM0017_LIFNR  text
*      -->P_LT_ZTMM0017_LIFNR2  text
*      -->P_LT_ZTMM0017_ZLEVEL  text
*      -->P_LT_ZTMM0017_ZTYPE  text
*      -->P_LT_ZTMM0017_BUDAT  text
*      -->P_LT_ZTMM0017_MENGE  text
*      -->P_LT_ZTMM0017_ZMWGT  text
*      <--P_LT_TEMP_DANGA_0231  text
*----------------------------------------------------------------------*
FORM get_incentive_0231  USING p_werks p_lifnr p_lifnr2 p_zlevel
                                                    p_ztype p_budat p_menge p_zmwgt
                                         CHANGING p_danga_0231.

  DATA: lv_cnt(1) TYPE n.
  DATA: lv_cnt2(1) TYPE n.
  DATA: lv_lifnr2 LIKE lfa1-lifnr.

  DATA: lt_0231 LIKE gt_0231 OCCURS 0 WITH HEADER LINE.
*** U1. 정기지급인 경우 저장된 단가 표시.
  DATA: lv_zlvl LIKE ztmm0238-zlvl_0229.

*** 지원금 단가 선택 시 우선 등급선택기준을 통해 적용등급 선택.
*** 선택 기준이 1 = 검수등급. 2 = 판정등급.
  SELECT SINGLE zlvl_0231
  FROM ztmm0238
  INTO lv_zlvl
  WHERE werks EQ p_werks
      AND datab LE p_budat
      AND datai GE p_budat
      AND lvorm EQ ''
      AND zgubun EQ ''.

  IF lv_zlvl EQ '1'.
    SELECT *
    FROM ztmm0231
    INTO CORRESPONDING FIELDS OF TABLE gt_0231
    WHERE werks EQ p_werks
         AND lifnr EQ p_lifnr
         AND zlevel EQ p_ztype
         AND datab LE p_budat
         AND datai GE p_budat
         AND zgubun EQ ''
         AND lvorm EQ ''.
  ELSEIF lv_zlvl EQ '2'.
    SELECT *
    FROM ztmm0231
    INTO CORRESPONDING FIELDS OF TABLE gt_0231
    WHERE werks EQ p_werks
         AND lifnr EQ p_lifnr
         AND zlevel EQ p_zlevel
         AND datab LE p_budat
         AND datai GE p_budat
         AND zgubun EQ ''
         AND lvorm EQ ''.
  ENDIF.

  DESCRIBE TABLE gt_0231 LINES lv_cnt.

  IF lv_cnt GE 2.   "2개 이상이면 우선 실공급업체 동일한 항목 검색.
    LOOP AT gt_0231 WHERE lifnr2 = p_lifnr2.
      MOVE-CORRESPONDING gt_0231 TO lt_0231.
      APPEND lt_0231.
    ENDLOOP.

    IF lt_0231[] IS NOT INITIAL.   "실공급업체 동일 데이터 존재.
      DESCRIBE TABLE lt_0231 LINES lv_cnt2.
      IF lv_cnt2 GE 2.   "실공급업체 동일 데이터 2개 이상이면 가장 최근 등록분.
        SORT lt_0231 DESCENDING BY datab.
        READ TABLE lt_0231 INDEX 1.
*** 정기지급이면 단가 삭제.
        IF lt_0231-zpacond EQ '2'.
          CLEAR p_danga_0231.
        ELSE.
*** 지급조건과 감가 기준으로 단가 선택.
          IF p_zmwgt LE lt_0231-zmwgt.
            p_danga_0231 = lt_0231-danga.
          ELSE.
            CLEAR p_danga_0231.
          ENDIF.
        ENDIF.
      ELSE.
*** 1개면 해당 건 단가 적용.
        READ TABLE lt_0231 INDEX 1.
*** 정기지급이면 단가 삭제.
        IF lt_0231-zpacond EQ '2'.
          CLEAR p_danga_0231.
        ELSE.
*** 지급조건과 감가 기준으로 단가 선택.
          IF p_zmwgt LE lt_0231-zmwgt.
            p_danga_0231 = lt_0231-danga.
          ELSE.
            CLEAR p_danga_0231.
          ENDIF.
        ENDIF.
      ENDIF.
    ELSE.   "동일한 실공급업체 미존재.
      DESCRIBE TABLE gt_0231 LINES lv_cnt2.
      IF lv_cnt2 GE 2.
        SORT gt_0231 DESCENDING BY datab.
        READ TABLE gt_0231 INDEX 1.
*** 정기지급이면 단가 삭제.
        IF gt_0231-zpacond EQ '2'.
          CLEAR p_danga_0231.
        ELSE.
          IF p_zmwgt LE gt_0231-zmwgt.
            p_danga_0231 = gt_0231-danga.
          ELSE.
            CLEAR p_danga_0231.
          ENDIF.
        ENDIF.
      ELSE.
*** 1개면 해당 건 단가 적용.
        READ TABLE gt_0231 INDEX 1.
*** 정기지급이면 단가 삭제.
        IF gt_0231-zpacond EQ '2'.
          CLEAR p_danga_0231.
        ELSE.
*** 지급조건과 감가 기준으로 단가 선택.
          IF p_zmwgt LE gt_0231-zmwgt.
            p_danga_0231 = gt_0231-danga.
          ELSE.
            CLEAR p_danga_0231.
          ENDIF.
        ENDIF.
      ENDIF.
    ENDIF.

  ELSEIF lv_cnt EQ 1.
*** 1개면 해당 건 단가 적용.
    READ TABLE gt_0231 INDEX 1.
*** 정기지급이면 단가 삭제.
    IF gt_0231-zpacond EQ '2'.
      CLEAR p_danga_0231.
    ELSE.
*** 지급조건과 감가 기준으로 단가 선택.
      IF p_zmwgt LE gt_0231-zmwgt.
        p_danga_0231 = gt_0231-danga.
      ELSE.
        CLEAR p_danga_0231.
      ENDIF.
    ENDIF.
  ELSE.
    CLEAR p_danga_0231.
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  GET_INCENTIVE_0232
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_LT_ZTMM0017_WERKS  text
*      -->P_LT_ZTMM0017_LIFNR  text
*      -->P_LT_ZTMM0017_LIFNR2  text
*      -->P_LT_ZTMM0017_ZLEVEL  text
*      -->P_LT_ZTMM0017_ZTYPE  text
*      -->P_LT_ZTMM0017_BUDAT  text
*      -->P_LT_ZTMM0017_MENGE  text
*      <--P_LT_TEMP_DANGA_0232  text
*----------------------------------------------------------------------*
FORM get_incentive_0232  USING p_werks p_lifnr p_lifnr2 p_zlevel
                                                    p_ztype p_budat p_menge
                                         CHANGING p_danga_0232.


  DATA: lv_cnt(1) TYPE n.
  DATA: lv_zlvl LIKE ztmm0238-zlvl_0229.


*** 지원금 단가 선택 시 우선 등급선택기준을 통해 적용등급 선택.
*** 선택 기준이 1 = 검수등급. 2 = 판정등급.
  SELECT SINGLE zlvl_0232
  FROM ztmm0238
  INTO lv_zlvl
  WHERE werks EQ p_werks
      AND datab LE p_budat
      AND datai GE p_budat
      AND lvorm EQ ''
      AND zgubun EQ ''.

  IF lv_zlvl EQ '1'.
*** 하치장지원 등급 입력 여부로 나뉨.
    SELECT *
    FROM ztmm0232
    INTO CORRESPONDING FIELDS OF TABLE gt_0232
    WHERE werks EQ p_werks
         AND lifnr EQ p_lifnr
         AND zlevel EQ p_ztype
         AND datab LE p_budat
         AND datai GE p_budat
         AND zgubun EQ ''
         AND lvorm EQ ''.
  ELSEIF lv_zlvl EQ '2'.
    SELECT *
    FROM ztmm0232
    INTO CORRESPONDING FIELDS OF TABLE gt_0232
    WHERE werks EQ p_werks
         AND lifnr EQ p_lifnr
         AND zlevel EQ p_zlevel
         AND datab LE p_budat
         AND datai GE p_budat
         AND zgubun EQ ''
         AND lvorm EQ ''.
  ENDIF.

*** 동일한 등급의 마스터가 없을 경우 등급없는 마스터를 대상으로.
  IF gt_0232[] IS INITIAL.
    SELECT *
    FROM ztmm0232
    INTO CORRESPONDING FIELDS OF TABLE gt_0232
    WHERE werks EQ p_werks
         AND lifnr EQ p_lifnr
         AND datab LE p_budat
         AND datai GE p_budat
         AND lvorm EQ ''.
  ENDIF.

  DESCRIBE TABLE gt_0232 LINES lv_cnt.

  IF lv_cnt GE 2.
    SORT gt_0232 DESCENDING BY datab.
    READ TABLE gt_0232 INDEX 1.
*** 정기지급이면 단가 삭제.
    IF gt_0232-zpacond EQ '2'.
      CLEAR p_danga_0232.
    ELSE.
      IF p_lifnr2 EQ gt_0232-lifnr.
        IF gt_0232-danga IS NOT INITIAL.
          p_danga_0232 = gt_0232-danga.
        ENDIF.
      ELSE.
        CLEAR p_danga_0232.
      ENDIF.
    ENDIF.
  ELSEIF lv_cnt EQ 1.
    READ TABLE gt_0232 INDEX 1.
*** 정기지급이면 단가 삭제.
    IF gt_0232-zpacond EQ '2'.
      CLEAR p_danga_0232.
    ELSE.
      IF p_lifnr2 EQ gt_0232-lifnr.
        IF gt_0232-danga IS NOT INITIAL.
          p_danga_0232 = gt_0232-danga.
        ENDIF.
      ELSE.
        CLEAR p_danga_0232.
      ENDIF.
    ENDIF.
  ELSE.
    CLEAR p_danga_0232.
  ENDIF.


ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  GET_INCENTIVE_0233
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_LT_ZTMM0017_WERKS  text
*      -->P_LT_ZTMM0017_LIFNR  text
*      -->P_LT_ZTMM0017_LIFNR2  text
*      -->P_LT_ZTMM0017_ZLEVEL  text
*      -->P_LT_ZTMM0017_ZTYPE  text
*      -->P_LT_ZTMM0017_BUDAT  text
*      -->P_LT_ZTMM0017_MENGE  text
*      <--P_LT_TEMP_DANGA_0233  text
*----------------------------------------------------------------------*
FORM get_incentive_0233  USING p_werks p_lifnr p_lifnr2 p_zlevel
                                                    p_ztype p_budat p_menge
                                         CHANGING p_danga_0233.

  DATA: lv_cnt(1) TYPE n.
  DATA: lv_cnt2(1) TYPE n.
  DATA: lv_menge LIKE ztmm0233-bmenge.
**************************************************
  DATA: lt_0233 LIKE gt_0233 OCCURS 0 WITH HEADER LINE.
  DATA: lv_zlvl LIKE ztmm0238-zlvl_0229.


*** 지원금 단가 선택 시 우선 등급선택기준을 통해 적용등급 선택.
*** 선택 기준이 1 = 검수등급. 2 = 판정등급.
  SELECT SINGLE zlvl_0233
  FROM ztmm0238
  INTO lv_zlvl
  WHERE werks EQ p_werks
      AND datab LE p_budat
      AND datai GE p_budat
      AND lvorm EQ ''
      AND zgubun EQ ''.

  IF lv_zlvl EQ '1'.
    SELECT *
    FROM ztmm0233
    INTO CORRESPONDING FIELDS OF TABLE gt_0233
    WHERE werks EQ p_werks
         AND lifnr EQ p_lifnr
         AND ( zlevel1 EQ p_ztype
           OR zlevel2 EQ p_ztype
           OR zlevel3 EQ p_ztype
           OR zlevel4 EQ p_ztype
           OR zlevel5 EQ p_ztype
           OR zlevel6 EQ p_ztype
           OR zlevel7 EQ p_ztype )
          AND datab LE p_budat
          AND datai GE p_budat
          AND zgubun EQ ''
          AND lvorm EQ ''.
  ELSEIF lv_zlvl EQ '2'.
    SELECT *
    FROM ztmm0233
    INTO CORRESPONDING FIELDS OF TABLE gt_0233
    WHERE werks EQ p_werks
         AND lifnr EQ p_lifnr
         AND ( zlevel1 EQ p_zlevel
           OR zlevel2 EQ p_zlevel
           OR zlevel3 EQ p_zlevel
           OR zlevel4 EQ p_zlevel
           OR zlevel5 EQ p_zlevel
           OR zlevel6 EQ p_zlevel
           OR zlevel7 EQ p_zlevel )
          AND datab LE p_budat
          AND datai GE p_budat
          AND zgubun EQ ''
          AND lvorm EQ ''.
  ENDIF.

  DESCRIBE TABLE gt_0233 LINES lv_cnt.

  IF lv_cnt GE 2.   "2개 이상이면 우선 실공급업체 동일한 항목 검색.
    LOOP AT gt_0233 WHERE lifnr2 = p_lifnr2.
      MOVE-CORRESPONDING gt_0233 TO lt_0233.
      APPEND lt_0233.
    ENDLOOP.

    IF lt_0233[] IS NOT INITIAL.   "실공급업체 동일 데이터 존재.
      DESCRIBE TABLE lt_0233 LINES lv_cnt2.
      IF lv_cnt2 GE 2.   "실공급업체 동일 데이터 2개 이상이면 가장 최근 등록분.
        SORT lt_0233 DESCENDING BY datab.
        READ TABLE lt_0233 INDEX 1.
*** 정기지급이면 단가 삭제.
        IF lt_0233-zpacond EQ '2'.
          CLEAR p_danga_0233.
        ELSE.
*** 입고량+누적량이 목표량을 넘어서면 지원금 X.
          IF lt_0233-zuse EQ 'X'.
            lv_menge = lt_0233-zmenge + p_menge.
            IF lt_0233-bmenge GT lv_menge.
              p_danga_0233 = lt_0233-danga.
            ELSE.
              CLEAR p_danga_0233.
            ENDIF.
          ELSE.
            p_danga_0233 = lt_0233-danga.
          ENDIF.
        ENDIF.
      ELSE.
*** 1개면 해당 건 단가 적용.
        READ TABLE lt_0233 INDEX 1.
*** 정기지급이면 단가 삭제.
        IF lt_0233-zpacond EQ '2'.
          CLEAR p_danga_0233.
        ELSE.
*** 지급조건과 감가 기준으로 단가 선택.
          IF lt_0233-zuse EQ 'X'.
            lv_menge = lt_0233-zmenge + p_menge.
            IF lt_0233-bmenge GT lv_menge.
              p_danga_0233 = lt_0233-danga.
            ELSE.
              CLEAR p_danga_0233.
            ENDIF.
          ELSE.
            p_danga_0233 = lt_0233-danga.
          ENDIF.
        ENDIF.
      ENDIF.
    ELSE.   "동일한 실공급업체 미존재.
      DESCRIBE TABLE gt_0233 LINES lv_cnt2.
      IF lv_cnt2 GE 2.
        SORT gt_0233 DESCENDING BY datab.
        READ TABLE gt_0233 INDEX 1.
*** 정기지급이면 단가 삭제.
        IF gt_0233-zpacond EQ '2'.
          CLEAR p_danga_0233.
        ELSE.
          IF gt_0233-zuse EQ 'X'.
            lv_menge = gt_0233-zmenge + p_menge.
            IF gt_0233-bmenge GT lv_menge.
              p_danga_0233 = gt_0233-danga.
            ELSE.
              CLEAR p_danga_0233.
            ENDIF.
          ELSE.
            p_danga_0233 = gt_0233-danga.
          ENDIF.
        ENDIF.
      ELSE.
*** 1개면 해당 건 단가 적용.
        READ TABLE gt_0233 INDEX 1.
*** 정기지급이면 단가 삭제.
        IF gt_0233-zpacond EQ '2'.
          CLEAR p_danga_0233.
        ELSE.
          IF gt_0233-zuse EQ 'X'.
            lv_menge = gt_0233-zmenge + p_menge.
            IF gt_0233-bmenge GT lv_menge.
              p_danga_0233 = gt_0233-danga.
            ELSE.
              CLEAR p_danga_0233.
            ENDIF.
          ELSE.
            p_danga_0233 = gt_0233-danga.
          ENDIF.
        ENDIF.
      ENDIF.
    ENDIF.
  ELSEIF lv_cnt EQ 1.
*** 1개면 해당 건 단가 적용.
    READ TABLE gt_0233 INDEX 1.
*** 정기지급이면 단가 삭제.
    IF gt_0233-zpacond EQ '2'.
      CLEAR p_danga_0233.
    ELSE.
      IF gt_0233-zuse EQ 'X'.
        lv_menge = gt_0233-zmenge + p_menge.
        IF gt_0233-bmenge GT lv_menge.
          p_danga_0233 = gt_0233-danga.
        ELSE.
          CLEAR p_danga_0233.
        ENDIF.
      ELSE.
        p_danga_0233 = gt_0233-danga.
      ENDIF.
    ENDIF.
  ELSE.
    CLEAR p_danga_0233.
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  GET_INCENTIVE_0166
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_LT_ZTMM0017_WERKS  text
*      -->P_LT_ZTMM0017_LIFNR  text
*      -->P_LT_ZTMM0017_LIFNR2  text
*      -->P_LT_ZTMM0017_ZLEVEL  text
*      -->P_LT_ZTMM0017_ZTYPE  text
*      -->P_LT_ZTMM0017_BUDAT  text
*      -->P_LT_ZTMM0017_MENGE  text
*      <--P_LT_TEMP_DANGA_0166  text
*----------------------------------------------------------------------*
FORM get_incentive_0166  USING p_werks p_lifnr p_lifnr2 p_zlevel
                                                    p_ztype p_budat p_menge
                                         CHANGING p_danga_0166.

  DATA: lv_cnt(1) TYPE n.
  DATA: lv_cnt2(1) TYPE n.
*** 고철 업체관리 마스터 상 지역코드.
  DATA: lv_zcode LIKE ztmm0219-zcode1.
  DATA: lv_index LIKE sy-tabix.

  DATA: lt_0166 LIKE gt_0166 OCCURS 0 WITH HEADER LINE.

*** 고철 업체정보 마스터의 지역코드 Select.
  SELECT SINGLE zcode1
  FROM ztmm0219
  INTO lv_zcode
  WHERE werks EQ p_werks
       AND lifnr1 EQ p_lifnr
       AND lifnr2 EQ p_lifnr2.
*       AND zgubun EQ 'X'.

*** 운송비 지원금 단가.
  SELECT *
  FROM ztmm0166
  INTO CORRESPONDING FIELDS OF TABLE gt_0166
  WHERE werks EQ p_werks
       AND lifnr EQ p_lifnr
       AND datab LE p_budat
       AND datai GE p_budat
       AND zgubun EQ ''     "마감되지 않은 건.
       AND lvorm EQ ''.

  DESCRIBE TABLE gt_0166 LINES lv_cnt.

  IF lv_cnt GE 2.   "중복되는 항목 존재.
    LOOP AT gt_0166 WHERE region IS NOT INITIAL.
      MOVE-CORRESPONDING gt_0166 TO lt_0166.
      APPEND lt_0166.
    ENDLOOP.

    IF lt_0166[] IS NOT INITIAL.   "미스터에 지역코드 존재.

*** 원거리할증 마스터에 지역코드 있을 시 실공급업체 마스터의 지역코드와 비교
      LOOP AT lt_0166.
        lv_index = sy-tabix.
        IF lt_0166-region LT 10.
          CONCATENATE '0' lt_0166-region INTO lt_0166-region.
        ENDIF.
        IF lt_0166-region NE lv_zcode.
          DELETE lt_0166 INDEX lv_index.
        ENDIF.
        CLEAR: lt_0166, lv_index.
      ENDLOOP.

      DESCRIBE TABLE lt_0166 LINES lv_cnt2.
      IF lv_cnt2 GE 2.   "지역코드 동일 데이터 2개 이상이면 가장 최근 등록분.
        SORT lt_0166 DESCENDING BY datab.
        READ TABLE lt_0166 INDEX 1.
*** U1. 정기지급이면 저장된 단가 표시.
        IF lt_0166-zpacond EQ '2'.
          CLEAR p_danga_0166.
        ELSE.
          p_danga_0166 = lt_0166-danga.
        ENDIF.
      ELSE.
*** 1개면 해당 건 단가 적용.
        READ TABLE lt_0166 INDEX 1.
*** U1. 정기지급이면 저장된 단가 표시.
        IF lt_0166-zpacond EQ '2'.
          CLEAR p_danga_0166.
        ELSE.
          p_danga_0166 = lt_0166-danga.
        ENDIF.
      ENDIF.

    ELSE.   "마스터에 지역코드가 없음.
      DESCRIBE TABLE gt_0166 LINES lv_cnt2.
      IF lv_cnt2 GE 2.
        SORT gt_0166 DESCENDING BY datab.
        READ TABLE gt_0166 INDEX 1.
*** U1. 정기지급이면 저장된 단가 표시.
        IF gt_0166-zpacond EQ '2'.
          CLEAR p_danga_0166.
        ELSE.
          p_danga_0166 = gt_0166-danga.
        ENDIF.
      ELSE.
*** 1개면 해당 건 단가 적용.
        READ TABLE gt_0166 INDEX 1.
*** U1. 정기지급이면 저장된 단가 표시.
        IF gt_0166-zpacond EQ '2'.
          CLEAR p_danga_0166.
        ELSE.
          p_danga_0166 = gt_0166-danga.
        ENDIF.
      ENDIF.
    ENDIF.

  ELSEIF lv_cnt EQ 1.
    READ TABLE gt_0166 INDEX 1.
*** U1. 정기지급이면 저장된 단가 표시.
    IF gt_0166-zpacond EQ '2'.
      CLEAR p_danga_0166.
    ELSE.
      IF gt_0166-region IS INITIAL.
        p_danga_0166 = gt_0166-danga.
      ELSE.
        IF gt_0166-region LT 10.
          CONCATENATE '0' gt_0166-region INTO gt_0166-region.
        ENDIF.
        IF gt_0166-region EQ lv_zcode.
          p_danga_0166 = gt_0166-danga.
        ELSE.
          CLEAR p_danga_0166.
        ENDIF.
      ENDIF.
    ENDIF.
  ELSE.
    CLEAR p_danga_0166.
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  GET_INCENTIVE_0234
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_LT_ZTMM0017_WERKS  text
*      -->P_LT_ZTMM0017_LIFNR  text
*      -->P_LT_ZTMM0017_LIFNR2  text
*      -->P_LT_ZTMM0017_ZLEVEL  text
*      -->P_LT_ZTMM0017_ZTYPE  text
*      -->P_LT_ZTMM0017_BUDAT  text
*      -->P_LT_ZTMM0017_MENGE  text
*      <--P_LT_TEMP_DANGA_0234  text
*----------------------------------------------------------------------*
FORM get_incentive_0234  USING p_werks p_lifnr p_lifnr2 p_zlevel
                                                    p_ztype p_budat p_menge
                                         CHANGING p_danga_0234.

  DATA: lv_cnt(1) TYPE n.
  DATA: lv_zmenge LIKE ztmm0234-zmenge.

  DATA: lv_zlvl LIKE ztmm0238-zlvl_0229.
*** U5.
  DATA: lv_chk(1) TYPE c.

  CLEAR lv_chk.

*** 지원금 단가 선택 시 우선 등급선택기준을 통해 적용등급 선택.
*** 선택 기준이 1 = 검수등급. 2 = 판정등급.
  SELECT SINGLE zlvl_0234
  FROM ztmm0238
  INTO lv_zlvl
  WHERE werks EQ p_werks
      AND datab LE p_budat
      AND datai GE p_budat
      AND lvorm EQ ''
      AND zgubun EQ ''.

*** U4. 16.03.17. 수량인센티브의 등급은 예외 등급으로 변경.
* - 수량인센티브의 등급을 찾으면 지원금 미적용.
* - 못찾았을 경우 지원금 적용.

*** 수량인센티브는 등급이 존재하는 인티와 그렇지 않은 인티로 구분해서 태움.
*** 마스터 상에 등급이 존재하는 인티를 우선 탐색.
  IF lv_zlvl EQ '1'.
    SELECT *
    FROM ztmm0234
    INTO CORRESPONDING FIELDS OF TABLE gt_0234
    WHERE werks EQ p_werks
         AND lifnr EQ p_lifnr
         AND ( zlevel1 EQ p_ztype
           OR zlevel2 EQ p_ztype
           OR zlevel3 EQ p_ztype
           OR zlevel4 EQ p_ztype
           OR zlevel5 EQ p_ztype
           OR zlevel6 EQ p_ztype )
          AND datab LE p_budat
          AND datai GE p_budat
          AND zgubun EQ ''
          AND lvorm EQ ''.
  ELSEIF lv_zlvl EQ '2'.
    SELECT *
    FROM ztmm0234
    INTO CORRESPONDING FIELDS OF TABLE gt_0234
    WHERE werks EQ p_werks
         AND lifnr EQ p_lifnr
         AND ( zlevel1 EQ p_zlevel
           OR zlevel2 EQ p_zlevel
           OR zlevel3 EQ p_zlevel
           OR zlevel4 EQ p_zlevel
           OR zlevel5 EQ p_zlevel
           OR zlevel6 EQ p_zlevel )
          AND datab LE p_budat
          AND datai GE p_budat
          AND zgubun EQ ''
          AND lvorm EQ ''.
  ENDIF.

  IF gt_0234[] IS INITIAL. "존재하지 않으면 등급이 없는 인티 탐색.
    SELECT *
    FROM ztmm0234
    INTO CORRESPONDING FIELDS OF TABLE gt_0234
    WHERE werks EQ p_werks
         AND lifnr EQ p_lifnr
          AND datab LE p_budat
          AND datai GE p_budat
          AND zgubun EQ ''
          AND lvorm EQ ''.
*** U4. gt_0234가 initial이 아니면 예외처리 될 등급을 포함.
  ELSE.
    lv_chk = 'X'.   "지원금 미적용.
  ENDIF.

  CHECK lv_chk = ''.

  DESCRIBE TABLE gt_0234 LINES lv_cnt.

  IF lv_cnt GE 2.
    SORT gt_0234 DESCENDING BY datab.
    READ TABLE gt_0234 INDEX 1.
*** 정기지급이면 단가 삭제.
    IF gt_0234-zpacond EQ '2'.
      CLEAR p_danga_0234.
    ELSE.
      lv_zmenge = gt_0234-zmenge + p_menge.
      IF ( lv_zmenge GE gt_0234-bmenge1 AND lv_zmenge LT gt_0234-bmenge2 ).
        p_danga_0234 = gt_0234-danga1.
      ELSEIF ( lv_zmenge GE gt_0234-bmenge2 AND lv_zmenge LT gt_0234-bmenge3 ).
        p_danga_0234 = gt_0234-danga2.
      ELSEIF ( lv_zmenge GE gt_0234-bmenge3 AND lv_zmenge LT gt_0234-bmenge4 ).
        p_danga_0234 = gt_0234-danga3.
      ELSEIF ( lv_zmenge GE gt_0234-bmenge4 AND lv_zmenge LT gt_0234-bmenge5 ).
        p_danga_0234 = gt_0234-danga4.
*      ELSEIF ( lv_zmenge GE gt_0234-bmenge5 AND lv_zmenge LT gt_0234-bmenge6 ).
      ELSEIF  lv_zmenge GE gt_0234-bmenge5.
        p_danga_0234 = gt_0234-danga5.
*      ELSEIF ( lv_zmenge GE gt_0234-bmenge6 AND lv_zmenge LT gt_0234-bmenge7 ).
*        p_danga_0234 = gt_0234-danga6.
*      ELSEIF lv_zmenge GE gt_0234-bmenge7.
*        p_danga_0234 = gt_0234-danga7.
      ENDIF.
    ENDIF.
  ELSEIF lv_cnt EQ 1.
    READ TABLE gt_0234 INDEX 1.
*** 정기지급이면 단가 삭제.
    IF gt_0234-zpacond EQ '2'.
      CLEAR p_danga_0234.
    ELSE.
      lv_zmenge = gt_0234-zmenge + p_menge.
      IF ( lv_zmenge GE gt_0234-bmenge1 AND lv_zmenge LT gt_0234-bmenge2 ).
        p_danga_0234 = gt_0234-danga1.
      ELSEIF ( lv_zmenge GE gt_0234-bmenge2 AND lv_zmenge LT gt_0234-bmenge3 ).
        p_danga_0234 = gt_0234-danga2.
      ELSEIF ( lv_zmenge GE gt_0234-bmenge3 AND lv_zmenge LT gt_0234-bmenge4 ).
        p_danga_0234 = gt_0234-danga3.
      ELSEIF ( lv_zmenge GE gt_0234-bmenge4 AND lv_zmenge LT gt_0234-bmenge5 ).
        p_danga_0234 = gt_0234-danga4.
*      ELSEIF ( lv_zmenge GE gt_0234-bmenge5 AND lv_zmenge LT gt_0234-bmenge6 ).
      ELSEIF  lv_zmenge GE gt_0234-bmenge5.
        p_danga_0234 = gt_0234-danga5.
*      ELSEIF ( lv_zmenge GE gt_0234-bmenge6 AND lv_zmenge LT gt_0234-bmenge7 ).
*        p_danga_0234 = gt_0234-danga6.
*      ELSEIF lv_zmenge GE gt_0234-bmenge7.
*        p_danga_0234 = gt_0234-danga7.
      ENDIF.
    ENDIF.
  ELSE.
    CLEAR p_danga_0234.
  ENDIF.
  CLEAR lv_zmenge.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  GET_INCENTIVE_0235
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_LT_ZTMM0017_WERKS  text
*      -->P_LT_ZTMM0017_LIFNR  text
*      -->P_LT_ZTMM0017_LIFNR2  text
*      -->P_LT_ZTMM0017_ZLEVEL  text
*      -->P_LT_ZTMM0017_ZTYPE  text
*      -->P_LT_ZTMM0017_BUDAT  text
*      -->P_LT_ZTMM0017_MENGE  text
*      <--P_LT_TEMP_DANGA_0235  text
*----------------------------------------------------------------------*
FORM get_incentive_0235  USING p_werks p_lifnr p_lifnr2 p_zlevel
                                                    p_ztype p_budat p_menge
                                         CHANGING p_danga_0235.

  DATA: lv_cnt(1) TYPE n.

  SELECT *
  FROM ztmm0235
  INTO CORRESPONDING FIELDS OF TABLE gt_0235
  WHERE werks EQ p_werks
       AND lifnr EQ p_lifnr
       AND datab LE p_budat
       AND datai GE p_budat
       AND zgubun EQ ''     "마감되지 않은 건.
       AND lvorm EQ ''.

  DESCRIBE TABLE gt_0235 LINES lv_cnt.

  IF lv_cnt GE 2.
    SORT gt_0235 DESCENDING BY datab.
    READ TABLE gt_0235 INDEX 1.
*** 정기지급이면 단가 삭제.
    IF gt_0235-zpacond EQ '2'.
      CLEAR p_danga_0235.
    ELSE.
      p_danga_0235 = gt_0235-danga.
    ENDIF.
  ELSEIF lv_cnt EQ 1.
    READ TABLE gt_0235 INDEX 1.
*** 정기지급이면 단가 삭제.
    IF gt_0235-zpacond EQ '2'.
      CLEAR p_danga_0235.
    ELSE.
      p_danga_0235 = gt_0235-danga.
    ENDIF.
  ELSE.
    CLEAR p_danga_0235.
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  GET_INCENTIVE_0236
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_LT_ZTMM0017_WERKS  text
*      -->P_LT_ZTMM0017_LIFNR  text
*      -->P_LT_ZTMM0017_LIFNR2  text
*      -->P_LT_ZTMM0017_ZLEVEL  text
*      -->P_LT_ZTMM0017_ZTYPE  text
*      -->P_LT_ZTMM0017_BUDAT  text
*      -->P_LT_ZTMM0017_MENGE  text
*      <--P_LT_TEMP_DANGA_0236  text
*----------------------------------------------------------------------*
FORM get_incentive_0236  USING p_werks p_lifnr p_lifnr2 p_zlevel
                                                    p_ztype p_budat p_menge
                                         CHANGING p_danga_0236.

*** 수량인센티브 추정은 입고리스트에서 참고 값으로만 활용 되므로 로직 불필요.
*** -> 수량인센티브 추정에서 일일 수량인센티브로 변경.
  DATA: lv_cnt(1) TYPE n.
  DATA: lv_zmenge LIKE ztmm0234-zmenge.


  SELECT *
  FROM ztmm0236
  INTO CORRESPONDING FIELDS OF TABLE gt_0236
  WHERE werks EQ p_werks
       AND lifnr EQ p_lifnr
       AND datab LE p_budat
       AND datai GE p_budat
       AND lvorm EQ ''
       AND zgubun EQ ''.

  DESCRIBE TABLE gt_0236 LINES lv_cnt.

  IF lv_cnt GE 2.
    SORT gt_0236 DESCENDING BY datab.
    READ TABLE gt_0236 INDEX 1.
    IF gt_0236-zpacond EQ '1'.
*** 영업일수가 있을 때는 영업일수를 계산한 누적량을 비교. 없으면 누적량 그대로.
      IF gt_0236-wkday IS NOT INITIAL.
        lv_zmenge = gt_0236-zmenge / gt_0236-wkday.
      ELSE.
        lv_zmenge = gt_0236-zmenge.
      ENDIF.
      IF ( lv_zmenge GE gt_0236-bmenge1 AND lv_zmenge LT gt_0236-bmenge2 ).
        p_danga_0236 = gt_0236-danga1.
      ELSEIF ( lv_zmenge GE gt_0236-bmenge2 AND lv_zmenge LT gt_0236-bmenge3 ).
        p_danga_0236 = gt_0236-danga2.
      ELSEIF lv_zmenge GE gt_0236-bmenge3.
        p_danga_0236 = gt_0236-danga3.
      ENDIF.
    ELSE.
      CLEAR p_danga_0236.
    ENDIF.
  ELSEIF lv_cnt EQ 1.
    READ TABLE gt_0236 INDEX 1.
    IF gt_0236-zpacond EQ '1'.
*** 영업일수가 있을 때는 영업일수를 계산한 누적량을 비교. 없으면 누적량 그대로.
      IF gt_0236-wkday IS NOT INITIAL.
        lv_zmenge = gt_0236-zmenge  / gt_0236-wkday.
      ELSE.
        lv_zmenge = gt_0236-zmenge.
      ENDIF.
      IF ( lv_zmenge GE gt_0236-bmenge1 AND lv_zmenge LT gt_0236-bmenge2 ).
        p_danga_0236 = gt_0236-danga1.
      ELSEIF ( lv_zmenge GE gt_0236-bmenge2 AND lv_zmenge LT gt_0236-bmenge3 ).
        p_danga_0236 = gt_0236-danga2.
      ELSEIF lv_zmenge GE gt_0236-bmenge3.
        p_danga_0236 = gt_0236-danga3.
      ENDIF.
    ELSE.
      CLEAR p_danga_0236.
    ENDIF.
  ELSE.
    CLEAR p_danga_0236.
  ENDIF.

  CLEAR lv_zmenge.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  ATTACH_FILE
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_GV_ZOBJRNR  text
*      -->P_0062   text
*      -->P_G_DOCID  text
*----------------------------------------------------------------------*
FORM attach_file  USING  p_zobjrnr p_objtyp p_docid.

  DATA : lt_instid         LIKE STANDARD TABLE OF zsap0020 WITH HEADER LINE,
         lt_docinfo        LIKE STANDARD TABLE OF zsap0030 WITH HEADER LINE,
         lt_attach_file_be LIKE STANDARD TABLE OF zsap0040 WITH HEADER LINE.

  CLEAR : lt_instid, lt_attach_file_be.
  lt_instid-instid = p_zobjrnr.
  APPEND lt_instid.
  CALL FUNCTION 'Z_AP_GOS_FILE_BE'
    EXPORTING
      i_typeid          = p_objtyp
      i_catid           = 'BO'
      i_reltype         = 'ATTA'
    TABLES
      it_instid         = lt_instid
      et_attach_file_be = lt_attach_file_be.

  LOOP AT lt_attach_file_be WHERE be_flag = 'X'.
    lt_docinfo-docid  = p_docid.
    lt_docinfo-instid = p_zobjrnr.
    APPEND lt_docinfo.
  ENDLOOP.

  CHECK NOT lt_docinfo[] IS INITIAL.
  CALL FUNCTION 'Z_AP_FILE_INFO_UPDATE'
    EXPORTING
      i_typeid   = p_objtyp
      i_catid    = 'BO'
      i_reltype  = 'ATTA'
    IMPORTING
      e_mtype    = g_mtype
      e_mtext    = g_mtext
    TABLES
      it_docinfo = lt_docinfo.


ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  SET_DOCU_STATUS
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM set_docu_status .

  IF ra_netp = 'X'.
    LOOP AT gt_0015 INTO gs_0015.
      gs_0015-zdrfst = 'X'.
      gs_0015-zscrdno = gv_zscrdno.
      UPDATE ztmm0015
            SET zdrfst = 'X'
                   zscrdno = gs_0015-zscrdno
       WHERE werks = gs_0015-werks
            AND matnr = gs_0015-matnr
            AND zlevel = gs_0015-zlevel
            AND datab = gs_0015-datab.
    ENDLOOP.
  ELSEIF ra_cont = 'X'.
    LOOP AT gt_0221 INTO gs_0221.
      gs_0221-zdrfst = 'X'.
      gs_0221-zscrdno = gv_zscrdno.
      UPDATE ztmm0221
            SET zdrfst = 'X'
                   zscrdno = gs_0221-zscrdno
       WHERE werks = gs_0221-werks
            AND ebeln = gs_0221-ebeln
            AND ebelp = gs_0221-ebelp
            AND lifnr1 = gs_0221-lifnr1.
*         MODIFY ztmm0221 FROM gs_0221 TRANSPORTING zdrfst zscrdno
*                   WHERE werks = gs_0221-werks
*                        AND ebeln = gs_0221-ebeln
*                        AND ebelp = gs_0221-ebelp
*                        AND lifnr1 = gs_0221-lifnr1.
    ENDLOOP.
*** 기간목표 통합단가관리로 이관.
*  ELSEIF ra_peri = 'X'.

*    LOOP AT gt_0233 INTO gs_0233.
*      gs_0233-zdrfst = 'X'.
*      gs_0233-zscrdno = gv_zscrdno.
*      UPDATE ztmm0233
*            SET zdrfst = 'X'
*                   zscrdno = gs_0233-zscrdno
*       WHERE werks = gs_0233-werks
*            AND lifnr = gs_0233-lifnr
*            AND datab = gs_0233-datab
*            AND datai = gs_0233-datai
*            AND lifnr2 = gs_0233-lifnr2
*            AND zlevel1 = gs_0233-zlevel1.
*      MODIFY ztmm0233 FROM gs_0233 TRANSPORTING zdrfst zscrdno
*                WHERE werks = gs_0233-werks
*                     AND lifnr = gs_0233-lifnr
*                     AND datab = gs_0233-datab
*                     AND datai = gs_0233-datai
*                     AND lifnr2 = gs_0233-lifnr2
*                     AND zlevel = gs_0233-zlevel.
*    ENDLOOP.
*** 하치장 통합단가관리로 이관.
*  ELSEIF ra_road = 'X'.
*    LOOP AT gt_0232 INTO gs_0232.
*      gs_0232-zdrfst = 'X'.
*      gs_0232-zscrdno = gv_zscrdno.
*      UPDATE ztmm0232
*            SET zdrfst = 'X'
*                   zscrdno = gs_0232-zscrdno
*       WHERE werks = gs_0232-werks
*            AND lifnr = gs_0232-lifnr
*            AND datab = gs_0232-datab
*            AND datai = gs_0232-datai
*            AND zlevel = gs_0232-zlevel.
**      MODIFY ztmm0232 FROM gs_0232 TRANSPORTING zdrfst zscrdno
**                WHERE werks = gs_0232-werks
**                     AND lifnr = gs_0232-lifnr
**                     AND datab = gs_0232-datab
**                     AND datai = gs_0232-datai
**                     AND zlevel = gs_0232-zlevel.
*    ENDLOOP.
  ELSEIF ra_qual = 'X'.
    LOOP AT gt_0231 INTO gs_0231.
      gs_0231-zdrfst = 'X'.
      gs_0231-zscrdno = gv_zscrdno.
      UPDATE ztmm0231
            SET zdrfst = 'X'
                   zscrdno = gs_0231-zscrdno
       WHERE werks = gs_0231-werks
            AND lifnr = gs_0231-lifnr
            AND datab = gs_0231-datab
            AND datai = gs_0231-datai
            AND zlevel = gs_0231-zlevel.
*      MODIFY ztmm0231 FROM gs_0231 TRANSPORTING zdrfst zscrdno
*                WHERE werks = gs_0231-werks
*                     AND lifnr = gs_0231-lifnr
*                     AND datab = gs_0231-datab
*                     AND datai = gs_0231-datai
*                     AND zlevel = gs_0231-zlevel.
    ENDLOOP.
  ELSEIF ra_day = 'X'.

  ELSEIF ra_mon = 'X'.

  ELSEIF ra_comp = 'X' OR ra_stra = 'X' OR ra_peri = 'X' OR
         ra_achi = 'X' OR ra_dura = 'X' OR ra_road = 'X' OR
         ra_regi = 'X' OR ra_mng = 'X'  OR ra_fina = 'X' OR
         ra_prom = 'X' OR ra_serv = 'X' OR ra_rtfg = 'X' OR
         ra_midm = 'X' OR ra_term = 'X' OR ra_reba = 'X'.
    LOOP AT gt_0268 INTO gs_0268.
      gs_0268-zdrfst = 'X'.
      gs_0268-zscrdno = gv_zscrdno.
      UPDATE ztmm0268
         SET zdrfst = 'X'
             zscrdno = gs_0268-zscrdno
       WHERE zscexno = gs_0268-zscexno.
*         AND werks = gs_0233-werks
*         AND lifnr = gs_0233-lifnr
*         AND datab = gs_0233-datab
*         AND datai = gs_0233-datai
*         AND lifnr2 = gs_0233-lifnr2
*         AND zlevel1 = gs_0233-zlevel1.
    ENDLOOP.

  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  SELECT_MENGE_0236
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_LT_TEMP_LIFNR  text
*      <--P_LV_MENGE  text
*----------------------------------------------------------------------*
FORM select_menge_0236  USING p_lifnr
                        CHANGING p_menge.

  DATA: BEGIN OF lt_tmp_0236 OCCURS 0,
          werks   LIKE ztmm0236-werks,
          lifnr   LIKE ztmm0236-lifnr,
          datab   LIKE ztmm0236-datab,
          datai   LIKE ztmm0236-datai,
          bmenge1 LIKE ztmm0236-bmenge1,
          zmenge  LIKE ztmm0236-zmenge,
          wkday   LIKE ztmm0236-wkday,
        END OF lt_tmp_0236.

*** 기간 내 일일 수량 인센티브 데이터.
  SELECT
    werks
    lifnr
    datab
    datai
    bmenge1
    zmenge
    wkday
  FROM ztmm0236
  INTO CORRESPONDING FIELDS OF TABLE lt_tmp_0236
  WHERE werks EQ pa_werks
       AND datab GE so_datab-low
       AND datai LE so_datab-high
       AND lifnr EQ p_lifnr.

  LOOP AT lt_tmp_0236.
    IF lt_tmp_0236-wkday IS INITIAL.
      IF lt_tmp_0236-zmenge GE lt_tmp_0236-bmenge1. "최소 목표수량1보다도 크면.
        p_menge = p_menge + lt_tmp_0236-zmenge.    "누적량 계산.
      ENDIF.
    ELSE.   "영업일수 있을 시.
      IF ( lt_tmp_0236-zmenge / lt_tmp_0236-wkday )  "누적량 / 영업일수.
        GE lt_tmp_0236-bmenge1. "최소 목표수량1보다도 크면.
        p_menge = p_menge + lt_tmp_0236-zmenge.    "누적량 계산.
      ENDIF.
    ENDIF.
  ENDLOOP.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  SELECT_MENGE_0229
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_LT_TEMP_LIFNR  text
*      <--P_LV_MENGE_0229  text
*----------------------------------------------------------------------*
FORM select_menge_0229  USING p_lifnr
                        CHANGING p_menge.

  DATA: BEGIN OF lt_tmp_0229 OCCURS 0,
          werks   LIKE ztmm0229-werks,
          lifnr   LIKE ztmm0229-lifnr,
          datab   LIKE ztmm0229-datab,
          datai   LIKE ztmm0229-datai,
          bmenge1 LIKE ztmm0229-bmenge1,
          zmenge  LIKE ztmm0229-zmenge,
        END OF lt_tmp_0229.

*** 기간 내 일일 수량 인센티브 데이터.
  SELECT
    werks
    lifnr
    datab
    datai
    bmenge1
    zmenge
  FROM ztmm0229
  INTO CORRESPONDING FIELDS OF TABLE lt_tmp_0229
  WHERE werks EQ pa_werks
       AND datab GE so_datab-low
       AND datai LE so_datab-high
       AND lifnr EQ p_lifnr.

  LOOP AT lt_tmp_0229.
    IF lt_tmp_0229-zmenge GE lt_tmp_0229-bmenge1. "최소 목표수량1보다도 크면.
      p_menge = p_menge + lt_tmp_0229-zmenge.    "누적량 계산.
    ENDIF.
  ENDLOOP.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  TYPE_SETTING
*&---------------------------------------------------------------------*
FORM type_setting .

  CLEAR: ra_netp,
         ra_cont,
         ra_peri,
         ra_road,
         ra_qual,
         ra_day,
         ra_mon,
         ra_comp,
         ra_stra,
         ra_achi,
         ra_dura,
         ra_regi,
         ra_fina,
         ra_prom,
         ra_mng,
         ra_serv,
         ra_rtfg,                     "품질단가
         ra_midm,
         ra_term.

  CASE pa_type.
    WHEN '기본단가'.
      ra_netp = 'X'.
    WHEN '계약구매'.
      ra_cont = 'X'.
    WHEN '기간목표'.
      ra_peri = 'X'.
    WHEN '하치장'.
      ra_road = 'X'.
    WHEN '품질보증'.
      ra_qual = 'X'.
    WHEN '정기마감'.
      ra_day = 'X'.
    WHEN '월마감'.
      ra_mon = 'X'.
    WHEN '지역단가2'. " 기존 경합지역 구매단가
      ra_comp = 'X'.
    WHEN '전략구매단가'.
      ra_stra = 'X'.
    WHEN '육성 증대'. " 기존 납품계획 달성
      ra_achi = 'X'.
    WHEN '납품지속기여'.
      ra_dura = 'X'.
    WHEN '지역단가적용'.
      ra_regi = 'X'.
    WHEN '월수량달성'.
      ra_mng = 'X'.
*    WHEN '금융비용'.
    WHEN '기간목표3'.
      ra_fina = 'X'.
    WHEN '하치장 가공'. " 기존 중소업체 육성비
      ra_prom = 'X'.
    WHEN '납품지속기여(주간)'.
      ra_serv = 'X'.
    WHEN '품질단가'.                    "품질단가
      ra_rtfg = 'X'.
    WHEN '계약구매(조건)'.                    "품질단가
      ra_midm = 'X'.
    WHEN '기간목표2'.
      ra_term = 'X'.
    WHEN '지역단가기준'.                                          "250805
      ra_reba = 'X'.
    WHEN OTHERS.
  ENDCASE.

ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  CREATE_COMP_GRID
*&---------------------------------------------------------------------*
FORM create_comp_grid.

  DATA: BEGIN OF lt_temp OCCURS 0,
          zscexno  LIKE ztmm0268-zscexno,
          werks    LIKE ztmm0268-werks,
          lifnr    LIKE ztmm0268-lifnr,
          lifnr2   LIKE ztmm0268-lifnr,
          datab    LIKE ztmm0268-datab,
          datbi    LIKE ztmm0268-datbi,
          zlvuse   LIKE ztmm0268-zlvuse,
          zlvqty   LIKE ztmm0268-zlvqty,
          zgruse   LIKE ztmm0268-zgruse,
          zgrqty   LIKE ztmm0268-zgrqty,
          zlevel1  LIKE ztmm0269-zlevel,
          zlevel2  LIKE ztmm0269-zlevel,
          zlevel3  LIKE ztmm0269-zlevel,
          zlevel4  LIKE ztmm0269-zlevel,
          zlevel5  LIKE ztmm0269-zlevel,
          zlevel6  LIKE ztmm0269-zlevel,
          zlevel7  LIKE ztmm0269-zlevel,
          zlevel8  LIKE ztmm0269-zlevel,
          zlevel9  LIKE ztmm0269-zlevel,
          zlevel10 LIKE ztmm0269-zlevel,
          bmenge1  LIKE ztmm0269-bmenge1,
          bmenge2  LIKE ztmm0269-bmenge1,
          bmenge3  LIKE ztmm0269-bmenge1,
          bmenge4  LIKE ztmm0269-bmenge1,
          bmenge5  LIKE ztmm0269-bmenge1,
          bmenge6  LIKE ztmm0269-bmenge1,
          bmenge7  LIKE ztmm0269-bmenge1,
          bmenge8  LIKE ztmm0269-bmenge1,
          bmenge9  LIKE ztmm0269-bmenge1,
          bmenge10 LIKE ztmm0269-bmenge1,
          lmenge   LIKE ztmm0269-lmenge,
          danga1   LIKE ztmm0269-danga,
          danga2   LIKE ztmm0269-danga,
          danga3   LIKE ztmm0269-danga,
          danga4   LIKE ztmm0269-danga,
          danga5   LIKE ztmm0269-danga,
          danga6   LIKE ztmm0269-danga,
          danga7   LIKE ztmm0269-danga,
          danga8   LIKE ztmm0269-danga,
          danga9   LIKE ztmm0269-danga,
          danga10  LIKE ztmm0269-danga,
          zsdnm    LIKE ztmm0269-zsdnm,       "시도명
          zsggnm   LIKE ztmm0269-zsggnm,      "시군구명
        END OF lt_temp.

  DATA: lv_zscrdnp LIKE ztmm0243-zscrdnp.

*-지역단가2 Select
*-추후 단가관리 타이틀 하드코딩 부분 고민 필요
  SELECT h~zscexno h~werks  h~lifnr  h~lifnr2 h~datab h~datbi
         h~zlvuse  h~zlvqty h~zgruse h~zgrqty
         i~zlevel AS zlevel1
         i~zlevel2 i~zlevel3 i~zlevel4 i~zlevel5
         i~zlevel6 i~zlevel7 i~zlevel8 i~zlevel9 i~zlevel10
         i~bmenge1 i~bmenge2 i~bmenge3 i~bmenge4 i~bmenge5
         i~bmenge6 i~bmenge7 i~bmenge8 i~bmenge9 i~bmenge10 i~lmenge
         i~danga AS danga1
         i~danga2  i~danga3  i~danga4  i~danga5
         i~danga6  i~danga7  i~danga8  i~danga9  i~danga10
         i~zsdnm   i~zsggnm
    FROM ztmm0268 AS h
   INNER JOIN ztmm0269 AS i
      ON h~zscexno = i~zscexno
    INTO CORRESPONDING FIELDS OF TABLE lt_temp
   WHERE h~zscextt = 'A01'
     AND h~werks EQ pa_werks
     AND h~datab GE so_datab-low
     AND h~datbi LE so_datab-high
     AND h~lifnr IN so_lifnr
     AND h~zgubun EQ ''
     AND h~lvorm EQ ''
     AND h~zdrfst EQ ''.

*-상태 업데이트용 테이블에 우선 삽입.
  CLEAR: gt_0268[], gt_0268.

  LOOP AT lt_temp.
    MOVE-CORRESPONDING lt_temp TO gt_0268.
    APPEND gt_0268.
    CLEAR lt_temp.
  ENDLOOP.

  SORT gt_0268 BY zscexno.
  DELETE ADJACENT DUPLICATES FROM gt_0268 COMPARING ALL FIELDS.

*-품의 Grid 처리
  FIELD-SYMBOLS <field>.

  DATA: fname(16),
        lv_lvcnt  TYPE n,
        lv_grcnt  TYPE n.

  SORT lt_temp BY lifnr lifnr2 datab datbi.

  LOOP AT lt_temp.
    "1. 등급개수 존재할 경우
    IF lt_temp-zlvqty IS NOT INITIAL.

      "등급개수 만큼 실행
      DO lt_temp-zlvqty TIMES.
        lv_lvcnt = sy-index.

        "등급 필드값 존재여부 체크
        CONCATENATE 'LT_TEMP-ZLEVEL' lv_lvcnt INTO fname.
        ASSIGN (fname) TO <field>.
        CHECK <field> IS NOT INITIAL.

        "1-1. 수량개수 존재할 경우
        IF lt_temp-zgrqty IS NOT INITIAL.

          "수량개수 만큼 실행
          DO lt_temp-zgrqty TIMES.
            lv_grcnt = sy-index.

            "수량 필드값 존재여부 체크
            IF lt_temp-zgruse = 'C01'. "제한량일경우
              CHECK lt_temp-lmenge IS NOT INITIAL.
            ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
              CONCATENATE 'LT_TEMP-BMENGE' lv_grcnt INTO fname.
              ASSIGN (fname) TO <field>.
              CHECK <field> IS NOT INITIAL.
            ENDIF.

            MOVE-CORRESPONDING lt_temp TO gt_grid.

            "등급
            CONCATENATE 'LT_TEMP-ZLEVEL' lv_lvcnt INTO fname.
            ASSIGN (fname) TO <field>.
            gt_grid-zlevel = <field>.

            "수량
            IF lt_temp-zgruse = 'C01'. "제한량일경우
              gt_grid-bmenge = lt_temp-lmenge.
            ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
              CONCATENATE 'LT_TEMP-BMENGE' lv_grcnt INTO fname.
              ASSIGN (fname) TO <field>.
              gt_grid-bmenge = <field>.
            ENDIF.

            "단가
            CONCATENATE 'LT_TEMP-DANGA' lv_grcnt INTO fname.
            ASSIGN (fname) TO <field>.
            gt_grid-danga_0233 = <field>.

            "효력종료일
            gt_grid-datai = lt_temp-datbi.

            APPEND gt_grid.
            CLEAR gt_grid.
          ENDDO.

          "1-2. 수량개수 존재하지 않을 경우
        ELSE.
          MOVE-CORRESPONDING lt_temp TO gt_grid.

          CONCATENATE 'LT_TEMP-ZLEVEL' lv_lvcnt INTO fname.
          ASSIGN (fname) TO <field>.
          gt_grid-zlevel = <field>.

          "단가
          gt_grid-danga_0233 = lt_temp-danga1.

          "효력종료일
          gt_grid-datai = lt_temp-datbi.

          APPEND gt_grid.
          CLEAR gt_grid.
        ENDIF.

      ENDDO.

      "2. 등급개수 없고 수량개수만 있을 경우
    ELSEIF lt_temp-zgrqty IS NOT INITIAL.

      "수량개수 만큼 실행
      DO lt_temp-zgrqty TIMES.
        lv_grcnt = sy-index.

        "수량 필드값 존재여부 체크
        IF lt_temp-zgruse = 'C01'. "제한량일경우
          CHECK lt_temp-lmenge IS NOT INITIAL.
        ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
          CONCATENATE 'LT_TEMP-BMENGE' lv_grcnt INTO fname.
          ASSIGN (fname) TO <field>.
          CHECK <field> IS NOT INITIAL.
        ENDIF.

        MOVE-CORRESPONDING lt_temp TO gt_grid.

        "수량
        IF lt_temp-zgruse = 'C01'. "제한량일경우
          gt_grid-bmenge = lt_temp-lmenge.
        ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
          gt_grid-bmenge = <field>.
        ENDIF.

        "단가
        CONCATENATE 'LT_TEMP-DANGA' lv_grcnt INTO fname.
        ASSIGN (fname) TO <field>.
        gt_grid-danga_0233 = <field>.

        "효력종료일
        gt_grid-datai = lt_temp-datbi.

        APPEND gt_grid.
        CLEAR gt_grid.

      ENDDO.

      "3. 등급개수, 수량개수 둘 다 없을 경우
    ELSE.
      MOVE-CORRESPONDING lt_temp TO gt_grid.

      "단가
      gt_grid-danga_0233 = lt_temp-danga1.

      "효력종료일
      gt_grid-datai = lt_temp-datbi.

      APPEND gt_grid.
    ENDIF.

  ENDLOOP.


  CLEAR lv_zscrdnp.

  LOOP AT gt_grid.

    IF lv_zscrdnp IS INITIAL.
      lv_zscrdnp = '00010'.
      gt_grid-zscrdnp = lv_zscrdnp.
    ELSE.
      lv_zscrdnp = lv_zscrdnp + 10.
      gt_grid-zscrdnp = lv_zscrdnp.
    ENDIF.

*** 실공급업체 이름.
    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        input  = gt_grid-lifnr2
      IMPORTING
        output = gt_grid-lifnr2.

    SELECT SINGLE name1
    FROM lfa1
    INTO gt_grid-name2
    WHERE lifnr EQ gt_grid-lifnr2.

*** 공급업체명.
    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        input  = gt_grid-lifnr
      IMPORTING
        output = gt_grid-lifnr.

    SELECT SINGLE name1
    FROM lfa1
    INTO gt_grid-name1
    WHERE lifnr EQ gt_grid-lifnr.

*** 판정등급코드명.
    SELECT SINGLE btext AS zlevel_txt
    FROM ztmm0014
    INTO gt_grid-zlevel_txt
    WHERE zlevel EQ gt_grid-zlevel.

*** 등급사용유형
    SELECT SINGLE ddtext
    FROM dd07t
    INTO gt_grid-zlvuse_txt
    WHERE domname EQ 'ZDLVUSE'
    AND ddlanguage EQ '3'
    AND as4local EQ 'A'
    AND domvalue_l EQ gt_grid-zlvuse.

*** 수량사용유형
    SELECT SINGLE ddtext
    FROM dd07t
    INTO gt_grid-zgruse_txt
    WHERE domname EQ 'ZDGRUSE'
    AND ddlanguage EQ '3'
    AND as4local EQ 'A'
    AND domvalue_l EQ gt_grid-zgruse.

*** 기본단가.
    SELECT SINGLE danga
    FROM ztmm0015
    INTO gt_grid-danga
    WHERE werks EQ gt_grid-werks
        AND zlevel EQ gt_grid-zlevel
        AND lvorm EQ ''
        AND datab EQ ( SELECT MAX( datab )
                         FROM ztmm0015
                        WHERE werks = pa_werks
*                          AND matnr EQ gt_grid-matnr
                          AND zlevel EQ gt_grid-zlevel
                          AND lvorm EQ '' ).
*** 단가합계
    gt_grid-danga_sum = gt_grid-danga + gt_grid-danga_0233.

    MODIFY  gt_grid.
    CLEAR gt_grid.

  ENDLOOP.

  CLEAR lv_zscrdnp.

ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  CREATE_STRA_GRID
*&---------------------------------------------------------------------*
FORM create_stra_grid.

  DATA: BEGIN OF lt_temp OCCURS 0,
          zscexno  LIKE ztmm0268-zscexno,
          werks    LIKE ztmm0268-werks,
          lock_in  LIKE ztmm0268-lock_in,
          lifnr    LIKE ztmm0268-lifnr,
          lifnr2   LIKE ztmm0268-lifnr,
          datab    LIKE ztmm0268-datab,
          datbi    LIKE ztmm0268-datbi,
          zlvuse   LIKE ztmm0268-zlvuse,
          zlvqty   LIKE ztmm0268-zlvqty,
          zgruse   LIKE ztmm0268-zgruse,
          zgrqty   LIKE ztmm0268-zgrqty,
          zlevel1  LIKE ztmm0269-zlevel,
          zlevel2  LIKE ztmm0269-zlevel,
          zlevel3  LIKE ztmm0269-zlevel,
          zlevel4  LIKE ztmm0269-zlevel,
          zlevel5  LIKE ztmm0269-zlevel,
          zlevel6  LIKE ztmm0269-zlevel,
          zlevel7  LIKE ztmm0269-zlevel,
          zlevel8  LIKE ztmm0269-zlevel,
          zlevel9  LIKE ztmm0269-zlevel,
          zlevel10 LIKE ztmm0269-zlevel,
          bmenge1  LIKE ztmm0269-bmenge1,
          bmenge2  LIKE ztmm0269-bmenge1,
          bmenge3  LIKE ztmm0269-bmenge1,
          bmenge4  LIKE ztmm0269-bmenge1,
          bmenge5  LIKE ztmm0269-bmenge1,
          bmenge6  LIKE ztmm0269-bmenge1,
          bmenge7  LIKE ztmm0269-bmenge1,
          bmenge8  LIKE ztmm0269-bmenge1,
          bmenge9  LIKE ztmm0269-bmenge1,
          bmenge10 LIKE ztmm0269-bmenge1,
          lmenge   LIKE ztmm0269-lmenge,
          danga1   LIKE ztmm0269-danga,
          danga2   LIKE ztmm0269-danga,
          danga3   LIKE ztmm0269-danga,
          danga4   LIKE ztmm0269-danga,
          danga5   LIKE ztmm0269-danga,
          danga6   LIKE ztmm0269-danga,
          danga7   LIKE ztmm0269-danga,
          danga8   LIKE ztmm0269-danga,
          danga9   LIKE ztmm0269-danga,
          danga10  LIKE ztmm0269-danga,
          lv_txt   LIKE ztmm0179-lv_txt,
        END OF lt_temp.

  DATA: lv_zscrdnp LIKE ztmm0243-zscrdnp.

*-전략구매단가 Select
*-추후 단가관리 타이틀 하드코딩 부분 고민 필요
*  SELECT h~zscexno h~werks h~lock_in h~lifnr  h~lifnr2
*         h~datab   h~datbi h~zlvuse  h~zlvqty h~zgruse h~zgrqty
*         i~zlevel AS zlevel1
*         i~zlevel2 i~zlevel3 i~zlevel4 i~zlevel5
*         i~zlevel6 i~zlevel7 i~zlevel8 i~zlevel9 i~zlevel10
*         i~bmenge1 i~bmenge2 i~bmenge3 i~bmenge4 i~bmenge5
*         i~bmenge6 i~bmenge7 i~bmenge8 i~bmenge9 i~bmenge10 i~lmenge
*         i~danga AS danga1
*         i~danga2  i~danga3  i~danga4  i~danga5
*         i~danga6  i~danga7  i~danga8  i~danga9  i~danga10
*    FROM ztmm0268 AS h
*   INNER JOIN ztmm0269 AS i
*      ON h~zscexno = i~zscexno
*    INTO CORRESPONDING FIELDS OF TABLE lt_temp
*   WHERE h~zscextt = 'A02'
*     AND h~werks EQ pa_werks
*     AND h~datab GE so_datab-low
*     AND h~datbi LE so_datab-high
*     AND h~lifnr IN so_lifnr
*     AND h~zgubun EQ ''
*     AND h~lvorm EQ ''
*     AND h~zdrfst EQ ''.

  SELECT h~zscexno h~werks h~lock_in h~lifnr  h~lifnr2
         h~datab   h~datbi h~zlvuse  h~zlvqty h~zgruse h~zgrqty
         i~zlevel AS zlevel1
         i~zlevel2 i~zlevel3 i~zlevel4 i~zlevel5
         i~zlevel6 i~zlevel7 i~zlevel8 i~zlevel9 i~zlevel10
         i~bmenge1 i~bmenge2 i~bmenge3 i~bmenge4 i~bmenge5
         i~bmenge6 i~bmenge7 i~bmenge8 i~bmenge9 i~bmenge10 i~lmenge
         i~danga AS danga1
         i~danga2  i~danga3  i~danga4  i~danga5
         i~danga6  i~danga7  i~danga8  i~danga9  i~danga10
    FROM ztmm0268 AS h
   INNER JOIN ztmm0269 AS i
      ON h~zscexno = i~zscexno
    INTO CORRESPONDING FIELDS OF TABLE lt_temp
   WHERE h~zscextt = 'A02'
     AND h~werks EQ pa_werks
     AND h~datab GE so_datab-low
     AND h~datbi LE so_datab-high
     AND h~lifnr IN so_lifnr
     AND h~zgubun EQ ''
     AND h~lvorm EQ ''
     AND h~zdrfst EQ ''
    AND  ( h~lock_in = '1' OR h~lock_in = '2' OR
             h~lock_in = '3' OR h~lock_in = '4' ).


  SELECT h~zscexno h~werks h~lock_in2 AS lock_in  h~lifnr  h~lifnr2
         h~datab   h~datbi h~zlvuse  h~zlvqty h~zgruse h~zgrqty
         i~zlevel AS zlevel1
         i~zlevel2 i~zlevel3 i~zlevel4 i~zlevel5
         i~zlevel6 i~zlevel7 i~zlevel8 i~zlevel9 i~zlevel10
         i~bmenge1 i~bmenge2 i~bmenge3 i~bmenge4 i~bmenge5
         i~bmenge6 i~bmenge7 i~bmenge8 i~bmenge9 i~bmenge10 i~lmenge
         i~danga2 AS danga1
         i~danga  i~danga3  i~danga4  i~danga5
         i~danga6  i~danga7  i~danga8  i~danga9  i~danga10
    FROM ztmm0268 AS h
   INNER JOIN ztmm0269 AS i
      ON h~zscexno = i~zscexno
    APPENDING CORRESPONDING FIELDS OF TABLE lt_temp
   WHERE h~zscextt = 'A02'
     AND h~werks EQ pa_werks
     AND h~datab GE so_datab-low
     AND h~datbi LE so_datab-high
     AND h~lifnr IN so_lifnr
     AND h~zgubun EQ ''
     AND h~lvorm EQ ''
     AND h~zdrfst EQ ''
        AND  ( h~lock_in2 = '1' OR h~lock_in2 = '2' OR
             h~lock_in2 = '3' OR h~lock_in2 = '4' ).

  SELECT h~zscexno h~werks h~lock_in3 AS lock_in  h~lifnr  h~lifnr2
     h~datab   h~datbi h~zlvuse  h~zlvqty h~zgruse h~zgrqty
     i~zlevel AS zlevel1
     i~zlevel2 i~zlevel3 i~zlevel4 i~zlevel5
     i~zlevel6 i~zlevel7 i~zlevel8 i~zlevel9 i~zlevel10
     i~bmenge1 i~bmenge2 i~bmenge3 i~bmenge4 i~bmenge5
     i~bmenge6 i~bmenge7 i~bmenge8 i~bmenge9 i~bmenge10 i~lmenge
     i~danga3 AS danga1
     i~danga  i~danga3  i~danga4  i~danga5
     i~danga6  i~danga7  i~danga8  i~danga9  i~danga10
FROM ztmm0268 AS h
INNER JOIN ztmm0269 AS i
  ON h~zscexno = i~zscexno
APPENDING CORRESPONDING FIELDS OF TABLE lt_temp
WHERE h~zscextt = 'A02'
 AND h~werks EQ pa_werks
 AND h~datab GE so_datab-low
 AND h~datbi LE so_datab-high
 AND h~lifnr IN so_lifnr
 AND h~zgubun EQ ''
 AND h~lvorm EQ ''
 AND h~zdrfst EQ ''
    AND  ( h~lock_in3 = '1' OR h~lock_in3 = '2' OR
             h~lock_in3 = '3' OR h~lock_in3 = '4' ).


  SELECT h~zscexno h~werks h~lock_in4 AS lock_in  h~lifnr  h~lifnr2
 h~datab   h~datbi h~zlvuse  h~zlvqty h~zgruse h~zgrqty
 i~zlevel AS zlevel1
 i~zlevel2 i~zlevel3 i~zlevel4 i~zlevel5
 i~zlevel6 i~zlevel7 i~zlevel8 i~zlevel9 i~zlevel10
 i~bmenge1 i~bmenge2 i~bmenge3 i~bmenge4 i~bmenge5
 i~bmenge6 i~bmenge7 i~bmenge8 i~bmenge9 i~bmenge10 i~lmenge
 i~danga4 AS danga1
 i~danga  i~danga3  i~danga4  i~danga5
 i~danga6  i~danga7  i~danga8  i~danga9  i~danga10
FROM ztmm0268 AS h
INNER JOIN ztmm0269 AS i
ON h~zscexno = i~zscexno
APPENDING CORRESPONDING FIELDS OF TABLE lt_temp
WHERE h~zscextt = 'A02'
AND h~werks EQ pa_werks
AND h~datab GE so_datab-low
AND h~datbi LE so_datab-high
AND h~lifnr IN so_lifnr
AND h~zgubun EQ ''
AND h~lvorm EQ ''
AND h~zdrfst EQ ''
    AND  ( h~lock_in4 = '1' OR h~lock_in4 = '2' OR
             h~lock_in4 = '3' OR h~lock_in4 = '4' ).



*-상태 업데이트용 테이블에 우선 삽입.
  CLEAR: gt_0268[], gt_0268.

  LOOP AT lt_temp.
    CASE lt_temp-lock_in.
      WHEN '1'.
        lt_temp-lv_txt = '협력사하치장'.
      WHEN '2'.
        lt_temp-lv_txt = '우수공급업체'.
      WHEN '3'.
        lt_temp-lv_txt = '일반공급업체'.
      WHEN '4'.
        lt_temp-lv_txt = '상차지'.
    ENDCASE.
    MODIFY lt_temp.
    MOVE-CORRESPONDING lt_temp TO gt_0268.
    APPEND gt_0268.
    CLEAR lt_temp.
  ENDLOOP.

  SORT gt_0268 BY zscexno.
  DELETE ADJACENT DUPLICATES FROM gt_0268 COMPARING ALL FIELDS.

*-품의 Grid 처리
  FIELD-SYMBOLS <field>.
*  FIELD-SYMBOLS <field> TYPE ANY.

  DATA: fname(16),
        lv_lvcnt(2) TYPE c,
        lv_grcnt(2) TYPE c.

  SORT lt_temp BY lifnr lifnr2 datab datbi.

  LOOP AT lt_temp.
    "1. 등급개수 존재할 경우
    IF lt_temp-zlvqty IS NOT INITIAL.

      "등급개수 만큼 실행
      DO lt_temp-zlvqty TIMES.
        lv_lvcnt = sy-index.



        "등급 필드값 존재여부 체크
        CONCATENATE 'LT_TEMP-ZLEVEL' lv_lvcnt INTO fname.
        ASSIGN (fname) TO <field>.
*        CHECK <field> IS NOT INITIAL.

        "1-1. 수량개수 존재할 경우
        IF lt_temp-zgrqty IS NOT INITIAL.

          "수량개수 만큼 실행
          DO lt_temp-zgrqty TIMES.
            lv_grcnt = sy-index.

            "수량 필드값 존재여부 체크
            IF lt_temp-zgruse = 'C01'. "제한량일경우
              CHECK lt_temp-lmenge IS NOT INITIAL.
            ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
              CONCATENATE 'LT_TEMP-BMENGE' lv_grcnt INTO fname.
              ASSIGN (fname) TO <field>.
              CHECK <field> IS NOT INITIAL.
            ENDIF.

            MOVE-CORRESPONDING lt_temp TO gt_grid.

            "등급
            CONCATENATE 'LT_TEMP-ZLEVEL' lv_lvcnt INTO fname.
            ASSIGN (fname) TO <field>.
            gt_grid-zlevel = <field>.

            "수량
            IF lt_temp-zgruse = 'C01'. "제한량일경우
              gt_grid-bmenge = lt_temp-lmenge.
            ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
              CONCATENATE 'LT_TEMP-BMENGE' lv_grcnt INTO fname.
              ASSIGN (fname) TO <field>.
              gt_grid-bmenge = <field>.
            ENDIF.

            "단가
            CONCATENATE 'LT_TEMP-DANGA' lv_grcnt INTO fname.
            ASSIGN (fname) TO <field>.
            gt_grid-danga_0233 = <field>.

            "효력종료일
            gt_grid-datai = lt_temp-datbi.

            APPEND gt_grid.
            CLEAR gt_grid.
          ENDDO.

          "1-2. 수량개수 존재하지 않을 경우
        ELSE.
          MOVE-CORRESPONDING lt_temp TO gt_grid.

          CONCATENATE 'LT_TEMP-ZLEVEL' lv_lvcnt INTO fname.
          ASSIGN (fname) TO <field>.
          gt_grid-zlevel = <field>.

          "단가
          gt_grid-danga_0233 = lt_temp-danga1.

          "효력종료일
          gt_grid-datai = lt_temp-datbi.

          APPEND gt_grid.
          CLEAR gt_grid.
        ENDIF.

      ENDDO.

      "2. 등급개수 없고 수량개수만 있을 경우
    ELSEIF lt_temp-zgrqty IS NOT INITIAL.

      "수량개수 만큼 실행
      DO lt_temp-zgrqty TIMES.
        lv_grcnt = sy-index.

        "수량 필드값 존재여부 체크
        IF lt_temp-zgruse = 'C01'. "제한량일경우
          CHECK lt_temp-lmenge IS NOT INITIAL.
        ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
          CONCATENATE 'LT_TEMP-BMENGE' lv_grcnt INTO fname.
          ASSIGN (fname) TO <field>.
          CHECK <field> IS NOT INITIAL.
        ENDIF.

        MOVE-CORRESPONDING lt_temp TO gt_grid.

        "수량
        IF lt_temp-zgruse = 'C01'. "제한량일경우
          gt_grid-bmenge = lt_temp-lmenge.
        ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
          gt_grid-bmenge = <field>.
        ENDIF.

        "단가
        CONCATENATE 'LT_TEMP-DANGA' lv_grcnt INTO fname.
        ASSIGN (fname) TO <field>.
        gt_grid-danga_0233 = <field>.

        "효력종료일
        gt_grid-datai = lt_temp-datbi.

        APPEND gt_grid.
        CLEAR gt_grid.

      ENDDO.

      "3. 등급개수, 수량개수 둘 다 없을 경우
    ELSE.
      MOVE-CORRESPONDING lt_temp TO gt_grid.

      "단가
      gt_grid-danga_0233 = lt_temp-danga1.

      "효력종료일
      gt_grid-datai = lt_temp-datbi.

      APPEND gt_grid.
    ENDIF.

  ENDLOOP.


  CLEAR lv_zscrdnp.

  LOOP AT gt_grid.

    IF lv_zscrdnp IS INITIAL.
      lv_zscrdnp = '00010'.
      gt_grid-zscrdnp = lv_zscrdnp.
    ELSE.
      lv_zscrdnp = lv_zscrdnp + 10.
      gt_grid-zscrdnp = lv_zscrdnp.
    ENDIF.

*** 실공급업체 이름.
    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        input  = gt_grid-lifnr2
      IMPORTING
        output = gt_grid-lifnr2.

    SELECT SINGLE name1
    FROM lfa1
    INTO gt_grid-name2
    WHERE lifnr EQ gt_grid-lifnr2.

*** 공급업체명.
    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        input  = gt_grid-lifnr
      IMPORTING
        output = gt_grid-lifnr.

    SELECT SINGLE name1
    FROM lfa1
    INTO gt_grid-name1
    WHERE lifnr EQ gt_grid-lifnr.

*** 판정등급코드명.
    SELECT SINGLE btext AS zlevel_txt
    FROM ztmm0014
    INTO gt_grid-zlevel_txt
    WHERE zlevel EQ gt_grid-zlevel.

*** 등급사용유형
    SELECT SINGLE ddtext
    FROM dd07t
    INTO gt_grid-zlvuse_txt
    WHERE domname EQ 'ZDLVUSE'
    AND ddlanguage EQ '3'
    AND as4local EQ 'A'
    AND domvalue_l EQ gt_grid-zlvuse.

*** 수량사용유형
    SELECT SINGLE ddtext
    FROM dd07t
    INTO gt_grid-zgruse_txt
    WHERE domname EQ 'ZDGRUSE'
    AND ddlanguage EQ '3'
    AND as4local EQ 'A'
    AND domvalue_l EQ gt_grid-zgruse.

*** 기본단가.
    SELECT SINGLE danga
    FROM ztmm0015
    INTO gt_grid-danga
    WHERE werks EQ gt_grid-werks
        AND zlevel EQ gt_grid-zlevel
        AND lvorm EQ ''
        AND datab EQ ( SELECT MAX( datab )
                         FROM ztmm0015
                        WHERE werks = pa_werks
*                          AND matnr EQ gt_grid-matnr
                          AND zlevel EQ gt_grid-zlevel
                          AND lvorm EQ '' ).
*** 단가합계
    gt_grid-danga_sum = gt_grid-danga + gt_grid-danga_0233.

    MODIFY  gt_grid.
    CLEAR gt_grid.

  ENDLOOP.

**  LOOP AT gt_grid.
**    IF gt_grid-zlevel IS INITIAL AND gt_grid-zlevel_txt IS INITIAL.
**      DELETE gt_grid INDEX sy-tabix.
**    ENDIF.
**  ENDLOOP.

  CLEAR lv_zscrdnp.

ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  CREATE_ACHI_GRID
*&---------------------------------------------------------------------*
FORM create_achi_grid.

  DATA: BEGIN OF lt_temp OCCURS 0,
          zscexno  LIKE ztmm0268-zscexno,
          zscexnp  LIKE ztmm0269-zscexnp,
          werks    LIKE ztmm0268-werks,
          lifnr    LIKE ztmm0268-lifnr,
          lifnr2   LIKE ztmm0268-lifnr,
          datab    LIKE ztmm0268-datab,
          datbi    LIKE ztmm0268-datbi,
          zlvuse   LIKE ztmm0268-zlvuse,
          zlvqty   LIKE ztmm0268-zlvqty,
          zgruse   LIKE ztmm0268-zgruse,
          zgrqty   LIKE ztmm0268-zgrqty,
          zspop    LIKE ztmm0268-zspop,
          zcrssfg  LIKE ztmm0268-zcrssfg,
          zlevel1  LIKE ztmm0269-zlevel,
          zlevel2  LIKE ztmm0269-zlevel,
          zlevel3  LIKE ztmm0269-zlevel,
          zlevel4  LIKE ztmm0269-zlevel,
          zlevel5  LIKE ztmm0269-zlevel,
          zlevel6  LIKE ztmm0269-zlevel,
          zlevel7  LIKE ztmm0269-zlevel,
          zlevel8  LIKE ztmm0269-zlevel,
          zlevel9  LIKE ztmm0269-zlevel,
          zlevel10 LIKE ztmm0269-zlevel,
          bmenge1  LIKE ztmm0269-bmenge1,
          bmenge2  LIKE ztmm0269-bmenge1,
          bmenge3  LIKE ztmm0269-bmenge1,
          bmenge4  LIKE ztmm0269-bmenge1,
          bmenge5  LIKE ztmm0269-bmenge1,
          bmenge6  LIKE ztmm0269-bmenge1,
          bmenge7  LIKE ztmm0269-bmenge1,
          bmenge8  LIKE ztmm0269-bmenge1,
          bmenge9  LIKE ztmm0269-bmenge1,
          bmenge10 LIKE ztmm0269-bmenge1,
          lmenge   LIKE ztmm0269-lmenge,
          danga1   LIKE ztmm0269-danga,
          danga2   LIKE ztmm0269-danga,
          danga3   LIKE ztmm0269-danga,
          danga4   LIKE ztmm0269-danga,
          danga5   LIKE ztmm0269-danga,
          danga6   LIKE ztmm0269-danga,
          danga7   LIKE ztmm0269-danga,
          danga8   LIKE ztmm0269-danga,
          danga9   LIKE ztmm0269-danga,
          danga10  LIKE ztmm0269-danga,
          zscstfr  LIKE ztmm0269-zscstfr,
          zscstto  LIKE ztmm0269-zscstto,
        END OF lt_temp.

  DATA: lv_zscrdnp LIKE ztmm0243-zscrdnp.

*-육성 증대달성 Select
*-추후 단가관리 타이틀 하드코딩 부분 고민 필요
  SELECT h~zscexno i~zscexnp h~werks   h~lifnr  h~lifnr2 h~datab h~datbi
         h~zlvuse  h~zlvqty  h~zgruse h~zgrqty
         h~zspop   h~zcrssfg
         i~zlevel AS zlevel1
         i~zlevel2 i~zlevel3 i~zlevel4 i~zlevel5
         i~zlevel6 i~zlevel7 i~zlevel8 i~zlevel9 i~zlevel10
         i~bmenge1 i~bmenge2 i~bmenge3 i~bmenge4 i~bmenge5
         i~bmenge6 i~bmenge7 i~bmenge8 i~bmenge9 i~bmenge10 i~lmenge
         i~danga AS danga1
         i~danga2  i~danga3  i~danga4  i~danga5
         i~danga6  i~danga7  i~danga8  i~danga9  i~danga10
         i~zscstfr i~zscstto
    FROM ztmm0268 AS h
   INNER JOIN ztmm0269 AS i
      ON h~zscexno = i~zscexno
    INTO CORRESPONDING FIELDS OF TABLE lt_temp
   WHERE h~zscextt = 'A03'
     AND h~werks EQ pa_werks
     AND h~datab GE so_datab-low
     AND h~datbi LE so_datab-high
     AND h~lifnr IN so_lifnr
     AND h~zgubun EQ ''
     AND h~lvorm EQ ''
     AND h~zdrfst EQ ''.

*-상태 업데이트용 테이블에 우선 삽입.
  CLEAR: gt_0268[], gt_0268.

  LOOP AT lt_temp.
    MOVE-CORRESPONDING lt_temp TO gt_0268.
    APPEND gt_0268.
    CLEAR lt_temp.
  ENDLOOP.

  SORT gt_0268 BY zscexno.
  DELETE ADJACENT DUPLICATES FROM gt_0268 COMPARING ALL FIELDS.

*-품의 Grid 처리
  FIELD-SYMBOLS <field>.

  DATA: fname(16),
        lv_lvcnt  TYPE n,
        lv_grcnt  TYPE n.

  SORT lt_temp BY lifnr lifnr2 datab datbi.

  LOOP AT lt_temp.
    "1. 등급개수 존재할 경우
    IF lt_temp-zlvqty IS NOT INITIAL.

      "등급개수 만큼 실행
      DO lt_temp-zlvqty TIMES.
        lv_lvcnt = sy-index.

        "등급 필드값 존재여부 체크
        CONCATENATE 'LT_TEMP-ZLEVEL' lv_lvcnt INTO fname.
        ASSIGN (fname) TO <field>.
        CHECK <field> IS NOT INITIAL.

        "1-1. 수량개수 존재할 경우
        IF lt_temp-zgrqty IS NOT INITIAL.

          "수량개수 만큼 실행
          DO lt_temp-zgrqty TIMES.
            lv_grcnt = sy-index.

            "수량 필드값 존재여부 체크
            IF lt_temp-zgruse = 'C01'. "제한량일경우
              CHECK lt_temp-lmenge IS NOT INITIAL.
            ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
              CONCATENATE 'LT_TEMP-BMENGE' lv_grcnt INTO fname.
              ASSIGN (fname) TO <field>.
              IF NOT lt_temp-zscexnp = '00010'.
                CHECK <field> IS NOT INITIAL.
              ENDIF.
            ENDIF.

            MOVE-CORRESPONDING lt_temp TO gt_grid.

            "등급
            CONCATENATE 'LT_TEMP-ZLEVEL' lv_lvcnt INTO fname.
            ASSIGN (fname) TO <field>.
            gt_grid-zlevel = <field>.

            "수량
            IF lt_temp-zgruse = 'C01'. "제한량일경우
              gt_grid-bmenge = lt_temp-lmenge.
            ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
              CONCATENATE 'LT_TEMP-BMENGE' lv_grcnt INTO fname.
              ASSIGN (fname) TO <field>.
              gt_grid-bmenge = <field>.
            ENDIF.

            "단가
            CONCATENATE 'LT_TEMP-DANGA' lv_grcnt INTO fname.
            ASSIGN (fname) TO <field>.
            gt_grid-danga_0233 = <field>.

            "효력종료일
            gt_grid-datai = lt_temp-datbi.

            "달성율
            gt_grid-zoption1 = lt_temp-zscstfr.
            gt_grid-zoption2 = lt_temp-zscstto.

            "Cross납품
            gt_grid-zcrssfg = lt_temp-zcrssfg.


            APPEND gt_grid.
            CLEAR gt_grid.
          ENDDO.

          "1-2. 수량개수 존재하지 않을 경우
        ELSE.
          MOVE-CORRESPONDING lt_temp TO gt_grid.

          CONCATENATE 'LT_TEMP-ZLEVEL' lv_lvcnt INTO fname.
          ASSIGN (fname) TO <field>.
          gt_grid-zlevel = <field>.

          "단가
          gt_grid-danga_0233 = lt_temp-danga1.

          "효력종료일
          gt_grid-datai = lt_temp-datbi.

          "달성율
          gt_grid-zoption1 = lt_temp-zscstfr.
          gt_grid-zoption2 = lt_temp-zscstto.

          "Cross납품
          gt_grid-zcrssfg = lt_temp-zcrssfg.

          APPEND gt_grid.
          CLEAR gt_grid.
        ENDIF.

      ENDDO.

      "2. 등급개수 없고 수량개수만 있을 경우
    ELSEIF lt_temp-zgrqty IS NOT INITIAL.

      "수량개수 만큼 실행
      DO lt_temp-zgrqty TIMES.
        lv_grcnt = sy-index.

        "수량 필드값 존재여부 체크
        IF lt_temp-zgruse = 'C01'. "제한량일경우
          CHECK lt_temp-lmenge IS NOT INITIAL.
        ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
          CONCATENATE 'LT_TEMP-BMENGE' lv_grcnt INTO fname.
          ASSIGN (fname) TO <field>.
          IF NOT lt_temp-zscexnp = '00010'.
            CHECK <field> IS NOT INITIAL.
          ENDIF.
        ENDIF.

        MOVE-CORRESPONDING lt_temp TO gt_grid.

        "수량
        IF lt_temp-zgruse = 'C01'. "제한량일경우
          gt_grid-bmenge = lt_temp-lmenge.
        ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
          gt_grid-bmenge = <field>.
        ENDIF.

        "단가
        CONCATENATE 'LT_TEMP-DANGA' lv_grcnt INTO fname.
        ASSIGN (fname) TO <field>.
        gt_grid-danga_0233 = <field>.

        "효력종료일
        gt_grid-datai = lt_temp-datbi.

        "달성율
        gt_grid-zoption1 = lt_temp-zscstfr.
        gt_grid-zoption2 = lt_temp-zscstto.

        "Cross납품
        gt_grid-zcrssfg = lt_temp-zcrssfg.

        APPEND gt_grid.
        CLEAR gt_grid.

      ENDDO.

      "3. 등급개수, 수량개수 둘 다 없을 경우
    ELSE.
      MOVE-CORRESPONDING lt_temp TO gt_grid.

      "단가
      gt_grid-danga_0233 = lt_temp-danga1.

      "효력종료일
      gt_grid-datai = lt_temp-datbi.

      "달성율
      gt_grid-zoption1 = lt_temp-zscstfr.
      gt_grid-zoption2 = lt_temp-zscstto.

      "Cross납품
      gt_grid-zcrssfg = lt_temp-zcrssfg.

      APPEND gt_grid.
    ENDIF.

  ENDLOOP.

  CLEAR lv_zscrdnp.

  LOOP AT gt_grid.

    IF lv_zscrdnp IS INITIAL.
      lv_zscrdnp = '00010'.
      gt_grid-zscrdnp = lv_zscrdnp.
    ELSE.
      lv_zscrdnp = lv_zscrdnp + 10.
      gt_grid-zscrdnp = lv_zscrdnp.
    ENDIF.

*** 실공급업체 이름.
    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        input  = gt_grid-lifnr2
      IMPORTING
        output = gt_grid-lifnr2.

    SELECT SINGLE name1
    FROM lfa1
    INTO gt_grid-name2
    WHERE lifnr EQ gt_grid-lifnr2.

*** 공급업체명.
    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        input  = gt_grid-lifnr
      IMPORTING
        output = gt_grid-lifnr.

    SELECT SINGLE name1
    FROM lfa1
    INTO gt_grid-name1
    WHERE lifnr EQ gt_grid-lifnr.

*** 판정등급코드명.
    SELECT SINGLE btext AS zlevel_txt
    FROM ztmm0014
    INTO gt_grid-zlevel_txt
    WHERE zlevel EQ gt_grid-zlevel.

*** 등급사용유형
    SELECT SINGLE ddtext
    FROM dd07t
    INTO gt_grid-zlvuse_txt
    WHERE domname EQ 'ZDLVUSE'
    AND ddlanguage EQ '3'
    AND as4local EQ 'A'
    AND domvalue_l EQ gt_grid-zlvuse.

*** 수량사용유형
    SELECT SINGLE ddtext
    FROM dd07t
    INTO gt_grid-zgruse_txt
    WHERE domname EQ 'ZDGRUSE'
    AND ddlanguage EQ '3'
    AND as4local EQ 'A'
    AND domvalue_l EQ gt_grid-zgruse.

*** 특수옵션유형
    SELECT SINGLE ddtext
    FROM dd07t
    INTO gt_grid-zspop_txt
    WHERE domname EQ 'ZDSPOP'
    AND ddlanguage EQ '3'
    AND as4local EQ 'A'
    AND domvalue_l EQ gt_grid-zspop.

*** 기본단가.
    IF gt_grid-zlvuse NE 'B03'.
      SELECT SINGLE danga
      FROM ztmm0015
      INTO gt_grid-danga
      WHERE werks EQ gt_grid-werks
          AND zlevel EQ gt_grid-zlevel
          AND lvorm EQ ''
          AND datab EQ ( SELECT MAX( datab )
                           FROM ztmm0015
                          WHERE werks = pa_werks
*                            AND matnr EQ gt_grid-matnr
                            AND zlevel EQ gt_grid-zlevel
                            AND lvorm EQ '' ).
    ENDIF.
*** 단가합계
    gt_grid-danga_sum = gt_grid-danga + gt_grid-danga_0233.

    MODIFY  gt_grid.
    CLEAR gt_grid.

  ENDLOOP.

  CLEAR lv_zscrdnp.

ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  CREATE_DURA_GRID
*&---------------------------------------------------------------------*
FORM create_dura_grid .

  DATA: BEGIN OF lt_temp OCCURS 0,
          zscexno  LIKE ztmm0268-zscexno,
          werks    LIKE ztmm0268-werks,
          lifnr    LIKE ztmm0268-lifnr,
          lifnr2   LIKE ztmm0268-lifnr,
          datab    LIKE ztmm0268-datab,
          datbi    LIKE ztmm0268-datbi,
          zlvuse   LIKE ztmm0268-zlvuse,
          zlvqty   LIKE ztmm0268-zlvqty,
          zgruse   LIKE ztmm0268-zgruse,
          zgrqty   LIKE ztmm0268-zgrqty,
          zspop    LIKE ztmm0268-zspop,
          zlevel1  LIKE ztmm0269-zlevel,
          zlevel2  LIKE ztmm0269-zlevel,
          zlevel3  LIKE ztmm0269-zlevel,
          zlevel4  LIKE ztmm0269-zlevel,
          zlevel5  LIKE ztmm0269-zlevel,
          zlevel6  LIKE ztmm0269-zlevel,
          zlevel7  LIKE ztmm0269-zlevel,
          zlevel8  LIKE ztmm0269-zlevel,
          zlevel9  LIKE ztmm0269-zlevel,
          zlevel10 LIKE ztmm0269-zlevel,
          bmenge1  LIKE ztmm0269-bmenge1,
          bmenge2  LIKE ztmm0269-bmenge1,
          bmenge3  LIKE ztmm0269-bmenge1,
          bmenge4  LIKE ztmm0269-bmenge1,
          bmenge5  LIKE ztmm0269-bmenge1,
          bmenge6  LIKE ztmm0269-bmenge1,
          bmenge7  LIKE ztmm0269-bmenge1,
          bmenge8  LIKE ztmm0269-bmenge1,
          bmenge9  LIKE ztmm0269-bmenge1,
          bmenge10 LIKE ztmm0269-bmenge1,
          lmenge   LIKE ztmm0269-lmenge,
          danga1   LIKE ztmm0269-danga,
          danga2   LIKE ztmm0269-danga,
          danga3   LIKE ztmm0269-danga,
          danga4   LIKE ztmm0269-danga,
          danga5   LIKE ztmm0269-danga,
          danga6   LIKE ztmm0269-danga,
          danga7   LIKE ztmm0269-danga,
          danga8   LIKE ztmm0269-danga,
          danga9   LIKE ztmm0269-danga,
          danga10  LIKE ztmm0269-danga,
          zscstfr  LIKE ztmm0269-zscstfr,
          zscstto  LIKE ztmm0269-zscstto,
        END OF lt_temp.

  DATA: lv_zscrdnp LIKE ztmm0243-zscrdnp.

*-육성 증대달성 Select
*-추후 단가관리 타이틀 하드코딩 부분 고민 필요
  SELECT h~zscexno h~werks  h~lifnr  h~lifnr2 h~datab h~datbi
         h~zlvuse  h~zlvqty h~zgruse h~zgrqty
         h~zspop
         i~zlevel AS zlevel1
         i~zlevel2 i~zlevel3 i~zlevel4 i~zlevel5
         i~zlevel6 i~zlevel7 i~zlevel8 i~zlevel9 i~zlevel10
         i~bmenge1 i~bmenge2 i~bmenge3 i~bmenge4 i~bmenge5
         i~bmenge6 i~bmenge7 i~bmenge8 i~bmenge9 i~bmenge10 i~lmenge
         i~danga AS danga1
         i~danga2  i~danga3  i~danga4  i~danga5
         i~danga6  i~danga7  i~danga8  i~danga9  i~danga10
         i~zscstfr i~zscstto
    FROM ztmm0268 AS h
   INNER JOIN ztmm0269 AS i
      ON h~zscexno = i~zscexno
    INTO CORRESPONDING FIELDS OF TABLE lt_temp
   WHERE h~zscextt = 'A04'
     AND h~werks EQ pa_werks
     AND h~datab GE so_datab-low
     AND h~datbi LE so_datab-high
     AND h~lifnr IN so_lifnr
     AND h~zgubun EQ ''
     AND h~lvorm EQ ''
     AND h~zdrfst EQ ''.

*-상태 업데이트용 테이블에 우선 삽입.
  CLEAR: gt_0268[], gt_0268.

  LOOP AT lt_temp.
    MOVE-CORRESPONDING lt_temp TO gt_0268.
    APPEND gt_0268.
    CLEAR lt_temp.
  ENDLOOP.

  SORT gt_0268 BY zscexno.
  DELETE ADJACENT DUPLICATES FROM gt_0268 COMPARING ALL FIELDS.

*-품의 Grid 처리
  FIELD-SYMBOLS <field>.

  DATA: fname(16),
        lv_lvcnt  TYPE n,
        lv_grcnt  TYPE n.

  SORT lt_temp BY lifnr lifnr2 datab datbi.

  LOOP AT lt_temp.
    "1. 등급개수 존재할 경우
    IF lt_temp-zlvqty IS NOT INITIAL.

      "등급개수 만큼 실행
      DO lt_temp-zlvqty TIMES.
        lv_lvcnt = sy-index.

        "등급 필드값 존재여부 체크
        CONCATENATE 'LT_TEMP-ZLEVEL' lv_lvcnt INTO fname.
        ASSIGN (fname) TO <field>.
        CHECK <field> IS NOT INITIAL.

        "1-1. 수량개수 존재할 경우
        IF lt_temp-zgrqty IS NOT INITIAL.

          "수량개수 만큼 실행
          DO lt_temp-zgrqty TIMES.
            lv_grcnt = sy-index.

            "수량 필드값 존재여부 체크
            IF lt_temp-zgruse = 'C01'. "제한량일경우
              CHECK lt_temp-lmenge IS NOT INITIAL.
            ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
              CONCATENATE 'LT_TEMP-BMENGE' lv_grcnt INTO fname.
              ASSIGN (fname) TO <field>.
              CHECK <field> IS NOT INITIAL.
            ENDIF.

            MOVE-CORRESPONDING lt_temp TO gt_grid.

            "등급
            CONCATENATE 'LT_TEMP-ZLEVEL' lv_lvcnt INTO fname.
            ASSIGN (fname) TO <field>.
            gt_grid-zlevel = <field>.

            "수량
            IF lt_temp-zgruse = 'C01'. "제한량일경우
              gt_grid-bmenge = lt_temp-lmenge.
            ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
              CONCATENATE 'LT_TEMP-BMENGE' lv_grcnt INTO fname.
              ASSIGN (fname) TO <field>.
              gt_grid-bmenge = <field>.
            ENDIF.

            "단가
            CONCATENATE 'LT_TEMP-DANGA' lv_grcnt INTO fname.
            ASSIGN (fname) TO <field>.
            gt_grid-danga_0233 = <field>.

            "효력종료일
            gt_grid-datai = lt_temp-datbi.

            "편차율
            gt_grid-zoption1 = lt_temp-zscstfr.
            gt_grid-zoption2 = lt_temp-zscstto.

            APPEND gt_grid.
            CLEAR gt_grid.
          ENDDO.

          "1-2. 수량개수 존재하지 않을 경우
        ELSE.
          MOVE-CORRESPONDING lt_temp TO gt_grid.

          CONCATENATE 'LT_TEMP-ZLEVEL' lv_lvcnt INTO fname.
          ASSIGN (fname) TO <field>.
          gt_grid-zlevel = <field>.

          "단가
          gt_grid-danga_0233 = lt_temp-danga1.

          "효력종료일
          gt_grid-datai = lt_temp-datbi.

          "편차율
          gt_grid-zoption1 = lt_temp-zscstfr.
          gt_grid-zoption2 = lt_temp-zscstto.

          APPEND gt_grid.
          CLEAR gt_grid.
        ENDIF.

      ENDDO.

      "2. 등급개수 없고 수량개수만 있을 경우
    ELSEIF lt_temp-zgrqty IS NOT INITIAL.

      "수량개수 만큼 실행
      DO lt_temp-zgrqty TIMES.
        lv_grcnt = sy-index.

        "수량 필드값 존재여부 체크
        IF lt_temp-zgruse = 'C01'. "제한량일경우
          CHECK lt_temp-lmenge IS NOT INITIAL.
        ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
          CONCATENATE 'LT_TEMP-BMENGE' lv_grcnt INTO fname.
          ASSIGN (fname) TO <field>.
          CHECK <field> IS NOT INITIAL.
        ENDIF.

        MOVE-CORRESPONDING lt_temp TO gt_grid.

        "수량
        IF lt_temp-zgruse = 'C01'. "제한량일경우
          gt_grid-bmenge = lt_temp-lmenge.
        ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
          gt_grid-bmenge = <field>.
        ENDIF.

        "단가
        CONCATENATE 'LT_TEMP-DANGA' lv_grcnt INTO fname.
        ASSIGN (fname) TO <field>.
        gt_grid-danga_0233 = <field>.

        "효력종료일
        gt_grid-datai = lt_temp-datbi.

        "편차율
        gt_grid-zoption1 = lt_temp-zscstfr.
        gt_grid-zoption2 = lt_temp-zscstto.

        APPEND gt_grid.
        CLEAR gt_grid.

      ENDDO.

      "3. 등급개수, 수량개수 둘 다 없을 경우
    ELSE.
      MOVE-CORRESPONDING lt_temp TO gt_grid.

      "단가
      gt_grid-danga_0233 = lt_temp-danga1.

      "효력종료일
      gt_grid-datai = lt_temp-datbi.

      "편차율
      gt_grid-zoption1 = lt_temp-zscstfr.
      gt_grid-zoption2 = lt_temp-zscstto.

      APPEND gt_grid.
    ENDIF.

  ENDLOOP.


  CLEAR lv_zscrdnp.

  LOOP AT gt_grid.

    IF lv_zscrdnp IS INITIAL.
      lv_zscrdnp = '00010'.
      gt_grid-zscrdnp = lv_zscrdnp.
    ELSE.
      lv_zscrdnp = lv_zscrdnp + 10.
      gt_grid-zscrdnp = lv_zscrdnp.
    ENDIF.

*** 실공급업체 이름.
    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        input  = gt_grid-lifnr2
      IMPORTING
        output = gt_grid-lifnr2.

    SELECT SINGLE name1
    FROM lfa1
    INTO gt_grid-name2
    WHERE lifnr EQ gt_grid-lifnr2.

*** 공급업체명.
    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        input  = gt_grid-lifnr
      IMPORTING
        output = gt_grid-lifnr.

    SELECT SINGLE name1
    FROM lfa1
    INTO gt_grid-name1
    WHERE lifnr EQ gt_grid-lifnr.

*** 판정등급코드명.
    SELECT SINGLE btext AS zlevel_txt
    FROM ztmm0014
    INTO gt_grid-zlevel_txt
    WHERE zlevel EQ gt_grid-zlevel.

*** 등급사용유형
    SELECT SINGLE ddtext
    FROM dd07t
    INTO gt_grid-zlvuse_txt
    WHERE domname EQ 'ZDLVUSE'
    AND ddlanguage EQ '3'
    AND as4local EQ 'A'
    AND domvalue_l EQ gt_grid-zlvuse.

*** 수량사용유형
    SELECT SINGLE ddtext
    FROM dd07t
    INTO gt_grid-zgruse_txt
    WHERE domname EQ 'ZDGRUSE'
    AND ddlanguage EQ '3'
    AND as4local EQ 'A'
    AND domvalue_l EQ gt_grid-zgruse.

*** 특수옵션유형
    SELECT SINGLE ddtext
    FROM dd07t
    INTO gt_grid-zspop_txt
    WHERE domname EQ 'ZDSPOP'
    AND ddlanguage EQ '3'
    AND as4local EQ 'A'
    AND domvalue_l EQ gt_grid-zspop.

*** 기본단가.
    SELECT SINGLE danga
    FROM ztmm0015
    INTO gt_grid-danga
    WHERE werks EQ gt_grid-werks
        AND zlevel EQ gt_grid-zlevel
        AND lvorm EQ ''
        AND datab EQ ( SELECT MAX( datab )
                         FROM ztmm0015
                        WHERE werks = pa_werks
*                          AND matnr EQ gt_grid-matnr
                          AND zlevel EQ gt_grid-zlevel
                          AND lvorm EQ '' ).
*** 단가합계
    gt_grid-danga_sum = gt_grid-danga + gt_grid-danga_0233.

    MODIFY  gt_grid.
    CLEAR gt_grid.

  ENDLOOP.

  CLEAR lv_zscrdnp.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  GET_LONG_TEXT_100
*&---------------------------------------------------------------------*
FORM get_long_text_100.
* 화면에서 입력한 data 읽어오기
* 변경사유 입력내용 읽어오기(string) - edit control에 입력된 data
* get whole text as stream from control (incl. "\r" and "\n")
  CALL METHOD g_editor100->get_text_as_stream
    IMPORTING
      text = gt_text_100.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  TEXT_SAVE
*&---------------------------------------------------------------------*
FORM text_save .

  DATA lv_tdname LIKE thead-tdname.

  CLEAR : g_theader_100.

*---[ Long text 저장 ]---*
* 스크랩 품의서 번호
*  CONCATENATE pa_spmon pa_werks '2' INTO lv_tdname.
  lv_tdname = gv_zscrdno.

* 용역비 기안내용
  g_theader_100-tdobject = 'ZMMTXT'.
  g_theader_100-tdname   = lv_tdname.
  g_theader_100-tdid     = 'ZM21'.
  g_theader_100-tdspras  = '3'.

  CALL FUNCTION 'CONVERT_STREAM_TO_ITF_TEXT'
    TABLES
      text_stream = gt_text_100
      itf_text    = gt_itftext_100.

  CALL FUNCTION 'SAVE_TEXT'
    EXPORTING
      header          = g_theader_100
      insert          = ' '
      savemode_direct = 'X'
    TABLES
      lines           = gt_itftext_100
    EXCEPTIONS
      id              = 1
      language        = 2
      name            = 3
      object          = 4
      OTHERS          = 5.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  CREATE_REGI_GRID
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM create_regi_grid .

  DATA: BEGIN OF lt_temp OCCURS 0,
          zscexno  LIKE ztmm0268-zscexno,
          werks    LIKE ztmm0268-werks,
          lifnr    LIKE ztmm0268-lifnr,
          lifnr2   LIKE ztmm0268-lifnr,
          datab    LIKE ztmm0268-datab,
          datbi    LIKE ztmm0268-datbi,
          zlvuse   LIKE ztmm0268-zlvuse,
          zlvqty   LIKE ztmm0268-zlvqty,
          zgruse   LIKE ztmm0268-zgruse,
          zgrqty   LIKE ztmm0268-zgrqty,
          zspop    LIKE ztmm0268-zspop,
          zlevel1  LIKE ztmm0269-zlevel,
          zlevel2  LIKE ztmm0269-zlevel,
          zlevel3  LIKE ztmm0269-zlevel,
          zlevel4  LIKE ztmm0269-zlevel,
          zlevel5  LIKE ztmm0269-zlevel,
          zlevel6  LIKE ztmm0269-zlevel,
          zlevel7  LIKE ztmm0269-zlevel,
          zlevel8  LIKE ztmm0269-zlevel,
          zlevel9  LIKE ztmm0269-zlevel,
          zlevel10 LIKE ztmm0269-zlevel,
          bmenge1  LIKE ztmm0269-bmenge1,
          bmenge2  LIKE ztmm0269-bmenge1,
          bmenge3  LIKE ztmm0269-bmenge1,
          bmenge4  LIKE ztmm0269-bmenge1,
          bmenge5  LIKE ztmm0269-bmenge1,
          bmenge6  LIKE ztmm0269-bmenge1,
          bmenge7  LIKE ztmm0269-bmenge1,
          bmenge8  LIKE ztmm0269-bmenge1,
          bmenge9  LIKE ztmm0269-bmenge1,
          bmenge10 LIKE ztmm0269-bmenge1,
          lmenge   LIKE ztmm0269-lmenge,
          danga1   LIKE ztmm0269-danga,
          danga2   LIKE ztmm0269-danga,
          danga3   LIKE ztmm0269-danga,
          danga4   LIKE ztmm0269-danga,
          danga5   LIKE ztmm0269-danga,
          danga6   LIKE ztmm0269-danga,
          danga7   LIKE ztmm0269-danga,
          danga8   LIKE ztmm0269-danga,
          danga9   LIKE ztmm0269-danga,
          danga10  LIKE ztmm0269-danga,
          zscstfr  LIKE ztmm0269-zscstfr,
          zscstto  LIKE ztmm0269-zscstto,
          zsdnm    LIKE ztmm0269-zsdnm,
          zsggnm   LIKE ztmm0269-zsggnm,
          lifnr_rg LIKE ztmm0268-lifnr,
        END OF lt_temp.

  DATA: lv_zscrdnp LIKE ztmm0243-zscrdnp.

*-육성 증대달성 Select
*-추후 단가관리 타이틀 하드코딩 부분 고민 필요
  SELECT h~zscexno h~werks  h~lifnr  h~lifnr2 h~datab h~datbi
         h~zlvuse  h~zlvqty h~zgruse h~zgrqty
         h~zspop
         i~zlevel AS zlevel1
         i~zlevel2 i~zlevel3 i~zlevel4 i~zlevel5
         i~zlevel6 i~zlevel7 i~zlevel8 i~zlevel9 i~zlevel10
         i~bmenge1 i~bmenge2 i~bmenge3 i~bmenge4 i~bmenge5
         i~bmenge6 i~bmenge7 i~bmenge8 i~bmenge9 i~bmenge10 i~lmenge
         i~danga AS danga1
         i~danga2  i~danga3  i~danga4  i~danga5
         i~danga6  i~danga7  i~danga8  i~danga9  i~danga10
         i~zscstfr i~zscstto
         i~zsdnm i~zsggnm
         i~lifnr_rg
    FROM ztmm0268 AS h
   INNER JOIN ztmm0269 AS i
      ON h~zscexno = i~zscexno
    INTO CORRESPONDING FIELDS OF TABLE lt_temp
   WHERE h~zscextt = 'A07'
     AND h~werks EQ pa_werks
     AND h~datab GE so_datab-low
     AND h~datbi LE so_datab-high
     AND h~lifnr IN so_lifnr
     AND h~zgubun EQ ''
     AND h~lvorm EQ ''
     AND h~zdrfst EQ ''.

*-상태 업데이트용 테이블에 우선 삽입.
  CLEAR: gt_0268[], gt_0268.

  LOOP AT lt_temp.
    MOVE-CORRESPONDING lt_temp TO gt_0268.
    APPEND gt_0268.
    CLEAR lt_temp.
  ENDLOOP.

  SORT gt_0268 BY zscexno.
  DELETE ADJACENT DUPLICATES FROM gt_0268 COMPARING ALL FIELDS.

*-품의 Grid 처리
  FIELD-SYMBOLS <field>.

  DATA: fname(16),
        lv_lvcnt  TYPE n,
        lv_grcnt  TYPE n.

  SORT lt_temp BY lifnr lifnr2 datab datbi.

  LOOP AT lt_temp.
    "1. 등급개수 존재할 경우
    IF lt_temp-zlvqty IS NOT INITIAL.

      "등급개수 만큼 실행
      DO lt_temp-zlvqty TIMES.
        lv_lvcnt = sy-index.

        "등급 필드값 존재여부 체크
        CONCATENATE 'LT_TEMP-ZLEVEL' lv_lvcnt INTO fname.
        ASSIGN (fname) TO <field>.
        CHECK <field> IS NOT INITIAL.

        "1-1. 수량개수 존재할 경우
        IF lt_temp-zgrqty IS NOT INITIAL.

          "수량개수 만큼 실행
          DO lt_temp-zgrqty TIMES.
            lv_grcnt = sy-index.

            "수량 필드값 존재여부 체크
            IF lt_temp-zgruse = 'C01'. "제한량일경우
              CHECK lt_temp-lmenge IS NOT INITIAL.
            ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
              CONCATENATE 'LT_TEMP-BMENGE' lv_grcnt INTO fname.
              ASSIGN (fname) TO <field>.
              CHECK <field> IS NOT INITIAL.
            ENDIF.

            MOVE-CORRESPONDING lt_temp TO gt_grid.

            "등급
            CONCATENATE 'LT_TEMP-ZLEVEL' lv_lvcnt INTO fname.
            ASSIGN (fname) TO <field>.
            gt_grid-zlevel = <field>.

            "수량
            IF lt_temp-zgruse = 'C01'. "제한량일경우
              gt_grid-bmenge = lt_temp-lmenge.
            ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
              CONCATENATE 'LT_TEMP-BMENGE' lv_grcnt INTO fname.
              ASSIGN (fname) TO <field>.
              gt_grid-bmenge = <field>.
            ENDIF.

*** 지역단가의 지역별 단가.
            IF lt_temp-zsggnm IS NOT INITIAL.
              SELECT SINGLE b~danga
              FROM ztmm0269 AS b
              INNER JOIN ztmm0268 AS a
              ON a~zscexno = b~zscexno
              INTO gt_grid-danga
              WHERE a~werks = lt_temp-werks
                   AND a~lifnr = lt_temp-lifnr
                   AND b~zsdnm = lt_temp-zsdnm
                   AND b~zsggnm = lt_temp-zsggnm
                   AND a~zscextt = 'A06'
*                   AND a~datbi = ( SELECT MAX( datbi ) AS datbi
*                                            FROM ztmm0268
*                                            WHERE werks = lt_temp-werks
*                                                 AND lifnr = lt_temp-lifnr
*                                                 AND b~zsdnm = lt_temp-zsdnm
*                                                 AND b~zsggnm = lt_temp-zsggnm
*                                                 AND a~zscextt = 'A06'
*                                                 AND a~zgubun = ''
*                                                 AND a~lvorm = '' )
                   AND a~zgubun = ''
                   AND a~lvorm = ''.
            ELSE.
              SELECT SINGLE b~danga
              FROM ztmm0269 AS b
              INNER JOIN ztmm0268 AS a
              ON a~zscexno = b~zscexno
              INTO gt_grid-danga
              WHERE a~werks = lt_temp-werks
                   AND a~lifnr = lt_temp-lifnr
                   AND b~zsdnm = lt_temp-zsdnm
                   AND a~zscextt = 'A06'
                   AND a~zgubun = ''
                   AND a~lvorm = ''.
            ENDIF.


            "단가
*            CONCATENATE 'LT_TEMP-DANGA' lv_grcnt INTO fname.
*            ASSIGN (fname) TO <field>.
*            gt_grid-danga_0233 = <field>.

            "효력종료일
            gt_grid-datai = lt_temp-datbi.

            "지역.
            gt_grid-zsdnm = lt_temp-zsdnm.
            gt_grid-zsggnm = lt_temp-zsggnm.

            APPEND gt_grid.
            CLEAR gt_grid.
          ENDDO.

          "1-2. 수량개수 존재하지 않을 경우
        ELSE.
          MOVE-CORRESPONDING lt_temp TO gt_grid.

          CONCATENATE 'LT_TEMP-ZLEVEL' lv_lvcnt INTO fname.
          ASSIGN (fname) TO <field>.
          gt_grid-zlevel = <field>.

*** 지역단가의 지역별 단가.
          IF lt_temp-zsggnm IS NOT INITIAL.
            SELECT SINGLE b~danga
            FROM ztmm0269 AS b
            INNER JOIN ztmm0268 AS a
            ON a~zscexno = b~zscexno
            INTO gt_grid-danga
            WHERE a~werks = lt_temp-werks
                 AND a~lifnr = lt_temp-lifnr
                 AND b~zsdnm = lt_temp-zsdnm
                 AND b~zsggnm = lt_temp-zsggnm
                 AND a~zscextt = 'A06'
*                   AND a~datbi = ( SELECT MAX( datbi ) AS datbi
*                                            FROM ztmm0268
*                                            WHERE werks = lt_temp-werks
*                                                 AND lifnr = lt_temp-lifnr
*                                                 AND b~zsdnm = lt_temp-zsdnm
*                                                 AND b~zsggnm = lt_temp-zsggnm
*                                                 AND a~zscextt = 'A06'
*                                                 AND a~zgubun = ''
*                                                 AND a~lvorm = '' )
                 AND a~zgubun = ''
                 AND a~lvorm = ''.
          ELSE.
            SELECT SINGLE b~danga
            FROM ztmm0269 AS b
            INNER JOIN ztmm0268 AS a
            ON a~zscexno = b~zscexno
            INTO gt_grid-danga
            WHERE a~werks = lt_temp-werks
                 AND a~lifnr = lt_temp-lifnr
                 AND b~zsdnm = lt_temp-zsdnm
                 AND a~zscextt = 'A06'
                 AND a~zgubun = ''
                 AND a~lvorm = ''.
          ENDIF.

          "단가
*          gt_grid-danga_0233 = lt_temp-danga1.

          "효력종료일
          gt_grid-datai = lt_temp-datbi.

          "지역.
          gt_grid-zsdnm = lt_temp-zsdnm.
          gt_grid-zsggnm = lt_temp-zsggnm.

          APPEND gt_grid.
          CLEAR gt_grid.
        ENDIF.

      ENDDO.

      "2. 등급개수 없고 수량개수만 있을 경우
    ELSEIF lt_temp-zgrqty IS NOT INITIAL.

      "수량개수 만큼 실행
      DO lt_temp-zgrqty TIMES.
        lv_grcnt = sy-index.

        "수량 필드값 존재여부 체크
        IF lt_temp-zgruse = 'C01'. "제한량일경우
          IF lt_temp-zspop NE 'E05'.
            CHECK lt_temp-lmenge IS NOT INITIAL.
          ENDIF.
        ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
          CONCATENATE 'LT_TEMP-BMENGE' lv_grcnt INTO fname.
          ASSIGN (fname) TO <field>.
          CHECK <field> IS NOT INITIAL.
        ENDIF.

        MOVE-CORRESPONDING lt_temp TO gt_grid.

        "수량
        IF lt_temp-zgruse = 'C01'. "제한량일경우
          gt_grid-bmenge = lt_temp-lmenge.
        ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
          gt_grid-bmenge = <field>.
        ENDIF.

*** 지역단가의 지역별 단가.
        IF lt_temp-zsggnm IS NOT INITIAL.
          SELECT SINGLE b~danga
          FROM ztmm0269 AS b
          INNER JOIN ztmm0268 AS a
          ON a~zscexno = b~zscexno
          INTO gt_grid-danga
          WHERE a~werks = lt_temp-werks
               AND a~lifnr = lt_temp-lifnr
               AND b~zsdnm = lt_temp-zsdnm
               AND b~zsggnm = lt_temp-zsggnm
               AND a~zscextt = 'A06'
*                   AND a~datbi = ( SELECT MAX( datbi ) AS datbi
*                                            FROM ztmm0268
*                                            WHERE werks = lt_temp-werks
*                                                 AND lifnr = lt_temp-lifnr
*                                                 AND b~zsdnm = lt_temp-zsdnm
*                                                 AND b~zsggnm = lt_temp-zsggnm
*                                                 AND a~zscextt = 'A06'
*                                                 AND a~zgubun = ''
*                                                 AND a~lvorm = '' )
               AND a~zgubun = ''
               AND a~lvorm = ''.
        ELSE.
          SELECT SINGLE b~danga
          FROM ztmm0269 AS b
          INNER JOIN ztmm0268 AS a
          ON a~zscexno = b~zscexno
          INTO gt_grid-danga
          WHERE a~werks = lt_temp-werks
               AND a~lifnr = lt_temp-lifnr
               AND b~zsdnm = lt_temp-zsdnm
               AND a~zscextt = 'A06'
               AND a~zgubun = ''
               AND a~lvorm = ''.
        ENDIF.

        "단가
*        CONCATENATE 'LT_TEMP-DANGA' lv_grcnt INTO fname.
*        ASSIGN (fname) TO <field>.
*        gt_grid-danga_0233 = <field>.

        "효력종료일
        gt_grid-datai = lt_temp-datbi.

        "지역.
        gt_grid-zsdnm = lt_temp-zsdnm.
        gt_grid-zsggnm = lt_temp-zsggnm.

        APPEND gt_grid.
        CLEAR gt_grid.

      ENDDO.

      "3. 등급개수, 수량개수 둘 다 없을 경우
    ELSE.
      MOVE-CORRESPONDING lt_temp TO gt_grid.

*** 지역단가의 지역별 단가.
      IF lt_temp-zsggnm IS NOT INITIAL.
        SELECT SINGLE b~danga
        FROM ztmm0269 AS b
        INNER JOIN ztmm0268 AS a
        ON a~zscexno = b~zscexno
        INTO gt_grid-danga
        WHERE a~werks = lt_temp-werks
             AND a~lifnr = lt_temp-lifnr
             AND b~zsdnm = lt_temp-zsdnm
             AND b~zsggnm = lt_temp-zsggnm
             AND a~zscextt = 'A06'
*                   AND a~datbi = ( SELECT MAX( datbi ) AS datbi
*                                            FROM ztmm0268
*                                            WHERE werks = lt_temp-werks
*                                                 AND lifnr = lt_temp-lifnr
*                                                 AND b~zsdnm = lt_temp-zsdnm
*                                                 AND b~zsggnm = lt_temp-zsggnm
*                                                 AND a~zscextt = 'A06'
*                                                 AND a~zgubun = ''
*                                                 AND a~lvorm = '' )
             AND a~zgubun = ''
             AND a~lvorm = ''.
      ELSE.
        SELECT SINGLE b~danga
        FROM ztmm0269 AS b
        INNER JOIN ztmm0268 AS a
        ON a~zscexno = b~zscexno
        INTO gt_grid-danga
        WHERE a~werks = lt_temp-werks
             AND a~lifnr = lt_temp-lifnr
             AND b~zsdnm = lt_temp-zsdnm
             AND a~zscextt = 'A06'
             AND a~zgubun = ''
             AND a~lvorm = ''.
      ENDIF.

      "단가
*      gt_grid-danga_0233 = lt_temp-danga1.

      "효력종료일
      gt_grid-datai = lt_temp-datbi.

      "지역.
      gt_grid-zsdnm = lt_temp-zsdnm.
      gt_grid-zsggnm = lt_temp-zsggnm.

      APPEND gt_grid.
    ENDIF.

  ENDLOOP.


  CLEAR lv_zscrdnp.

  LOOP AT gt_grid.

    IF lv_zscrdnp IS INITIAL.
      lv_zscrdnp = '00010'.
      gt_grid-zscrdnp = lv_zscrdnp.
    ELSE.
      lv_zscrdnp = lv_zscrdnp + 10.
      gt_grid-zscrdnp = lv_zscrdnp.
    ENDIF.

*** 실공급업체 이름.
    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        input  = gt_grid-lifnr2
      IMPORTING
        output = gt_grid-lifnr2.

    SELECT SINGLE name1
    FROM lfa1
    INTO gt_grid-name2
    WHERE lifnr EQ gt_grid-lifnr2.

*** 공급업체명.
    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        input  = gt_grid-lifnr
      IMPORTING
        output = gt_grid-lifnr.

    SELECT SINGLE name1
    FROM lfa1
    INTO gt_grid-name1
    WHERE lifnr EQ gt_grid-lifnr.

*** 판정등급코드명.
    SELECT SINGLE btext AS zlevel_txt
    FROM ztmm0014
    INTO gt_grid-zlevel_txt
    WHERE zlevel EQ gt_grid-zlevel.

*** 등급사용유형
    SELECT SINGLE ddtext
    FROM dd07t
    INTO gt_grid-zlvuse_txt
    WHERE domname EQ 'ZDLVUSE'
    AND ddlanguage EQ '3'
    AND as4local EQ 'A'
    AND domvalue_l EQ gt_grid-zlvuse.

*** 수량사용유형
    SELECT SINGLE ddtext
    FROM dd07t
    INTO gt_grid-zgruse_txt
    WHERE domname EQ 'ZDGRUSE'
    AND ddlanguage EQ '3'
    AND as4local EQ 'A'
    AND domvalue_l EQ gt_grid-zgruse.

*** 특수옵션유형
    SELECT SINGLE ddtext
    FROM dd07t
    INTO gt_grid-zspop_txt
    WHERE domname EQ 'ZDSPOP'
    AND ddlanguage EQ '3'
    AND as4local EQ 'A'
    AND domvalue_l EQ gt_grid-zspop.

*** 기본단가.
*    SELECT SINGLE danga
*    FROM ztmm0015
*    INTO gt_grid-danga
*    WHERE werks EQ gt_grid-werks
*        AND zlevel EQ gt_grid-zlevel
*        AND lvorm EQ ''
*        AND datab EQ ( SELECT MAX( datab )
*                         FROM ztmm0015
*                        WHERE werks = pa_werks
**                          AND matnr EQ gt_grid-matnr
*                          AND zlevel EQ gt_grid-zlevel
*                          AND lvorm EQ '' ).
*** 단가합계
*    gt_grid-danga_sum = gt_grid-danga + gt_grid-danga_0233.

*** 지역단가적용 실공급업체.
    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        input  = gt_grid-lifnr_rg
      IMPORTING
        output = gt_grid-lifnr_rg.

    SELECT SINGLE name1
    FROM lfa1
    INTO gt_grid-name_rg
    WHERE lifnr EQ gt_grid-lifnr_rg.

    MODIFY  gt_grid.
    CLEAR gt_grid.

  ENDLOOP.

  CLEAR lv_zscrdnp.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  CREATE_PERI_GRID_NEW
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM create_peri_grid_new .

  DATA: BEGIN OF lt_temp OCCURS 0,
          zscexno  LIKE ztmm0268-zscexno,
          werks    LIKE ztmm0268-werks,
          lifnr    LIKE ztmm0268-lifnr,
          lifnr2   LIKE ztmm0268-lifnr,
          datab    LIKE ztmm0268-datab,
          datbi    LIKE ztmm0268-datbi,
          zlvuse   LIKE ztmm0268-zlvuse,
          zlvqty   LIKE ztmm0268-zlvqty,
          zgruse   LIKE ztmm0268-zgruse,
          zgrqty   LIKE ztmm0268-zgrqty,
          zlevel1  LIKE ztmm0269-zlevel,
          zlevel2  LIKE ztmm0269-zlevel,
          zlevel3  LIKE ztmm0269-zlevel,
          zlevel4  LIKE ztmm0269-zlevel,
          zlevel5  LIKE ztmm0269-zlevel,
          zlevel6  LIKE ztmm0269-zlevel,
          zlevel7  LIKE ztmm0269-zlevel,
          zlevel8  LIKE ztmm0269-zlevel,
          zlevel9  LIKE ztmm0269-zlevel,
          zlevel10 LIKE ztmm0269-zlevel,
          bmenge1  LIKE ztmm0269-bmenge1,
          bmenge2  LIKE ztmm0269-bmenge1,
          bmenge3  LIKE ztmm0269-bmenge1,
          bmenge4  LIKE ztmm0269-bmenge1,
          bmenge5  LIKE ztmm0269-bmenge1,
          bmenge6  LIKE ztmm0269-bmenge1,
          bmenge7  LIKE ztmm0269-bmenge1,
          bmenge8  LIKE ztmm0269-bmenge1,
          bmenge9  LIKE ztmm0269-bmenge1,
          bmenge10 LIKE ztmm0269-bmenge1,
          lmenge   LIKE ztmm0269-lmenge,
          danga1   LIKE ztmm0269-danga,
          danga2   LIKE ztmm0269-danga,
          danga3   LIKE ztmm0269-danga,
          danga4   LIKE ztmm0269-danga,
          danga5   LIKE ztmm0269-danga,
          danga6   LIKE ztmm0269-danga,
          danga7   LIKE ztmm0269-danga,
          danga8   LIKE ztmm0269-danga,
          danga9   LIKE ztmm0269-danga,
          danga10  LIKE ztmm0269-danga,
        END OF lt_temp.

  DATA: lv_zscrdnp LIKE ztmm0243-zscrdnp.

*-지역단가2 Select
*-추후 단가관리 타이틀 하드코딩 부분 고민 필요
  SELECT h~zscexno h~werks  h~lifnr  h~lifnr2 h~datab h~datbi
         h~zlvuse  h~zlvqty h~zgruse h~zgrqty
         i~zlevel AS zlevel1
         i~zlevel2 i~zlevel3 i~zlevel4 i~zlevel5
         i~zlevel6 i~zlevel7 i~zlevel8 i~zlevel9 i~zlevel10
         i~bmenge1 i~bmenge2 i~bmenge3 i~bmenge4 i~bmenge5
         i~bmenge6 i~bmenge7 i~bmenge8 i~bmenge9 i~bmenge10 i~lmenge
         i~danga AS danga1
         i~danga2  i~danga3  i~danga4  i~danga5
         i~danga6  i~danga7  i~danga8  i~danga9  i~danga10
    FROM ztmm0268 AS h
   INNER JOIN ztmm0269 AS i
      ON h~zscexno = i~zscexno
    INTO CORRESPONDING FIELDS OF TABLE lt_temp
   WHERE h~zscextt = 'A11'
     AND h~werks EQ pa_werks
     AND h~datab GE so_datab-low
     AND h~datbi LE so_datab-high
     AND h~lifnr IN so_lifnr
     AND h~zgubun EQ ''
     AND h~lvorm EQ ''
     AND h~zdrfst EQ ''.

*-상태 업데이트용 테이블에 우선 삽입.
  CLEAR: gt_0268[], gt_0268.

  LOOP AT lt_temp.
    MOVE-CORRESPONDING lt_temp TO gt_0268.
    APPEND gt_0268.
    CLEAR lt_temp.
  ENDLOOP.

  SORT gt_0268 BY zscexno.
  DELETE ADJACENT DUPLICATES FROM gt_0268 COMPARING ALL FIELDS.

*-품의 Grid 처리
  FIELD-SYMBOLS <field>.

  DATA: fname(16),
        lv_lvcnt  TYPE n,
        lv_grcnt  TYPE n.

  SORT lt_temp BY lifnr lifnr2 datab datbi.

  LOOP AT lt_temp.
    "1. 등급개수 존재할 경우
    IF lt_temp-zlvqty IS NOT INITIAL.

      "등급개수 만큼 실행
      DO lt_temp-zlvqty TIMES.
        lv_lvcnt = sy-index.

        "등급 필드값 존재여부 체크
        CONCATENATE 'LT_TEMP-ZLEVEL' lv_lvcnt INTO fname.
        IF fname = 'LT_TEMP-ZLEVEL0'.
          fname = 'LT_TEMP-ZLEVEL10'.
        ENDIF.
        ASSIGN (fname) TO <field>.
        CHECK <field> IS NOT INITIAL.

        "1-1. 수량개수 존재할 경우
        IF lt_temp-zgrqty IS NOT INITIAL.

          "수량개수 만큼 실행
          DO lt_temp-zgrqty TIMES.
            lv_grcnt = sy-index.

            "수량 필드값 존재여부 체크
            IF lt_temp-zgruse = 'C01'. "제한량일경우
              CHECK lt_temp-lmenge IS NOT INITIAL.
            ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
              CONCATENATE 'LT_TEMP-BMENGE' lv_grcnt INTO fname.
              ASSIGN (fname) TO <field>.
              CHECK <field> IS NOT INITIAL.
            ENDIF.

            MOVE-CORRESPONDING lt_temp TO gt_grid.

            "등급
            CONCATENATE 'LT_TEMP-ZLEVEL' lv_lvcnt INTO fname.
            ASSIGN (fname) TO <field>.
            gt_grid-zlevel = <field>.

            "수량
            IF lt_temp-zgruse = 'C01'. "제한량일경우
              gt_grid-bmenge = lt_temp-lmenge.
            ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
              CONCATENATE 'LT_TEMP-BMENGE' lv_grcnt INTO fname.
              ASSIGN (fname) TO <field>.
              gt_grid-bmenge = <field>.
            ENDIF.

            "단가
            CONCATENATE 'LT_TEMP-DANGA' lv_grcnt INTO fname.
            ASSIGN (fname) TO <field>.
            gt_grid-danga_0233 = <field>.

            "효력종료일
            gt_grid-datai = lt_temp-datbi.

            APPEND gt_grid.
            CLEAR gt_grid.
          ENDDO.

          "1-2. 수량개수 존재하지 않을 경우
        ELSE.
          MOVE-CORRESPONDING lt_temp TO gt_grid.

          CONCATENATE 'LT_TEMP-ZLEVEL' lv_lvcnt INTO fname.
          ASSIGN (fname) TO <field>.
          gt_grid-zlevel = <field>.

          "단가
          gt_grid-danga_0233 = lt_temp-danga1.

          "효력종료일
          gt_grid-datai = lt_temp-datbi.

          APPEND gt_grid.
          CLEAR gt_grid.
        ENDIF.

      ENDDO.

      "2. 등급개수 없고 수량개수만 있을 경우
    ELSEIF lt_temp-zgrqty IS NOT INITIAL.

      "수량개수 만큼 실행
      DO lt_temp-zgrqty TIMES.
        lv_grcnt = sy-index.

        "수량 필드값 존재여부 체크
        IF lt_temp-zgruse = 'C01'. "제한량일경우
          CHECK lt_temp-lmenge IS NOT INITIAL.
        ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
          CONCATENATE 'LT_TEMP-BMENGE' lv_grcnt INTO fname.
          ASSIGN (fname) TO <field>.
          CHECK <field> IS NOT INITIAL.
        ENDIF.

        MOVE-CORRESPONDING lt_temp TO gt_grid.

        "수량
        IF lt_temp-zgruse = 'C01'. "제한량일경우
          gt_grid-bmenge = lt_temp-lmenge.
        ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
          gt_grid-bmenge = <field>.
        ENDIF.

        "단가
        CONCATENATE 'LT_TEMP-DANGA' lv_grcnt INTO fname.
        ASSIGN (fname) TO <field>.
        gt_grid-danga_0233 = <field>.

        "효력종료일
        gt_grid-datai = lt_temp-datbi.

        APPEND gt_grid.
        CLEAR gt_grid.

      ENDDO.

      "3. 등급개수, 수량개수 둘 다 없을 경우
    ELSE.
      MOVE-CORRESPONDING lt_temp TO gt_grid.

      "단가
      gt_grid-danga_0233 = lt_temp-danga1.

      "효력종료일
      gt_grid-datai = lt_temp-datbi.

      APPEND gt_grid.
    ENDIF.

  ENDLOOP.


  CLEAR lv_zscrdnp.

  LOOP AT gt_grid.

    IF lv_zscrdnp IS INITIAL.
      lv_zscrdnp = '00010'.
      gt_grid-zscrdnp = lv_zscrdnp.
    ELSE.
      lv_zscrdnp = lv_zscrdnp + 10.
      gt_grid-zscrdnp = lv_zscrdnp.
    ENDIF.

*** 실공급업체 이름.
    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        input  = gt_grid-lifnr2
      IMPORTING
        output = gt_grid-lifnr2.

    SELECT SINGLE name1
    FROM lfa1
    INTO gt_grid-name2
    WHERE lifnr EQ gt_grid-lifnr2.

*** 공급업체명.
    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        input  = gt_grid-lifnr
      IMPORTING
        output = gt_grid-lifnr.

    SELECT SINGLE name1
    FROM lfa1
    INTO gt_grid-name1
    WHERE lifnr EQ gt_grid-lifnr.

*** 판정등급코드명.
    SELECT SINGLE btext AS zlevel_txt
    FROM ztmm0014
    INTO gt_grid-zlevel_txt
    WHERE zlevel EQ gt_grid-zlevel.

*** 등급사용유형
    SELECT SINGLE ddtext
    FROM dd07t
    INTO gt_grid-zlvuse_txt
    WHERE domname EQ 'ZDLVUSE'
    AND ddlanguage EQ '3'
    AND as4local EQ 'A'
    AND domvalue_l EQ gt_grid-zlvuse.

*** 수량사용유형
    SELECT SINGLE ddtext
    FROM dd07t
    INTO gt_grid-zgruse_txt
    WHERE domname EQ 'ZDGRUSE'
    AND ddlanguage EQ '3'
    AND as4local EQ 'A'
    AND domvalue_l EQ gt_grid-zgruse.

*** 기본단가.
    SELECT SINGLE danga
    FROM ztmm0015
    INTO gt_grid-danga
    WHERE werks EQ gt_grid-werks
        AND zlevel EQ gt_grid-zlevel
        AND lvorm EQ ''
        AND datab EQ ( SELECT MAX( datab )
                         FROM ztmm0015
                        WHERE werks = pa_werks
*                          AND matnr EQ gt_grid-matnr
                          AND zlevel EQ gt_grid-zlevel
                          AND lvorm EQ '' ).
*** 단가합계
    gt_grid-danga_sum = gt_grid-danga + gt_grid-danga_0233.

    MODIFY  gt_grid.
    CLEAR gt_grid.

  ENDLOOP.

  CLEAR lv_zscrdnp.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  CREATE_LOAD_GRID_NEW
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM create_load_grid_new .

  DATA: BEGIN OF lt_temp OCCURS 0,
          zscexno  LIKE ztmm0268-zscexno,
          werks    LIKE ztmm0268-werks,
          lifnr    LIKE ztmm0268-lifnr,
          lifnr2   LIKE ztmm0268-lifnr,
          datab    LIKE ztmm0268-datab,
          datbi    LIKE ztmm0268-datbi,
          zlvuse   LIKE ztmm0268-zlvuse,
          zlvqty   LIKE ztmm0268-zlvqty,
          zspop    LIKE ztmm0268-zspop,
          zgruse   LIKE ztmm0268-zgruse,
          zgrqty   LIKE ztmm0268-zgrqty,
          zlevel1  LIKE ztmm0269-zlevel,
          zlevel2  LIKE ztmm0269-zlevel,
          zlevel3  LIKE ztmm0269-zlevel,
          zlevel4  LIKE ztmm0269-zlevel,
          zlevel5  LIKE ztmm0269-zlevel,
          zlevel6  LIKE ztmm0269-zlevel,
          zlevel7  LIKE ztmm0269-zlevel,
          zlevel8  LIKE ztmm0269-zlevel,
          zlevel9  LIKE ztmm0269-zlevel,
          zlevel10 LIKE ztmm0269-zlevel,
          bmenge1  LIKE ztmm0269-bmenge1,
          bmenge2  LIKE ztmm0269-bmenge1,
          bmenge3  LIKE ztmm0269-bmenge1,
          bmenge4  LIKE ztmm0269-bmenge1,
          bmenge5  LIKE ztmm0269-bmenge1,
          bmenge6  LIKE ztmm0269-bmenge1,
          bmenge7  LIKE ztmm0269-bmenge1,
          bmenge8  LIKE ztmm0269-bmenge1,
          bmenge9  LIKE ztmm0269-bmenge1,
          bmenge10 LIKE ztmm0269-bmenge1,
          lmenge   LIKE ztmm0269-lmenge,
          danga1   LIKE ztmm0269-danga,
          danga2   LIKE ztmm0269-danga,
          danga3   LIKE ztmm0269-danga,
          danga4   LIKE ztmm0269-danga,
          danga5   LIKE ztmm0269-danga,
          danga6   LIKE ztmm0269-danga,
          danga7   LIKE ztmm0269-danga,
          danga8   LIKE ztmm0269-danga,
          danga9   LIKE ztmm0269-danga,
          danga10  LIKE ztmm0269-danga,
          zuldpcd  LIKE ztmm0269-zuldpcd,
          zuldpcd2 LIKE ztmm0269-zuldpcd,
          zuldpcd3 LIKE ztmm0269-zuldpcd,
          zuldpcd4 LIKE ztmm0269-zuldpcd,
          zuldpcd5 LIKE ztmm0269-zuldpcd,
          zuldpcd6 LIKE ztmm0269-zuldpcd,
          zuldpcd7 LIKE ztmm0269-zuldpcd,
          zuldpcd8 LIKE ztmm0269-zuldpcd,
        END OF lt_temp.

  DATA: lv_zscrdnp LIKE ztmm0243-zscrdnp.

*-지역단가2 Select
*-추후 단가관리 타이틀 하드코딩 부분 고민 필요
  SELECT h~zscexno h~werks  h~lifnr  h~lifnr2 h~datab h~datbi
         h~zlvuse  h~zlvqty h~zgruse h~zgrqty h~zspop
         i~zlevel AS zlevel1
         i~zlevel2 i~zlevel3 i~zlevel4 i~zlevel5
         i~zlevel6 i~zlevel7 i~zlevel8 i~zlevel9 i~zlevel10
         i~bmenge1 i~bmenge2 i~bmenge3 i~bmenge4 i~bmenge5
         i~bmenge6 i~bmenge7 i~bmenge8 i~bmenge9 i~bmenge10 i~lmenge
         i~danga AS danga1
         i~danga2  i~danga3  i~danga4  i~danga5
         i~danga6  i~danga7  i~danga8  i~danga9  i~danga10
         i~zuldpcd i~zuldpcd2 i~zuldpcd3 i~zuldpcd4 i~zuldpcd5
        i~zuldpcd6  i~zuldpcd7  i~zuldpcd8
    FROM ztmm0268 AS h
   INNER JOIN ztmm0269 AS i
      ON h~zscexno = i~zscexno
    INTO CORRESPONDING FIELDS OF TABLE lt_temp
   WHERE h~zscextt = 'A10'
     AND h~werks EQ pa_werks
     AND h~datab GE so_datab-low
     AND h~datbi LE so_datab-high
     AND h~lifnr IN so_lifnr
     AND h~zgubun EQ ''
     AND h~lvorm EQ ''
     AND h~zdrfst EQ ''.

*-상태 업데이트용 테이블에 우선 삽입.
  CLEAR: gt_0268[], gt_0268.

  LOOP AT lt_temp.
    MOVE-CORRESPONDING lt_temp TO gt_0268.
    APPEND gt_0268.
    CLEAR lt_temp.
  ENDLOOP.

  SORT gt_0268 BY zscexno.
  DELETE ADJACENT DUPLICATES FROM gt_0268 COMPARING ALL FIELDS.

*-품의 Grid 처리
  FIELD-SYMBOLS <field>.

  DATA: fname(16),
*       lv_lvcnt  TYPE n,
        lv_lvcnt(2) TYPE c,
        lv_grcnt    TYPE n.

  SORT lt_temp BY lifnr lifnr2 datab datbi.

  LOOP AT lt_temp.
    "1. 등급개수 존재할 경우
    IF lt_temp-zlvqty IS NOT INITIAL.

      "등급개수 만큼 실행
      DO lt_temp-zlvqty TIMES.
        lv_lvcnt = sy-index.

        "등급 필드값 존재여부 체크
        CONCATENATE 'LT_TEMP-ZLEVEL' lv_lvcnt INTO fname.
        ASSIGN (fname) TO <field>.
        CHECK <field> IS NOT INITIAL.

        "1-1. 수량개수 존재할 경우
        IF lt_temp-zgrqty IS NOT INITIAL.

          "수량개수 만큼 실행
          DO lt_temp-zgrqty TIMES.
            lv_grcnt = sy-index.

            "수량 필드값 존재여부 체크
            IF lt_temp-zgruse = 'C01'. "제한량일경우
              CHECK lt_temp-lmenge IS NOT INITIAL.
            ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
              CONCATENATE 'LT_TEMP-BMENGE' lv_grcnt INTO fname.
              ASSIGN (fname) TO <field>.
              CHECK <field> IS NOT INITIAL.
            ENDIF.

            MOVE-CORRESPONDING lt_temp TO gt_grid.

            "등급
            CONCATENATE 'LT_TEMP-ZLEVEL' lv_lvcnt INTO fname.
            ASSIGN (fname) TO <field>.
            gt_grid-zlevel = <field>.

            "수량
            IF lt_temp-zgruse = 'C01'. "제한량일경우
              gt_grid-bmenge = lt_temp-lmenge.
            ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
              CONCATENATE 'LT_TEMP-BMENGE' lv_grcnt INTO fname.
              ASSIGN (fname) TO <field>.
              gt_grid-bmenge = <field>.
            ENDIF.

            "단가
            CONCATENATE 'LT_TEMP-DANGA' lv_grcnt INTO fname.
            ASSIGN (fname) TO <field>.
            gt_grid-danga_0233 = <field>.

            "효력종료일
            gt_grid-datai = lt_temp-datbi.

            APPEND gt_grid.
            CLEAR gt_grid.
          ENDDO.

          "1-2. 수량개수 존재하지 않을 경우
        ELSE.
          MOVE-CORRESPONDING lt_temp TO gt_grid.

          CONCATENATE 'LT_TEMP-ZLEVEL' lv_lvcnt INTO fname.
          ASSIGN (fname) TO <field>.
          gt_grid-zlevel = <field>.

          "단가
          gt_grid-danga_0233 = lt_temp-danga1.

          "효력종료일
          gt_grid-datai = lt_temp-datbi.

          APPEND gt_grid.
          CLEAR gt_grid.
        ENDIF.

      ENDDO.

      "2. 등급개수 없고 수량개수만 있을 경우
    ELSEIF lt_temp-zgrqty IS NOT INITIAL.

      "수량개수 만큼 실행
      DO lt_temp-zgrqty TIMES.
        lv_grcnt = sy-index.

        "수량 필드값 존재여부 체크
        IF lt_temp-zgruse = 'C01'. "제한량일경우
          CHECK lt_temp-lmenge IS NOT INITIAL.
        ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
          CONCATENATE 'LT_TEMP-BMENGE' lv_grcnt INTO fname.
          ASSIGN (fname) TO <field>.
          CHECK <field> IS NOT INITIAL.
        ENDIF.

        MOVE-CORRESPONDING lt_temp TO gt_grid.

        "수량
        IF lt_temp-zgruse = 'C01'. "제한량일경우
          gt_grid-bmenge = lt_temp-lmenge.
        ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
          gt_grid-bmenge = <field>.
        ENDIF.

        "단가
        CONCATENATE 'LT_TEMP-DANGA' lv_grcnt INTO fname.
        ASSIGN (fname) TO <field>.
        gt_grid-danga_0233 = <field>.

        "효력종료일
        gt_grid-datai = lt_temp-datbi.

        APPEND gt_grid.
        CLEAR gt_grid.

      ENDDO.

      "3. 등급개수, 수량개수 둘 다 없을 경우
    ELSE.
      MOVE-CORRESPONDING lt_temp TO gt_grid.

      "단가
      gt_grid-danga_0233 = lt_temp-danga1.

      "효력종료일
      gt_grid-datai = lt_temp-datbi.

      APPEND gt_grid.
    ENDIF.

  ENDLOOP.


  CLEAR lv_zscrdnp.

  LOOP AT gt_grid.

    IF lv_zscrdnp IS INITIAL.
      lv_zscrdnp = '00010'.
      gt_grid-zscrdnp = lv_zscrdnp.
    ELSE.
      lv_zscrdnp = lv_zscrdnp + 10.
      gt_grid-zscrdnp = lv_zscrdnp.
    ENDIF.

*** 실공급업체 이름.
    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        input  = gt_grid-lifnr2
      IMPORTING
        output = gt_grid-lifnr2.

    SELECT SINGLE name1
    FROM lfa1
    INTO gt_grid-name2
    WHERE lifnr EQ gt_grid-lifnr2.

*** 공급업체명.
    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        input  = gt_grid-lifnr
      IMPORTING
        output = gt_grid-lifnr.

    SELECT SINGLE name1
    FROM lfa1
    INTO gt_grid-name1
    WHERE lifnr EQ gt_grid-lifnr.

*** 판정등급코드명.
    SELECT SINGLE btext AS zlevel_txt
    FROM ztmm0014
    INTO gt_grid-zlevel_txt
    WHERE zlevel EQ gt_grid-zlevel.

*** 등급사용유형
    SELECT SINGLE ddtext
    FROM dd07t
    INTO gt_grid-zlvuse_txt
    WHERE domname EQ 'ZDLVUSE'
    AND ddlanguage EQ '3'
    AND as4local EQ 'A'
    AND domvalue_l EQ gt_grid-zlvuse.

*** 수량사용유형
    SELECT SINGLE ddtext
    FROM dd07t
    INTO gt_grid-zgruse_txt
    WHERE domname EQ 'ZDGRUSE'
    AND ddlanguage EQ '3'
    AND as4local EQ 'A'
    AND domvalue_l EQ gt_grid-zgruse.

*** 상차지명1.
    SELECT SINGLE zuldpnm
    FROM ztmm0219
    INTO gt_grid-zuldpnm
    WHERE zuldpcd EQ gt_grid-zuldpcd
         AND werks EQ gt_grid-werks                         "240611
         AND lifnr1 EQ gt_grid-lifnr
         AND lifnr2 EQ gt_grid-lifnr2.

*** 상차지명2.
    SELECT SINGLE zuldpnm
    FROM ztmm0219
    INTO gt_grid-zuldpnm2
    WHERE zuldpcd EQ gt_grid-zuldpcd2
         AND werks EQ gt_grid-werks                         "240611
         AND lifnr1 EQ gt_grid-lifnr
         AND lifnr2 EQ gt_grid-lifnr2.

*** 상차지명3.
    SELECT SINGLE zuldpnm
    FROM ztmm0219
    INTO gt_grid-zuldpnm3
    WHERE zuldpcd EQ gt_grid-zuldpcd3
         AND werks EQ gt_grid-werks                         "240611
         AND lifnr1 EQ gt_grid-lifnr
         AND lifnr2 EQ gt_grid-lifnr2.

*** 상차지명4.
    SELECT SINGLE zuldpnm
    FROM ztmm0219
    INTO gt_grid-zuldpnm4
    WHERE zuldpcd EQ gt_grid-zuldpcd4
         AND werks EQ gt_grid-werks                         "240611
         AND lifnr1 EQ gt_grid-lifnr
         AND lifnr2 EQ gt_grid-lifnr2.

*** 상차지명5.
    SELECT SINGLE zuldpnm
    FROM ztmm0219
    INTO gt_grid-zuldpnm5
    WHERE zuldpcd EQ gt_grid-zuldpcd5
         AND werks EQ gt_grid-werks                         "240611
         AND lifnr1 EQ gt_grid-lifnr
         AND lifnr2 EQ gt_grid-lifnr2.


*    *** 상차지명6.
    SELECT SINGLE zuldpnm
    FROM ztmm0219
    INTO gt_grid-zuldpnm6
    WHERE zuldpcd EQ gt_grid-zuldpcd6
         AND werks EQ gt_grid-werks                         "240611
         AND lifnr1 EQ gt_grid-lifnr
         AND lifnr2 EQ gt_grid-lifnr2.


*    *** 상차지명7.
    SELECT SINGLE zuldpnm
    FROM ztmm0219
    INTO gt_grid-zuldpnm7
    WHERE zuldpcd EQ gt_grid-zuldpcd7
         AND werks EQ gt_grid-werks                         "240611
         AND lifnr1 EQ gt_grid-lifnr
         AND lifnr2 EQ gt_grid-lifnr2.


*    *** 상차지명8.
    SELECT SINGLE zuldpnm
    FROM ztmm0219
    INTO gt_grid-zuldpnm8
    WHERE zuldpcd EQ gt_grid-zuldpcd8
         AND werks EQ gt_grid-werks                         "240611
         AND lifnr1 EQ gt_grid-lifnr
         AND lifnr2 EQ gt_grid-lifnr2.

*** 기본단가.
    SELECT SINGLE danga
    FROM ztmm0015
    INTO gt_grid-danga
    WHERE werks EQ gt_grid-werks
        AND zlevel EQ gt_grid-zlevel
        AND lvorm EQ ''
        AND datab EQ ( SELECT MAX( datab )
                         FROM ztmm0015
                        WHERE werks = pa_werks
*                          AND matnr EQ gt_grid-matnr
                          AND zlevel EQ gt_grid-zlevel
                          AND lvorm EQ '' ).
*** 단가합계
    gt_grid-danga_sum = gt_grid-danga + gt_grid-danga_0233.

    MODIFY  gt_grid.
    CLEAR gt_grid.

  ENDLOOP.

  CLEAR lv_zscrdnp.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  CREATE_MNG_GRID
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM create_mng_grid .

  DATA: BEGIN OF lt_temp OCCURS 0,
          zscexno   LIKE ztmm0268-zscexno,
          werks     LIKE ztmm0268-werks,
          lifnr     LIKE ztmm0268-lifnr,
          lifnr2    LIKE ztmm0268-lifnr,
          datab     LIKE ztmm0268-datab,
          datbi     LIKE ztmm0268-datbi,
          zlvuse    LIKE ztmm0268-zlvuse,
          zlvqty    LIKE ztmm0268-zlvqty,
          zgruse    LIKE ztmm0268-zgruse,
          zgrqty    LIKE ztmm0268-zgrqty,
          zlevel1   LIKE ztmm0269-zlevel,
          zlevel2   LIKE ztmm0269-zlevel,
          zlevel3   LIKE ztmm0269-zlevel,
          zlevel4   LIKE ztmm0269-zlevel,
          zlevel5   LIKE ztmm0269-zlevel,
          zlevel6   LIKE ztmm0269-zlevel,
          zlevel7   LIKE ztmm0269-zlevel,
          zlevel8   LIKE ztmm0269-zlevel,
          zlevel9   LIKE ztmm0269-zlevel,
          zlevel10  LIKE ztmm0269-zlevel,
          bmenge1   LIKE ztmm0269-bmenge1,
          bmenge2   LIKE ztmm0269-bmenge1,
          bmenge3   LIKE ztmm0269-bmenge1,
          bmenge4   LIKE ztmm0269-bmenge1,
          bmenge5   LIKE ztmm0269-bmenge1,
          bmenge6   LIKE ztmm0269-bmenge1,
          bmenge7   LIKE ztmm0269-bmenge1,
          bmenge8   LIKE ztmm0269-bmenge1,
          bmenge9   LIKE ztmm0269-bmenge1,
          bmenge10  LIKE ztmm0269-bmenge1,
          lmenge    LIKE ztmm0269-lmenge,
          "230921_누적량제외(실공급업체 추가)
          zexlifnr1 LIKE ztmm0269-zexlifnr1,
          zexlifnr2 LIKE ztmm0269-zexlifnr2,
          zexlifnr3 LIKE ztmm0269-zexlifnr3,
          danga1    LIKE ztmm0269-danga,
          danga2    LIKE ztmm0269-danga,
          danga3    LIKE ztmm0269-danga,
          danga4    LIKE ztmm0269-danga,
          danga5    LIKE ztmm0269-danga,
          danga6    LIKE ztmm0269-danga,
          danga7    LIKE ztmm0269-danga,
          danga8    LIKE ztmm0269-danga,
          danga9    LIKE ztmm0269-danga,
          danga10   LIKE ztmm0269-danga,
          zcrssfg   LIKE ztmm0268-zcrssfg,    "Corss납품지시자_250909
        END OF lt_temp.

  DATA: lv_zscrdnp LIKE ztmm0243-zscrdnp.

*-지역단가2 Select
*-추후 단가관리 타이틀 하드코딩 부분 고민 필요
  SELECT h~zscexno h~werks  h~lifnr  h~lifnr2 h~datab h~datbi
         h~zlvuse  h~zlvqty h~zgruse h~zgrqty
         i~zlevel AS zlevel1
         i~zlevel2 i~zlevel3 i~zlevel4 i~zlevel5
         i~zlevel6 i~zlevel7 i~zlevel8 i~zlevel9 i~zlevel10
         i~bmenge1 i~bmenge2 i~bmenge3 i~bmenge4 i~bmenge5
         i~bmenge6 i~bmenge7 i~bmenge8 i~bmenge9 i~bmenge10 i~lmenge
         i~danga AS danga1
         i~danga2  i~danga3  i~danga4  i~danga5
         i~danga6  i~danga7  i~danga8  i~danga9  i~danga10
         i~zexlifnr1   i~zexlifnr2 i~zexlifnr3              "230921
         h~zcrssfg                                          "250909
    FROM ztmm0268 AS h
   INNER JOIN ztmm0269 AS i
      ON h~zscexno = i~zscexno
    INTO CORRESPONDING FIELDS OF TABLE lt_temp
   WHERE h~zscextt = 'A09'
     AND h~werks EQ pa_werks
     AND h~datab GE so_datab-low
     AND h~datbi LE so_datab-high
     AND h~lifnr IN so_lifnr
     AND h~zgubun EQ ''
     AND h~lvorm EQ ''
     AND h~zdrfst EQ ''.

*-상태 업데이트용 테이블에 우선 삽입.
  CLEAR: gt_0268[], gt_0268.

  LOOP AT lt_temp.
    MOVE-CORRESPONDING lt_temp TO gt_0268.
    APPEND gt_0268.
    CLEAR lt_temp.
  ENDLOOP.

  SORT gt_0268 BY zscexno.
  DELETE ADJACENT DUPLICATES FROM gt_0268 COMPARING ALL FIELDS.

*-품의 Grid 처리
  FIELD-SYMBOLS <field>.

  DATA: fname(16),
        lv_lvcnt  TYPE n,
        lv_grcnt  TYPE n.

  SORT lt_temp BY lifnr lifnr2 datab datbi.

  LOOP AT lt_temp.
    "1. 등급개수 존재할 경우
    IF lt_temp-zlvqty IS NOT INITIAL.

      "등급개수 만큼 실행
      DO lt_temp-zlvqty TIMES.
        lv_lvcnt = sy-index.

        "등급 필드값 존재여부 체크
        CONCATENATE 'LT_TEMP-ZLEVEL' lv_lvcnt INTO fname.
        ASSIGN (fname) TO <field>.
        CHECK <field> IS NOT INITIAL.

        "1-1. 수량개수 존재할 경우
        IF lt_temp-zgrqty IS NOT INITIAL.

          "수량개수 만큼 실행
          DO lt_temp-zgrqty TIMES.
            lv_grcnt = sy-index.

            "수량 필드값 존재여부 체크
            IF lt_temp-zgruse = 'C01'. "제한량일경우
              CHECK lt_temp-lmenge IS NOT INITIAL.
            ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
              CONCATENATE 'LT_TEMP-BMENGE' lv_grcnt INTO fname.
              ASSIGN (fname) TO <field>.
              CHECK <field> IS NOT INITIAL.
            ENDIF.

            MOVE-CORRESPONDING lt_temp TO gt_grid.

            "등급
            CONCATENATE 'LT_TEMP-ZLEVEL' lv_lvcnt INTO fname.
            ASSIGN (fname) TO <field>.
            gt_grid-zlevel = <field>.

            "수량
            IF lt_temp-zgruse = 'C01'. "제한량일경우
              gt_grid-bmenge = lt_temp-lmenge.
            ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
              CONCATENATE 'LT_TEMP-BMENGE' lv_grcnt INTO fname.
              ASSIGN (fname) TO <field>.
              gt_grid-bmenge = <field>.
            ENDIF.

            "단가
            CONCATENATE 'LT_TEMP-DANGA' lv_grcnt INTO fname.
            ASSIGN (fname) TO <field>.
            gt_grid-danga_0233 = <field>.

            "효력종료일
            gt_grid-datai = lt_temp-datbi.

            APPEND gt_grid.
            CLEAR gt_grid.
          ENDDO.

          "1-2. 수량개수 존재하지 않을 경우
        ELSE.
          MOVE-CORRESPONDING lt_temp TO gt_grid.

          CONCATENATE 'LT_TEMP-ZLEVEL' lv_lvcnt INTO fname.
          ASSIGN (fname) TO <field>.
          gt_grid-zlevel = <field>.

          "단가
          gt_grid-danga_0233 = lt_temp-danga1.

          "효력종료일
          gt_grid-datai = lt_temp-datbi.

          APPEND gt_grid.
          CLEAR gt_grid.
        ENDIF.

      ENDDO.

      "2. 등급개수 없고 수량개수만 있을 경우
    ELSEIF lt_temp-zgrqty IS NOT INITIAL.

      "수량개수 만큼 실행
      DO lt_temp-zgrqty TIMES.
        lv_grcnt = sy-index.

        "수량 필드값 존재여부 체크
        IF lt_temp-zgruse = 'C01'. "제한량일경우
          CHECK lt_temp-lmenge IS NOT INITIAL.
        ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
          CONCATENATE 'LT_TEMP-BMENGE' lv_grcnt INTO fname.
          ASSIGN (fname) TO <field>.
          CHECK <field> IS NOT INITIAL.
        ENDIF.

        MOVE-CORRESPONDING lt_temp TO gt_grid.

        "수량
        IF lt_temp-zgruse = 'C01'. "제한량일경우
          gt_grid-bmenge = lt_temp-lmenge.
        ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
          gt_grid-bmenge = <field>.
        ENDIF.

        "단가
        CONCATENATE 'LT_TEMP-DANGA' lv_grcnt INTO fname.
        ASSIGN (fname) TO <field>.
        gt_grid-danga_0233 = <field>.

        "효력종료일
        gt_grid-datai = lt_temp-datbi.

        APPEND gt_grid.
        CLEAR gt_grid.

      ENDDO.

      "3. 등급개수, 수량개수 둘 다 없을 경우
    ELSE.
      MOVE-CORRESPONDING lt_temp TO gt_grid.

      "단가
      gt_grid-danga_0233 = lt_temp-danga1.

      "효력종료일
      gt_grid-datai = lt_temp-datbi.

      APPEND gt_grid.
    ENDIF.

  ENDLOOP.


  CLEAR lv_zscrdnp.

  LOOP AT gt_grid.

    IF lv_zscrdnp IS INITIAL.
      lv_zscrdnp = '00010'.
      gt_grid-zscrdnp = lv_zscrdnp.
    ELSE.
      lv_zscrdnp = lv_zscrdnp + 10.
      gt_grid-zscrdnp = lv_zscrdnp.
    ENDIF.

*** 실공급업체 이름.
    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        input  = gt_grid-lifnr2
      IMPORTING
        output = gt_grid-lifnr2.

    SELECT SINGLE name1
    FROM lfa1
    INTO gt_grid-name2
    WHERE lifnr EQ gt_grid-lifnr2.

*** 공급업체명.
    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        input  = gt_grid-lifnr
      IMPORTING
        output = gt_grid-lifnr.

    SELECT SINGLE name1
    FROM lfa1
    INTO gt_grid-name1
    WHERE lifnr EQ gt_grid-lifnr.

*** 판정등급코드명.
    SELECT SINGLE btext AS zlevel_txt
    FROM ztmm0014
    INTO gt_grid-zlevel_txt
    WHERE zlevel EQ gt_grid-zlevel.

*** 등급사용유형
    SELECT SINGLE ddtext
    FROM dd07t
    INTO gt_grid-zlvuse_txt
    WHERE domname EQ 'ZDLVUSE'
    AND ddlanguage EQ '3'
    AND as4local EQ 'A'
    AND domvalue_l EQ gt_grid-zlvuse.

*** 수량사용유형
    SELECT SINGLE ddtext
    FROM dd07t
    INTO gt_grid-zgruse_txt
    WHERE domname EQ 'ZDGRUSE'
    AND ddlanguage EQ '3'
    AND as4local EQ 'A'
    AND domvalue_l EQ gt_grid-zgruse.

*** 기본단가.
    IF gt_grid-zlvuse NE 'B03'.
      SELECT SINGLE danga
      FROM ztmm0015
      INTO gt_grid-danga
      WHERE werks EQ gt_grid-werks
          AND zlevel EQ gt_grid-zlevel
          AND lvorm EQ ''
          AND datab EQ ( SELECT MAX( datab )
                           FROM ztmm0015
                          WHERE werks = pa_werks
*                            AND matnr EQ gt_grid-matnr
                            AND zlevel EQ gt_grid-zlevel
                            AND lvorm EQ '' ).
    ENDIF.
*** 단가합계
    gt_grid-danga_sum = gt_grid-danga + gt_grid-danga_0233.


***   누적량제외(실공급업체명)
    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        input  = gt_grid-zexlifnr1
      IMPORTING
        output = gt_grid-zexlifnr1.

    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        input  = gt_grid-zexlifnr2
      IMPORTING
        output = gt_grid-zexlifnr2.

    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        input  = gt_grid-zexlifnr3
      IMPORTING
        output = gt_grid-zexlifnr3.

    SELECT SINGLE name1
    FROM lfa1
    INTO gt_grid-zexlifnr1_nm
    WHERE lifnr EQ gt_grid-zexlifnr1.

    SELECT SINGLE name1
    FROM lfa1
    INTO gt_grid-zexlifnr2_nm
    WHERE lifnr EQ gt_grid-zexlifnr2.

    SELECT SINGLE name1
    FROM lfa1
    INTO gt_grid-zexlifnr3_nm
    WHERE lifnr EQ gt_grid-zexlifnr3.
    "--------------------------------------------------------------------------------------

    MODIFY  gt_grid.
    CLEAR gt_grid.

  ENDLOOP.

  CLEAR lv_zscrdnp.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  CREATE_FINA_GRID
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM create_fina_grid .

  DATA: BEGIN OF lt_temp OCCURS 0,
          zscexno  LIKE ztmm0268-zscexno,
          werks    LIKE ztmm0268-werks,
          lifnr    LIKE ztmm0268-lifnr,
          lifnr2   LIKE ztmm0268-lifnr,
          datab    LIKE ztmm0268-datab,
          datbi    LIKE ztmm0268-datbi,
          zlvuse   LIKE ztmm0268-zlvuse,
          zlvqty   LIKE ztmm0268-zlvqty,
          zgruse   LIKE ztmm0268-zgruse,
          zgrqty   LIKE ztmm0268-zgrqty,
          zlevel1  LIKE ztmm0269-zlevel,
          zlevel2  LIKE ztmm0269-zlevel,
          zlevel3  LIKE ztmm0269-zlevel,
          zlevel4  LIKE ztmm0269-zlevel,
          zlevel5  LIKE ztmm0269-zlevel,
          zlevel6  LIKE ztmm0269-zlevel,
          zlevel7  LIKE ztmm0269-zlevel,
          zlevel8  LIKE ztmm0269-zlevel,
          zlevel9  LIKE ztmm0269-zlevel,
          zlevel10 LIKE ztmm0269-zlevel,
          bmenge1  LIKE ztmm0269-bmenge1,
          bmenge2  LIKE ztmm0269-bmenge1,
          bmenge3  LIKE ztmm0269-bmenge1,
          bmenge4  LIKE ztmm0269-bmenge1,
          bmenge5  LIKE ztmm0269-bmenge1,
          bmenge6  LIKE ztmm0269-bmenge1,
          bmenge7  LIKE ztmm0269-bmenge1,
          bmenge8  LIKE ztmm0269-bmenge1,
          bmenge9  LIKE ztmm0269-bmenge1,
          bmenge10 LIKE ztmm0269-bmenge1,
          lmenge   LIKE ztmm0269-lmenge,
          danga1   LIKE ztmm0269-danga,
          danga2   LIKE ztmm0269-danga,
          danga3   LIKE ztmm0269-danga,
          danga4   LIKE ztmm0269-danga,
          danga5   LIKE ztmm0269-danga,
          danga6   LIKE ztmm0269-danga,
          danga7   LIKE ztmm0269-danga,
          danga8   LIKE ztmm0269-danga,
          danga9   LIKE ztmm0269-danga,
          danga10  LIKE ztmm0269-danga,
        END OF lt_temp.

  DATA: lv_zscrdnp LIKE ztmm0243-zscrdnp.

*-지역단가2 Select
*-추후 단가관리 타이틀 하드코딩 부분 고민 필요
  SELECT h~zscexno h~werks  h~lifnr  h~lifnr2 h~datab h~datbi
         h~zlvuse  h~zlvqty h~zgruse h~zgrqty
         i~zlevel AS zlevel1
         i~zlevel2 i~zlevel3 i~zlevel4 i~zlevel5
         i~zlevel6 i~zlevel7 i~zlevel8 i~zlevel9 i~zlevel10
         i~bmenge1 i~bmenge2 i~bmenge3 i~bmenge4 i~bmenge5
         i~bmenge6 i~bmenge7 i~bmenge8 i~bmenge9 i~bmenge10 i~lmenge
         i~danga AS danga1
         i~danga2  i~danga3  i~danga4  i~danga5
         i~danga6  i~danga7  i~danga8  i~danga9  i~danga10
    FROM ztmm0268 AS h
   INNER JOIN ztmm0269 AS i
      ON h~zscexno = i~zscexno
    INTO CORRESPONDING FIELDS OF TABLE lt_temp
   WHERE h~zscextt = 'A08'
     AND h~werks EQ pa_werks
     AND h~datab GE so_datab-low
     AND h~datbi LE so_datab-high
     AND h~lifnr IN so_lifnr
     AND h~zgubun EQ ''
     AND h~lvorm EQ ''
     AND h~zdrfst EQ ''.

*-상태 업데이트용 테이블에 우선 삽입.
  CLEAR: gt_0268[], gt_0268.

  LOOP AT lt_temp.
    MOVE-CORRESPONDING lt_temp TO gt_0268.
    APPEND gt_0268.
    CLEAR lt_temp.
  ENDLOOP.

  SORT gt_0268 BY zscexno.
  DELETE ADJACENT DUPLICATES FROM gt_0268 COMPARING ALL FIELDS.

*-품의 Grid 처리
  FIELD-SYMBOLS <field>.

  DATA: fname(16),
        lv_lvcnt  TYPE n,
        lv_grcnt  TYPE n.

  SORT lt_temp BY lifnr lifnr2 datab datbi.

  LOOP AT lt_temp.
    "1. 등급개수 존재할 경우
    IF lt_temp-zlvqty IS NOT INITIAL.

      "등급개수 만큼 실행
      DO lt_temp-zlvqty TIMES.
        lv_lvcnt = sy-index.

        "등급 필드값 존재여부 체크
        CONCATENATE 'LT_TEMP-ZLEVEL' lv_lvcnt INTO fname.
        ASSIGN (fname) TO <field>.
        CHECK <field> IS NOT INITIAL.

        "1-1. 수량개수 존재할 경우
        IF lt_temp-zgrqty IS NOT INITIAL.

          "수량개수 만큼 실행
          DO lt_temp-zgrqty TIMES.
            lv_grcnt = sy-index.

            "수량 필드값 존재여부 체크
            IF lt_temp-zgruse = 'C01'. "제한량일경우
              CHECK lt_temp-lmenge IS NOT INITIAL.
            ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
              CONCATENATE 'LT_TEMP-BMENGE' lv_grcnt INTO fname.
              ASSIGN (fname) TO <field>.
              CHECK <field> IS NOT INITIAL.
            ENDIF.

            MOVE-CORRESPONDING lt_temp TO gt_grid.

            "등급
            CONCATENATE 'LT_TEMP-ZLEVEL' lv_lvcnt INTO fname.
            ASSIGN (fname) TO <field>.
            gt_grid-zlevel = <field>.

            "수량
            IF lt_temp-zgruse = 'C01'. "제한량일경우
              gt_grid-bmenge = lt_temp-lmenge.
            ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
              CONCATENATE 'LT_TEMP-BMENGE' lv_grcnt INTO fname.
              ASSIGN (fname) TO <field>.
              gt_grid-bmenge = <field>.
            ENDIF.

            "단가
            CONCATENATE 'LT_TEMP-DANGA' lv_grcnt INTO fname.
            ASSIGN (fname) TO <field>.
            gt_grid-danga_0233 = <field>.

            "효력종료일
            gt_grid-datai = lt_temp-datbi.

            APPEND gt_grid.
            CLEAR gt_grid.
          ENDDO.

          "1-2. 수량개수 존재하지 않을 경우
        ELSE.
          MOVE-CORRESPONDING lt_temp TO gt_grid.

          CONCATENATE 'LT_TEMP-ZLEVEL' lv_lvcnt INTO fname.
          ASSIGN (fname) TO <field>.
          gt_grid-zlevel = <field>.

          "단가
          gt_grid-danga_0233 = lt_temp-danga1.

          "효력종료일
          gt_grid-datai = lt_temp-datbi.

          APPEND gt_grid.
          CLEAR gt_grid.
        ENDIF.

      ENDDO.

      "2. 등급개수 없고 수량개수만 있을 경우
    ELSEIF lt_temp-zgrqty IS NOT INITIAL.

      "수량개수 만큼 실행
      DO lt_temp-zgrqty TIMES.
        lv_grcnt = sy-index.

        "수량 필드값 존재여부 체크
        IF lt_temp-zgruse = 'C01'. "제한량일경우
          CHECK lt_temp-lmenge IS NOT INITIAL.
        ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
          CONCATENATE 'LT_TEMP-BMENGE' lv_grcnt INTO fname.
          ASSIGN (fname) TO <field>.
          CHECK <field> IS NOT INITIAL.
        ENDIF.

        MOVE-CORRESPONDING lt_temp TO gt_grid.

        "수량
        IF lt_temp-zgruse = 'C01'. "제한량일경우
          gt_grid-bmenge = lt_temp-lmenge.
        ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
          gt_grid-bmenge = <field>.
        ENDIF.

        "단가
        CONCATENATE 'LT_TEMP-DANGA' lv_grcnt INTO fname.
        ASSIGN (fname) TO <field>.
        gt_grid-danga_0233 = <field>.

        "효력종료일
        gt_grid-datai = lt_temp-datbi.

        APPEND gt_grid.
        CLEAR gt_grid.

      ENDDO.

      "3. 등급개수, 수량개수 둘 다 없을 경우
    ELSE.
      MOVE-CORRESPONDING lt_temp TO gt_grid.

      "단가
      gt_grid-danga_0233 = lt_temp-danga1.

      "효력종료일
      gt_grid-datai = lt_temp-datbi.

      APPEND gt_grid.
    ENDIF.

  ENDLOOP.


  CLEAR lv_zscrdnp.

  LOOP AT gt_grid.

    IF lv_zscrdnp IS INITIAL.
      lv_zscrdnp = '00010'.
      gt_grid-zscrdnp = lv_zscrdnp.
    ELSE.
      lv_zscrdnp = lv_zscrdnp + 10.
      gt_grid-zscrdnp = lv_zscrdnp.
    ENDIF.

*** 실공급업체 이름.
    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        input  = gt_grid-lifnr2
      IMPORTING
        output = gt_grid-lifnr2.

    SELECT SINGLE name1
    FROM lfa1
    INTO gt_grid-name2
    WHERE lifnr EQ gt_grid-lifnr2.

*** 공급업체명.
    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        input  = gt_grid-lifnr
      IMPORTING
        output = gt_grid-lifnr.

    SELECT SINGLE name1
    FROM lfa1
    INTO gt_grid-name1
    WHERE lifnr EQ gt_grid-lifnr.

*** 판정등급코드명.
    SELECT SINGLE btext AS zlevel_txt
    FROM ztmm0014
    INTO gt_grid-zlevel_txt
    WHERE zlevel EQ gt_grid-zlevel.

*** 등급사용유형
    SELECT SINGLE ddtext
    FROM dd07t
    INTO gt_grid-zlvuse_txt
    WHERE domname EQ 'ZDLVUSE'
    AND ddlanguage EQ '3'
    AND as4local EQ 'A'
    AND domvalue_l EQ gt_grid-zlvuse.

*** 수량사용유형
    SELECT SINGLE ddtext
    FROM dd07t
    INTO gt_grid-zgruse_txt
    WHERE domname EQ 'ZDGRUSE'
    AND ddlanguage EQ '3'
    AND as4local EQ 'A'
    AND domvalue_l EQ gt_grid-zgruse.

*** 기본단가.
    SELECT SINGLE danga
    FROM ztmm0015
    INTO gt_grid-danga
    WHERE werks EQ gt_grid-werks
        AND zlevel EQ gt_grid-zlevel
        AND lvorm EQ ''
        AND datab EQ ( SELECT MAX( datab )
                         FROM ztmm0015
                        WHERE werks = pa_werks
*                          AND matnr EQ gt_grid-matnr
                          AND zlevel EQ gt_grid-zlevel
                          AND lvorm EQ '' ).
*** 단가합계
    gt_grid-danga_sum = gt_grid-danga + gt_grid-danga_0233.

    MODIFY  gt_grid.
    CLEAR gt_grid.

  ENDLOOP.

  CLEAR lv_zscrdnp.

ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  CREATE_PROM_GRID
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM create_prom_grid.

  DATA: BEGIN OF lt_temp OCCURS 0,
          zscexno  LIKE ztmm0268-zscexno,
          werks    LIKE ztmm0268-werks,
          lifnr    LIKE ztmm0268-lifnr,
          lifnr2   LIKE ztmm0268-lifnr,
          datab    LIKE ztmm0268-datab,
          datbi    LIKE ztmm0268-datbi,
          zlvuse   LIKE ztmm0268-zlvuse,
          zlvqty   LIKE ztmm0268-zlvqty,
          zspop    LIKE ztmm0268-zspop,
          zgruse   LIKE ztmm0268-zgruse,
          zgrqty   LIKE ztmm0268-zgrqty,
          zlevel1  LIKE ztmm0269-zlevel,
          zlevel2  LIKE ztmm0269-zlevel,
          zlevel3  LIKE ztmm0269-zlevel,
          zlevel4  LIKE ztmm0269-zlevel,
          zlevel5  LIKE ztmm0269-zlevel,
          zlevel6  LIKE ztmm0269-zlevel,
          zlevel7  LIKE ztmm0269-zlevel,
          zlevel8  LIKE ztmm0269-zlevel,
          zlevel9  LIKE ztmm0269-zlevel,
          zlevel10 LIKE ztmm0269-zlevel,
          bmenge1  LIKE ztmm0269-bmenge1,
          bmenge2  LIKE ztmm0269-bmenge1,
          bmenge3  LIKE ztmm0269-bmenge1,
          bmenge4  LIKE ztmm0269-bmenge1,
          bmenge5  LIKE ztmm0269-bmenge1,
          bmenge6  LIKE ztmm0269-bmenge1,
          bmenge7  LIKE ztmm0269-bmenge1,
          bmenge8  LIKE ztmm0269-bmenge1,
          bmenge9  LIKE ztmm0269-bmenge1,
          bmenge10 LIKE ztmm0269-bmenge1,
          lmenge   LIKE ztmm0269-lmenge,
          danga1   LIKE ztmm0269-danga,
          danga2   LIKE ztmm0269-danga,
          danga3   LIKE ztmm0269-danga,
          danga4   LIKE ztmm0269-danga,
          danga5   LIKE ztmm0269-danga,
          danga6   LIKE ztmm0269-danga,
          danga7   LIKE ztmm0269-danga,
          danga8   LIKE ztmm0269-danga,
          danga9   LIKE ztmm0269-danga,
          danga10  LIKE ztmm0269-danga,
          zuldpcd  LIKE ztmm0269-zuldpcd,
          zuldpcd2 LIKE ztmm0269-zuldpcd,
          zuldpcd3 LIKE ztmm0269-zuldpcd,
          zuldpcd4 LIKE ztmm0269-zuldpcd,
          zuldpcd5 LIKE ztmm0269-zuldpcd,
          zuldpcd6 LIKE ztmm0269-zuldpcd,
          zuldpcd7 LIKE ztmm0269-zuldpcd,
          zuldpcd8 LIKE ztmm0269-zuldpcd,
        END OF lt_temp.

  DATA: lv_zscrdnp LIKE ztmm0243-zscrdnp.

*-하치장 가공(중소업체육성비) 단가 Select
*-추후 단가관리 타이틀 하드코딩 부분 고민 필요
  SELECT h~zscexno h~werks  h~lifnr  h~lifnr2 h~datab h~datbi
         h~zlvuse  h~zlvqty h~zgruse h~zgrqty h~zspop
         i~zlevel AS zlevel1
         i~zlevel2 i~zlevel3 i~zlevel4 i~zlevel5
         i~zlevel6 i~zlevel7 i~zlevel8 i~zlevel9 i~zlevel10
         i~bmenge1 i~bmenge2 i~bmenge3 i~bmenge4 i~bmenge5
         i~bmenge6 i~bmenge7 i~bmenge8 i~bmenge9 i~bmenge10 i~lmenge
         i~danga AS danga1
         i~danga2  i~danga3  i~danga4  i~danga5
         i~danga6  i~danga7  i~danga8  i~danga9  i~danga10
         i~zuldpcd i~zuldpcd2 i~zuldpcd3 i~zuldpcd4 i~zuldpcd5
         i~zuldpcd6 i~zuldpcd7 i~zuldpcd8
    FROM ztmm0268 AS h
   INNER JOIN ztmm0269 AS i
      ON h~zscexno = i~zscexno
    INTO CORRESPONDING FIELDS OF TABLE lt_temp
   WHERE h~zscextt = 'A12'
     AND h~werks EQ pa_werks
     AND h~datab GE so_datab-low
     AND h~datbi LE so_datab-high
     AND h~lifnr IN so_lifnr
     AND h~zgubun EQ ''
     AND h~lvorm EQ ''
     AND h~zdrfst EQ ''.

*-상태 업데이트용 테이블에 우선 삽입.
  CLEAR: gt_0268[], gt_0268.

  LOOP AT lt_temp.
    MOVE-CORRESPONDING lt_temp TO gt_0268.
    APPEND gt_0268.
    CLEAR lt_temp.
  ENDLOOP.

  SORT gt_0268 BY zscexno.
  DELETE ADJACENT DUPLICATES FROM gt_0268 COMPARING ALL FIELDS.

*-품의 Grid 처리
  FIELD-SYMBOLS <field>.

  DATA: fname(16),
        lv_lvcnt  TYPE n,
        lv_grcnt  TYPE n.

  SORT lt_temp BY lifnr lifnr2 datab datbi.

  LOOP AT lt_temp.
    "1. 등급개수 존재할 경우
    IF lt_temp-zlvqty IS NOT INITIAL.

      "등급개수 만큼 실행
      DO lt_temp-zlvqty TIMES.
        lv_lvcnt = sy-index.

        "등급 필드값 존재여부 체크
        CONCATENATE 'LT_TEMP-ZLEVEL' lv_lvcnt INTO fname.
        ASSIGN (fname) TO <field>.
        CHECK <field> IS NOT INITIAL.

        "1-1. 수량개수 존재할 경우
        IF lt_temp-zgrqty IS NOT INITIAL.

          "수량개수 만큼 실행
          DO lt_temp-zgrqty TIMES.
            lv_grcnt = sy-index.

            "수량 필드값 존재여부 체크
            IF lt_temp-zgruse = 'C01'. "제한량일경우
              CHECK lt_temp-lmenge IS NOT INITIAL.
            ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
              CONCATENATE 'LT_TEMP-BMENGE' lv_grcnt INTO fname.
              ASSIGN (fname) TO <field>.
              CHECK <field> IS NOT INITIAL.
            ENDIF.

            MOVE-CORRESPONDING lt_temp TO gt_grid.

            "등급
            CONCATENATE 'LT_TEMP-ZLEVEL' lv_lvcnt INTO fname.
            ASSIGN (fname) TO <field>.
            gt_grid-zlevel = <field>.

            "수량
            IF lt_temp-zgruse = 'C01'. "제한량일경우
              gt_grid-bmenge = lt_temp-lmenge.
            ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
              CONCATENATE 'LT_TEMP-BMENGE' lv_grcnt INTO fname.
              ASSIGN (fname) TO <field>.
              gt_grid-bmenge = <field>.
            ENDIF.

            "단가
            CONCATENATE 'LT_TEMP-DANGA' lv_grcnt INTO fname.
            ASSIGN (fname) TO <field>.
            gt_grid-danga_0233 = <field>.

            "효력종료일
            gt_grid-datai = lt_temp-datbi.

            APPEND gt_grid.
            CLEAR gt_grid.
          ENDDO.

          "1-2. 수량개수 존재하지 않을 경우
        ELSE.
          MOVE-CORRESPONDING lt_temp TO gt_grid.

          CONCATENATE 'LT_TEMP-ZLEVEL' lv_lvcnt INTO fname.
          ASSIGN (fname) TO <field>.
          gt_grid-zlevel = <field>.

          "단가
          gt_grid-danga_0233 = lt_temp-danga1.

          "효력종료일
          gt_grid-datai = lt_temp-datbi.

          APPEND gt_grid.
          CLEAR gt_grid.
        ENDIF.

      ENDDO.

      "2. 등급개수 없고 수량개수만 있을 경우
    ELSEIF lt_temp-zgrqty IS NOT INITIAL.

      "수량개수 만큼 실행
      DO lt_temp-zgrqty TIMES.
        lv_grcnt = sy-index.

        "수량 필드값 존재여부 체크
        IF lt_temp-zgruse = 'C01'. "제한량일경우
          CHECK lt_temp-lmenge IS NOT INITIAL.
        ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
          CONCATENATE 'LT_TEMP-BMENGE' lv_grcnt INTO fname.
          ASSIGN (fname) TO <field>.
          CHECK <field> IS NOT INITIAL.
        ENDIF.

        MOVE-CORRESPONDING lt_temp TO gt_grid.

        "수량
        IF lt_temp-zgruse = 'C01'. "제한량일경우
          gt_grid-bmenge = lt_temp-lmenge.
        ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
          gt_grid-bmenge = <field>.
        ENDIF.

        "단가
        CONCATENATE 'LT_TEMP-DANGA' lv_grcnt INTO fname.
        ASSIGN (fname) TO <field>.
        gt_grid-danga_0233 = <field>.

        "효력종료일
        gt_grid-datai = lt_temp-datbi.

        APPEND gt_grid.
        CLEAR gt_grid.

      ENDDO.

      "3. 등급개수, 수량개수 둘 다 없을 경우
    ELSE.
      MOVE-CORRESPONDING lt_temp TO gt_grid.

      "단가
      gt_grid-danga_0233 = lt_temp-danga1.

      "효력종료일
      gt_grid-datai = lt_temp-datbi.

      APPEND gt_grid.
    ENDIF.

  ENDLOOP.


  CLEAR lv_zscrdnp.

  LOOP AT gt_grid.

    IF lv_zscrdnp IS INITIAL.
      lv_zscrdnp = '00010'.
      gt_grid-zscrdnp = lv_zscrdnp.
    ELSE.
      lv_zscrdnp = lv_zscrdnp + 10.
      gt_grid-zscrdnp = lv_zscrdnp.
    ENDIF.

*** 실공급업체 이름.
    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        input  = gt_grid-lifnr2
      IMPORTING
        output = gt_grid-lifnr2.

    SELECT SINGLE name1
    FROM lfa1
    INTO gt_grid-name2
    WHERE lifnr EQ gt_grid-lifnr2.

*** 공급업체명.
    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        input  = gt_grid-lifnr
      IMPORTING
        output = gt_grid-lifnr.

    SELECT SINGLE name1
    FROM lfa1
    INTO gt_grid-name1
    WHERE lifnr EQ gt_grid-lifnr.

*** 판정등급코드명.
    SELECT SINGLE btext AS zlevel_txt
    FROM ztmm0014
    INTO gt_grid-zlevel_txt
    WHERE zlevel EQ gt_grid-zlevel.

*** 등급사용유형
    SELECT SINGLE ddtext
    FROM dd07t
    INTO gt_grid-zlvuse_txt
    WHERE domname EQ 'ZDLVUSE'
    AND ddlanguage EQ '3'
    AND as4local EQ 'A'
    AND domvalue_l EQ gt_grid-zlvuse.

*** 수량사용유형
    SELECT SINGLE ddtext
    FROM dd07t
    INTO gt_grid-zgruse_txt
    WHERE domname EQ 'ZDGRUSE'
    AND ddlanguage EQ '3'
    AND as4local EQ 'A'
    AND domvalue_l EQ gt_grid-zgruse.

*** 상차지명1.
    SELECT SINGLE zuldpnm
    FROM ztmm0219
    INTO gt_grid-zuldpnm
    WHERE zuldpcd EQ gt_grid-zuldpcd
         AND lifnr1 EQ gt_grid-lifnr
         AND lifnr2 EQ gt_grid-lifnr2.

*** 상차지명2.
    SELECT SINGLE zuldpnm
    FROM ztmm0219
    INTO gt_grid-zuldpnm2
    WHERE zuldpcd EQ gt_grid-zuldpcd2
         AND lifnr1 EQ gt_grid-lifnr
         AND lifnr2 EQ gt_grid-lifnr2.

*** 상차지명3.
    SELECT SINGLE zuldpnm
    FROM ztmm0219
    INTO gt_grid-zuldpnm3
    WHERE zuldpcd EQ gt_grid-zuldpcd3
         AND lifnr1 EQ gt_grid-lifnr
         AND lifnr2 EQ gt_grid-lifnr2.

*** 상차지명4.
    SELECT SINGLE zuldpnm
    FROM ztmm0219
    INTO gt_grid-zuldpnm4
    WHERE zuldpcd EQ gt_grid-zuldpcd4
         AND lifnr1 EQ gt_grid-lifnr
         AND lifnr2 EQ gt_grid-lifnr2.

*** 상차지명5.
    SELECT SINGLE zuldpnm
    FROM ztmm0219
    INTO gt_grid-zuldpnm5
    WHERE zuldpcd EQ gt_grid-zuldpcd5
         AND lifnr1 EQ gt_grid-lifnr
         AND lifnr2 EQ gt_grid-lifnr2.

*** 상차지명6.
    SELECT SINGLE zuldpnm
    FROM ztmm0219
    INTO gt_grid-zuldpnm6
    WHERE zuldpcd EQ gt_grid-zuldpcd6
         AND lifnr1 EQ gt_grid-lifnr
         AND lifnr2 EQ gt_grid-lifnr2.

*** 상차지명7
    SELECT SINGLE zuldpnm
    FROM ztmm0219
    INTO gt_grid-zuldpnm7
    WHERE zuldpcd EQ gt_grid-zuldpcd7
         AND lifnr1 EQ gt_grid-lifnr
         AND lifnr2 EQ gt_grid-lifnr2.

*** 상차지명8.
    SELECT SINGLE zuldpnm
    FROM ztmm0219
    INTO gt_grid-zuldpnm8
    WHERE zuldpcd EQ gt_grid-zuldpcd8
         AND lifnr1 EQ gt_grid-lifnr
         AND lifnr2 EQ gt_grid-lifnr2.

*** 기본단가.
    SELECT SINGLE danga
    FROM ztmm0015
    INTO gt_grid-danga
    WHERE werks EQ gt_grid-werks
        AND zlevel EQ gt_grid-zlevel
        AND lvorm EQ ''
        AND datab EQ ( SELECT MAX( datab )
                         FROM ztmm0015
                        WHERE werks = pa_werks
*                          AND matnr EQ gt_grid-matnr
                          AND zlevel EQ gt_grid-zlevel
                          AND lvorm EQ '' ).
*** 단가합계
    gt_grid-danga_sum = gt_grid-danga + gt_grid-danga_0233.

    MODIFY  gt_grid.
    CLEAR gt_grid.

  ENDLOOP.

  CLEAR lv_zscrdnp.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  CREATE_SERV_GRID
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM create_serv_grid.

  DATA: BEGIN OF lt_temp OCCURS 0,
          zscexno  LIKE ztmm0268-zscexno,
          werks    LIKE ztmm0268-werks,
          lifnr    LIKE ztmm0268-lifnr,
          lifnr2   LIKE ztmm0268-lifnr,
          datab    LIKE ztmm0268-datab,
          datbi    LIKE ztmm0268-datbi,
          zlvuse   LIKE ztmm0268-zlvuse,
          zlvqty   LIKE ztmm0268-zlvqty,
          zspop    LIKE ztmm0268-zspop,
          zgruse   LIKE ztmm0268-zgruse,
          zgrqty   LIKE ztmm0268-zgrqty,
          zlevel1  LIKE ztmm0269-zlevel,
          zlevel2  LIKE ztmm0269-zlevel,
          zlevel3  LIKE ztmm0269-zlevel,
          zlevel4  LIKE ztmm0269-zlevel,
          zlevel5  LIKE ztmm0269-zlevel,
          zlevel6  LIKE ztmm0269-zlevel,
          zlevel7  LIKE ztmm0269-zlevel,
          zlevel8  LIKE ztmm0269-zlevel,
          zlevel9  LIKE ztmm0269-zlevel,
          zlevel10 LIKE ztmm0269-zlevel,
          bmenge1  LIKE ztmm0269-bmenge1,
          bmenge2  LIKE ztmm0269-bmenge1,
          bmenge3  LIKE ztmm0269-bmenge1,
          bmenge4  LIKE ztmm0269-bmenge1,
          bmenge5  LIKE ztmm0269-bmenge1,
          bmenge6  LIKE ztmm0269-bmenge1,
          bmenge7  LIKE ztmm0269-bmenge1,
          bmenge8  LIKE ztmm0269-bmenge1,
          bmenge9  LIKE ztmm0269-bmenge1,
          bmenge10 LIKE ztmm0269-bmenge1,
          lmenge   LIKE ztmm0269-lmenge,
          danga1   LIKE ztmm0269-danga,
          danga2   LIKE ztmm0269-danga,
          danga3   LIKE ztmm0269-danga,
          danga4   LIKE ztmm0269-danga,
          danga5   LIKE ztmm0269-danga,
          danga6   LIKE ztmm0269-danga,
          danga7   LIKE ztmm0269-danga,
          danga8   LIKE ztmm0269-danga,
          danga9   LIKE ztmm0269-danga,
          danga10  LIKE ztmm0269-danga,
          budat    LIKE ztmm0269-budat,
          budat2   LIKE ztmm0269-budat2,
          zscstpc1 LIKE ztmm0269-zscstpc1,
          zscstpc2 LIKE ztmm0269-zscstpc1,
          zscstpc3 LIKE ztmm0269-zscstpc1,
          zscstpc4 LIKE ztmm0269-zscstpc1,
          zscstpc5 LIKE ztmm0269-zscstpc1,
          zscstpc6 LIKE ztmm0269-zscstpc1,
          zscstpc7 LIKE ztmm0269-zscstpc1,
          zscstpc8 LIKE ztmm0269-zscstpc1,
          zscstpc9 LIKE ztmm0269-zscstpc1,
          zscstpc10 LIKE ztmm0269-zscstpc1,
          zcrssfg  LIKE ztmm0268-zcrssfg,     "Corss납품지시자_250909
        END OF lt_temp.

  DATA: lv_zscrdnp LIKE ztmm0243-zscrdnp.

*-납품지속기여(주간) Select
*-추후 단가관리 타이틀 하드코딩 부분 고민 필요
  SELECT h~zscexno h~werks  h~lifnr  h~lifnr2 h~datab h~datbi
         h~zlvuse  h~zlvqty h~zgruse h~zgrqty h~zspop
         i~zlevel AS zlevel1
         i~zlevel2 i~zlevel3 i~zlevel4 i~zlevel5
         i~zlevel6 i~zlevel7 i~zlevel8 i~zlevel9 i~zlevel10
         i~bmenge1 i~bmenge2 i~bmenge3 i~bmenge4 i~bmenge5
         i~bmenge6 i~bmenge7 i~bmenge8 i~bmenge9 i~bmenge10 i~lmenge
         i~danga AS danga1
         i~danga2  i~danga3  i~danga4  i~danga5
         i~danga6  i~danga7  i~danga8  i~danga9  i~danga10
         i~budat   i~budat2
         i~zscstpc1 i~zscstpc2 i~zscstpc3 i~zscstpc4 i~zscstpc5  i~zscstpc6  i~zscstpc7  i~zscstpc8
         i~zscstpc9   i~zscstpc10
         h~zcrssfg                                          "250909
    FROM ztmm0268 AS h
   INNER JOIN ztmm0269 AS i
      ON h~zscexno = i~zscexno
    INTO CORRESPONDING FIELDS OF TABLE lt_temp
   WHERE h~zscextt = 'A13'
     AND h~werks EQ pa_werks
     AND h~datab GE so_datab-low
     AND h~datbi LE so_datab-high
     AND h~lifnr IN so_lifnr
     AND h~zgubun EQ ''
     AND h~lvorm  EQ ''
     AND h~zdrfst EQ ''.

*-상태 업데이트용 테이블에 우선 삽입.
  CLEAR: gt_0268[], gt_0268.

  SORT lt_temp BY zscexno lifnr2 datab budat.

  LOOP AT lt_temp.
    MOVE-CORRESPONDING lt_temp TO gt_0268.
    APPEND gt_0268.
    CLEAR lt_temp.
  ENDLOOP.

  SORT gt_0268 BY zscexno.
  DELETE ADJACENT DUPLICATES FROM gt_0268 COMPARING ALL FIELDS.

*-품의 Grid 처리
  FIELD-SYMBOLS <field>.

  DATA: fname(16),
        lv_lvcnt  TYPE n,
        lv_grcnt  TYPE n,
        lv_pccnt  TYPE n.

  SORT lt_temp BY lifnr lifnr2 datab datbi budat zscstpc2.

  LOOP AT lt_temp.
    "1. 등급개수 존재할 경우
    IF lt_temp-zlvqty IS NOT INITIAL.

      "등급개수 만큼 실행
      DO lt_temp-zlvqty TIMES.
        lv_lvcnt = sy-index.

        "등급 필드값 존재여부 체크
        CONCATENATE 'LT_TEMP-ZLEVEL' lv_lvcnt INTO fname.
        ASSIGN (fname) TO <field>.
        CHECK <field> IS NOT INITIAL.

        "1-1. 수량개수 존재할 경우
        IF lt_temp-zgrqty IS NOT INITIAL.

          "수량개수 만큼 실행
          DO lt_temp-zgrqty TIMES.
            lv_grcnt = sy-index.

            "수량 필드값 존재여부 체크
            IF lt_temp-zgruse = 'C01'. "제한량일경우
              CHECK lt_temp-lmenge IS NOT INITIAL.
            ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
              CONCATENATE 'LT_TEMP-BMENGE' lv_grcnt INTO fname.
              ASSIGN (fname) TO <field>.
              CHECK <field> IS NOT INITIAL.
            ENDIF.

            "입고율기준 개수만큼 실행
            DO.
              lv_pccnt = sy-index.

              "입고율기준값 존재여부 체크
              CONCATENATE 'LT_TEMP-ZSCSTPC' lv_pccnt INTO fname.
              ASSIGN (fname) TO <field>.
              IF sy-subrc NE '0'.
                CLEAR <field>.
              ENDIF.
              IF <field> IS NOT INITIAL.

                gt_grid-zoption3 = <field>.

                MOVE-CORRESPONDING lt_temp TO gt_grid.

                "등급
                CONCATENATE 'LT_TEMP-ZLEVEL' lv_lvcnt INTO fname.
                ASSIGN (fname) TO <field>.
                gt_grid-zlevel = <field>.

                "수량
                CONCATENATE 'LT_TEMP-BMENGE' lv_grcnt INTO fname.
                ASSIGN (fname) TO <field>.
                gt_grid-bmenge = <field>.

                "단가
                CONCATENATE 'LT_TEMP-DANGA' lv_pccnt INTO fname.
                ASSIGN (fname) TO <field>.
                gt_grid-danga_0233 = <field>.

                "효력종료일
                gt_grid-datai = lt_temp-datbi.

                "입고일From~To
                CONCATENATE lt_temp-budat+0(4) '.'
                            lt_temp-budat+4(2) '.'
                            lt_temp-budat+6(2)
                       INTO gt_grid-zoption1.

                CONCATENATE lt_temp-budat2+0(4) '.'
                            lt_temp-budat2+4(2) '.'
                            lt_temp-budat2+6(2)
                       INTO gt_grid-zoption2.

                APPEND gt_grid.
                CLEAR gt_grid.

              ELSE. "필드에 값이 없을 경우 Do 빠져나가기
                EXIT.
              ENDIF.

            ENDDO.
          ENDDO.

          "1-2. 수량개수 존재하지 않을 경우
        ELSE.
          MOVE-CORRESPONDING lt_temp TO gt_grid.

          CONCATENATE 'LT_TEMP-ZLEVEL' lv_lvcnt INTO fname.
          ASSIGN (fname) TO <field>.
          gt_grid-zlevel = <field>.

          "단가
          gt_grid-danga_0233 = lt_temp-danga1.

          "효력종료일
          gt_grid-datai = lt_temp-datbi.

          APPEND gt_grid.
          CLEAR gt_grid.
        ENDIF.

      ENDDO.

      "2. 등급개수 없고 수량개수만 있을 경우
    ELSEIF lt_temp-zgrqty IS NOT INITIAL.

      "수량개수 만큼 실행
      DO lt_temp-zgrqty TIMES.
        lv_grcnt = sy-index.

        "수량 필드값 존재여부 체크
        IF lt_temp-zgruse = 'C01'. "제한량일경우
          CHECK lt_temp-lmenge IS NOT INITIAL.
        ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
          CONCATENATE 'LT_TEMP-BMENGE' lv_grcnt INTO fname.
          ASSIGN (fname) TO <field>.
          CHECK <field> IS NOT INITIAL.
        ENDIF.

        "입고율기준 개수만큼 실행
        DO.
          lv_pccnt = sy-index.

          "입고율기준값 존재여부 체크
          CONCATENATE 'LT_TEMP-ZSCSTPC' lv_pccnt INTO fname.
          ASSIGN (fname) TO <field>.
          IF <field> IS NOT INITIAL.

            gt_grid-zoption3 = <field>.

            MOVE-CORRESPONDING lt_temp TO gt_grid.

            "수량
            CONCATENATE 'LT_TEMP-BMENGE' lv_grcnt INTO fname.
            ASSIGN (fname) TO <field>.
            gt_grid-bmenge = <field>.

            "단가
            CONCATENATE 'LT_TEMP-DANGA' lv_pccnt INTO fname.
            ASSIGN (fname) TO <field>.
            gt_grid-danga_0233 = <field>.

            "효력종료일
            gt_grid-datai = lt_temp-datbi.

            "입고일From~To
            CONCATENATE lt_temp-budat+0(4) '.'
                        lt_temp-budat+4(2) '.'
                        lt_temp-budat+6(2)
                   INTO gt_grid-zoption1.

            CONCATENATE lt_temp-budat2+0(4) '.'
                        lt_temp-budat2+4(2) '.'
                        lt_temp-budat2+6(2)
                   INTO gt_grid-zoption2.

            APPEND gt_grid.
            CLEAR gt_grid.

          ELSE. "필드에 값이 없을 경우 Do 빠져나가기
            EXIT.
          ENDIF.

        ENDDO.

      ENDDO.

      "3. 등급개수, 수량개수 둘 다 없을 경우
    ELSE.
      MOVE-CORRESPONDING lt_temp TO gt_grid.

      "단가
      gt_grid-danga_0233 = lt_temp-danga1.

      "효력종료일
      gt_grid-datai = lt_temp-datbi.

      APPEND gt_grid.
    ENDIF.

  ENDLOOP.


  CLEAR lv_zscrdnp.

  LOOP AT gt_grid.

    IF lv_zscrdnp IS INITIAL.
      lv_zscrdnp = '00010'.
      gt_grid-zscrdnp = lv_zscrdnp.
    ELSE.
      lv_zscrdnp = lv_zscrdnp + 10.
      gt_grid-zscrdnp = lv_zscrdnp.
    ENDIF.

*** 실공급업체 이름.
    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        input  = gt_grid-lifnr2
      IMPORTING
        output = gt_grid-lifnr2.

    SELECT SINGLE name1
    FROM lfa1
    INTO gt_grid-name2
    WHERE lifnr EQ gt_grid-lifnr2.

*** 공급업체명.
    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        input  = gt_grid-lifnr
      IMPORTING
        output = gt_grid-lifnr.

    SELECT SINGLE name1
    FROM lfa1
    INTO gt_grid-name1
    WHERE lifnr EQ gt_grid-lifnr.

*** 판정등급코드명.
    SELECT SINGLE btext AS zlevel_txt
    FROM ztmm0014
    INTO gt_grid-zlevel_txt
    WHERE zlevel EQ gt_grid-zlevel.

*** 등급사용유형
    SELECT SINGLE ddtext
    FROM dd07t
    INTO gt_grid-zlvuse_txt
    WHERE domname EQ 'ZDLVUSE'
    AND ddlanguage EQ '3'
    AND as4local EQ 'A'
    AND domvalue_l EQ gt_grid-zlvuse.

*** 수량사용유형
    SELECT SINGLE ddtext
    FROM dd07t
    INTO gt_grid-zgruse_txt
    WHERE domname EQ 'ZDGRUSE'
    AND ddlanguage EQ '3'
    AND as4local EQ 'A'
    AND domvalue_l EQ gt_grid-zgruse.

*** 기본단가.
    IF gt_grid-zlvuse NE 'B03'.
      SELECT SINGLE danga
      FROM ztmm0015
      INTO gt_grid-danga
      WHERE werks EQ gt_grid-werks
          AND zlevel EQ gt_grid-zlevel
          AND lvorm EQ ''
          AND datab EQ ( SELECT MAX( datab )
                           FROM ztmm0015
                          WHERE werks = pa_werks
*                            AND matnr EQ gt_grid-matnr
                            AND zlevel EQ gt_grid-zlevel
                            AND lvorm EQ '' ).
    ENDIF.
*** 단가합계
    gt_grid-danga_sum = gt_grid-danga + gt_grid-danga_0233.

    MODIFY  gt_grid.
    CLEAR gt_grid.

  ENDLOOP.

  CLEAR lv_zscrdnp.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  CREATE_RTFG_GRID
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM create_rtfg_grid .     "2006_품질단가

  DATA: BEGIN OF lt_temp OCCURS 0,
          zscexno  LIKE ztmm0268-zscexno,
          werks    LIKE ztmm0268-werks,
          lifnr    LIKE ztmm0268-lifnr,
          lifnr2   LIKE ztmm0268-lifnr,
          datab    LIKE ztmm0268-datab,
          datbi    LIKE ztmm0268-datbi,
          zlvuse   LIKE ztmm0268-zlvuse,
          zlvqty   LIKE ztmm0268-zlvqty,
          zgruse   LIKE ztmm0268-zgruse,
          zgrqty   LIKE ztmm0268-zgrqty,
          zspop    LIKE ztmm0268-zspop,
          zcrssfg  LIKE ztmm0268-zcrssfg,
          zlevel1  LIKE ztmm0269-zlevel,
          zlevel2  LIKE ztmm0269-zlevel,
          zlevel3  LIKE ztmm0269-zlevel,
          zlevel4  LIKE ztmm0269-zlevel,
          zlevel5  LIKE ztmm0269-zlevel,
          zlevel6  LIKE ztmm0269-zlevel,
          zlevel7  LIKE ztmm0269-zlevel,
          zlevel8  LIKE ztmm0269-zlevel,
          zlevel9  LIKE ztmm0269-zlevel,
          zlevel10 LIKE ztmm0269-zlevel,
          bmenge1  LIKE ztmm0269-bmenge1,
          bmenge2  LIKE ztmm0269-bmenge1,
          bmenge3  LIKE ztmm0269-bmenge1,
          bmenge4  LIKE ztmm0269-bmenge1,
          bmenge5  LIKE ztmm0269-bmenge1,
          bmenge6  LIKE ztmm0269-bmenge1,
          bmenge7  LIKE ztmm0269-bmenge1,
          bmenge8  LIKE ztmm0269-bmenge1,
          bmenge9  LIKE ztmm0269-bmenge1,
          bmenge10 LIKE ztmm0269-bmenge1,
          lmenge   LIKE ztmm0269-lmenge,
          danga1   LIKE ztmm0269-danga,
          danga2   LIKE ztmm0269-danga,
          danga3   LIKE ztmm0269-danga,
          danga4   LIKE ztmm0269-danga,
          danga5   LIKE ztmm0269-danga,
          danga6   LIKE ztmm0269-danga,
          danga7   LIKE ztmm0269-danga,
          danga8   LIKE ztmm0269-danga,
          danga9   LIKE ztmm0269-danga,
          danga10  LIKE ztmm0269-danga,
          zscstfr  LIKE ztmm0269-zscstfr,
          zscstto  LIKE ztmm0269-zscstto,
          zmwgtfr  LIKE ztmm0269-zmwgtfr,         "품질단가 추가
          zmwgtto  LIKE ztmm0269-zmwgtto,
          rftg     LIKE ztmm0269-rftg,
        END OF lt_temp.

  DATA: lv_zscrdnp LIKE ztmm0243-zscrdnp.


*-품질단가 select
  SELECT h~zscexno h~werks   h~lifnr  h~lifnr2 h~datab h~datbi
         h~zlvuse  h~zlvqty  h~zgruse h~zgrqty
         h~zspop   h~zcrssfg
         i~zlevel AS zlevel1
         i~zlevel2 i~zlevel3 i~zlevel4 i~zlevel5
         i~zlevel6 i~zlevel7 i~zlevel8 i~zlevel9 i~zlevel10
         i~bmenge1 i~bmenge2 i~bmenge3 i~bmenge4 i~bmenge5
         i~bmenge6 i~bmenge7 i~bmenge8 i~bmenge9 i~bmenge10 i~lmenge
         i~danga AS danga1
         i~danga2  i~danga3  i~danga4  i~danga5
         i~danga6  i~danga7  i~danga8  i~danga9  i~danga10
         i~zscstfr   i~zscstto
         i~zmwgtfr   i~zmwgtto                                        "품질단가
         i~rftg
    FROM ztmm0268 AS h
   INNER JOIN ztmm0269 AS i
      ON h~zscexno = i~zscexno
    INTO CORRESPONDING FIELDS OF TABLE lt_temp
   WHERE h~zscextt = 'A14'     "품질단가
     AND h~werks EQ pa_werks
     AND h~datab GE so_datab-low
     AND h~datbi LE so_datab-high
     AND h~lifnr IN so_lifnr
     AND h~zgubun EQ ''
     AND h~lvorm EQ ''
     AND h~zdrfst EQ ''.

* 상태 업데이트용 테이블에 우선 삽입.
  CLEAR: gt_0268[], gt_0268.

  LOOP AT lt_temp.
    MOVE-CORRESPONDING lt_temp TO gt_0268.
    APPEND gt_0268.
    CLEAR lt_temp.
  ENDLOOP.

  SORT gt_0268 BY zscexno.
  DELETE ADJACENT DUPLICATES FROM gt_0268 COMPARING ALL FIELDS.


*-품의 Grid 처리
  FIELD-SYMBOLS <field>.

  DATA: fname(16),
        lv_lvcnt  TYPE n,
        lv_grcnt  TYPE n.

  SORT lt_temp BY lifnr lifnr2 datab datbi.


  LOOP AT lt_temp.
    "1. 등급개수 존재할 경우
    IF lt_temp-zlvqty IS NOT INITIAL.

      "등급개수 만큼 실행
      DO lt_temp-zlvqty TIMES.
        lv_lvcnt = sy-index.

        "등급 필드값 존재여부 체크
        CONCATENATE 'LT_TEMP-ZLEVEL' lv_lvcnt INTO fname.
        ASSIGN (fname) TO <field>.
        CHECK <field> IS NOT INITIAL.

        "1-1. 수량개수 존재할 경우(입고량개수) --> 품질단가 여기 올일 없다.
        IF lt_temp-zgrqty IS NOT INITIAL.

          "수량개수 만큼 실행
          DO lt_temp-zgrqty TIMES.
            lv_grcnt = sy-index.

            "수량 필드값 존재여부 체크
            IF lt_temp-zgruse = 'C01'. "제한량일경우
              CHECK lt_temp-lmenge IS NOT INITIAL.
            ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
              CONCATENATE 'LT_TEMP-BMENGE' lv_grcnt INTO fname.
              ASSIGN (fname) TO <field>.
              CHECK <field> IS NOT INITIAL.
            ENDIF.

            MOVE-CORRESPONDING lt_temp TO gt_grid.

            "등급
            CONCATENATE 'LT_TEMP-ZLEVEL' lv_lvcnt INTO fname.
            ASSIGN (fname) TO <field>.
            gt_grid-zlevel = <field>.

            "수량
            IF lt_temp-zgruse = 'C01'. "제한량일경우
              gt_grid-bmenge = lt_temp-lmenge.
            ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
              CONCATENATE 'LT_TEMP-BMENGE' lv_grcnt INTO fname.
              ASSIGN (fname) TO <field>.
              gt_grid-bmenge = <field>.
            ENDIF.

            "단가
            CONCATENATE 'LT_TEMP-DANGA' lv_grcnt INTO fname.
            ASSIGN (fname) TO <field>.
            gt_grid-danga_0233 = <field>.

            "효력종료일
            gt_grid-datai = lt_temp-datbi.

            "달성율
            gt_grid-zoption1 = lt_temp-zscstfr.
            gt_grid-zoption2 = lt_temp-zscstto.

            "Cross납품
            gt_grid-zcrssfg = lt_temp-zcrssfg.


            APPEND gt_grid.
            CLEAR gt_grid.
          ENDDO.

          "1-2. 수량개수 존재하지 않을 경우(=등급지정은있고 입고량 개수는 없는것) ==>여기를 품질단가 탈듯.
        ELSE.
          MOVE-CORRESPONDING lt_temp TO gt_grid.

          CONCATENATE 'LT_TEMP-ZLEVEL' lv_lvcnt INTO fname.
          ASSIGN (fname) TO <field>.
          gt_grid-zlevel = <field>.

          "단가
          gt_grid-danga_0233 = lt_temp-danga1.

          "효력종료일
          gt_grid-datai = lt_temp-datbi.

          "달성율
*          gt_grid-zoption1 = lt_temp-zscstfr.
*          gt_grid-zoption2 = lt_temp-zscstto.
          gt_grid-zoption1 = lt_temp-zmwgtfr.          "감량량
          gt_grid-zoption2 = lt_temp-zmwgtto.

          "Cross납품
          gt_grid-zcrssfg = lt_temp-zcrssfg.

          APPEND gt_grid.
          CLEAR gt_grid.
        ENDIF.

      ENDDO.

      "2. 등급개수 없고 수량개수만 있을 경우(품질단가는 이쪽에 올일이 없다)
    ELSEIF lt_temp-zgrqty IS NOT INITIAL.

      "수량개수 만큼 실행
      DO lt_temp-zgrqty TIMES.
        lv_grcnt = sy-index.

        "수량 필드값 존재여부 체크
        IF lt_temp-zgruse = 'C01'. "제한량일경우
          CHECK lt_temp-lmenge IS NOT INITIAL.
        ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
          CONCATENATE 'LT_TEMP-BMENGE' lv_grcnt INTO fname.
          ASSIGN (fname) TO <field>.
          CHECK <field> IS NOT INITIAL.
        ENDIF.

        MOVE-CORRESPONDING lt_temp TO gt_grid.

        "수량
        IF lt_temp-zgruse = 'C01'. "제한량일경우
          gt_grid-bmenge = lt_temp-lmenge.
        ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
          gt_grid-bmenge = <field>.
        ENDIF.

        "단가
        CONCATENATE 'LT_TEMP-DANGA' lv_grcnt INTO fname.
        ASSIGN (fname) TO <field>.
        gt_grid-danga_0233 = <field>.

        "효력종료일
        gt_grid-datai = lt_temp-datbi.

        "달성율
        gt_grid-zoption1 = lt_temp-zscstfr.
        gt_grid-zoption2 = lt_temp-zscstto.

        "Cross납품
        gt_grid-zcrssfg = lt_temp-zcrssfg.

        APPEND gt_grid.
        CLEAR gt_grid.

      ENDDO.

      "3. 등급개수, 수량개수 둘 다 없을 경우(품질단가는 이쪽에 올일이 없다)
    ELSE.
      MOVE-CORRESPONDING lt_temp TO gt_grid.

      "단가
      gt_grid-danga_0233 = lt_temp-danga1.

      "효력종료일
      gt_grid-datai = lt_temp-datbi.

      "달성율
      gt_grid-zoption1 = lt_temp-zscstfr.
      gt_grid-zoption2 = lt_temp-zscstto.

      "Cross납품
      gt_grid-zcrssfg = lt_temp-zcrssfg.

      APPEND gt_grid.
    ENDIF.

  ENDLOOP.




  "gt_grid 작업
  CLEAR lv_zscrdnp.

  LOOP AT gt_grid.

    IF lv_zscrdnp IS INITIAL.
      lv_zscrdnp = '00010'.
      gt_grid-zscrdnp = lv_zscrdnp.
    ELSE.
      lv_zscrdnp = lv_zscrdnp + 10.
      gt_grid-zscrdnp = lv_zscrdnp.
    ENDIF.

*** 실공급업체 이름.
    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        input  = gt_grid-lifnr2
      IMPORTING
        output = gt_grid-lifnr2.

    SELECT SINGLE name1
    FROM lfa1
    INTO gt_grid-name2
    WHERE lifnr EQ gt_grid-lifnr2.

*** 공급업체명.
    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        input  = gt_grid-lifnr
      IMPORTING
        output = gt_grid-lifnr.

    SELECT SINGLE name1
    FROM lfa1
    INTO gt_grid-name1
    WHERE lifnr EQ gt_grid-lifnr.

*** 판정등급코드명.
    SELECT SINGLE btext AS zlevel_txt
    FROM ztmm0014
    INTO gt_grid-zlevel_txt
    WHERE zlevel EQ gt_grid-zlevel.

*** 등급사용유형(미사용, 전체등급, 적용등급,예외등급)
    SELECT SINGLE ddtext
    FROM dd07t
    INTO gt_grid-zlvuse_txt
    WHERE domname EQ 'ZDLVUSE'
    AND ddlanguage EQ '3'
    AND as4local EQ 'A'
    AND domvalue_l EQ gt_grid-zlvuse.

*** 수량사용유형
    SELECT SINGLE ddtext
    FROM dd07t
    INTO gt_grid-zgruse_txt
    WHERE domname EQ 'ZDGRUSE'
    AND ddlanguage EQ '3'
    AND as4local EQ 'A'
    AND domvalue_l EQ gt_grid-zgruse.

*** 특수옵션유형
    SELECT SINGLE ddtext
    FROM dd07t
    INTO gt_grid-zspop_txt
    WHERE domname EQ 'ZDSPOP'
    AND ddlanguage EQ '3'
    AND as4local EQ 'A'
    AND domvalue_l EQ gt_grid-zspop.

*** 기본단가.
    IF gt_grid-zlvuse NE 'B03'.    "등급사용코드(제한등급이 아니면)
      SELECT SINGLE danga
      FROM ztmm0015
      INTO gt_grid-danga
      WHERE werks EQ gt_grid-werks
          AND zlevel EQ gt_grid-zlevel
          AND lvorm EQ ''
          AND datab EQ ( SELECT MAX( datab )
                           FROM ztmm0015
                          WHERE werks = pa_werks
*                            AND matnr EQ gt_grid-matnr
                            AND zlevel EQ gt_grid-zlevel
                            AND lvorm EQ '' ).
    ENDIF.
*** 단가합계
    gt_grid-danga_sum = gt_grid-danga + gt_grid-danga_0233.

    MODIFY  gt_grid.
    CLEAR gt_grid.

  ENDLOOP.

  CLEAR lv_zscrdnp.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  CREATE_MIDM_GRID
*&---------------------------------------------------------------------*
FORM create_midm_grid.

  DATA: BEGIN OF lt_temp OCCURS 0,
          zscexno   LIKE ztmm0268-zscexno,
          werks     LIKE ztmm0268-werks,
          lifnr     LIKE ztmm0268-lifnr,
          lifnr2    LIKE ztmm0268-lifnr,
          datab     LIKE ztmm0268-datab,
          datbi     LIKE ztmm0268-datbi,
          zlvuse    LIKE ztmm0268-zlvuse,
          zlvqty    LIKE ztmm0268-zlvqty,
          zgruse    LIKE ztmm0268-zgruse,
          zgrqty    LIKE ztmm0268-zgrqty,
          zspop     LIKE ztmm0268-zspop,
          zlevel1   LIKE ztmm0269-zlevel,
          zlevel2   LIKE ztmm0269-zlevel,
          zlevel3   LIKE ztmm0269-zlevel,
          zlevel4   LIKE ztmm0269-zlevel,
          zlevel5   LIKE ztmm0269-zlevel,
          zlevel6   LIKE ztmm0269-zlevel,
          zlevel7   LIKE ztmm0269-zlevel,
          zlevel8   LIKE ztmm0269-zlevel,
          zlevel9   LIKE ztmm0269-zlevel,
          zlevel10  LIKE ztmm0269-zlevel,
          zuldpcd   LIKE ztmm0269-zuldpcd,
          zuldpcd2  LIKE ztmm0269-zuldpcd,
          zuldpcd3  LIKE ztmm0269-zuldpcd,
          zuldpcd4  LIKE ztmm0269-zuldpcd,
          zuldpcd5  LIKE ztmm0269-zuldpcd,
          zuldpcd6  LIKE ztmm0269-zuldpcd,
          zuldpcd7  LIKE ztmm0269-zuldpcd,
          zuldpcd8  LIKE ztmm0269-zuldpcd,
          bmenge1   LIKE ztmm0269-bmenge1,
          lmenge    LIKE ztmm0269-lmenge,
          danga1    LIKE ztmm0269-danga,
          lv_txt    LIKE ztmm0179-lv_txt,
          zrate_fr  LIKE ztmm0269-zrate_fr,
          zrate_to  LIKE ztmm0269-zrate_to,
          danga     LIKE ztmm0243-danga,
          zcut_type LIKE ztmm0269-zcut_type,  "240717_절단방법
        END OF lt_temp.

  DATA: lv_zscrdnp LIKE ztmm0243-zscrdnp.

*-계약구매(조건)단가 Select
*-추후 단가관리 타이틀 하드코딩 부분 고민 필요
  SELECT h~zscexno h~werks h~lock_in h~lifnr  i~lifnr_rg AS lifnr2
         h~datab   h~datbi h~zlvuse  h~zlvqty h~zgruse h~zgrqty
         i~zlevel AS zlevel1 i~zrate_fr i~zrate_to h~zspop
         i~bmenge1
         i~danga AS danga1
         i~zuldpcd i~zuldpcd2 i~zuldpcd3 i~zuldpcd4 i~zuldpcd5
         i~zuldpcd6 i~zuldpcd7 i~zuldpcd8
         i~zfixed AS danga
         i~zcut_type                                        "240717
    FROM ztmm0268 AS h
   INNER JOIN ztmm0269 AS i
      ON h~zscexno = i~zscexno
    INTO CORRESPONDING FIELDS OF TABLE lt_temp
   WHERE h~zscextt = 'A15'
     AND h~werks EQ pa_werks
     AND h~datab GE so_datab-low
     AND h~datbi LE so_datab-high
     AND h~lifnr IN so_lifnr
     AND h~zgubun EQ ''
     AND h~lvorm EQ ''
     AND h~zdrfst EQ ''.

*-상태 업데이트용 테이블에 우선 삽입.
  CLEAR: gt_0268[], gt_0268.

  LOOP AT lt_temp.
    MOVE-CORRESPONDING lt_temp TO gt_0268.
    APPEND gt_0268.
    CLEAR lt_temp.
  ENDLOOP.

  SORT gt_0268 BY zscexno.
  DELETE ADJACENT DUPLICATES FROM gt_0268 COMPARING ALL FIELDS.

*-품의 Grid 처리
  FIELD-SYMBOLS <field>.

  DATA: fname(16),
        lv_lvcnt(2) TYPE c,
        lv_grcnt(2) TYPE c.

  SORT lt_temp BY lifnr lifnr2 datab datbi.

  LOOP AT lt_temp.
    "1. 등급개수 존재할 경우
    IF lt_temp-zlvqty IS NOT INITIAL.

      "등급개수 만큼 실행
      DO lt_temp-zlvqty TIMES.
        lv_lvcnt = sy-index.



        "등급 필드값 존재여부 체크
        CONCATENATE 'LT_TEMP-ZLEVEL' lv_lvcnt INTO fname.
        ASSIGN (fname) TO <field>.
        CHECK <field> IS NOT INITIAL.

        "1-1. 수량개수 존재할 경우
        IF lt_temp-zgrqty IS NOT INITIAL.

          "수량개수 만큼 실행
          DO lt_temp-zgrqty TIMES.
            lv_grcnt = sy-index.

            "수량 필드값 존재여부 체크
            IF lt_temp-zgruse = 'C01'. "제한량일경우
              CHECK lt_temp-lmenge IS NOT INITIAL.
            ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
              CONCATENATE 'LT_TEMP-BMENGE' lv_grcnt INTO fname.
              ASSIGN (fname) TO <field>.
              CHECK <field> IS NOT INITIAL.
            ENDIF.

            MOVE-CORRESPONDING lt_temp TO gt_grid.

            "등급
            CONCATENATE 'LT_TEMP-ZLEVEL' lv_lvcnt INTO fname.
            ASSIGN (fname) TO <field>.
            gt_grid-zlevel = <field>.

            "수량
            IF lt_temp-zgruse = 'C01'. "제한량일경우
              gt_grid-bmenge = lt_temp-lmenge.
            ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
              CONCATENATE 'LT_TEMP-BMENGE' lv_grcnt INTO fname.
              ASSIGN (fname) TO <field>.
              gt_grid-bmenge = <field>.
            ENDIF.

            "단가
            CONCATENATE 'LT_TEMP-DANGA' lv_grcnt INTO fname.
            ASSIGN (fname) TO <field>.
            gt_grid-danga_0233 = <field>.

            "효력종료일
            gt_grid-datai = lt_temp-datbi.

            APPEND gt_grid.
            CLEAR gt_grid.
          ENDDO.

          "1-2. 수량개수 존재하지 않을 경우
        ELSE.
          MOVE-CORRESPONDING lt_temp TO gt_grid.

          CONCATENATE 'LT_TEMP-ZLEVEL' lv_lvcnt INTO fname.
          ASSIGN (fname) TO <field>.
          gt_grid-zlevel = <field>.

          "단가
          gt_grid-danga_0233 = lt_temp-danga1.

          "효력종료일
          gt_grid-datai = lt_temp-datbi.

          APPEND gt_grid.
          CLEAR gt_grid.
        ENDIF.

      ENDDO.

      "2. 등급개수 없고 수량개수만 있을 경우
    ELSEIF lt_temp-zgrqty IS NOT INITIAL.

      "수량개수 만큼 실행
      DO lt_temp-zgrqty TIMES.
        lv_grcnt = sy-index.

        "수량 필드값 존재여부 체크
        IF lt_temp-zgruse = 'C01'. "제한량일경우
          CHECK lt_temp-lmenge IS NOT INITIAL.
        ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
          CONCATENATE 'LT_TEMP-BMENGE' lv_grcnt INTO fname.
          ASSIGN (fname) TO <field>.
          CHECK <field> IS NOT INITIAL.
        ENDIF.

        MOVE-CORRESPONDING lt_temp TO gt_grid.

        "수량
        IF lt_temp-zgruse = 'C01'. "제한량일경우
          gt_grid-bmenge = lt_temp-lmenge.
        ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
          gt_grid-bmenge = <field>.
        ENDIF.

        "단가
        CONCATENATE 'LT_TEMP-DANGA' lv_grcnt INTO fname.
        ASSIGN (fname) TO <field>.
        gt_grid-danga_0233 = <field>.

        "효력종료일
        gt_grid-datai = lt_temp-datbi.

        APPEND gt_grid.
        CLEAR gt_grid.

      ENDDO.

      "3. 등급개수, 수량개수 둘 다 없을 경우
    ELSE.
      MOVE-CORRESPONDING lt_temp TO gt_grid.

      "단가
      gt_grid-danga_0233 = lt_temp-danga1.

      "효력종료일
      gt_grid-datai = lt_temp-datbi.

      APPEND gt_grid.
    ENDIF.

  ENDLOOP.


  CLEAR lv_zscrdnp.

  LOOP AT gt_grid.

    IF lv_zscrdnp IS INITIAL.
      lv_zscrdnp = '00010'.
      gt_grid-zscrdnp = lv_zscrdnp.
    ELSE.
      lv_zscrdnp = lv_zscrdnp + 10.
      gt_grid-zscrdnp = lv_zscrdnp.
    ENDIF.

*** 실공급업체 이름.
    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        input  = gt_grid-lifnr2
      IMPORTING
        output = gt_grid-lifnr2.

    SELECT SINGLE name1
    FROM lfa1
    INTO gt_grid-name2
    WHERE lifnr EQ gt_grid-lifnr2.

*** 공급업체명.
    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        input  = gt_grid-lifnr
      IMPORTING
        output = gt_grid-lifnr.

    SELECT SINGLE name1
    FROM lfa1
    INTO gt_grid-name1
    WHERE lifnr EQ gt_grid-lifnr.

*** 판정등급코드명.
    SELECT SINGLE btext AS zlevel_txt
    FROM ztmm0014
    INTO gt_grid-zlevel_txt
    WHERE zlevel EQ gt_grid-zlevel.

*** 등급사용유형
    SELECT SINGLE ddtext
    FROM dd07t
    INTO gt_grid-zlvuse_txt
    WHERE domname EQ 'ZDLVUSE'
    AND ddlanguage EQ '3'
    AND as4local EQ 'A'
    AND domvalue_l EQ gt_grid-zlvuse.

*** 수량사용유형
    SELECT SINGLE ddtext
    FROM dd07t
    INTO gt_grid-zgruse_txt
    WHERE domname EQ 'ZDGRUSE'
    AND ddlanguage EQ '3'
    AND as4local EQ 'A'
    AND domvalue_l EQ gt_grid-zgruse.

*** 상차지명1.
    SELECT SINGLE zuldpnm
    FROM ztmm0219
    INTO gt_grid-zuldpnm
    WHERE zuldpcd EQ gt_grid-zuldpcd
         AND lifnr1 EQ gt_grid-lifnr
         AND lifnr2 EQ gt_grid-lifnr2.

*** 상차지명2.
    SELECT SINGLE zuldpnm
    FROM ztmm0219
    INTO gt_grid-zuldpnm2
    WHERE zuldpcd EQ gt_grid-zuldpcd2
         AND lifnr1 EQ gt_grid-lifnr
         AND lifnr2 EQ gt_grid-lifnr2.

*** 상차지명3.
    SELECT SINGLE zuldpnm
    FROM ztmm0219
    INTO gt_grid-zuldpnm3
    WHERE zuldpcd EQ gt_grid-zuldpcd3
         AND lifnr1 EQ gt_grid-lifnr
         AND lifnr2 EQ gt_grid-lifnr2.

*** 상차지명4.
    SELECT SINGLE zuldpnm
    FROM ztmm0219
    INTO gt_grid-zuldpnm4
    WHERE zuldpcd EQ gt_grid-zuldpcd4
         AND lifnr1 EQ gt_grid-lifnr
         AND lifnr2 EQ gt_grid-lifnr2.

*** 상차지명5.
    SELECT SINGLE zuldpnm
    FROM ztmm0219
    INTO gt_grid-zuldpnm5
    WHERE zuldpcd EQ gt_grid-zuldpcd5
         AND lifnr1 EQ gt_grid-lifnr
         AND lifnr2 EQ gt_grid-lifnr2.

*** 상차지명6.
    SELECT SINGLE zuldpnm
    FROM ztmm0219
    INTO gt_grid-zuldpnm6
    WHERE zuldpcd EQ gt_grid-zuldpcd6
         AND lifnr1 EQ gt_grid-lifnr
         AND lifnr2 EQ gt_grid-lifnr2.

*** 상차지명7.
    SELECT SINGLE zuldpnm
    FROM ztmm0219
    INTO gt_grid-zuldpnm7
    WHERE zuldpcd EQ gt_grid-zuldpcd7
         AND lifnr1 EQ gt_grid-lifnr
         AND lifnr2 EQ gt_grid-lifnr2.

*** 상차지명8
    SELECT SINGLE zuldpnm
    FROM ztmm0219
    INTO gt_grid-zuldpnm8
    WHERE zuldpcd EQ gt_grid-zuldpcd8
         AND lifnr1 EQ gt_grid-lifnr
         AND lifnr2 EQ gt_grid-lifnr2.

*** 특수옵션유형
    SELECT SINGLE ddtext
    FROM dd07t
    INTO gt_grid-zspop_txt
    WHERE domname EQ 'ZDSPOP'
    AND ddlanguage EQ '3'
    AND as4local EQ 'A'
    AND domvalue_l EQ gt_grid-zspop.



***  절단방법명_240717
    PERFORM get_ddtext USING gt_grid-zcut_type
              CHANGING gt_grid-zcut_type_txt.

*** 기본단가
    IF gt_grid-danga IS INITIAL.
      SELECT SINGLE danga
      FROM ztmm0015
      INTO gt_grid-danga
      WHERE werks EQ gt_grid-werks
          AND zlevel EQ gt_grid-zlevel
          AND lvorm EQ ''
          AND datab EQ ( SELECT MAX( datab )
                           FROM ztmm0015
                          WHERE werks = pa_werks
                            AND zlevel EQ gt_grid-zlevel
                            AND lvorm EQ '' ).
    ENDIF.

*** 단가합계
    gt_grid-danga_sum = gt_grid-danga + gt_grid-danga_0233.

    MODIFY  gt_grid.
    CLEAR gt_grid.

  ENDLOOP.

  CLEAR lv_zscrdnp.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  CREATE_TERM_GRID
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM create_term_grid .

  DATA: BEGIN OF lt_temp OCCURS 0,
          zscexno  LIKE ztmm0268-zscexno,
          werks    LIKE ztmm0268-werks,
          lifnr    LIKE ztmm0268-lifnr,
          lifnr2   LIKE ztmm0268-lifnr,
          datab    LIKE ztmm0268-datab,
          datbi    LIKE ztmm0268-datbi,
          zlvuse   LIKE ztmm0268-zlvuse,
          zlvqty   LIKE ztmm0268-zlvqty,
          zgruse   LIKE ztmm0268-zgruse,
          zgrqty   LIKE ztmm0268-zgrqty,
          zlevel1  LIKE ztmm0269-zlevel,
          zlevel2  LIKE ztmm0269-zlevel,
          zlevel3  LIKE ztmm0269-zlevel,
          zlevel4  LIKE ztmm0269-zlevel,
          zlevel5  LIKE ztmm0269-zlevel,
          zlevel6  LIKE ztmm0269-zlevel,
          zlevel7  LIKE ztmm0269-zlevel,
          zlevel8  LIKE ztmm0269-zlevel,
          zlevel9  LIKE ztmm0269-zlevel,
          zlevel10 LIKE ztmm0269-zlevel,
          bmenge1  LIKE ztmm0269-bmenge1,
          bmenge2  LIKE ztmm0269-bmenge1,
          bmenge3  LIKE ztmm0269-bmenge1,
          bmenge4  LIKE ztmm0269-bmenge1,
          bmenge5  LIKE ztmm0269-bmenge1,
          bmenge6  LIKE ztmm0269-bmenge1,
          bmenge7  LIKE ztmm0269-bmenge1,
          bmenge8  LIKE ztmm0269-bmenge1,
          bmenge9  LIKE ztmm0269-bmenge1,
          bmenge10 LIKE ztmm0269-bmenge1,
          lmenge   LIKE ztmm0269-lmenge,
          danga1   LIKE ztmm0269-danga,
          danga2   LIKE ztmm0269-danga,
          danga3   LIKE ztmm0269-danga,
          danga4   LIKE ztmm0269-danga,
          danga5   LIKE ztmm0269-danga,
          danga6   LIKE ztmm0269-danga,
          danga7   LIKE ztmm0269-danga,
          danga8   LIKE ztmm0269-danga,
          danga9   LIKE ztmm0269-danga,
          danga10  LIKE ztmm0269-danga,
        END OF lt_temp.

  DATA: lv_zscrdnp LIKE ztmm0243-zscrdnp.

*-지역단가2 Select
*-추후 단가관리 타이틀 하드코딩 부분 고민 필요
  SELECT h~zscexno h~werks  h~lifnr  h~lifnr2 h~datab h~datbi
         h~zlvuse  h~zlvqty h~zgruse h~zgrqty
         i~zlevel AS zlevel1
         i~zlevel2 i~zlevel3 i~zlevel4 i~zlevel5
         i~zlevel6 i~zlevel7 i~zlevel8 i~zlevel9 i~zlevel10
         i~bmenge1 i~bmenge2 i~bmenge3 i~bmenge4 i~bmenge5
         i~bmenge6 i~bmenge7 i~bmenge8 i~bmenge9 i~bmenge10 i~lmenge
         i~danga AS danga1
         i~danga2  i~danga3  i~danga4  i~danga5
         i~danga6  i~danga7  i~danga8  i~danga9  i~danga10
    FROM ztmm0268 AS h
   INNER JOIN ztmm0269 AS i
      ON h~zscexno = i~zscexno
    INTO CORRESPONDING FIELDS OF TABLE lt_temp
   WHERE h~zscextt = 'A16'
     AND h~werks EQ pa_werks
     AND h~datab GE so_datab-low
     AND h~datbi LE so_datab-high
     AND h~lifnr IN so_lifnr
     AND h~zgubun EQ ''
     AND h~lvorm EQ ''
     AND h~zdrfst EQ ''.

*-상태 업데이트용 테이블에 우선 삽입.
  CLEAR: gt_0268[], gt_0268.

  LOOP AT lt_temp.
    MOVE-CORRESPONDING lt_temp TO gt_0268.
    APPEND gt_0268.
    CLEAR lt_temp.
  ENDLOOP.

  SORT gt_0268 BY zscexno.
  DELETE ADJACENT DUPLICATES FROM gt_0268 COMPARING ALL FIELDS.

*-품의 Grid 처리
  FIELD-SYMBOLS <field>.

  DATA: fname(16),
        lv_lvcnt  TYPE n,
        lv_grcnt  TYPE n.

  SORT lt_temp BY lifnr lifnr2 datab datbi.

  LOOP AT lt_temp.
    "1. 등급개수 존재할 경우
    IF lt_temp-zlvqty IS NOT INITIAL.

      "등급개수 만큼 실행
      DO lt_temp-zlvqty TIMES.
        lv_lvcnt = sy-index.

        "등급 필드값 존재여부 체크
        CONCATENATE 'LT_TEMP-ZLEVEL' lv_lvcnt INTO fname.
        IF fname = 'LT_TEMP-ZLEVEL0'.
          fname = 'LT_TEMP-ZLEVEL10'.
        ENDIF.
        ASSIGN (fname) TO <field>.
        CHECK <field> IS NOT INITIAL.

        "1-1. 수량개수 존재할 경우
        IF lt_temp-zgrqty IS NOT INITIAL.

          "수량개수 만큼 실행
          DO lt_temp-zgrqty TIMES.
            lv_grcnt = sy-index.

            "수량 필드값 존재여부 체크
            IF lt_temp-zgruse = 'C01'. "제한량일경우
              CHECK lt_temp-lmenge IS NOT INITIAL.
            ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
              CONCATENATE 'LT_TEMP-BMENGE' lv_grcnt INTO fname.
              ASSIGN (fname) TO <field>.
              CHECK <field> IS NOT INITIAL.
            ENDIF.

            MOVE-CORRESPONDING lt_temp TO gt_grid.

            "등급
            CONCATENATE 'LT_TEMP-ZLEVEL' lv_lvcnt INTO fname.
            ASSIGN (fname) TO <field>.
            gt_grid-zlevel = <field>.

            "수량
            IF lt_temp-zgruse = 'C01'. "제한량일경우
              gt_grid-bmenge = lt_temp-lmenge.
            ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
              CONCATENATE 'LT_TEMP-BMENGE' lv_grcnt INTO fname.
              ASSIGN (fname) TO <field>.
              gt_grid-bmenge = <field>.
            ENDIF.

            "단가
            CONCATENATE 'LT_TEMP-DANGA' lv_grcnt INTO fname.
            ASSIGN (fname) TO <field>.
            gt_grid-danga_0233 = <field>.

            "효력종료일
            gt_grid-datai = lt_temp-datbi.

            APPEND gt_grid.
            CLEAR gt_grid.
          ENDDO.

          "1-2. 수량개수 존재하지 않을 경우
        ELSE.
          MOVE-CORRESPONDING lt_temp TO gt_grid.

          CONCATENATE 'LT_TEMP-ZLEVEL' lv_lvcnt INTO fname.
          ASSIGN (fname) TO <field>.
          gt_grid-zlevel = <field>.

          "단가
          gt_grid-danga_0233 = lt_temp-danga1.

          "효력종료일
          gt_grid-datai = lt_temp-datbi.

          APPEND gt_grid.
          CLEAR gt_grid.
        ENDIF.

      ENDDO.

      "2. 등급개수 없고 수량개수만 있을 경우
    ELSEIF lt_temp-zgrqty IS NOT INITIAL.

      "수량개수 만큼 실행
      DO lt_temp-zgrqty TIMES.
        lv_grcnt = sy-index.

        "수량 필드값 존재여부 체크
        IF lt_temp-zgruse = 'C01'. "제한량일경우
          CHECK lt_temp-lmenge IS NOT INITIAL.
        ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
          CONCATENATE 'LT_TEMP-BMENGE' lv_grcnt INTO fname.
          ASSIGN (fname) TO <field>.
          CHECK <field> IS NOT INITIAL.
        ENDIF.

        MOVE-CORRESPONDING lt_temp TO gt_grid.

        "수량
        IF lt_temp-zgruse = 'C01'. "제한량일경우
          gt_grid-bmenge = lt_temp-lmenge.
        ELSEIF lt_temp-zgruse = 'C02'. "목표량일경우
          gt_grid-bmenge = <field>.
        ENDIF.

        "단가
        CONCATENATE 'LT_TEMP-DANGA' lv_grcnt INTO fname.
        ASSIGN (fname) TO <field>.
        gt_grid-danga_0233 = <field>.

        "효력종료일
        gt_grid-datai = lt_temp-datbi.

        APPEND gt_grid.
        CLEAR gt_grid.

      ENDDO.

      "3. 등급개수, 수량개수 둘 다 없을 경우
    ELSE.
      MOVE-CORRESPONDING lt_temp TO gt_grid.

      "단가
      gt_grid-danga_0233 = lt_temp-danga1.

      "효력종료일
      gt_grid-datai = lt_temp-datbi.

      APPEND gt_grid.
    ENDIF.

  ENDLOOP.


  CLEAR lv_zscrdnp.

  LOOP AT gt_grid.

    IF lv_zscrdnp IS INITIAL.
      lv_zscrdnp = '00010'.
      gt_grid-zscrdnp = lv_zscrdnp.
    ELSE.
      lv_zscrdnp = lv_zscrdnp + 10.
      gt_grid-zscrdnp = lv_zscrdnp.
    ENDIF.

*** 실공급업체 이름.
    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        input  = gt_grid-lifnr2
      IMPORTING
        output = gt_grid-lifnr2.

    SELECT SINGLE name1
    FROM lfa1
    INTO gt_grid-name2
    WHERE lifnr EQ gt_grid-lifnr2.

*** 공급업체명.
    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        input  = gt_grid-lifnr
      IMPORTING
        output = gt_grid-lifnr.

    SELECT SINGLE name1
    FROM lfa1
    INTO gt_grid-name1
    WHERE lifnr EQ gt_grid-lifnr.

*** 판정등급코드명.
    SELECT SINGLE btext AS zlevel_txt
    FROM ztmm0014
    INTO gt_grid-zlevel_txt
    WHERE zlevel EQ gt_grid-zlevel.

*** 등급사용유형
    SELECT SINGLE ddtext
    FROM dd07t
    INTO gt_grid-zlvuse_txt
    WHERE domname EQ 'ZDLVUSE'
    AND ddlanguage EQ '3'
    AND as4local EQ 'A'
    AND domvalue_l EQ gt_grid-zlvuse.

*** 수량사용유형
    SELECT SINGLE ddtext
    FROM dd07t
    INTO gt_grid-zgruse_txt
    WHERE domname EQ 'ZDGRUSE'
    AND ddlanguage EQ '3'
    AND as4local EQ 'A'
    AND domvalue_l EQ gt_grid-zgruse.

*** 기본단가.
    SELECT SINGLE danga
    FROM ztmm0015
    INTO gt_grid-danga
    WHERE werks EQ gt_grid-werks
        AND zlevel EQ gt_grid-zlevel
        AND lvorm EQ ''
        AND datab EQ ( SELECT MAX( datab )
                         FROM ztmm0015
                        WHERE werks = pa_werks
*                          AND matnr EQ gt_grid-matnr
                          AND zlevel EQ gt_grid-zlevel
                          AND lvorm EQ '' ).
*** 단가합계
    gt_grid-danga_sum = gt_grid-danga + gt_grid-danga_0233.

    MODIFY  gt_grid.
    CLEAR gt_grid.

  ENDLOOP.

  CLEAR lv_zscrdnp.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  SEND_IRIS
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_GV_DOCID  text
*----------------------------------------------------------------------*
FORM send_iris  USING pv_docid.
  DATA: lv_aprid    TYPE persno.

  lv_aprid = sy-uname.   "220504추가(타입 불일치)

  IF ra_netp = 'X'.
    CALL FUNCTION 'Z_MM_RFC_SCRAP_PRP_NETP'
      EXPORTING
        i_docid = pv_docid
        i_aprid = lv_aprid
        i_mode  = 'I'.
  ENDIF.

  IF ra_cont = 'X'.
    CALL FUNCTION 'Z_MM_RFC_SCRAP_PRP_CONT'
      EXPORTING
        i_docid = pv_docid
        i_aprid = lv_aprid
        i_mode  = 'I'.
  ENDIF.

  IF ra_day = 'X'.
    CALL FUNCTION 'Z_MM_RFC_SCRAP_PRP_DAY'
      EXPORTING
        i_docid = pv_docid
        i_aprid = lv_aprid
        i_mode  = 'I'.
  ENDIF.

  IF ra_mon = 'X'.
    CALL FUNCTION 'Z_MM_RFC_SCRAP_PRP_MON'
      EXPORTING
        i_docid = pv_docid
        i_aprid = lv_aprid
        i_mode  = 'I'.
  ENDIF.

  IF ra_comp = 'X'.
    CALL FUNCTION 'Z_MM_RFC_SCRAP_PRP_COMP'
      EXPORTING
        i_docid = pv_docid
        i_aprid = lv_aprid
        i_mode  = 'I'.
  ENDIF.

  IF ra_stra = 'X'.
    CALL FUNCTION 'Z_MM_RFC_SCRAP_PRP_STRA'
      EXPORTING
        i_docid = pv_docid
        i_aprid = lv_aprid
        i_mode  = 'I'.
  ENDIF.

  IF ra_achi = 'X'.
    CALL FUNCTION 'Z_MM_RFC_SCRAP_PRP_ACHI'
      EXPORTING
        i_docid = pv_docid
        i_aprid = lv_aprid
        i_mode  = 'I'.
  ENDIF.

  IF ra_regi = 'X'.
    CALL FUNCTION 'Z_MM_RFC_SCRAP_PRP_REGI'
      EXPORTING
        i_docid = pv_docid
        i_aprid = lv_aprid
        i_mode  = 'I'.
  ENDIF.

  IF ra_peri = 'X'.
    CALL FUNCTION 'Z_MM_RFC_SCRAP_PRP_PER2'
      EXPORTING
        i_docid = pv_docid
        i_aprid = lv_aprid
        i_mode  = 'I'.
  ENDIF.

  IF ra_road = 'X'.
    CALL FUNCTION 'Z_MM_RFC_SCRAP_PRP_LOD2'
      EXPORTING
        i_docid = pv_docid
        i_aprid = lv_aprid
        i_mode  = 'I'.
  ENDIF.

  IF ra_mng = 'X'.
    CALL FUNCTION 'Z_MM_RFC_SCRAP_PRP_MNG'
      EXPORTING
        i_docid = pv_docid
        i_aprid = lv_aprid
        i_mode  = 'I'.
  ENDIF.

  IF ra_fina = 'X'.
    CALL FUNCTION 'Z_MM_RFC_SCRAP_PRP_FINA'
      EXPORTING
        i_docid = pv_docid
        i_aprid = lv_aprid
        i_mode  = 'I'.
  ENDIF.

  IF ra_prom = 'X'.
    CALL FUNCTION 'Z_MM_RFC_SCRAP_PRP_PROM'
      EXPORTING
        i_docid = pv_docid
        i_aprid = lv_aprid
        i_mode  = 'I'.
  ENDIF.

  IF ra_serv = 'X'.
    CALL FUNCTION 'Z_MM_RFC_SCRAP_PRP_SERV'
      EXPORTING
        i_docid = pv_docid
        i_aprid = lv_aprid
        i_mode  = 'I'.
  ENDIF.

  IF ra_rtfg = 'X'.
    CALL FUNCTION 'Z_MM_RFC_SCRAP_PRP_RTFG'
      EXPORTING
        i_docid = pv_docid
        i_aprid = lv_aprid
        i_mode  = 'I'.
  ENDIF.

  IF ra_midm = 'X'.
    CALL FUNCTION 'Z_MM_RFC_SCRAP_PRP_MIDM'
      EXPORTING
        i_docid = pv_docid
        i_aprid = lv_aprid
        i_mode  = 'I'.
  ENDIF.

  IF ra_term = 'X'.
    CALL FUNCTION 'Z_MM_RFC_SCRAP_PRP_TERM'
      EXPORTING
        i_docid = pv_docid
        i_aprid = lv_aprid
        i_mode  = 'I'.
  ENDIF.

  "250806_신규 품의서 추가(지역단가 기준)
  IF ra_reba = 'X'.
    CALL FUNCTION 'Z_MM_RFC_SCRAP_PRP_REBA'
      EXPORTING
        i_docid = pv_docid
        i_aprid = lv_aprid
        i_mode  = 'I'.
  ENDIF.
ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  GET_DDTEXT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_GT_GRID_ZCUT_TYPE  text
*      <--P_GT_GRID_ZCUT_TYPE_TXT  text
*----------------------------------------------------------------------*
FORM get_ddtext  USING    p_zcut_type
                 CHANGING p_type_name.
  SELECT SINGLE ddtext INTO p_type_name
                       FROM dd07t
                      WHERE domname    = 'ZDMM_CUTTYPE'
                        AND ddlanguage = '3'
                        AND domvalue_l = p_zcut_type.
ENDFORM.                    " GET_DDTEXT
*&---------------------------------------------------------------------*
*&      Form  CREATE_REBA_GRID
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM create_reba_grid .

  "지역단가 기준(A06)
  DATA: BEGIN OF lt_temp OCCURS 0,
          zscexno  LIKE ztmm0268-zscexno,
          werks    LIKE ztmm0268-werks,
          lifnr    LIKE ztmm0268-lifnr,
          lifnr2   LIKE ztmm0268-lifnr,
          datab    LIKE ztmm0268-datab,
          datbi    LIKE ztmm0268-datbi,
          zlvuse   LIKE ztmm0268-zlvuse,
          zlvqty   LIKE ztmm0268-zlvqty,
          zgruse   LIKE ztmm0268-zgruse,
          zgrqty   LIKE ztmm0268-zgrqty,
          zspop    LIKE ztmm0268-zspop,
          zlevel1  LIKE ztmm0269-zlevel,
          zlevel2  LIKE ztmm0269-zlevel,
          zlevel3  LIKE ztmm0269-zlevel,
          zlevel4  LIKE ztmm0269-zlevel,
          zlevel5  LIKE ztmm0269-zlevel,
          zlevel6  LIKE ztmm0269-zlevel,
          zlevel7  LIKE ztmm0269-zlevel,
          zlevel8  LIKE ztmm0269-zlevel,
          zlevel9  LIKE ztmm0269-zlevel,
          zlevel10 LIKE ztmm0269-zlevel,
          bmenge1  LIKE ztmm0269-bmenge1,
          bmenge2  LIKE ztmm0269-bmenge1,
          bmenge3  LIKE ztmm0269-bmenge1,
          bmenge4  LIKE ztmm0269-bmenge1,
          bmenge5  LIKE ztmm0269-bmenge1,
          bmenge6  LIKE ztmm0269-bmenge1,
          bmenge7  LIKE ztmm0269-bmenge1,
          bmenge8  LIKE ztmm0269-bmenge1,
          bmenge9  LIKE ztmm0269-bmenge1,
          bmenge10 LIKE ztmm0269-bmenge1,
          lmenge   LIKE ztmm0269-lmenge,
          danga1   LIKE ztmm0269-danga,
          danga2   LIKE ztmm0269-danga,
          danga3   LIKE ztmm0269-danga,
          danga4   LIKE ztmm0269-danga,
          danga5   LIKE ztmm0269-danga,
          danga6   LIKE ztmm0269-danga,
          danga7   LIKE ztmm0269-danga,
          danga8   LIKE ztmm0269-danga,
          danga9   LIKE ztmm0269-danga,
          danga10  LIKE ztmm0269-danga,
          zscstfr  LIKE ztmm0269-zscstfr,
          zscstto  LIKE ztmm0269-zscstto,
          zsdnm    LIKE ztmm0269-zsdnm,
          zsggnm   LIKE ztmm0269-zsggnm,
          lifnr_rg LIKE ztmm0268-lifnr,
        END OF lt_temp.

  DATA: lv_zscrdnp LIKE ztmm0243-zscrdnp,
        lv_cnt     TYPE i.


*-지역단가 기준  Select
  SELECT h~zscexno h~werks  h~lifnr  h~lifnr2 h~datab h~datbi
         h~zlvuse  h~zlvqty h~zgruse h~zgrqty
         h~zspop
         i~zlevel AS zlevel1
         i~zlevel2 i~zlevel3 i~zlevel4 i~zlevel5
         i~zlevel6 i~zlevel7 i~zlevel8 i~zlevel9 i~zlevel10
         i~bmenge1 i~bmenge2 i~bmenge3 i~bmenge4 i~bmenge5
         i~bmenge6 i~bmenge7 i~bmenge8 i~bmenge9 i~bmenge10 i~lmenge
         i~danga AS danga1
         i~danga2  i~danga3  i~danga4  i~danga5
         i~danga6  i~danga7  i~danga8  i~danga9  i~danga10
         i~zscstfr i~zscstto
         i~zsdnm i~zsggnm
         i~lifnr_rg
    FROM ztmm0268 AS h
   INNER JOIN ztmm0269 AS i
      ON h~zscexno = i~zscexno
    INTO CORRESPONDING FIELDS OF TABLE lt_temp
   WHERE h~zscextt = 'A06'
     AND h~werks EQ pa_werks
     AND h~datab GE so_datab-low
     AND h~datbi LE so_datab-high
     AND h~lifnr IN so_lifnr
     AND h~zgubun EQ ''
     AND h~lvorm EQ ''
     AND h~zdrfst EQ ''.

*-상태 업데이트용 테이블에 우선 삽입.
  CLEAR: gt_0268[], gt_0268.

  LOOP AT lt_temp.
    MOVE-CORRESPONDING lt_temp TO gt_0268.
    APPEND gt_0268.
    CLEAR lt_temp.
  ENDLOOP.

  SORT gt_0268 BY zscexno.
  DELETE ADJACENT DUPLICATES FROM gt_0268 COMPARING ALL FIELDS.

*-품의 Grid 처리
  FIELD-SYMBOLS <field>.

  DATA: fname(16),
        lv_lvcnt  TYPE n,
        lv_grcnt  TYPE n.

  SORT lt_temp BY lifnr lifnr2 datab datbi.

  LOOP AT lt_temp.

    MOVE-CORRESPONDING lt_temp TO gt_grid.

*** 실공급업체 이름.
    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        input  = gt_grid-lifnr2
      IMPORTING
        output = gt_grid-lifnr2.

    SELECT SINGLE name1
    FROM lfa1
    INTO gt_grid-name2
    WHERE lifnr EQ gt_grid-lifnr2.

*** 공급업체명.
    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        input  = gt_grid-lifnr
      IMPORTING
        output = gt_grid-lifnr.

    SELECT SINGLE name1
    FROM lfa1
    INTO gt_grid-name1
    WHERE lifnr EQ gt_grid-lifnr.

    gt_grid-danga      =  lt_temp-danga1.
    gt_grid-datai         = lt_temp-datbi.
    gt_grid-zsggnm    = ''.
    gt_grid-lv_cnt_avg = 1.

    COLLECT gt_grid.
  ENDLOOP.

  CLEAR lv_zscrdnp.
  LOOP AT  gt_grid.

    IF lv_zscrdnp IS INITIAL.
      lv_zscrdnp = '00010'.
      gt_grid-zscrdnp = lv_zscrdnp.
    ELSE.
      lv_zscrdnp = lv_zscrdnp + 10.
      gt_grid-zscrdnp = lv_zscrdnp.
    ENDIF.


    gt_grid-danga = gt_grid-danga / gt_grid-lv_cnt_avg.
    MODIFY gt_grid.
  ENDLOOP.


ENDFORM.