* 조회일 2026-11-27 srd-abap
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


ENDFORM.                    " INIT_SCREEN
*&---------------------------------------------------------------------*
*&      Form  DATA_SELECT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM data_select USING p_zscrdno CHANGING p_return.

  DATA: lv_plant(8) TYPE c,
        lv_werks    LIKE ztmm0221-werks.

*** U1 플랜트 만들 때 품의서명이 아닌 품의서 내 data를 가져와서 진행.
*  IF p_zscrdno+3(2) EQ '포항'.
*    lv_werks = '2000'.
*  ELSEIF p_zscrdno+3(2) EQ '인천'.
*    lv_werks = '3000'.
*  ENDIF.

*** Header 구성.
  SELECT *
  FROM ztmm0242
  INTO CORRESPONDING FIELDS OF TABLE gt_list
  WHERE zscrdno = p_zscrdno.

  READ TABLE gt_list INDEX 1.
  lv_werks = gt_list-werks.
  gv_werks = gt_list-werks.

  IF gs_main-docty = 'H180' OR gs_main-docty = 'H190'.
    IF gt_list-period_txt IS INITIAL.
      CONCATENATE gt_list-budat_low ' ~ ' gt_list-budat_high INTO gt_list-period_txt RESPECTING BLANKS.
      MODIFY gt_list INDEX 1.
    ENDIF.
  ENDIF.

  IF gt_list[] IS INITIAL.
    p_return = 'X'.
  ELSE.
*** Long Text 가져오기
    PERFORM get_long_text USING p_zscrdno.

*** Item 구성.
    SELECT *
    FROM ztmm0243
    INTO CORRESPONDING FIELDS OF TABLE gt_grid
    WHERE zscrdno = p_zscrdno.

    LOOP AT gt_grid.
      IF gs_main-docty EQ 'H340'.
        CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
          EXPORTING
            input  = gt_grid-lifnr_rg
          IMPORTING
            output = gt_grid-lifnr_rg.

        CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
          EXPORTING
            input  = gt_grid-lifnr2
          IMPORTING
            output = gt_grid-lifnr2.
      ENDIF.

*** 공급업체명
      IF gt_grid-lifnr IS NOT INITIAL.
        SELECT SINGLE name1
        FROM lfa1
        INTO gt_grid-name1
        WHERE lifnr = gt_grid-lifnr.
      ENDIF.
      IF gs_main-docty EQ 'H340' AND gt_grid-lifnr_rg IS NOT INITIAL.

        SELECT SINGLE name1
        FROM lfa1
        INTO gt_grid-name1
        WHERE lifnr = gt_grid-lifnr_rg.
      ENDIF.
*** 실공급업체명.
      IF gt_grid-lifnr2 IS NOT INITIAL.
        SELECT SINGLE name1
        FROM lfa1
        INTO gt_grid-name2
        WHERE lifnr = gt_grid-lifnr2.
      ENDIF.
*** 검수등급명.
      IF gt_grid-ztype IS NOT INITIAL.
        IF gt_grid-matnr IS NOT INITIAL.
          SELECT SINGLE btext
          FROM ztmm0014
          INTO gt_grid-ztype_txt
          WHERE matnr = gt_grid-matnr
               AND zlevel = gt_grid-ztype.
        ELSE.
          SELECT SINGLE btext
          FROM ztmm0014
          INTO gt_grid-ztype_txt
          WHERE werks = lv_werks
               AND zlevel = gt_grid-ztype.
        ENDIF.

      ENDIF.
*** 판정등급명.
      IF gt_grid-zlevel IS NOT INITIAL.
        IF gt_grid-matnr IS NOT INITIAL.
          SELECT SINGLE btext
          FROM ztmm0014
          INTO gt_grid-zlevel_txt
          WHERE matnr = gt_grid-matnr
               AND zlevel = gt_grid-zlevel.
        ELSE.
          SELECT SINGLE btext
          FROM ztmm0014
          INTO gt_grid-zlevel_txt
          WHERE werks = lv_werks
               AND zlevel = gt_grid-zlevel.
        ENDIF.
      ENDIF.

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

*** 상차지명
      SELECT SINGLE zuldpnm
      FROM ztmm0219
      INTO gt_grid-zuldpnm
      WHERE lifnr1 EQ gt_grid-lifnr
      AND lifnr2 EQ gt_grid-lifnr2
      AND zuldpcd EQ gt_grid-zuldpcd.

      SELECT SINGLE zuldpnm
      FROM ztmm0219
      INTO gt_grid-zuldpnm2
      WHERE lifnr1 EQ gt_grid-lifnr
      AND lifnr2 EQ gt_grid-lifnr2
      AND zuldpcd EQ gt_grid-zuldpcd2.

      SELECT SINGLE zuldpnm
      FROM ztmm0219
      INTO gt_grid-zuldpnm3
      WHERE lifnr1 EQ gt_grid-lifnr
      AND lifnr2 EQ gt_grid-lifnr2
      AND zuldpcd EQ gt_grid-zuldpcd3.

      SELECT SINGLE zuldpnm
      FROM ztmm0219
      INTO gt_grid-zuldpnm4
      WHERE lifnr1 EQ gt_grid-lifnr
      AND lifnr2 EQ gt_grid-lifnr2
      AND zuldpcd EQ gt_grid-zuldpcd4.

      SELECT SINGLE zuldpnm
      FROM ztmm0219
      INTO gt_grid-zuldpnm5
      WHERE lifnr1 EQ gt_grid-lifnr
      AND lifnr2 EQ gt_grid-lifnr2
      AND zuldpcd EQ gt_grid-zuldpcd5.


      "230921_누적량제외 실공급업체명======================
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
      "=================================================

*** 기준단가의 경우 포항 기준비 생성. 2017.12.06.
*** 로직 변경. 2020.02.13
      IF gt_list-docty EQ 'H130'.
        IF gt_list-werks = '2000'.
          gt_grid-danga_2000_ga = gt_grid-danga_2000 - gt_grid-danga_2000_bf.
          IF gt_grid-danga_2000 IS NOT INITIAL AND
             gt_grid-danga_3000 IS NOT INITIAL.
            gt_grid-danga_3000_ga = gt_grid-danga_2000 - gt_grid-danga_3000.
          ENDIF.
        ELSEIF gt_list-werks = '3000'.
          gt_grid-danga_3000_ga = gt_grid-danga_3000 - gt_grid-danga_3000_bf.
          IF gt_grid-danga_3000 IS NOT INITIAL AND
             gt_grid-danga_2000 IS NOT INITIAL.
            gt_grid-danga_2000_ga = gt_grid-danga_3000 - gt_grid-danga_2000.
          ENDIF.
        ELSE.
          IF gt_grid-danga_2000_bf IS NOT INITIAL.
            gt_grid-danga_2000_ga = gt_grid-danga_2000 - gt_grid-danga.
          ENDIF.
        ENDIF.
      ENDIF.

*      전략구매 레벨명
      CASE gt_grid-lock_in.
        WHEN '1'.
          gt_grid-lv_txt = '협력사하치장'.
        WHEN '2'.
          gt_grid-lv_txt = '우수공급업체'.
        WHEN '3'.
          gt_grid-lv_txt = '일반공급업체'.
        WHEN '4'.
          gt_grid-lv_txt = '상차지'.
      ENDCASE.

      gt_grid-zmenge_mt = gt_grid-zmenge / 100.             "240109


      MODIFY gt_grid.
      CLEAR gt_grid.
    ENDLOOP.
  ENDIF.

  CLEAR: lv_werks, lv_plant.
  READ TABLE gt_list INDEX 1.
  CASE gt_list-docty.
    WHEN 'H130'.
      gt_list-main_tit = '단가 내용'.
    WHEN 'H140'.
      gt_list-main_tit = '계약 내용'.
    WHEN 'H150'.
      gt_list-main_tit = '(구)기간목표 내용'.
    WHEN 'H160'.
      gt_list-main_tit = '(구)하치장 지원 내용'.
    WHEN 'H170'.
      gt_list-main_tit = '품질보증 달성 내용'.
    WHEN 'H180'.
    WHEN 'H190'.
    WHEN 'H200'.
      gt_list-main_tit = '지역단가2 내용'. " 기존 경합지역 구매단가
    WHEN 'H210'.
      gt_list-main_tit = '전략구매단가 내용'.
    WHEN 'H220'.
      gt_list-main_tit = '육성 증대 내용'. " 기존 납품계획 달성
    WHEN 'H230'.
      gt_list-main_tit = '납품지속기여 내용'.
    WHEN 'H240'.
      gt_list-main_tit = '지역단가 내용'.
    WHEN 'H250'.
      gt_list-main_tit = '기간목표구매 내용'.
    WHEN 'H260'.
      gt_list-main_tit = '하치장구매 내용'.
    WHEN 'H270'.
      gt_list-main_tit = '월수량달성 내용'.
    WHEN 'H280'.
      gt_list-main_tit = '금육비용 내용'.
    WHEN 'H290'.
      gt_list-main_tit = '하치장 가공 내용'. " 기존 중소업체 육성비
    WHEN 'H300'.
      gt_list-main_tit = '납품지속기여(주간) 내용'.
    WHEN 'H310'.
      gt_list-main_tit = '품질단가 내용'.
    WHEN 'H320'.
      gt_list-main_tit = '계약구매(조건) 내용'.
    WHEN 'H330'.
      gt_list-main_tit = '기간목표구매2 내용'.
    WHEN 'H340'.
      gt_list-main_tit = '공급업체 레벨관리 내용'.
    WHEN 'H460'.
      gt_list-main_tit = '지역단가기준 내용'.
    WHEN OTHERS.
  ENDCASE.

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
*  PERFORM register_events CHANGING g_alvgrid g_event_handler.

*--- Exclude tool bar
  PERFORM exclude_tb_functions.

*--- Preparing layout
  PERFORM prepare_layout CHANGING gs_layout.

*--- Set variant
  PERFORM set_variant CHANGING gs_variant.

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

  CREATE OBJECT g_event_handler_10.
  SET HANDLER g_event_handler_10->handle_double_click
          FOR p_alvgrid.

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

**** 전체제거
*  APPEND cl_gui_alv_grid=>mc_fc_excl_all        TO gt_exclude.

*>> 공통제외
  APPEND cl_gui_alv_grid=>mc_fc_detail        TO gt_exclude.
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

  IF gs_main-docty = 'H130'.
    IF gv_werks = '2000'.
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

                'S'  'FIELDNAME'    'DATAB',
                ' '  'COLTEXT'      '유효시작일',
                'E'  'OUTPUTLEN'    '12'.

    ELSEIF gv_werks = '3000'.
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

                 'S'  'FIELDNAME'    'DATAB',
                ' '  'COLTEXT'      '유효시작일',
                'E'  'OUTPUTLEN'    '12'.

    ELSE.
      PERFORM fill_field_catalogs
        TABLES gt_fieldcat
         USING :
                 'S'  'FIELDNAME'    'ZTYPE_TXT',
                 ' '  'COLTEXT'      '품목(등급)',
*             ' '  'EMPHASIZE'    'C410',
                 'E'  'OUTPUTLEN'    '8',

                 'S'  'FIELDNAME'    'DANGA_3000_BF',
                 ' '  'COLTEXT'      '종전단가-인천',
                 ' '  'CURRENCY'   'KRW',
                 'E'  'OUTPUTLEN'    '8',

                 'S'  'FIELDNAME'    'DANGA_2000_BF',
                 ' '  'COLTEXT'      '종전단가-포항',
                 ' '  'CURRENCY'   'KRW',
                 'E'  'OUTPUTLEN'    '8',

                 'S'  'FIELDNAME'    'DANGA',
                 ' '  'COLTEXT'      '기준단가',
                 ' '  'CURRENCY'   'KRW',
                 'E'  'OUTPUTLEN'    '8',

                 'S'  'FIELDNAME'    'DANGA_SUM',
                 ' '  'COLTEXT'      '종전比',
                 ' '  'CURRENCY'   'KRW',
                 'E'  'OUTPUTLEN'    '8',

                 'S'  'FIELDNAME'    'DANGA_3000',
                 ' '  'COLTEXT'      '인천',
                 ' '  'CURRENCY'   'KRW',
                 'E'  'OUTPUTLEN'    '8',

                 'S'  'FIELDNAME'    'DANGA_3000_GA',
                 ' '  'COLTEXT'      '기준比',
                 ' '  'CURRENCY'   'KRW',
                 'E'  'OUTPUTLEN'    '8',

                 'S'  'FIELDNAME'    'DANGA_2000',
                 ' '  'COLTEXT'      '포항',
                 ' '  'CURRENCY'   'KRW',
                 'E'  'OUTPUTLEN'    '8',

                 'S'  'FIELDNAME'    'DANGA_2000_GA',
                 ' '  'COLTEXT'      '기준比',
                 ' '  'CURRENCY'   'KRW',
                 'E'  'OUTPUTLEN'    '8'.
    ENDIF.

  ELSEIF gs_main-docty = 'H140'.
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

                'S'  'FIELDNAME'    'ZCUT_TYPE_TXT',        "240717
                ' '  'COLTEXT'      '절단방법',
                'E'  'OUTPUTLEN'    '10',


                'S'  'FIELDNAME'    'ZMENGE',               "240109
*                'S'  'FIELDNAME'    'ZMENGE_MT',  "240110_이다미ERP만원복요청
                ' '  'COLTEXT'      '계약량',
                ' '  'QUANTITY'     'KG',
                'E'  'OUTPUTLEN'    '16',

                'S'  'FIELDNAME'    'DANGA',
*                ' '  'COLTEXT'      '기본단가',
                ' '  'COLTEXT'      '기본단가(원)',              "240109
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

  ELSEIF gs_main-docty = 'H150'.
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

                'S'  'FIELDNAME'    'ZLEVEL_TXT',
                ' '  'COLTEXT'      '등급',
                'E'  'OUTPUTLEN'    '10',

*                'S'  'FIELDNAME'    'ZLEVEL2_TXT',
*                ' '  'COLTEXT'      '등급',
*                'E'  'OUTPUTLEN'    '10',
*
*                'S'  'FIELDNAME'    'ZLEVEL3_TXT',
*                ' '  'COLTEXT'      '등급',
*                'E'  'OUTPUTLEN'    '10',
*
*                'S'  'FIELDNAME'    'ZLEVEL4_TXT',
*                ' '  'COLTEXT'      '등급',
*                'E'  'OUTPUTLEN'    '10',
*
*                'S'  'FIELDNAME'    'ZLEVEL5_TXT',
*                ' '  'COLTEXT'      '등급',
*                'E'  'OUTPUTLEN'    '10',
*
*                'S'  'FIELDNAME'    'ZLEVEL6_TXT',
*                ' '  'COLTEXT'      '등급',
*                'E'  'OUTPUTLEN'    '10',
*
*                'S'  'FIELDNAME'    'ZLEVEL7_TXT',
*                ' '  'COLTEXT'      '등급',
*                'E'  'OUTPUTLEN'    '10',

                'S'  'FIELDNAME'    'BMENGE',
                ' '  'COLTEXT'      '제한수량',
                ' '  'QUANTITY'     'KG',
                'E'  'OUTPUTLEN'    '16',

                'S'  'FIELDNAME'    'DANGA',
                ' '  'COLTEXT'      '기본단가',
*                ' '  'NO_ZERO'      'X',
                ' '  'CURRENCY'   'KRW',
                'E'  'OUTPUTLEN'    '12',

                'S'  'FIELDNAME'    'DANGA_0233',
                ' '  'COLTEXT'      '기간목표',
                ' '  'CURRENCY'   'KRW',
                'E'  'OUTPUTLEN'    '12',

                'S'  'FIELDNAME'    'DANGA_SUM',
                ' '  'COLTEXT'      '계',
*                ' '  'NO_ZERO'      'X',
                ' '  'CURRENCY'   'KRW',
*                ' '  'DO_SUM'       'X',
                'E'  'OUTPUTLEN'    '12'.

  ELSEIF gs_main-docty = 'H160'.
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

                'S'  'FIELDNAME'    'DANGA',
                ' '  'COLTEXT'      '지급단가',
*                ' '  'NO_ZERO'      'X',
                ' '  'CURRENCY'   'KRW',
                'E'  'OUTPUTLEN'    '12'.

  ELSEIF gs_main-docty = 'H170'.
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

  ELSEIF gs_main-docty = 'H180'.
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

  ELSEIF gs_main-docty = 'H190'.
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

  ELSEIF gs_main-docty = 'H200'.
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
                'E'  'OUTPUTLEN'    '12',

                 'S'  'FIELDNAME'    'ZSDNM',               "201026
                 ' '  'COLTEXT'      '시도명',
                 'E'  'OUTPUTLEN'    '40',

                 'S'  'FIELDNAME'    'ZSGGNM',
                 ' '  'COLTEXT'      '시군구명',
                 'E'  'OUTPUTLEN'    '40'.

  ELSEIF gs_main-docty = 'H210'.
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
                ' '  'COLTEXT'      '레벨 내역',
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

  ELSEIF gs_main-docty = 'H220' OR gs_main-docty = 'H230'
    OR gs_main-docty = 'H250' OR gs_main-docty = 'H270'
    OR gs_main-docty = 'H280' OR gs_main-docty = 'H260'
    OR gs_main-docty = 'H240' OR gs_main-docty = 'H290'
    OR gs_main-docty = 'H300' OR gs_main-docty = 'H310'
    OR gs_main-docty = 'H320' OR gs_main-docty = 'H330'.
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

*250915_Cross납품지시자 확대 시횅
*   IF gs_main-docty = 'H220'.
    IF gs_main-docty = 'H220' OR gs_main-docty = 'H270'  OR
      gs_main-docty = 'H300' .
      PERFORM fill_field_catalogs
       TABLES gt_fieldcat
        USING :
            'S'  'FIELDNAME'    'ZCRSSFG',
            ' '  'COLTEXT'      'Cross납품',
            ' '  'CHECKBOX'     'X',
            'E'  'OUTPUTLEN'    '10'.
    ENDIF.

    IF gs_main-docty = 'H320'.                              "240717
      PERFORM fill_field_catalogs
       TABLES gt_fieldcat
        USING :
            'S'  'FIELDNAME'    'ZCUT_TYPE_TXT',
            ' '  'COLTEXT'      '절단방법',
            'E'  'OUTPUTLEN'    '10'.
    ENDIF.

                                                            "230921
    IF gs_main-docty = 'H270'.
      PERFORM fill_field_catalogs
       TABLES gt_fieldcat
        USING :
            'S'  'FIELDNAME'    'ZEXLIFNR1_NM',
            ' '  'COLTEXT'      '누적량제외실업체1',
            'E'  'OUTPUTLEN'    '15'.
    ENDIF.




    IF gs_main-docty NE 'H310'.                   "품질단가는 제외
      PERFORM fill_field_catalogs
         TABLES gt_fieldcat
          USING :
                  'S'  'FIELDNAME'    'BMENGE',
                  ' '  'COLTEXT'      '수량',
                  ' '  'QUANTITY'     'KG',
                  'E'  'OUTPUTLEN'    '16'.
    ENDIF.

    IF gs_main-docty = 'H320'.
      PERFORM fill_field_catalogs
        TABLES gt_fieldcat
          USING :

               'S'  'FIELDNAME'    'ZRATE_FR',
               ' '  'COLTEXT'      '목표율From',
               'E'  'OUTPUTLEN'    '16',

               'S'  'FIELDNAME'    'ZRATE_TO',
               ' '  'COLTEXT'      '목표율To',
               'E'  'OUTPUTLEN'    '16'.
    ENDIF.

    IF gs_main-docty = 'H220'.
      PERFORM fill_field_catalogs
       TABLES gt_fieldcat
        USING :
            'S'  'FIELDNAME'    'ZOPTION1',
            ' '  'COLTEXT'      '달성률 From',
            'E'  'OUTPUTLEN'    '10',

            'S'  'FIELDNAME'    'ZOPTION2',
            ' '  'COLTEXT'      '달성률 To',
            'E'  'OUTPUTLEN'    '10'.
    ELSEIF gs_main-docty = 'H230'.
      PERFORM fill_field_catalogs
       TABLES gt_fieldcat
        USING :
            'S'  'FIELDNAME'    'ZOPTION1',
            ' '  'COLTEXT'      '편차율 From',
            'E'  'OUTPUTLEN'    '10',

            'S'  'FIELDNAME'    'ZOPTION2',
            ' '  'COLTEXT'      '편차율 To',
            'E'  'OUTPUTLEN'    '10'.
    ELSEIF gs_main-docty = 'H240'.
      PERFORM fill_field_catalogs
       TABLES gt_fieldcat
        USING :
            'S'  'FIELDNAME'    'ZSDNM',
            ' '  'COLTEXT'      '시도명',
            'E'  'OUTPUTLEN'    '40',

            'S'  'FIELDNAME'    'ZSGGNM',
            ' '  'COLTEXT'      '시군구명',
            'E'  'OUTPUTLEN'    '40'.
    ELSEIF gs_main-docty = 'H260' OR gs_main-docty = 'H290' OR gs_main-docty = 'H320'.
      PERFORM fill_field_catalogs
       TABLES gt_fieldcat
        USING :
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
            'E'  'OUTPUTLEN'    '40'.
    ELSEIF gs_main-docty = 'H300'.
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
            'E'  'OUTPUTLEN'    '10'.
    ELSEIF gs_main-docty = 'H310'.         "품질단가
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
        'E'  'OUTPUTLEN'    '5'.

      DELETE gt_fieldcat WHERE fieldname = 'ZGRUSE_TXT'.  "수량사용유형 제거
    ENDIF.

    IF gs_main-docty = 'H240'.
      PERFORM fill_field_catalogs
         TABLES gt_fieldcat
          USING :
                  'S'  'FIELDNAME'    'DANGA',
                  ' '  'COLTEXT'      '기본단가',
*                ' '  'NO_ZERO'      'X',
                  ' '  'CURRENCY'   'KRW',
                  'E'  'OUTPUTLEN'    '12'.
    ELSE.

      PERFORM fill_field_catalogs
         TABLES gt_fieldcat
          USING :
                  'S'  'FIELDNAME'    'DANGA',
                  ' '  'COLTEXT'      '기본단가',
*                ' '  'NO_ZERO'      'X',
                  ' '  'CURRENCY'   'KRW',
                  'E'  'OUTPUTLEN'    '12'.

      IF gs_main-docty = 'H270' OR gs_main-docty = 'H300' .
        IF gs_main-inidat >= '20260721'.
          PERFORM fill_field_catalogs
           TABLES gt_fieldcat
            USING :
                  'S'  'FIELDNAME'    'DANGA_0233',
                  ' '  'COLTEXT'      '단가',
                  ' '  'CURRENCY'   'USD',
                  'E'  'OUTPUTLEN'    '12',

                  'S'  'FIELDNAME'    'DANGA_SUM',
                  ' '  'COLTEXT'      '계',
*                        ' '  'NO_ZERO'      'X',
                  ' '  'CURRENCY'   'USD',
*                        ' '  'DO_SUM'       'X',
                  'E'  'OUTPUTLEN'    '12'.
        ELSE.
          PERFORM fill_field_catalogs
        TABLES gt_fieldcat
        USING :
        'S'  'FIELDNAME'    'DANGA_0233',
        ' '  'COLTEXT'      '단가',
        ' '  'CURRENCY'   'KRW',
        'E'  'OUTPUTLEN'    '12',

        'S'  'FIELDNAME'    'DANGA_SUM',
        ' '  'COLTEXT'      '계',
*                                        ' '  'NO_ZERO'      'X',
        ' '  'CURRENCY'   'KRW',
*                                        ' '  'DO_SUM'       'X',
        'E'  'OUTPUTLEN'    '12'.
        ENDIF.
      ELSE.
        PERFORM fill_field_catalogs
                TABLES gt_fieldcat
                USING :
                'S'  'FIELDNAME'    'DANGA_0233',
                ' '  'COLTEXT'      '단가',
                ' '  'CURRENCY'   'KRW',
                'E'  'OUTPUTLEN'    '12',

                'S'  'FIELDNAME'    'DANGA_SUM',
                ' '  'COLTEXT'      '계',
*                                        ' '  'NO_ZERO'      'X',
                ' '  'CURRENCY'   'KRW',
*                                        ' '  'DO_SUM'       'X',
                'E'  'OUTPUTLEN'    '12'.
      ENDIF.

*                'S'  'FIELDNAME'    'ZSPOP_TXT',
*                ' '  'COLTEXT'      '옵션사용명',
*                'E'  'OUTPUTLEN'    '8',
*
*                'S'  'FIELDNAME'    'ZOPTION1',
*                ' '  'COLTEXT'      '옵션1',
*                'E'  'OUTPUTLEN'    '8',
*
*                'S'  'FIELDNAME'    'ZOPTION2',
*                ' '  'COLTEXT'      '옵션2',
*                'E'  'OUTPUTLEN'    '8'.
    ENDIF.

  ELSEIF gs_main-docty = 'H340'.
    PERFORM fill_field_catalogs
       TABLES gt_fieldcat
        USING :
                'S'  'FIELDNAME'    'NAME1',
                ' '  'COLTEXT'      '공급업체(참조)',
*                ' '  'EMPHASIZE'    'C410',
                'E'  'OUTPUTLEN'    '8',

                'S'  'FIELDNAME'    'NAME2',
                ' '  'COLTEXT'      '실공급업체',
                'E'  'OUTPUTLEN'    '8',

                'S'  'FIELDNAME'    'LOCK_IN',
                ' '  'COLTEXT'      '레벨',
                'E'  'OUTPUTLEN'    '2',

                'S'  'FIELDNAME'    'LV_TXT',
                ' '  'COLTEXT'      '레벨명',
                'E'  'OUTPUTLEN'    '20'.

  ELSEIF  gs_main-docty = 'H460'.                "250812_추가(지역단가 기준)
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
*&      Form  RELEASE_PROCESS
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM release_process .
*
*  DATA: p_id  TYPE string,
*        p_out TYPE string.
*  DATA gt_zthr0026 LIKE zthr0026 OCCURS 0 WITH HEADER LINE.
*  DATA gt_zthr0027 LIKE zthr0027 OCCURS 0 WITH HEADER LINE.
**       결재선
*  DATA : lv_seqno    TYPE n,
*         lv_zpnr1(8) TYPE n,
*         lv_zpnr2(8) TYPE n,
*         lv_zpnr3(8) TYPE n,
*         lv_zpnr4(8) TYPE n,
*         lv_zpnr5(8) TYPE n.
*  DATA: lv_name         TYPE pa0001-ename,
*        l_pernr         LIKE pa0001-pernr,
*        lv_approvermail LIKE pa0105-usrid_long.
*  DATA: lv_title(100) TYPE c.
*  DATA: lv_docty LIKE zthr0026-docty.
*  DATA: lv_suc(100) TYPE c.
*
*  CLEAR : lv_seqno, gt_zthr0027, gt_zthr0027[], lv_zpnr1, lv_zpnr2,
*          lv_zpnr3, lv_zpnr4, lv_zpnr5, gv_answer.
*
*  CLEAR g_docid.
*
*  IF gt_ztmm0242[] IS INITIAL OR gt_ztmm0243[] IS INITIAL.
*    MESSAGE e000 WITH '상신 데이터 생성 에러! 운영자에게 확인 요청하세요.'.
*  ELSE.
*    CONCATENATE '(' gv_zscrdno ')품의 결재' INTO lv_title.
*
**** 품의서 별 결재 유형
*    IF ra_netp = 'X'.
*      lv_docty = 'H130'.
*    ELSEIF ra_cont = 'X'.
*      lv_docty = 'H140'.
*    ELSEIF ra_peri = 'X'.
*      lv_docty = 'H150'.
*    ELSEIF ra_road = 'X'.
*      lv_docty = 'H160'.
*    ELSEIF ra_qual = 'X'.
*      lv_docty = 'H170'.
*    ELSEIF ra_day = 'X'.
*      lv_docty = 'H180'.
*    ELSEIF ra_mon = 'X'.
*      lv_docty = 'H190'.
*    ENDIF.
*
** HR 결재 TABLE LOCK
*    CALL FUNCTION 'Z_FI_TABLELOCK'
*      EXPORTING
*        i_status = 'A'
*      IMPORTING
*        e_docid  = g_docid
*        e_mtype  = g_mtype
*        e_mtext  = g_mtext.
*
*    IF g_docid IS INITIAL.
*      g_mtype = 'E'.
*      g_mtext = '결재문서ID가 존재하지 않습니다.'.
*    ELSE.
*
**       결재마스터
*      CLEAR gt_zthr0026.
*      gt_zthr0026-docid = g_docid.                 "결재문서ID
*      gt_zthr0026-title = lv_title.  "제목
*      gt_zthr0026-docty = lv_docty.           "문서유형
*      gt_zthr0026-statu = '0200'.     "작성중/결재요청(문서상태)
*      gt_zthr0026-drfid = sy-uname.    "기안자   <- NRD 테스트를 위한 임시 입력.
*      gt_zthr0026-drdat = sy-datum.               "기안일자
*      MODIFY zthr0026 FROM gt_zthr0026.             "결재정보
*
*      CALL FUNCTION 'Z_WF_SELECTION_APPROVER'
*        EXPORTING
*          pv_tcode            = 'ZRMM0286'
*          pv_reqid            = sy-uname
*          i_module            = 'MM'
*        IMPORTING
*          pv_answer           = gv_answer
*        TABLES
*          lt_tc0100           = gt_tc0100
*        EXCEPTIONS
*          empty_parameters    = 1
*          can_not_find_person = 2
*          update_error        = 3
*          OTHERS              = 4.
*
*      IF gv_answer NE 'C'.
*        LOOP AT gt_tc0100.
*          IF gt_tc0100-agent IS NOT INITIAL.
*            lv_seqno = lv_seqno + 1.
*            gt_zthr0027-docid = g_docid.               "결재문서ID
*            gt_zthr0027-seqno = lv_seqno.       "순번
*            IF lv_seqno EQ 1.
*              gt_zthr0027-statu = '0100'.                "미확인
*            ELSE.
*              gt_zthr0027-statu = ''.                "미확인
*            ENDIF.
*            gt_zthr0027-depgu = '0100'."부서구분 (100 신청부서, 200 처리부서)
*            gt_zthr0027-aptyp = '0100'."처리유형 (100 결재 200 합의)
**      gt_zthr0027-statu = '0100'.
*            gt_zthr0027-aprid = gt_tc0100-agent.       "결재자(대결자)
** ztfi0012에 저장할 결재자.
*            IF lv_seqno = 1.
*              lv_zpnr1 = gt_tc0100-agent.
*            ELSEIF lv_seqno = 2.
*              lv_zpnr2 = gt_tc0100-agent.
*            ELSEIF lv_seqno = 3.
*              lv_zpnr3 = gt_tc0100-agent.
*            ELSEIF lv_seqno = 4.
*              lv_zpnr4 = gt_tc0100-agent.
*            ELSEIF lv_seqno = 5.
*              lv_zpnr5 = gt_tc0100-agent.
*            ENDIF.
*            gt_zthr0027-csdat = sy-datum.
*            APPEND gt_zthr0027 TO gt_zthr0027.
*            CLEAR gt_zthr0027.
*          ELSE.
*            DELETE gt_tc0100 INDEX sy-tabix.
*          ENDIF.
*        ENDLOOP.
*        MODIFY zthr0027 FROM TABLE gt_zthr0027.       "결재선
*
*        READ TABLE gt_zthr0027 INDEX 1.
**-- 상신 히스토리 관리
*        IF sy-subrc = 0.
*          l_pernr = lv_zpnr1.
*          PERFORM search_approver_mailaddr USING l_pernr
*                                        CHANGING lv_approvermail.
*
*          SELECT SINGLE ename FROM pa0001 INTO gv_name
*          WHERE pernr = sy-uname
*            AND endda = '99991231'.
*
*          SELECT SINGLE ename FROM pa0001 INTO lv_name
*          WHERE pernr = l_pernr
*            AND endda = '99991231'.
*
**** Header Table insert 구현.
*          READ TABLE gt_ztmm0242 INDEX 1.
*          ztmm0242-zscrdno = gv_zscrdno.
*          ztmm0242-docid = g_docid.
*          ztmm0242-docty = lv_docty.
*          ztmm0242-initiator = sy-uname.
*          ztmm0242-inidat = sy-datum.
*          ztmm0242-initim = sy-uzeit.
*          ztmm0242-approver1 = lv_zpnr1.
*          ztmm0242-step = '2'.  "품의서는 2차결재.
*          ztmm0242-main_txt = gt_ztmm0242-main_txt.
*          ztmm0242-title_txt = gt_ztmm0242-title_txt.
*          ztmm0242-purps_txt1 = gt_ztmm0242-purps_txt1.
*          ztmm0242-purps_txt2 = gt_ztmm0242-purps_txt2.
*          ztmm0242-purps_txt3 = gt_ztmm0242-purps_txt3.
*          ztmm0242-cont_txt1 = gt_ztmm0242-cont_txt1.
*          ztmm0242-cont_txt2 = gt_ztmm0242-cont_txt2.
*          ztmm0242-cont_txt3 = gt_ztmm0242-cont_txt3.
*          ztmm0242-cond_txt = gt_ztmm0242-cond_txt.
*          ztmm0242-etc_txt = gt_ztmm0242-etc_txt.
*          ztmm0242-bigo_txt1 = gt_ztmm0242-bigo_txt1.
*          ztmm0242-bigo_txt2 = gt_ztmm0242-bigo_txt2.
*          ztmm0242-bigo_txt3 = gt_ztmm0242-bigo_txt3.
*          ztmm0242-vendor_txt = gt_ztmm0242-vendor_txt.
*          ztmm0242-period_txt = gt_ztmm0242-period_txt.
*          ztmm0242-payed_txt = gt_ztmm0242-payed_txt.
*          MODIFY ztmm0242.
*          PERFORM set_status USING g_docid gv_zscrdno.
*
**** Item Table insert 구현.
*          PERFORM insert_item.
*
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
*
*          CALL FUNCTION 'CIF_GEN_SLEEP'
*            EXPORTING
*              iv_seconds = '1'.
*          COMMIT WORK AND WAIT.
*          CONCATENATE gv_zscrdno '결재 상신 성공!' INTO lv_suc
*          SEPARATED BY space.
*          MESSAGE s000 WITH lv_suc.
*          LEAVE TO SCREEN 0.
*        ENDIF.
*      ELSE.
*        MESSAGE i000 WITH '상신을 취소하였습니다.'.
*      ENDIF.
*    ENDIF.
*
*
*    CALL FUNCTION 'Z_FI_UNIDOS_COUNT'
*      EXPORTING
*        i_docid = g_docid
*        i_pernr = lv_zpnr1. "1차 결재자 지정하여 보내 줌
*
** HR 결재 TABLE LOCK
*    CALL FUNCTION 'Z_FI_TABLELOCK'
*      EXPORTING
*        i_status = 'B'
*      IMPORTING
*        e_docid  = g_docid
*        e_mtype  = g_mtype
*        e_mtext  = g_mtext.
*
*  ENDIF.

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
      object                  = 'ZMMSCRA'  "[MM]전자계약서 첨부파일 key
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
*&      Form  SELECT_MAIN
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM select_main .

  SELECT *
  FROM ztmm0242
  INTO CORRESPONDING FIELDS OF TABLE gt_main
  WHERE inidat GE so_datab-low
       AND inidat LE so_datab-high
       AND initiator IN so_init
       AND docty IN so_docty
       AND werks IN so_werks.

  "공급업체 조회조건 있을 경우
  IF so_lifnr[] IS NOT INITIAL.
    PERFORM condition_lifnr.
  ENDIF.

  IF gt_main[] IS INITIAL.
    gv_empty = 'X'.
  ELSE.
    LOOP AT gt_main.
*** 품의서 종류
      IF gt_main-docty = 'H130'.
        gt_main-docty_txt = '기준단가'.
      ELSEIF gt_main-docty = 'H140'.
        gt_main-docty_txt = '계약구매'.
      ELSEIF gt_main-docty = 'H150'.
        gt_main-docty_txt = '(구)기간목표'.
      ELSEIF gt_main-docty = 'H160'.
        gt_main-docty_txt = '(구)하치장지원'.
      ELSEIF gt_main-docty = 'H170'.
        gt_main-docty_txt = '품질보증'.
      ELSEIF gt_main-docty = 'H180'.
        gt_main-docty_txt = '정기마감'.
      ELSEIF gt_main-docty = 'H190'.
        gt_main-docty_txt = '월마감'.
      ELSEIF gt_main-docty = 'H200'.
        gt_main-docty_txt = '지역단가2'. " 기존 경합지역 구매단가
      ELSEIF gt_main-docty = 'H210'.
        gt_main-docty_txt = '전략구매단가'.
      ELSEIF gt_main-docty = 'H220'.
        gt_main-docty_txt = '육성 증대'. " 기존 납품계획 달성
      ELSEIF gt_main-docty = 'H230'.
        gt_main-docty_txt = '납품지속기여'.
      ELSEIF gt_main-docty = 'H240'.
        gt_main-docty_txt = '지역단가'.
      ELSEIF gt_main-docty = 'H250'.
        gt_main-docty_txt = '기간목표구매'.
      ELSEIF gt_main-docty = 'H260'.
        gt_main-docty_txt = '하치장구매'.
      ELSEIF gt_main-docty = 'H270'.
        gt_main-docty_txt = '월수량달성'.
      ELSEIF gt_main-docty = 'H280'.
        gt_main-docty_txt = '기간목표3'.
*        gt_main-docty_txt = '금융비용'.
      ELSEIF gt_main-docty = 'H290'.
        gt_main-docty_txt = '하치장 가공'. " 기존 중소업체 육성비
      ELSEIF gt_main-docty = 'H300'.
        gt_main-docty_txt = '납품지속기여(주간)'.
      ELSEIF gt_main-docty = 'H310'.
        gt_main-docty_txt = '품질단가'.
      ELSEIF gt_main-docty = 'H320'.
        gt_main-docty_txt = '계약구매(조건)'.
      ELSEIF gt_main-docty = 'H330'.
        gt_main-docty_txt = '기간목표2'.
      ELSEIF gt_main-docty = 'H340'.
        gt_main-docty_txt = '공급업체레벨관리'.
      ELSEIF gt_main-docty = 'H460'.       "250812추가_이다미
        gt_main-docty_txt = '지역단가기준'.
      ENDIF.

*** 결재상태
      IF gt_main-appsta = '1'.
        gt_main-appsta_txt = '1차결재대기'.
      ELSEIF gt_main-appsta = '2'.
        gt_main-appsta_txt = '2차결재대기'.
      ELSEIF gt_main-appsta = '3'.
        gt_main-appsta_txt = '3차결재대기'.
      ELSEIF gt_main-appsta = '4'.
        gt_main-appsta_txt = '4차결재대기'.
      ELSEIF gt_main-appsta = '5'.
        gt_main-appsta_txt = '결재완료(승인)'.
      ELSEIF gt_main-appsta = '6' OR gt_main-appsta = '06' .
        gt_main-appsta_txt = '결재완료(반려)'.
      ENDIF.

*** 첨부파일.
      IF gt_main-zobjrnr IS NOT INITIAL.
        gt_main-attach = icon_attachment.
      ENDIF.

      MODIFY gt_main.
      CLEAR gt_main.
    ENDLOOP.
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  CONSIST_CONTROL_10
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM consist_control_10 .

*--- Creating ALV grid instance
  PERFORM alv_grid_instance CHANGING g_alvgrid_10
                                     g_container_10.

*--- Preparing field catalog
  PERFORM prepare_field_catalog_10.

*--- Register events
  PERFORM register_events CHANGING g_alvgrid_10 g_event_handler_10.

*--- Exclude tool bar
  PERFORM exclude_tb_functions.

*--- Preparing layout
  PERFORM prepare_layout CHANGING gs_layout_10.

*--- Set variant
  PERFORM set_variant CHANGING gs_variant.

  PERFORM first_display TABLES gt_main
                         USING gt_fieldcat_10
                               gs_layout_10
                      CHANGING g_alvgrid_10.


ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  PREPARE_FIELD_CATALOG_10
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM prepare_field_catalog_10 .

  CLEAR: gt_fieldcat, gt_fieldcat.

  PERFORM fill_field_catalogs
         TABLES gt_fieldcat_10
          USING :

                  'S'  'FIELDNAME'    'ZSCRDNO',
                  ' '  'COLTEXT'      '품의서번호',
*                ' '  'EMPHASIZE'    'C410',
                  'E'  'OUTPUTLEN'    '20',

                  'S'  'FIELDNAME'    'DOCTY_TXT',
                  ' '  'COLTEXT'      '품의서종류',
*                  ' '  'CURRENCY'   'KRW',
                  'E'  'OUTPUTLEN'    '8',

                  'S'  'FIELDNAME'    'APPSTA_TXT',
                  ' '  'COLTEXT'      '진행상태',
*                  ' '  'CURRENCY'   'KRW',
                  'E'  'OUTPUTLEN'    '10',

                  'S'  'FIELDNAME'    'INITIATOR',
                  ' '  'COLTEXT'      '상신자',
*                  ' '  'CURRENCY'   'KRW',
                  'E'  'OUTPUTLEN'    '10',

                  'S'  'FIELDNAME'    'INIDAT',
                  ' '  'COLTEXT'      '상신일자',
*                  ' '  'CURRENCY'   'KRW',
                  'E'  'OUTPUTLEN'    '8',

                  'S'  'FIELDNAME'    'APPROVER1',
                  ' '  'COLTEXT'      '1차결재자',
*                  ' '  'CURRENCY'   'KRW',
                  'E'  'OUTPUTLEN'    '10',

                  'S'  'FIELDNAME'    'APDAT1',
                  ' '  'COLTEXT'      '1차결재일',
*                  ' '  'CURRENCY'   'KRW',
                  'E'  'OUTPUTLEN'    '8',

                  'S'  'FIELDNAME'    'APTIM1',
                  ' '  'COLTEXT'      '1차결재시간',
*                  ' '  'CURRENCY'   'KRW',
                  'E'  'OUTPUTLEN'    '10',

                  'S'  'FIELDNAME'    'APPROVER2',
                  ' '  'COLTEXT'      '2차결재자',
*                  ' '  'CURRENCY'   'KRW',
                  'E'  'OUTPUTLEN'    '10',

                  'S'  'FIELDNAME'    'APDAT2',
                  ' '  'COLTEXT'      '2차결재일',
*                  ' '  'CURRENCY'   'KRW',
                  'E'  'OUTPUTLEN'    '8',

                  'S'  'FIELDNAME'    'APTIM2',
                  ' '  'COLTEXT'      '2차결재시간',
*                  ' '  'CURRENCY'   'KRW',
                  'E'  'OUTPUTLEN'    '10',

                  'S'  'FIELDNAME'    'APPROVER3',
                  ' '  'COLTEXT'      '3차결재자',
*                  ' '  'CURRENCY'   'KRW',
                  'E'  'OUTPUTLEN'    '10',

                  'S'  'FIELDNAME'    'APDAT3',
                  ' '  'COLTEXT'      '3차결재일',
*                  ' '  'CURRENCY'   'KRW',
                  'E'  'OUTPUTLEN'    '8',

                  'S'  'FIELDNAME'    'APTIM3',
                  ' '  'COLTEXT'      '3차결재시간',
*                  ' '  'CURRENCY'   'KRW',
                  'E'  'OUTPUTLEN'    '10',

                  'S'  'FIELDNAME'    'APPROVER4',
                  ' '  'COLTEXT'      '4차결재자',
*                  ' '  'CURRENCY'   'KRW',
                  'E'  'OUTPUTLEN'    '10',

                  'S'  'FIELDNAME'    'APDAT4',
                  ' '  'COLTEXT'      '4차결재일',
*                  ' '  'CURRENCY'   'KRW',
                  'E'  'OUTPUTLEN'    '8',

                  'S'  'FIELDNAME'    'APTIM4',
                  ' '  'COLTEXT'      '4차결재시간',
*                  ' '  'CURRENCY'   'KRW',
                  'E'  'OUTPUTLEN'    '10',

                  'S'  'FIELDNAME'    'ATTACH',
                  ' '  'COLTEXT'      '첨부파일',
*                  ' '  'HOTSPOT'   'X',
                  ' '  'JUST'   'C',
                  'E'  'OUTPUTLEN'    '4'.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  DOUBLE_CLICK
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_E_ROW  text
*      -->P_E_COLUMN  text
*----------------------------------------------------------------------*
FORM double_click  USING    e_row
                            e_column.

  DATA: ls_object TYPE borident.

  CLEAR : gs_main.
  READ TABLE gt_main INDEX e_row INTO gs_main.
  CHECK sy-subrc  = 0.

  CASE e_column.
    WHEN 'ATTACH'.
      CHECK NOT gs_main-attach IS INITIAL.

      ls_object-objtype = 'ZMMSCRA'.
      ls_object-objkey  = gs_main-zobjrnr.

      CALL FUNCTION 'GOS_EXECUTE_SERVICE'
        EXPORTING
          ip_service   = 'VIEW_ATTA'
          is_object    = ls_object
          ip_no_commit = space
          ip_popup     = 'X'
          ip_rwmod     = 'E'.
    WHEN OTHERS.
  ENDCASE.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  RE_CONSIST_CONTROL
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM re_consist_control .

*--- Creating ALV grid instance
*  PERFORM alv_grid_instance CHANGING g_alvgrid
*                                     g_container.

*--- Preparing field catalog
  PERFORM prepare_field_catalog.

*--- Register events
*  PERFORM register_events CHANGING g_alvgrid g_event_handler.

*--- Exclude tool bar
  PERFORM exclude_tb_functions.

*--- Preparing layout
  PERFORM prepare_layout CHANGING gs_layout.

*--- Set variant
  PERFORM set_variant CHANGING gs_variant.

  PERFORM first_display TABLES gt_grid
                         USING gt_fieldcat
                               gs_layout
                      CHANGING g_alvgrid.


*--- Display ALV Grid
*  PERFORM first_display TABLES gt_300
*                         USING gt_fieldcat
*                               gs_layout
*                      CHANGING g_alvgrid.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  CONDITION_LIFNR
*&---------------------------------------------------------------------*
FORM condition_lifnr .

  DATA: BEGIN OF lt_temp OCCURS 0,
          zscrdno LIKE ztmm0268-zscrdno,
        END OF lt_temp.

  DATA: lv_tabix LIKE sy-tabix.

*-품의서 Item Table 에서 공급업체 정보 체크
  SELECT zscrdno
    INTO CORRESPONDING FIELDS OF TABLE lt_temp
    FROM ztmm0243
     FOR ALL ENTRIES IN gt_main
   WHERE lifnr IN so_lifnr
     AND zscrdno EQ gt_main-zscrdno.

  SORT lt_temp BY zscrdno.

  DELETE ADJACENT DUPLICATES FROM lt_temp COMPARING ALL FIELDS.

*-품의서 번호에 대한 공급업체 정보 없을 경우 삭제
  LOOP AT gt_main.
    lv_tabix = sy-tabix.

    READ TABLE lt_temp WITH KEY gt_main-zscrdno.

    IF sy-subrc <> 0.
      DELETE gt_main INDEX lv_tabix.
    ENDIF.
  ENDLOOP.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  GET_LONG_TEXT
*&---------------------------------------------------------------------*
FORM get_long_text USING p_zscrdno.

  DATA : lv_id_100 LIKE thead-tdid,
         lv_name   LIKE thead-tdname,
         lv_object LIKE thead-tdobject.

  CLEAR: gt_itftext_100[], gt_itftext_100.

*>> Object Name
  lv_name   = p_zscrdno.
  lv_object = 'ZMMTXT'.

*>> 텍스트 ID
  lv_id_100 = 'ZM21'.

  CALL FUNCTION 'READ_TEXT'
    EXPORTING
      id                      = lv_id_100
      language                = '3'
      name                    = lv_name
      object                  = lv_object
    TABLES
      lines                   = gt_itftext_100
    EXCEPTIONS
      id                      = 1
      language                = 2
      name                    = 3
      not_found               = 4
      object                  = 5
      reference_check         = 6
      wrong_access_to_archive = 7
      OTHERS                  = 8.

* 읽어온 long text를 edit container에 넣어준다.
  CALL FUNCTION 'CONVERT_ITF_TO_STREAM_TEXT'
    TABLES
      text_stream = gt_text_100
      itf_text    = gt_itftext_100.

ENDFORM.