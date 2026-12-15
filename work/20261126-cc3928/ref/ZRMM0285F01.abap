* 조회일 2026-11-27 srd-abap
*&---------------------------------------------------------------------*
*&  Include           ZRMM0621F01
*&---------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*&      Form  register_events
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM register_events USING p_dynnr
                     CHANGING p_alvgrid TYPE REF TO cl_gui_alv_grid.

* ENTER 칠때
  CALL METHOD p_alvgrid->register_edit_event
    EXPORTING
      i_event_id = cl_gui_alv_grid=>mc_evt_enter.

* 값이 변경됬을때
  CALL METHOD p_alvgrid->register_edit_event
    EXPORTING
      i_event_id = cl_gui_alv_grid=>mc_evt_modified.

*--- Register events on backend (ABAP Objects event handling)
*--- Creating an instance for event handler
*--- Registering an instance methods to handle AVL Grid events
  CASE p_dynnr.
    WHEN '100'.
      CREATE OBJECT g_event_handler_100.

      SET HANDLER g_event_handler_100->data_changed_finished_100
              FOR p_alvgrid.
      SET HANDLER g_event_handler_100->handle_user_command_100
              FOR p_alvgrid.
      SET HANDLER g_event_handler_100->handle_toolbar_100
              FOR p_alvgrid.
      SET HANDLER g_event_handler_100->handle_double_click
              FOR p_alvgrid.

    WHEN '200'.
      CREATE OBJECT g_event_handler_200.

      SET HANDLER g_event_handler_200->data_changed_finished_200
              FOR p_alvgrid.
      SET HANDLER g_event_handler_200->handle_user_command_200
              FOR p_alvgrid.
      SET HANDLER g_event_handler_200->handle_toolbar_200
              FOR p_alvgrid.
  ENDCASE.

ENDFORM.                    " register_events
*&---------------------------------------------------------------------*
*&      Form  user_command_part
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_E_UCOMM  text
*----------------------------------------------------------------------*
FORM user_command_part  TABLES  p_gt_itab
                         USING    p_dynnr
                                  p_e_ucomm.

  DATA : lt_rows  TYPE lvc_t_roid,
         ls_rows  TYPE lvc_s_roid,
         lv_secnt LIKE sy-loopc,
         lt_fidx  TYPE lvc_t_fidx,
         lv_tfill TYPE sy-tfill,
         lv_tabix LIKE sy-tabix.

  DATA: lv_selcount       TYPE sy-index,
        lv_txtselcount(3) TYPE c.

  DATA: result TYPE c.
  DATA: lv_ls_rows TYPE c.

  DATA: lv_line_cnt TYPE sy-index.

  UNASSIGN <alv_grid>.   "이전 로직에서 할당된 alv_grid를 Unassign-

*** 각 화면에 따른 alv_grid를 가져옴-
  CASE p_dynnr.
    WHEN '100'.
      ASSIGN g_alvgrid_100 TO <alv_grid>.

*** 각 화면에서 User action이 일어난 라인의 데이터를 읽어옴-
      IF <alv_grid> IS  NOT INITIAL.
        CLEAR: lt_rows, lt_rows[].
*  CALL METHOD <alv_grid>->get_selected_rows
*    IMPORTING
*      et_row_no = lt_rows[].
        CALL METHOD g_alvgrid_100->get_selected_rows
          IMPORTING
            et_row_no = lt_rows[].
      ENDIF.

*  CLEAR: lt_rows, lt_rows[].
*  CALL METHOD <alv_grid>->get_selected_rows
*    IMPORTING
*      et_row_no = lt_rows[].

*** User command-
      CASE p_e_ucomm.
          CLEAR: lt_temp, lt_temp[].
****************************************************************************
*     변경내용저장-
****************************************************************************
        WHEN 'GR_CREATE'.   "변경내용저장-
*          CLEAR gv_answer.
*
**** 선택한 라인이 없으면 lt_rows[]가 Blank 이므로 체크-
*          IF lt_rows[] IS INITIAL.
*            MESSAGE ID 'ZMMM'
*                    TYPE 'S'
*                    NUMBER '000'
*                    DISPLAY LIKE 'E' WITH '입고할 라인을 선택하세요'.
*          ELSE.
*
**** 선택한 라인의 데이터를 읽어옴-
*            LOOP AT lt_rows INTO ls_rows.
*              READ TABLE gt_main INDEX ls_rows-row_id.
*              IF gt_main IS NOT INITIAL.
*                MOVE-CORRESPONDING gt_main TO lt_temp.
*                APPEND lt_temp.
*              ENDIF.
*            ENDLOOP.
*
*            DESCRIBE TABLE lt_temp LINES lv_line_cnt.
*
*            IF lv_line_cnt GT 1.
*              MESSAGE ID 'ZMMM'
*                      TYPE 'S'
*                      NUMBER '000'
*                      DISPLAY LIKE 'E' WITH '하나의 라인만 선택하세요'.
*            ELSE.
**** U1 지역코드 추가로 Validation check 기능 삽입.
**            PERFORM validation_check USING gv_valid.
*
**            IF gv_valid EQ 'X'.
**              MESSAGE ID 'ZMMM'
**                      TYPE 'S'
**                      NUMBER '000'
**                      DISPLAY LIKE 'E' WITH '지원금 대상 지역코드가 아닙니다'.
**            ENDIF.
*
**** 메시지 표시 함수-
*              PERFORM confirm_message USING '확인을 누르면 입고를 실행합니다.'
*                                                    '실행 하시겠습니까?'
*                                                    '확인'
*                                            CHANGING gv_answer.
*              IF gv_answer = 'J'.
*
*                CLEAR: gv_eai_message, gv_eai_code, gv_lgort.
*
*                PERFORM execute_gr USING gv_eai_message.   "ztmm0164 테이블에 변경 내용으로 Modify 하고 결과 반환-
*              ELSEIF gv_answer = 'N'.
**          MESSAGE s000 WITH '작업을 취소하였습니다'.
*                MESSAGE ID 'ZMMM'
*                   TYPE 'S'
*                   NUMBER '000'
*                   DISPLAY LIKE 'S' WITH '작업을 취소하였습니다'.
*              ENDIF.
*
*              IF gv_eai_code = 'S'.
**          MESSAGE s000 WITH '변경 내용 저장을 성공적으로 완료하였습니다'.
*                CONCATENATE '입고에 성공했습니다' gv_eai_message INTO gv_eai_message.
*                CLEAR: gv_ebeln_ref.     "입고에 성공하면 REF PO번호 클리어.
*                MESSAGE ID 'ZMMM'
*                      TYPE 'S'
*                      NUMBER '000'
*                      DISPLAY LIKE 'S' WITH gv_eai_message.
**              LEAVE TO SCREEN 0.
*              ELSEIF result = 'N'.
**          MESSAGE e000 WITH '변경 내용 저장에 실패하였습니다'.
*                MESSAGE ID 'ZMMM'
*                      TYPE 'S'
*                      NUMBER '000'
*                      DISPLAY LIKE 'E' WITH '변경 내용 저장에 실패하였습니다'.
*              ENDIF.
*            ENDIF.
*          ENDIF.

        WHEN 'GR_CANCEL'.
*          CLEAR gv_answer.
*
**** 선택한 라인이 없으면 lt_rows[]가 Blank 이므로 체크-
*          IF lt_rows[] IS INITIAL.
*            MESSAGE ID 'ZMMM'
*                    TYPE 'S'
*                    NUMBER '000'
*                    DISPLAY LIKE 'E' WITH '입고할 라인을 선택하세요'.
*          ELSE.
*
**** 선택한 라인의 데이터를 읽어옴-
*            LOOP AT lt_rows INTO ls_rows.
*              READ TABLE gt_main INDEX ls_rows-row_id.
*              IF gt_main IS NOT INITIAL.
*                MOVE-CORRESPONDING gt_main TO lt_temp.
*                APPEND lt_temp.
*              ENDIF.
*            ENDLOOP.
*
*            DESCRIBE TABLE lt_temp LINES lv_line_cnt.
*
*            IF lv_line_cnt GT 1.
*              MESSAGE ID 'ZMMM'
*                      TYPE 'S'
*                      NUMBER '000'
*                      DISPLAY LIKE 'E' WITH '하나의 라인만 선택하세요'.
*            ELSE.
**** U1 지역코드 추가로 Validation check 기능 삽입.
**            PERFORM validation_check USING gv_valid.
*
**            IF gv_valid EQ 'X'.
**              MESSAGE ID 'ZMMM'
**                      TYPE 'S'
**                      NUMBER '000'
**                      DISPLAY LIKE 'E' WITH '지원금 대상 지역코드가 아닙니다'.
**            ENDIF.
*
**** 메시지 표시 함수-
*              PERFORM confirm_message USING '확인을 누르면 입고취소를 진행합니다.'
*                                                    '실행 하시겠습니까?'
*                                                    '확인'
*                                            CHANGING gv_answer.
*              IF gv_answer = 'J'.
*
*                CLEAR: gv_eai_message, gv_eai_code, gv_lgort.
*
*                PERFORM cancel_gr USING gv_eai_message.   "ztmm0164 테이블에 변경 내용으로 Modify 하고 결과 반환-
*              ELSEIF gv_answer = 'N'.
**          MESSAGE s000 WITH '작업을 취소하였습니다'.
*                MESSAGE ID 'ZMMM'
*                   TYPE 'S'
*                   NUMBER '000'
*                   DISPLAY LIKE 'S' WITH '작업을 취소하였습니다'.
*              ENDIF.
*
*              IF gv_eai_code = 'S'.
**          MESSAGE s000 WITH '변경 내용 저장을 성공적으로 완료하였습니다'.
*                CONCATENATE '입고에 성공했습니다' gv_eai_message INTO gv_eai_message.
*                CLEAR: gv_ebeln_ref.     "입고에 성공하면 REF PO번호 클리어.
*                MESSAGE ID 'ZMMM'
*                      TYPE 'S'
*                      NUMBER '000'
*                      DISPLAY LIKE 'S' WITH gv_eai_message.
**              LEAVE TO SCREEN 0.
*              ELSEIF result = 'N'.
**          MESSAGE e000 WITH '변경 내용 저장에 실패하였습니다'.
*                MESSAGE ID 'ZMMM'
*                      TYPE 'S'
*                      NUMBER '000'
*                      DISPLAY LIKE 'E' WITH '변경 내용 저장에 실패하였습니다'.
*              ENDIF.
*            ENDIF.
*          ENDIF.

        WHEN OTHERS.
*** do nothing.
      ENDCASE.

    WHEN '200'.
*** do nothing.
    WHEN OTHERS.
  ENDCASE.

  PERFORM select_data.

  gs_stable-row = 'X'.
  gs_stable-col = 'X'.

  CALL METHOD <alv_grid>->refresh_table_display
    EXPORTING
      i_soft_refresh = 'X'
      is_stable      = gs_stable     "현재 입력한 그대로 refresh
    EXCEPTIONS
      finished       = 1
      OTHERS         = 2.

ENDFORM.                    " user_command_part
*&---------------------------------------------------------------------*
*&      Form  confirm_message
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_0128   text
*      -->P_0129   text
*      -->P_0130   text
*      <--P_GV_ANSWER  text
*----------------------------------------------------------------------*
FORM confirm_message  USING    VALUE(p_text1)
                               VALUE(p_text2)
                               VALUE(p_titel)
                      CHANGING p_lv_answer.

  CALL FUNCTION 'POPUP_TO_CONFIRM_STEP'
    EXPORTING
      textline1 = p_text1
      textline2 = p_text2
      titel     = p_titel
    IMPORTING
      answer    = p_lv_answer.

ENDFORM.                    " confirm_message
*&---------------------------------------------------------------------*
*&      Form  data_changed_finished
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_E_MODIFIED  text
*      -->P_ET_GOOD_CELLS  text
*----------------------------------------------------------------------*
FORM data_changed_finished  TABLES   p_gt_itab
                            USING    p_dynnr
                                     p_e_modified
                                     p_et_good_cells TYPE lvc_t_modi.

  DATA : ls_mod_cells TYPE lvc_s_modi,
         lv_row_id    LIKE ls_mod_cells-row_id.

  DATA: lv_point(3) TYPE n,
        lv_indic(1) TYPE c.

  DATA: ls_main_tmp LIKE gt_main.
  DATA: lv_danga_sum LIKE ekpo-netpr.
  DATA: lv_danga_bf LIKE ekpo-netpr.


  CHECK p_e_modified = 'X'.

  CASE p_dynnr.
    WHEN '100'.
      ASSIGN g_alvgrid_100 TO <alv_grid>.

      LOOP AT p_et_good_cells INTO ls_mod_cells.
        READ TABLE p_gt_itab INDEX ls_mod_cells-row_id INTO gs_main.
        CASE ls_mod_cells-fieldname.     "셀의 필드명
          WHEN 'DANGA_0229'.
*           화면에서 입력한 값이 있을때
            IF NOT ls_mod_cells-value IS INITIAL.
*** 변경 전 단가에서 줄어들면 (-) 늘어나면 (+).
              READ TABLE gt_main_bak INDEX ls_mod_cells-row_id.
              lv_danga_bf = gt_main_bak-danga_0229.
              IF gs_main-danga_0229 GT lv_danga_bf.
                gs_main-danga_sum = gs_main-danga_sum + gs_main-danga_0229.
              ELSEIF gs_main-danga_0229 LT lv_danga_bf.
                gs_main-danga_sum = gs_main-danga_sum - gs_main-danga_0229.
              ENDIF.
              MODIFY gt_main FROM gs_main INDEX ls_mod_cells-row_id
                            TRANSPORTING danga_0229 danga_sum.
*              CLEAR: lv_point, lv_indic.
            ENDIF.

          WHEN 'DANGA_0230'.
*           화면에서 입력한 값이 있을때
            IF NOT ls_mod_cells-value IS INITIAL.
              gs_main-danga_sum = gs_main-danga_sum + gs_main-danga_0230.
              MODIFY gt_main FROM gs_main INDEX ls_mod_cells-row_id
                            TRANSPORTING danga_0230 danga_sum.
*              CLEAR: lv_point, lv_indic.
            ENDIF.

          WHEN 'DANGA_0231'.
*           화면에서 입력한 값이 있을때
            IF NOT ls_mod_cells-value IS INITIAL.
              gs_main-danga_sum = gs_main-danga_sum + gs_main-danga_0231.
              MODIFY gt_main FROM gs_main INDEX ls_mod_cells-row_id
                            TRANSPORTING danga_0231 danga_sum.
*              CLEAR: lv_point, lv_indic.
            ENDIF.

          WHEN 'DANGA_0232'.
*           화면에서 입력한 값이 있을때
            IF NOT ls_mod_cells-value IS INITIAL.
              gs_main-danga_sum = gs_main-danga_sum + gs_main-danga_0232.
              MODIFY gt_main FROM gs_main INDEX ls_mod_cells-row_id
                            TRANSPORTING danga_0232 danga_sum.
*              CLEAR: lv_point, lv_indic.
            ENDIF.

          WHEN 'DANGA_0233'.
*           화면에서 입력한 값이 있을때
            IF NOT ls_mod_cells-value IS INITIAL.
              gs_main-danga_sum = gs_main-danga_sum + gs_main-danga_0233.
              MODIFY gt_main FROM gs_main INDEX ls_mod_cells-row_id
                            TRANSPORTING danga_0233 danga_sum.
*              CLEAR: lv_point, lv_indic.
            ENDIF.

          WHEN 'DANGA_0166'.
*           화면에서 입력한 값이 있을때
            IF NOT ls_mod_cells-value IS INITIAL.
              gs_main-danga_sum = gs_main-danga_sum + gs_main-danga_0166.
              MODIFY gt_main FROM gs_main INDEX ls_mod_cells-row_id
                            TRANSPORTING danga_0166 danga_sum.
*              CLEAR: lv_point, lv_indic.
            ENDIF.

          WHEN OTHERS.
*
        ENDCASE.
        CLEAR ls_mod_cells.
      ENDLOOP.
    WHEN OTHERS.

  ENDCASE.
*
*  CALL METHOD cl_gui_cfw=>set_new_ok_code
*    EXPORTING
*      new_code = gv_comm.
*
  gs_stable-row = 'X'.
  gs_stable-col = 'X'.

  CALL METHOD <alv_grid>->refresh_table_display
    EXPORTING
      i_soft_refresh = 'X'
      is_stable      = gs_stable     "현재 입력한 그대로 refresh
    EXCEPTIONS
      finished       = 1
      OTHERS         = 2.

ENDFORM.                    " data_changed_finished

*&---------------------------------------------------------------------*
*&      Form  exclude_tb_functions
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_0316   text
*      -->P_0317   text
*      -->P_0318   text
*      -->P_0319   text
*      -->P_0320   text
*      -->P_0321   text
*      -->P_0322   text
*      -->P_0323   text
*      -->P_0324   text
*      -->P_0325   text
*      -->P_0326   text
*----------------------------------------------------------------------*
FORM exclude_tb_functions  USING p_dynnr
                                 refresh
                                 check
                                 cut
                                 copy
                                 paste
                                 paste_and_new_row
                                 undo
                                 copy_row
                                 insert_row
                                 append_row
                                 delete_row.
*-- 화면

*-- MENU
* 1 = REFRESH, 2 = CHECK, 3 = CUT, 4 = COPY
* 5 = PASTE, 6 = PASTE AND NEW ROW, 7 = UNDO, 8 = APPEND LOW,
* 9 = INSERT ROW, 10 = DELETE ROW, 11 = COPY ROW

*  CLEAR: gt_exclude, gt_exclude[].
*
*  IF refresh EQ 'X'. "REFRESH
*    gs_exclude = cl_gui_alv_grid=>mc_fc_refresh.
*    APPEND gs_exclude TO gt_exclude.
*  ENDIF.
*
*  IF check EQ 'X'. "CHECK
*    gs_exclude = cl_gui_alv_grid=>mc_fc_check.
*    APPEND gs_exclude TO gt_exclude.
*  ENDIF.
*
*  IF cut EQ 'X'. "CUT
*    gs_exclude = cl_gui_alv_grid=>mc_fc_loc_cut.
*    APPEND gs_exclude TO gt_exclude.
*  ENDIF.
*
*  IF copy EQ 'X'. "COPY
*    gs_exclude = cl_gui_alv_grid=>mc_fc_loc_copy.
*    APPEND gs_exclude TO gt_exclude.
*  ENDIF.
*
*  IF paste EQ 'X'. "PASTE
*    gs_exclude = cl_gui_alv_grid=>mc_fc_loc_paste.
*    APPEND gs_exclude TO gt_exclude.
*  ENDIF.
*
*  IF paste_and_new_row EQ 'X'. "PASTE AND NEW ROW
*    gs_exclude = cl_gui_alv_grid=>mc_fc_loc_paste_new_row.
*    APPEND gs_exclude TO gt_exclude.
*  ENDIF.
*
*  IF undo EQ 'X'. "UNDO
*    gs_exclude = cl_gui_alv_grid=>mc_fc_loc_undo.
*    APPEND gs_exclude TO gt_exclude.
*  ENDIF.
*
*  IF copy_row EQ 'X'. "COPY ROW
*    gs_exclude = cl_gui_alv_grid=>mc_fc_loc_copy_row.
*    APPEND gs_exclude TO gt_exclude.
*  ENDIF.
*
*  IF insert_row EQ 'X'. "INSERT ROW
*    gs_exclude = cl_gui_alv_grid=>mc_fc_loc_insert_row.
*    APPEND gs_exclude TO gt_exclude.
*  ENDIF.
*
*  IF append_row EQ 'X'. "APPEND ROW
*    gs_exclude = cl_gui_alv_grid=>mc_fc_loc_append_row.
*    APPEND gs_exclude TO gt_exclude.
*  ENDIF.
*
*  IF delete_row EQ 'X'. "DELETE ROW
*    gs_exclude = cl_gui_alv_grid=>mc_fc_loc_delete_row.
*    APPEND gs_exclude TO gt_exclude.
*  ENDIF.

*  ENDCASE.
ENDFORM.                    " exclude_tb_functions
*&---------------------------------------------------------------------*
*&      Form  first_display
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      <--P_G_ALVGRID_101_A  text
*----------------------------------------------------------------------*
FORM first_display  TABLES p_gt_itab
                  CHANGING p_alvgrid TYPE REF TO cl_gui_alv_grid.
  DATA: lt_variant  TYPE disvariant.

  lt_variant-report = sy-repid.
  lt_variant-username = sy-uname.

  CASE sy-dynnr.
    WHEN 100.
      CALL METHOD p_alvgrid->set_table_for_first_display
        EXPORTING
          is_variant                    = lt_variant
          i_save                        = 'A'
          is_layout                     = gs_layout
          it_toolbar_excluding          = gt_exclude_100
        CHANGING
          it_outtab                     = gt_main[]
          it_sort                       = gt_sort
          it_fieldcatalog               = gt_fieldcat_100
        EXCEPTIONS
          invalid_parameter_combination = 1
          program_error                 = 2
          too_many_lines                = 3
          OTHERS                        = 4.

    WHEN 200.
      CALL METHOD p_alvgrid->set_table_for_first_display
        EXPORTING
          is_variant                    = lt_variant
          i_save                        = 'A'
          is_layout                     = gs_layout
          it_toolbar_excluding          = gt_exclude_200
        CHANGING
          it_outtab                     = gt_list[]
          it_sort                       = gt_sort
          it_fieldcatalog               = gt_fieldcat_200
        EXCEPTIONS
          invalid_parameter_combination = 1
          program_error                 = 2
          too_many_lines                = 3
          OTHERS                        = 4.
  ENDCASE.

ENDFORM.                    " first_display
*&---------------------------------------------------------------------*
*&      Form  create_cust_container
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      <--P_G_CONTAINER_101_A  text
*      <--P_G_CUSTOM_CONTROL_NAME_101_A  text
*----------------------------------------------------------------------*
FORM create_cust_container  CHANGING p_container
                                     TYPE REF TO cl_gui_custom_container
                                     p_control_name TYPE scrfname.
  CREATE OBJECT p_container
    EXPORTING
      container_name = p_control_name.

ENDFORM.                    " create_cust_container
*&---------------------------------------------------------------------*
*&      Form  ALV_grid_instance
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      <--P_G_ALVGRID_101_A  text
*      <--P_G_CONTAINER_101_A  text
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

ENDFORM.                    " ALV_grid_instance
*&---------------------------------------------------------------------*
*&      Form  refresh_table_display
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      <--P_G_ALVGRID_101_A  text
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

ENDFORM.                    " refresh_table_display


*&---------------------------------------------------------------------*
*&      Form  consist_control_100
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM consist_control_100.
*--- Creating ALV grid instance
  PERFORM alv_grid_instance CHANGING g_alvgrid_100
                                     g_container_100.

*--- Preparing field catalog
  PERFORM prepare_field_catalog USING '100'
                                CHANGING gt_fieldcat_100.

  PERFORM set_cell_attribute_100 TABLES gt_main.

*--- Register events / Exclude tool bar
*--- Preparing layout / Display ALV Grid
  PERFORM register_events USING '100'
                          CHANGING g_alvgrid_100.

*  PERFORM exclude_tb_functions USING '100'
*                                     'X' 'X' 'X' 'X'
*                                     'X' 'X' 'X' 'X'
*                                     'X' ' ' ' '.

**--Preparing toolbar part setting
  PERFORM toolbar_part USING 'GT_EXCLUDE_100'.    " Tool Bar

**--sort
  PERFORM build_sort_field USING '100'
                         CHANGING gt_sort.

  PERFORM prepare_layout USING '100'
                         CHANGING gs_layout.

  PERFORM first_display TABLES gt_100
                        CHANGING g_alvgrid_100.

ENDFORM.                    " consist_control_100.
*&---------------------------------------------------------------------*
*&      Form  consist_control_104
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM consist_control_200.
*--- Creating ALV grid instance
  PERFORM alv_grid_instance CHANGING g_alvgrid_200
                                     g_container_200.

*--- Preparing field catalog
  PERFORM prepare_field_catalog USING '200'
                                CHANGING gt_fieldcat_200.

  PERFORM set_cell_attribute_200 TABLES gt_200.

*--- Register events / Exclude tool bar
*--- Preparing layout / Display ALV Grid
  PERFORM register_events USING '200'
                          CHANGING g_alvgrid_200.

*  PERFORM exclude_tb_functions USING '200'
*                                     'X' 'X' 'X' 'X'
*                                     'X' 'X' 'X' 'X'
*                                     'X' ' ' ' '.

**--Preparing toolbar part setting
  PERFORM toolbar_part USING 'GT_EXCLUDE_200'.    " Tool Bar

**--sort
  PERFORM build_sort_field USING '200'
                         CHANGING gt_sort.

  PERFORM prepare_layout USING '200'
                         CHANGING gs_layout.

  PERFORM first_display TABLES gt_200
                        CHANGING g_alvgrid_200.

ENDFORM.                    " consist_control_105
*&---------------------------------------------------------------------*
*&      Form  set_cell_attribute
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM set_cell_attribute_100 TABLES p_gt_itab.
*& 각 Cell의 특성 제어

  DATA : lt_celltab    TYPE lvc_t_styl,
         lt_cellcolors TYPE lvc_t_scol,
         lv_index      TYPE i,
         ls_main       LIKE gt_main.

  LOOP AT p_gt_itab INTO ls_main.

    CLEAR: lt_celltab, lt_celltab[],
           lt_cellcolors, lt_cellcolors[].
    lv_index = sy-tabix.

*    IF ls_mas-zwerks IS INITIAL.
    PERFORM mod_cell_style CHANGING lt_celltab
                                    gt_fieldcat_100.
*
*    ENDIF.

    CLEAR: ls_main-celltab[], ls_main-cellcolors[].
    ls_main-celltab = lt_celltab.
    ls_main-cellcolors = lt_cellcolors.

    MODIFY p_gt_itab FROM ls_main INDEX lv_index.

    CLEAR ls_main.
  ENDLOOP.

ENDFORM.                    " set_cell_attribute
*&---------------------------------------------------------------------*
*&      Form  set_cell_attribute
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM set_cell_attribute_200 TABLES p_gt_itab.
*& 각 Cell의 특성 제어

  DATA : lt_celltab    TYPE lvc_t_styl,
         lt_cellcolors TYPE lvc_t_scol,
         lv_index      TYPE i,
         ls_view       LIKE gt_list.

  LOOP AT p_gt_itab INTO ls_view.

    CLEAR: lt_celltab, lt_celltab[],
           lt_cellcolors, lt_cellcolors[].
    lv_index = sy-tabix.

*    IF ls_view-zwerks IS INITIAL.
    PERFORM mod_cell_style CHANGING lt_celltab
                                    gt_fieldcat_200.

*    ENDIF.

    CLEAR: ls_view-celltab[], ls_view-cellcolors[].
    ls_view-celltab = lt_celltab.
    ls_view-cellcolors = lt_cellcolors.

    MODIFY p_gt_itab FROM ls_view INDEX lv_index.

    CLEAR ls_view.
  ENDLOOP.

ENDFORM.                    " set_cell_attribute
*&---------------------------------------------------------------------*
*&      Form  mod_cell_style
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      <--P_LT_CELLTAB  text
*----------------------------------------------------------------------*
FORM mod_cell_style  CHANGING p_lt_celltab TYPE lvc_t_styl
                              p_fieldcat TYPE lvc_t_fcat.

  DATA : ls_celltab  TYPE lvc_s_styl,
         lv_mode     TYPE raw4,
         ls_fieldcat TYPE lvc_s_fcat.

  LOOP AT p_fieldcat INTO ls_fieldcat.
    CLEAR ls_celltab.
    CHECK: ls_fieldcat-fieldname NE 'ZEVALNO',
           ls_fieldcat-fieldname NE 'ZCONTNO',
           ls_fieldcat-fieldname NE 'ZCONTNM',
           ls_fieldcat-fieldname NE 'LIFNR',
           ls_fieldcat-fieldname NE 'NAME1',
           ls_fieldcat-fieldname NE 'ZCONTDT',
           ls_fieldcat-fieldname NE 'ZCONTPE_NM',
           ls_fieldcat-fieldname NE 'ZEVAL_DEA',
           ls_fieldcat-fieldname NE 'ZEVAL_SER',
           ls_fieldcat-fieldname NE 'ZEVAL_INJ',
           ls_fieldcat-fieldname NE 'ZEVAL_WAR',
           ls_fieldcat-fieldname NE 'ZEVAL_IND',
           ls_fieldcat-fieldname NE 'ZEVALFDT',
           ls_fieldcat-fieldname NE 'ZEVALPT',
           ls_fieldcat-fieldname NE 'ZEVALST_NM',
           ls_fieldcat-fieldname NE 'ZCONSCOMP',
           ls_fieldcat-fieldname NE 'ZCONSTDT'.
    ls_celltab-fieldname = ls_fieldcat-fieldname.
    ls_celltab-style = cl_gui_alv_grid=>mc_style_enabled.

    INSERT ls_celltab INTO TABLE p_lt_celltab.
  ENDLOOP.
ENDFORM.                    " mod_cell_style


*&---------------------------------------------------------------------*
*&      Form  DISPLAY_MSG
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_2130   text
*      -->P_LV_TEXT  text
*----------------------------------------------------------------------*
FORM display_msg  USING    p_msg_type
                           p_msg_text.
  DATA lv_msg_title TYPE string.

  IF p_msg_type EQ 'E'.
    lv_msg_title = '오류'.
  ELSEIF p_msg_type EQ 'I'.
    lv_msg_title = '정보'.
  ELSEIF p_msg_type EQ 'W'.
    lv_msg_title = '경고'.
  ELSE.
    lv_msg_title = '성공'.
  ENDIF.

  CALL FUNCTION 'WS_MSG'
    EXPORTING
      msg_type = p_msg_type
      text     = p_msg_text
      titl     = lv_msg_title.

ENDFORM.                    " DISPLAY_MSG

*&---------------------------------------------------------------------*
*&      Form  SELECT_DATA
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM select_data.

  DATA: lt_temp1 LIKE gt_main OCCURS 0 WITH HEADER LINE.
  DATA: lt_temp2 LIKE gt_main OCCURS 0 WITH HEADER LINE.
  DATA: lt_temp_ver LIKE gt_main OCCURS 0 WITH HEADER LINE.
  DATA: ls_temp LIKE gt_main.
*  DATA: lv_eqcar LIKE gt_main-eqcar.
*  DATA: lv_coown LIKE gt_main-coown.
  DATA: lv_tabix LIKE sy-tabix.
  DATA: lv_konnr LIKE ekab-konnr.
  DATA: lv_ktpnr LIKE ekab-ktpnr.

  DATA: lv_danga_bf LIKE ztmm0015-danga.
  DATA: lv_dmbtr LIKE ekbe-dmbtr.

  DATA: lv_contkey LIKE ztmm0228-contkey.
  DATA: lv_where TYPE string.

*** U1. 지역코드 추가.
*** 실적 Select 후, 지원금 존재하지 않으면 대상 삭제.
*** IF, 가져온 지원금 내역에 지역코드 존재하면, 지역코드 불일치 대상도 삭제.
  DATA: lv_region LIKE ztmm0017-region.
*** 고철 업체관리 마스터 상 지역코드.
  DATA: lv_zcode LIKE ztmm0219-zcode1.

*** 차후전표 생성 여부.
  DATA: lv_belnr_chk(1) TYPE c.

  DATA: lv_netpr LIKE ekpo-netpr.

*** 통합단가 프로그램에서 넘어온 경우 조회조건 설정.
  IF pa_link EQ 'X'.
    IF pa_budat IS NOT INITIAL.
      LOOP AT so_budat.
        so_budat-low = so_budat-low.
        so_budat-high = pa_budat.  "이전 프로그램에서 넘어온 값.
        so_budat-sign = 'I'.
        so_budat-option = 'BT'.

        MODIFY so_budat.
      ENDLOOP.
    ENDIF.
  ENDIF.
*** 통합단가 프로그램에서 넘어온 경우 조회조건 설정.


  IF ra1 = 'X'.
  ELSEIF ra2 = 'X'.
    CONCATENATE 'ztmm0228~contkey' ' EQ ' ' '''' ' INTO lv_where.
  ELSEIF ra3 = 'X'.
    CONCATENATE 'ztmm0228~contkey' ' NE ' ' '''' ' INTO lv_where.
  ENDIF.





  IF  pa_all = 'X'.   "전체입고분 조회

    SELECT ztmm0017~*, ztmm0228~contkey
    FROM ztmm0017 INNER JOIN ztmm0228
                          ON ztmm0017~zgno = ztmm0228~zgno
    INTO CORRESPONDING FIELDS OF TABLE @gt_main
    WHERE ztmm0017~budat IN @so_budat
      AND ztmm0017~lifnr IN @so_lifnr
      AND ztmm0017~werks IN @so_werks
      AND ztmm0017~zgno  IN @so_zgno
      AND (lv_where).


  ELSEIF  pa_scex = 'X'.   ""스크랩샵입고분제외(= 기존입고방식만 조회)

    SELECT ztmm0017~*, ztmm0228~contkey
    FROM ztmm0017 INNER JOIN ztmm0228
                          ON ztmm0017~zgno = ztmm0228~zgno
    INTO CORRESPONDING FIELDS OF TABLE @gt_main
    WHERE ztmm0017~budat IN @so_budat
      AND ztmm0017~lifnr IN @so_lifnr
      AND ztmm0017~werks IN @so_werks
      AND ztmm0017~zgno  IN @so_zgno
     AND ztmm0228~zflag_sc = ''                  "기존로직입고분
      AND (lv_where).

  ELSE.

    IF pa_sccom = 'X '.  "스크랩샵입고분(Olny)
      SELECT ztmm0017~*, ztmm0228~contkey
      FROM ztmm0017 INNER JOIN ztmm0228
                            ON ztmm0017~zgno = ztmm0228~zgno
      INTO CORRESPONDING FIELDS OF TABLE @gt_main
      WHERE ztmm0017~budat IN @so_budat
        AND ztmm0017~lifnr IN @so_lifnr
        AND ztmm0017~werks IN @so_werks
        AND ztmm0017~zgno  IN @so_zgno
        AND ztmm0228~zflag_sc = 'X'               "스크랩샵입고분만
        AND (lv_where).
***    ELSE.  "기존로직(스크랩샵외 입고분.제외)
***      SELECT ztmm0017~*, ztmm0228~contkey
***      FROM ztmm0017 INNER JOIN ztmm0228
***                            ON ztmm0017~zgno = ztmm0228~zgno
***      INTO CORRESPONDING FIELDS OF TABLE @gt_main
***      WHERE ztmm0017~budat IN @so_budat
***        AND ztmm0017~lifnr IN @so_lifnr
***        AND ztmm0017~werks IN @so_werks
***        AND ztmm0017~zgno  IN @so_zgno
***       AND ztmm0228~zflag_sc = ''                  "기존로직입고분
***        AND (lv_where).
    ENDIF.

  ENDIF.






  IF gt_main[] IS INITIAL.
    gv_empty = 'X'.
  ENDIF.

  LOOP AT gt_main.

    CASE gt_main-region.
      WHEN '01'.
        gt_main-region_txt = '서울'.
      WHEN '02'.
        gt_main-region_txt = '부산'.
      WHEN '03'.
        gt_main-region_txt = '대구'.
      WHEN '04'.
        gt_main-region_txt = '인천'.
      WHEN '05'.
        gt_main-region_txt = '광주'.
      WHEN '06'.
        gt_main-region_txt = '대전'.
      WHEN '07'.
        gt_main-region_txt = '울산'.
      WHEN '08'.
        gt_main-region_txt = '경기'.
      WHEN '09'.
        gt_main-region_txt = '강원'.
      WHEN '10'.
        gt_main-region_txt = '충북'.
      WHEN '11'.
        gt_main-region_txt = '충남'.
      WHEN '12'.
        gt_main-region_txt = '전북'.
      WHEN '13'.
        gt_main-region_txt = '전남'.
      WHEN '14'.
        gt_main-region_txt = '경북'.
      WHEN '15'.
        gt_main-region_txt = '경남'.
      WHEN '16'.
        gt_main-region_txt = '제주'.
      WHEN '17'.
        gt_main-region_txt = '평남'.
      WHEN '18'.
        gt_main-region_txt = '평북'.
      WHEN '19'.
        gt_main-region_txt = '함남'.
      WHEN '20'.
        gt_main-region_txt = '함북'.
      WHEN '21'.
        gt_main-region_txt = '황해'.
      WHEN OTHERS.
    ENDCASE.

    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        input  = gt_main-lifnr2
      IMPORTING
        output = gt_main-lifnr2.

*** 실공급업체 이름.
    SELECT SINGLE name1
    FROM lfa1
    INTO gt_main-name2
    WHERE lifnr EQ gt_main-lifnr2.

    IF gt_main-lifnr2 = '0000109529'.
      gt_main-name2 = '(구)하나건철'.
    ENDIF.

*** 공급업체명.
    SELECT SINGLE name1
    FROM lfa1
    INTO gt_main-name1
    WHERE lifnr EQ gt_main-lifnr.

*** 판정등급코드명.
    SELECT SINGLE btext AS zlevel_txt
    FROM ztmm0014
    INTO gt_main-zlevel_txt
    WHERE zlevel EQ gt_main-zlevel
         AND matnr EQ gt_main-matnr.

*** 검수등급코드명.
    SELECT SINGLE btext AS ztype_txt
    FROM ztmm0014
    INTO gt_main-ztype_txt
    WHERE zlevel EQ gt_main-ztype
         AND matnr EQ gt_main-matnr.

*** 계약 번호.
    SELECT SINGLE ebeln_cont ebelp_cont zexflag
    FROM ztmm0228
    INTO (gt_main-ebeln_cont, gt_main-ebelp_cont, gt_main-zexflag)
    WHERE zgno EQ gt_main-zgno.

********************************************************
*** 기본 단가 Select.
********************************************************
*** 기본 단가는 무조건 검수등급의 단가.
*    IF gt_main-ebeln_cont IS NOT INITIAL.   "계약번호 있으면 계약단가.
*      SELECT SINGLE netpr
*      FROM ztmm0221
*      INTO gt_main-netpr
*      WHERE ebeln EQ gt_main-ebeln_cont
*          AND ebelp EQ gt_main-ebelp_cont.
**      ELSE.   "계약 아닌 단가는 단가 테이블에서 Select.
*    ELSE.
*** 예외처리 경우 고려.
*** 예외처리 했으면 검수등급이 아닌 판정등급으로 단가 Select.
*** DSME 고철 단가 반영.
    IF gt_main-zexflag IS INITIAL.
      SELECT SINGLE danga AS netpr
      FROM ztmm0015
      INTO gt_main-netpr
      WHERE werks EQ gt_main-werks
          AND matnr EQ gt_main-matnr
          AND zlevel EQ gt_main-ztype
          AND lvorm EQ ''
          AND datab LE gt_main-budat
          AND datai GE gt_main-budat.
    ELSE.   "예외처리 했음.
      SELECT SINGLE danga AS netpr
      FROM ztmm0015
      INTO gt_main-netpr
      WHERE werks EQ gt_main-werks
          AND matnr EQ gt_main-matnr
          AND zlevel EQ gt_main-zlevel
          AND lvorm EQ ''
          AND datab LE gt_main-budat
          AND datai GE gt_main-budat.
    ENDIF.
*    ENDIF.

*** 계약 단가
    SELECT SINGLE netpr
    FROM ztmm0221
    INTO gt_main-danga_con
    WHERE ebeln EQ gt_main-ebeln_cont
        AND ebelp EQ gt_main-ebelp_cont.

*    IF gt_main-ebeln_cont IS NOT INITIAL.
*      gt_main-danga_con = gt_main-netpr.
*    ENDIF.

**** 검수등급의 단가 구해서 계약 단가와의 차이.
*    SELECT SINGLE danga
*    FROM ztmm0015
*    INTO lv_danga_bf
*    WHERE werks EQ gt_main-werks
*        AND matnr EQ gt_main-matnr
*        AND zlevel EQ gt_main-ztype
*        AND lvorm EQ ''
*           AND datab LE gt_main-budat
*           AND datai GE gt_main-budat.

*** 계약단가가 있는 경우에만 계약 - 기본단가 계산.
    IF gt_main-danga_con IS NOT INITIAL.
      gt_main-danga_con_cal = gt_main-danga_con - gt_main-netpr.
    ENDIF.

********************************************************
*** 각 지원금 대상 판별 및 Select.
********************************************************
*** 통합추가단가(Flexible) Select Logic.

    IF gt_main-contkey IS INITIAL.
      IF gt_main-zflag_sc NE 'X'.            "240109_추가단가는 스크랩샵아닌것만 처리
        PERFORM get_flexible_extra CHANGING gt_main-danga_a01
                                      gt_main-danga_a02 gt_main-danga_a03
                                      gt_main-danga_a04 gt_main-danga_a05
                                      gt_main-danga_a06 gt_main-danga_a07
                                      gt_main-danga_a08 gt_main-danga_a09
                                      gt_main-danga_a10 gt_main-danga_a11
                                      gt_main-danga_a12 gt_main-danga_a13
                                      gt_main-danga_a14 gt_main-danga_a15              "200611_품질단가
                                      gt_main-danga_a16
                                      gt_main-netpr.
      ENDIF.
    ENDIF.
*** 등급비율입고.
    PERFORM get_incentive_0229 CHANGING gt_main-danga_0229.

*** 평균물량유지.
    PERFORM get_incentive_0230 CHANGING gt_main-danga_0230.

*** 품질보증달성.
*** 품질보증달성은 퇴송여부가 Y면 무조건 지원금 X.
    IF gt_main-rtfg NE 'Y'.
      PERFORM get_incentive_0231 CHANGING gt_main-danga_0231.
    ENDIF.

*** 하치장지원.
    PERFORM get_incentive_0232 CHANGING gt_main-danga_0232.

*** 기간목표달성.
    PERFORM get_incentive_0233 CHANGING gt_main-danga_0233.

*** 원거리할증.
    PERFORM get_incentive_0166 CHANGING gt_main-danga_0166.

*** 수량인센티브..
    PERFORM get_incentive_0234 CHANGING gt_main-danga_0234.

*** 금융지원비.=>명칭변경:기간목표3
    PERFORM get_incentive_0235 CHANGING gt_main-danga_0235.

*** 수량 인센티브 추정. -> 일일 수량인센티브.
    PERFORM get_incentive_0236 CHANGING gt_main-danga_0236.

*** U3 DSME 단가 select.
    PERFORM get_incentive_0241 CHANGING gt_main-danga_dsme.

**** 상생지원금 단가 Select
    CLEAR: gt_main-danga_win.
    SELECT SINGLE danga_win
      FROM ztmm0239
      INTO gt_main-danga_win
     WHERE zgno = gt_main-zgno.

*** 입고시 수기 입력 단가 Select.
    PERFORM danga_manual CHANGING gt_main-danga_a01 gt_main-danga_a02
                                  gt_main-danga_a03 gt_main-danga_a04
                                  gt_main-danga_a05 gt_main-danga_a06
                                  gt_main-danga_a07 gt_main-danga_a08
                                  gt_main-danga_a09 gt_main-danga_a10
                                  gt_main-danga_a11 gt_main-danga_a12
                                  gt_main-danga_a13 gt_main-danga_a14
                                  gt_main-danga_a15 gt_main-danga_a16.

*** U2. 지원금 계산이 완료되면 각 지원금 별로 금액을 계산.
    IF gt_main-danga_0229 IS NOT INITIAL.
      gt_main-dmbtr_0229 = gt_main-danga_0229 * gt_main-menge.
    ENDIF.
    IF gt_main-danga_0230 IS NOT INITIAL.
      gt_main-dmbtr_0230 = gt_main-danga_0230 * gt_main-menge.
    ENDIF.
    IF gt_main-danga_0231 IS NOT INITIAL.
      gt_main-dmbtr_0231 = gt_main-danga_0231 * gt_main-menge.
    ENDIF.
    IF gt_main-danga_0232 IS NOT INITIAL.
      gt_main-dmbtr_0232 = gt_main-danga_0232 * gt_main-menge.
    ENDIF.
    IF gt_main-danga_0233 IS NOT INITIAL.
      gt_main-dmbtr_0233 = gt_main-danga_0233 * gt_main-menge.
    ENDIF.
    IF gt_main-danga_0166 IS NOT INITIAL.
      gt_main-dmbtr_0166 = gt_main-danga_0166 * gt_main-menge.
    ENDIF.
    IF gt_main-danga_0234 IS NOT INITIAL.
      gt_main-dmbtr_0234 = gt_main-danga_0234 * gt_main-menge.
    ENDIF.
    IF gt_main-danga_0235 IS NOT INITIAL.
      gt_main-dmbtr_0235 = gt_main-danga_0235 * gt_main-menge.
    ENDIF.
    IF gt_main-danga_0236 IS NOT INITIAL.
      gt_main-dmbtr_0236 = gt_main-danga_0236 * gt_main-menge.
    ENDIF.
*** U3. DSME 고철
    IF gt_main-danga_dsme IS NOT INITIAL.
      gt_main-dmbtr_dsme = gt_main-danga_dsme * gt_main-menge.
    ENDIF.
*** U9. 통합단가관리 적용.
    IF gt_main-danga_a01 IS NOT INITIAL.
      gt_main-dmbtr_a01 = gt_main-danga_a01 * gt_main-menge.
    ENDIF.
    IF gt_main-danga_a02 IS NOT INITIAL.
      gt_main-dmbtr_a02 = gt_main-danga_a02 * gt_main-menge.
    ENDIF.
    IF gt_main-danga_a03 IS NOT INITIAL.
      gt_main-dmbtr_a03 = gt_main-danga_a03 * gt_main-menge.
    ENDIF.
    IF gt_main-danga_a04 IS NOT INITIAL.
      gt_main-dmbtr_a04 = gt_main-danga_a04 * gt_main-menge.
    ENDIF.
    IF gt_main-danga_a05 IS NOT INITIAL.
      gt_main-dmbtr_a05 = gt_main-danga_a05 * gt_main-menge.
    ENDIF.
    IF gt_main-danga_a06 IS NOT INITIAL.
      gt_main-dmbtr_a06 = gt_main-danga_a06 * gt_main-menge.
    ENDIF.
    IF gt_main-danga_a07 IS NOT INITIAL.
      gt_main-dmbtr_a07 = gt_main-danga_a07 * gt_main-menge.
    ENDIF.
    IF gt_main-danga_a08 IS NOT INITIAL.
      gt_main-dmbtr_a08 = gt_main-danga_a08 * gt_main-menge.
    ENDIF.
    IF gt_main-danga_a09 IS NOT INITIAL.
      gt_main-dmbtr_a09 = gt_main-danga_a09 * gt_main-menge.
    ENDIF.
    IF gt_main-danga_a10 IS NOT INITIAL.
      gt_main-dmbtr_a10 = gt_main-danga_a10 * gt_main-menge.
    ENDIF.
    IF gt_main-danga_a11 IS NOT INITIAL.
      gt_main-dmbtr_a11 = gt_main-danga_a11 * gt_main-menge.
    ENDIF.
    IF gt_main-danga_a12 IS NOT INITIAL.
      gt_main-dmbtr_a12 = gt_main-danga_a12 * gt_main-menge.
    ENDIF.
    IF gt_main-danga_a13 IS NOT INITIAL.
      gt_main-dmbtr_a13 = gt_main-danga_a13 * gt_main-menge.
    ENDIF.
    IF gt_main-danga_a14 IS NOT INITIAL.                                           "품질단가
      gt_main-dmbtr_a14 = gt_main-danga_a14 * gt_main-menge.
    ENDIF.
    IF gt_main-danga_a15 IS NOT INITIAL.                                           "계약구매(조건)
      gt_main-dmbtr_a15 = gt_main-danga_a15 * gt_main-menge.
    ENDIF.
    IF gt_main-danga_a16 IS NOT INITIAL.
      gt_main-dmbtr_a16 = gt_main-danga_a16 * gt_main-menge.
    ENDIF.
    IF gt_main-danga_win IS NOT INITIAL.                                           "상생지원금
      gt_main-dmbtr_win = gt_main-danga_win * gt_main-menge.
    ENDIF.
********************************************************
*** 입고와 송장으로 단가 및 금액 Select.
********************************************************
    PERFORM get_gr_and_iv CHANGING gt_main-danga_gr gt_main-danga_iv
                                                  lv_belnr_chk lv_dmbtr.

    "250711_정보처리의뢰서(강제 조정)_엘지전자_합짐이슈
    IF gt_main-ebeln = '4520341059'.
      lv_dmbtr = '65053.60'.
      gt_main-dmbtr = lv_dmbtr.
    ELSE.
      gt_main-dmbtr = lv_dmbtr.
    ENDIF.
*** 마감단가 계산 시 차후전표 생성 여부 체크.
*** 차후전표가 있으면 수량인센티브를 마감단가에 합산.
*** 차후전표가 없으면 수량인센티브 추정을 마감단가에 합산.
*** -> 수량인센티브 추정이 일일 수량 인센티브가 되었기 때문에 전부 합산.

*** 추가금 단가 Sum 및 마감 단가 Sum.
*    IF lv_belnr_chk EQ 'X'.
*** 추가금.
    gt_main-danga_inc =
                             gt_main-danga_a01 + gt_main-danga_a02 +
                             gt_main-danga_a03 + gt_main-danga_a04 +
                             gt_main-danga_a05 + gt_main-danga_a06 +
                             gt_main-danga_a07 + gt_main-danga_a08 +
                             gt_main-danga_a09 + gt_main-danga_a10 +
                             gt_main-danga_a11 + gt_main-danga_a12 +
                             gt_main-danga_a13 + gt_main-danga_a14 +      "품질단가
                             gt_main-danga_a15 + gt_main-danga_a16 +
                             gt_main-danga_0229 +
                             gt_main-danga_0230 + gt_main-danga_0231 +
                             gt_main-danga_0232 + gt_main-danga_0233 +
                             gt_main-danga_0166 + gt_main-danga_0234 +
                             gt_main-danga_0235 + gt_main-danga_0236 +
                             gt_main-danga_win.                           "상생지원금(210415)

*** 마감단가(계약이 있는 경우는 계약 단가에 합산, 아닌 경우 기본단가에 합산).
    IF gt_main-danga_con IS INITIAL.

      "계약구매(조건)A15를  이미 진행됐을때 마감하고 신규료 고정단가 틀리게 하면서 발생한 현업 실수 문제  처리(현업요청)(
      IF gt_main-zgno = '260507NT2295' OR
          gt_main-zgno = '260507NT2300' OR
          gt_main-zgno = '260507NT2352' OR
           gt_main-zgno = '260508NT3137' OR
          gt_main-zgno = '260507NT2430' .
        gt_main-netpr = '4.45'.
      ENDIF.

      gt_main-danga_sum = gt_main-netpr +
                                          gt_main-danga_a01 + gt_main-danga_a02 +
                                          gt_main-danga_a03 + gt_main-danga_a04 +
                                          gt_main-danga_a05 + gt_main-danga_a06 +
                                          gt_main-danga_a07 + gt_main-danga_a08 +
                                          gt_main-danga_a09 + gt_main-danga_a10 +
                                          gt_main-danga_a11 + gt_main-danga_a12 +
                                          gt_main-danga_a13 + gt_main-danga_a14 +   "품질단가
                                          gt_main-danga_a15 + gt_main-danga_a16 +
                                          gt_main-danga_0229 +
                                          gt_main-danga_0230 + gt_main-danga_0231 +
                                          gt_main-danga_0232 + gt_main-danga_0233 +
                                          gt_main-danga_0166 + gt_main-danga_0234 +
                                          gt_main-danga_0235 + gt_main-danga_0236 +
                                          gt_main-danga_win  -                      "상생지원금(210415)
                                          ( gt_main-zgamga / 100 ) +
                                          ( gt_main-zplus / 100 ).
    ELSE.

      gt_main-danga_sum = gt_main-danga_con +
                                          gt_main-danga_a01 + gt_main-danga_a02 +
                                          gt_main-danga_a03 + gt_main-danga_a04 +
                                          gt_main-danga_a05 + gt_main-danga_a06 +
                                          gt_main-danga_a07 + gt_main-danga_a08 +
                                          gt_main-danga_a09 + gt_main-danga_a10 +
                                          gt_main-danga_a11 + gt_main-danga_a12 +
                                          gt_main-danga_a13 + gt_main-danga_a14 +   "품질단가
                                          gt_main-danga_a15 + gt_main-danga_a16 +
                                          gt_main-danga_0229 +
                                          gt_main-danga_0230 + gt_main-danga_0231 +
                                          gt_main-danga_0232 + gt_main-danga_0233 +
                                          gt_main-danga_0166 + gt_main-danga_0234 +
                                          gt_main-danga_0235 + gt_main-danga_0236 +
                                          gt_main-danga_win  -                      "상생지원금(210415)
                                          ( gt_main-zgamga / 100 ) +
                                          ( gt_main-zplus / 100 ).
    ENDIF.


*    ELSE.
**** 추가금.
*      gt_main-danga_inc = gt_main-danga_0229 +
*                               gt_main-danga_0230 + gt_main-danga_0231 +
*                               gt_main-danga_0232 + gt_main-danga_0233 +
*                               gt_main-danga_0166 + gt_main-danga_0235 +
*                               gt_main-danga_0236.
*
**** 마감단가.
*      gt_main-danga_sum = gt_main-netpr + gt_main-danga_0229 +
*                               gt_main-danga_0230 + gt_main-danga_0231 +
*                               gt_main-danga_0232 + gt_main-danga_0233 +
*                               gt_main-danga_0166 + gt_main-danga_0235 +
*                               gt_main-danga_0236  -
*                             ( gt_main-zgamga / 100 ) +
*                             ( gt_main-zplus / 100 ).
*    ENDIF.


*** 계산 단가.
*** 향후 2차 개발범위에서 검증을 위한 로직 도입.
*** 현재는 PO단가 - 입고단가.
    SELECT SINGLE netpr
    FROM ekpo
    INTO lv_netpr
    WHERE ebeln EQ gt_main-ebeln
        AND  ebelp EQ '10'.

    gt_main-danga_cal = lv_netpr - gt_main-danga_gr.

    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_OUTPUT'
      EXPORTING
        input  = gt_main-lifnr
      IMPORTING
        output = gt_main-lifnr.

    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_OUTPUT'
      EXPORTING
        input  = gt_main-lifnr2
      IMPORTING
        output = gt_main-lifnr2.

**** 지원금 단가 마스터상에 지역코드가 존재할 때, 지역코드가 다른 대상은 삭제.
*        IF lv_region IS NOT INITIAL.
*          IF lv_region LT 10.
*            CONCATENATE '0' lv_region INTO lv_region.
*          ENDIF.
*          IF lv_zcode NE lv_region.
*            DELETE gt_main INDEX sy-tabix.
*            CONTINUE.
*          ENDIF.
**** 지원금 단가 마스터상에 지역코드 없을 때, 단가 정보 없으면 대상에서 삭제.
*        ELSE.
*          IF gt_main-danga IS INITIAL.
*            DELETE gt_main INDEX sy-tabix.
*            CONTINUE.
*          ENDIF.
*        ENDIF.
*** 단가 변경용 백업 Internal table에 담아둠.
    MOVE-CORRESPONDING gt_main TO gt_main_bak.
    APPEND gt_main_bak.

    CLEAR: lv_contkey.
    SELECT SINGLE contkey
    FROM ztmm0228
    INTO  lv_contkey
    WHERE zgno EQ gt_main-zgno.
    IF lv_contkey NE ''.
      gt_main-flag_ship = 'X'.
    ENDIF.

    "230720_송장 처리금액 추가 (이다미)
    gt_main-dmbtr_iv =  gt_main-menge * gt_main-danga_iv.

    "엘지전자 합짐이슈 강제조정건(정보처리의뢰서)
    IF gt_main-ebeln = '4520341059'.
      gt_main-dmbtr_iv =  '65053.60'.
    ENDIF.

    MODIFY gt_main.
    CLEAR gt_main.
    CLEAR lv_netpr.
*        CLEAR lv_konnr.
*        CLEAR lv_ktpnr.
*        CLEAR: lv_region, lv_zcode.
  ENDLOOP.

*** 관리업체별로 정렬..
*      SORT gt_main DESCENDING BY comag.

ENDFORM.                    " SELECT_DATA
*&---------------------------------------------------------------------*
*&      Form  FILL_FIELD_CATALOGS_100
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_GT_FIELDCAT_100  text
*----------------------------------------------------------------------*
FORM fill_field_catalogs_100  TABLES pt_fieldcat TYPE lvc_t_fcat
                                USING pv_gub
                                      pv_fname
                                      pv_value.

*& 'S' -> Structure에 필드 속성 값 Setting을 Start 시점
*& 'E' -> Structure의 내용을 필드 카타로그 테이블에 저장 시점

  IF pv_gub = 'S'.
    CLEAR gs_fieldcat_100.
  ENDIF.

*& 출력될 Field 속성을 정의해서 필드 카타로그 테이블에 저장
  DATA : lv_fname(40).
  FIELD-SYMBOLS : <fs> TYPE any.

  CONCATENATE 'GS_FIELDCAT_100-' pv_fname  INTO  lv_fname.

  ASSIGN (lv_fname) TO <fs>.
  <fs> = pv_value.

  IF pv_gub = 'E'.
    APPEND gs_fieldcat_100  TO  pt_fieldcat.
  ENDIF.

ENDFORM.                    " FILL_FIELD_CATALOGS_0100
*&---------------------------------------------------------------------*
*&      Form  FILL_FIELD_CATALOGS_105
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_GT_FIELDCAT_105  text
*----------------------------------------------------------------------*
FORM fill_field_catalogs_200  TABLES pt_fieldcat TYPE lvc_t_fcat
                                USING pv_gub
                                      pv_fname
                                      pv_value.

*& 'S' -> Structure에 필드 속성 값 Setting을 Start 시점
*& 'E' -> Structure의 내용을 필드 카타로그 테이블에 저장 시점

  IF pv_gub = 'S'.
    CLEAR gs_fieldcat_200.
  ENDIF.

*& 출력될 Field 속성을 정의해서 필드 카타로그 테이블에 저장
  DATA : lv_fname(40).
  FIELD-SYMBOLS : <fs> TYPE any.

  CONCATENATE 'GS_FIELDCAT_200-' pv_fname  INTO  lv_fname.

  ASSIGN (lv_fname) TO <fs>.
  <fs> = pv_value.

  IF pv_gub = 'E'.
    APPEND gs_fieldcat_200  TO  pt_fieldcat.
  ENDIF.

ENDFORM.                    " FILL_FIELD_CATALOGS_0104
*&---------------------------------------------------------------------*
*&      Form  CALL_POPUP_SCR_FOR_CONFIRM
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM call_popup_scr_for_confirm .
  CALL SCREEN 200 STARTING AT 13 13
                    ENDING AT 60 18.

ENDFORM.                    " CALL_POPUP_SCR_FOR_CONFIRM
*&---------------------------------------------------------------------*
*&      Form  TOOLBAR_PART_100
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_E_OBJECT  text
*      -->P_E_INTERACTIVE  text
*----------------------------------------------------------------------*
FORM toolbar_button  USING   p_dynnr
                                p_e_object
                                p_e_interactive.

*  PERFORM toolbar_part_grid USING p_dynnr p_e_object p_e_interactive.

*  CASE p_dynnr.
*    WHEN '100'.
*      PERFORM toolbar_detail USING: p_e_object
*                              ' '
*                              'GR_CREATE'
*                              icon_plant
*                              ' 입고실행'
*                              ' 입고실행'
*                              ''.
*
*      PERFORM toolbar_detail USING: p_e_object
*                              ' '
*                              'GR_CANCEL'
*                              icon_cancel
*                              ' 입고취소'
*                              ' 입고취소'
*                              ''.
*
*    WHEN '200'.
**** do nothing.
*  ENDCASE.

ENDFORM.                    " TOOLBAR_PART_100
*&---------------------------------------------------------------------*
*&      Form  TOOLBAR_PART_GRID_100
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_P_E_OBJECT  text
*      -->P_P_E_INTERACTIVE  text
*----------------------------------------------------------------------*
FORM toolbar_part_grid  USING p_dynnr
                                     p_e_object
                                     p_e_interactive.

*CASE p_dynnr.
*  WHEN '100'.
*  PERFORM toolbar_detail USING: p_e_object
*                          ' '
*                          'HISTORY'
*                          icon_layout_control
*                          '이력보기'
*                          '이력보기'
*                          ''.
*
*WHEN '200'.
*  PERFORM toobar_detail USING:
*                        p_e_object
*                        ' '
*                        'ATTACHMENT'
*                        icon_attachment
*                        '첨부문서조회'
*                        '첨부문서조회'
*                        ''.
*  ENDCASE.

ENDFORM.                    " TOOLBAR_PART_GRID_100
*&---------------------------------------------------------------------*
*&      Form  TOOLBAR_DETAIL
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_P_E_OBJECT  text
*      -->P_1397   text
*      -->P_1398   text
*      -->P_ICON_LAYOUT_CONTROL  text
*      -->P_1400   text
*      -->P_1401   text
*      -->P_1402   text
*----------------------------------------------------------------------*
FORM toolbar_detail  USING  p_c_object TYPE REF TO cl_alv_event_toolbar_set
              VALUE(p_btype)
              VALUE(p_func)
              VALUE(p_ficon)
              VALUE(p_fqinfo)
              VALUE(p_ftext)
              VALUE(p_fdisa).

  DATA : ls_toolbar  TYPE stb_button.

  CLEAR ls_toolbar.
  MOVE p_btype      TO ls_toolbar-butn_type.
  MOVE p_func       TO ls_toolbar-function.
  MOVE p_ficon      TO ls_toolbar-icon.
  MOVE p_fqinfo     TO ls_toolbar-quickinfo.
  MOVE p_ftext      TO ls_toolbar-text.
  MOVE p_fdisa      TO ls_toolbar-disabled.
  APPEND ls_toolbar TO p_c_object->mt_toolbar.

ENDFORM.                    " TOOLBAR_DETAIL
*&---------------------------------------------------------------------*
*&      Form  APPEND_EXCLUDE_FUNCTIONS
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_<TABLE>  text
*      -->P_CL_GUI_ALV_GRID=>MC_EVT_DELAYE  text
*----------------------------------------------------------------------*
FORM append_exclude_functions  TABLES p_t_table
                               USING p_value.

  DATA : l_ui_func TYPE ui_func.

  l_ui_func = p_value.
  APPEND l_ui_func TO p_t_table.

ENDFORM.                    " APPEND_EXCLUDE_FUNCTIONS
*&---------------------------------------------------------------------*
*&      Form  DISPLAY_ATTACHMENT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_GV_OBJTYP  text
*      -->P_GV_OBKEY  text
*----------------------------------------------------------------------*
FORM display_attachment  USING    p_gv_objtyp
                                  p_gv_obkey.

  CALL FUNCTION 'SWU_OBJECT_PUBLISH'
    EXPORTING
      objtype = p_gv_objtyp
      objkey  = p_gv_obkey.

ENDFORM.                    " DISPLAY_ATTACHMENT
*&---------------------------------------------------------------------*
*&      Form  GOS_RESTORE
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_GV_OBJTYP  text
*      -->P_GV_OBKEY  text
*----------------------------------------------------------------------*
FORM gos_restore  USING    p_gv_objtyp
                           p_gv_obkey.

  CALL FUNCTION 'SWU_OBJECT_RESTORE'
    EXPORTING
      objtype = p_gv_objtyp
      objkey  = p_gv_obkey.

ENDFORM.                    " GOS_RESTORE
*&---------------------------------------------------------------------*
*&      Form  SELECT_GR_AND_IV
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_GT_MAIN_EBELN  text
*      <--P_GT_MAIN_WRBTR_GR  text
*      <--P_GT_MAIN_WRBTR_IV  text
*----------------------------------------------------------------------*
FORM select_gr_and_iv  USING    p_ebeln
                       CHANGING p_wrbtr_gr
                                p_wrbtr_iv.

  DATA : lt_xekbe     LIKE ekbe OCCURS 0 WITH HEADER LINE,
         lt_xekbe2    LIKE ekbe OCCURS 0 WITH HEADER LINE,
         lt_xekbes    LIKE ekbes OCCURS 0 WITH HEADER LINE,
         lt_rbkp      LIKE rbkp OCCURS 0 WITH HEADER LINE,
         lv_duplicate LIKE sy-tabix,
         lv_meins     TYPE ekpo-meins,     "입고(G/R) 단위
         ls_xekbe2    LIKE ekbe.

  DATA : lv_check(1).                   "U7 continue 체크

  DATA : lt_102          LIKE mseg OCCURS 0 WITH HEADER LINE,        "102취소전표
         lv_cancel_menge LIKE mseg-menge,                          "취소수량 체크
         lv_c_menge_ekbe LIKE mseg-menge,                     "취소수량 체크"U4
         lv_del_chk      TYPE c.

  DATA: p_ebelp LIKE ekpo-ebelp.

  p_ebelp = '00010'.

  CALL FUNCTION 'ME_READ_HISTORY'
    EXPORTING
      ebeln  = p_ebeln
      ebelp  = p_ebelp
      webre  = 'X'
    TABLES
      xekbe  = lt_xekbe                   "구매문서별 이력
      xekbes = lt_xekbes.                 "구매오더이력의 품목총계

  IF lt_xekbe[] IS NOT INITIAL.

*   입고문서 갯수 count
    SORT lt_xekbe BY lfbnr.

***      lt_xekbe2[] = lt_xekbe[].
    CLEAR lt_102.
    REFRESH lt_102.

*-> U10 *  취소전표는 mseg에서 찾음
    SELECT * FROM mseg
        APPENDING CORRESPONDING FIELDS OF TABLE lt_102
              FOR ALL ENTRIES IN lt_xekbe
            WHERE smbln = lt_xekbe-belnr     "자재문서번호
              AND sjahr = lt_xekbe-gjahr     "자재문서연도
              AND smblp = lt_xekbe-buzei     "자재문서품목
              AND bwart = '102'.

*    IF p_arc EQ 'X'.
*      PERFORM get_structure_table USING c_sap_mm_matbel01
*                               CHANGING gv_sap_mm_matbel01 .
*
*      SELECT *
*          APPENDING CORRESPONDING FIELDS OF TABLE lt_102
*        FROM (gv_sap_mm_matbel01) AS a
*                FOR ALL ENTRIES IN lt_xekbe
*              WHERE a~smbln =  lt_xekbe-belnr
*                AND   a~sjahr = lt_xekbe-gjahr     "자재문서연도
*                 AND  a~smblp = lt_xekbe-buzei     "자재문서품목
*                AND a~bwart = '102'.
*    ENDIF.

    LOOP AT lt_xekbe WHERE bwart = '101' AND vgabe = '1'.

      CLEAR : lv_cancel_menge, lv_del_chk, lv_c_menge_ekbe.

*       자재이동문서로 취소된 자재이동문서 찾기
      LOOP AT lt_102 WHERE smbln = lt_xekbe-belnr
                       AND sjahr = lt_xekbe-gjahr
                       AND smblp = lt_xekbe-buzei.

*->U4     취소수량 비교를 위한 ekbe Select
        SELECT SUM( menge ) INTO lv_c_menge_ekbe
          FROM ekbe
         WHERE ebeln = p_ebeln      "PO번호
           AND ebelp = p_ebelp      "PO품번
           AND gjahr = lt_xekbe-gjahr    "자재문서연도
           AND belnr = lt_xekbe-belnr    "자재문서번호
           AND buzei = lt_xekbe-buzei    "자재문서품목
           AND vgabe = '1'.              "입고

        lv_cancel_menge = lv_cancel_menge + lv_c_menge_ekbe.
*<-U4
        IF lv_cancel_menge = lt_xekbe-menge.
          lv_del_chk = 'X'.

*         원문서와 취소문서 둘다 삭제
          DELETE lt_xekbe.
          DELETE lt_xekbe WHERE belnr = lt_102-mblnr
                             AND gjahr = lt_102-mjahr
                             AND buzei = lt_102-zeile.

**            DELETE lt_xekbe.
          CLEAR lt_xekbe.
        ENDIF.
      ENDLOOP.


      IF lv_del_chk EQ 'X' OR sy-subrc = 4.
        CONTINUE.
      ELSE.

*          gw_main_all-gjahr_gr = lt_xekbe-gjahr.
*          gw_main_all-belnr_gr = lt_xekbe-belnr.
*          gw_main_all-buzei_gr = lt_xekbe-buzei.
*          gw_main_all-budat_gr = lt_xekbe-budat.
*        p_menge_gr = lt_xekbe-menge.
*          gw_main_all-meins_gr = gw_po_tmp-meins_po.
        p_wrbtr_gr = lt_xekbe-wrbtr.
*        p_waers_gr = lt_xekbe-waers.

        CLEAR ls_xekbe2.
        LOOP AT lt_xekbe INTO ls_xekbe2
                         WHERE lfgja = lt_xekbe-gjahr
                           AND lfbnr = lt_xekbe-belnr
                           AND lfpos = lt_xekbe-buzei
                           AND ( bewtp = 'Q' OR bewtp = 'T').
*            gw_main_all-gjahr_iv = ls_xekbe2-gjahr.
*            gw_main_all-belnr_iv = ls_xekbe2-belnr.
*            gw_main_all-buzei_iv = ls_xekbe2-buzei.
*          p_menge_iv = ls_xekbe2-menge.
*            gw_main_all-meins_iv = gw_po_tmp-meins_po.
          p_wrbtr_iv = ls_xekbe2-wrbtr.
*          p_waers_iv = ls_xekbe2-waers.
*            APPEND gw_main_all TO gt_main_all.
        ENDLOOP.
*          IF sy-subrc EQ 4.
*            APPEND gw_main_all TO gt_main_all.
*          ENDIF.

      ENDIF.
    ENDLOOP.


*->U5     List의 금액 = PO단가 * 입고수량
***         gt_pr-dmbtr = lt_xekbe-dmbtr.                     "U5 복귀
*          gt_pr-dmbtr = ( gt_pr-netpr * lt_xekbe-menge )  "U5
*                        / gt_pr-peinh.
*<-U5
***          gt_pr-bwart = lt_xekbe-bwart.
***          APPEND gt_pr. CLEAR gt_pr.

    LOOP AT lt_xekbe.
      CASE lt_xekbe-bewtp.
        WHEN 'E'.
          IF lt_xekbe-bwart = '101'.
            CLEAR lv_duplicate.
            LOOP AT lt_xekbe2 WHERE lfbnr = lt_xekbe-belnr
                                AND bewtp = 'E'.

              ADD 1 TO lv_duplicate.
            ENDLOOP.

            IF lv_duplicate = 2.
*       입고취소 및 원입고문서 삭제
              DELETE lt_xekbe2 WHERE lfbnr = lt_xekbe-belnr.
            ENDIF.
          ENDIF.
        WHEN 'Q' OR 'T'.
          CLEAR : gw_rbkp.

*       송장취소 및 원송장문서 삭제
          SELECT SINGLE
                 belnr              "송장문서의 문서번호
                 gjahr                     "회계 년도   (=송장문서의 회계 년도)
            FROM rbkp                      "(테이블) 문서헤더: 송장수령
            INTO CORRESPONDING FIELDS OF gw_rbkp
           WHERE stblg = lt_xekbe-belnr   "역분개(逆分介)문서번호 (=송장 번호)
             AND stjah = lt_xekbe-gjahr.  "역분개(逆分介)문서 회계년도

          IF sy-subrc = 0.
*         원문서와 취소문서 둘다 삭제
            DELETE lt_xekbe WHERE belnr = lt_xekbe-belnr
                               AND gjahr = lt_xekbe-gjahr.
            DELETE lt_xekbe2 WHERE belnr = gw_rbkp-belnr
                               AND gjahr = gw_rbkp-gjahr.
            CLEAR lt_xekbe2.

          ELSE.
*** 역분개 문서번호가 없는 역분개 건들에 대하여 RSEG에서 찾아서 지워줌.
            SELECT SINGLE
                 rbkp~belnr              "송장문서의 문서번호
                 rbkp~gjahr                     "회계 년도   (=송장문서의 회계 년도)
                 rseg~lfbnr
                 rseg~wrbtr
                 rseg~buzei
            FROM rbkp                      "(테이블) 문서헤더: 송장수령
            INNER JOIN rseg
            ON rbkp~belnr = rseg~belnr
            AND rbkp~gjahr = rseg~gjahr
            INTO CORRESPONDING FIELDS OF gw_rbkp
           WHERE rseg~belnr = lt_xekbe-belnr   "역분개(逆分介)문서번호 (=송장 번호)
                AND rseg~gjahr = lt_xekbe-gjahr  "역분개(逆分介)문서 회계년도
                AND rseg~buzei = lt_xekbe-buzei
                AND rseg~shkzg EQ 'H'.

            IF sy-subrc = 0.
              DELETE lt_xekbe WHERE belnr = lt_xekbe-belnr
                                 AND gjahr = lt_xekbe-gjahr.
              IF sy-subrc = 0.
*** 취소 송장의 원송장을 찾아서 함께 지워줌.
                SELECT SINGLE
                     belnr              "송장문서의 문서번호
            gjahr              "회계 년도   (=송장문서의 회계 년도) "(테이블) 문서헤더: 송장수령
       FROM rseg
       INTO CORRESPONDING FIELDS OF gw_rbkp_tmp
      WHERE lfbnr = gw_rbkp-lfbnr   "역분개(逆分介)문서번호 (=송장 번호)
           AND wrbtr = gw_rbkp-wrbtr  "역분개(逆分介)문서 회계년도
           AND buzei = gw_rbkp-buzei  "역분개(逆分介)문서 회계년도
           AND shkzg EQ 'S'.

                IF sy-subrc = 0.
                  DELETE lt_xekbe WHERE belnr = gw_rbkp_tmp-belnr
                                     AND gjahr = gw_rbkp_tmp-gjahr.
                ENDIF.
              ENDIF.

              DELETE lt_xekbe2 WHERE belnr = gw_rbkp-belnr
                                 AND gjahr = gw_rbkp-gjahr.
              CLEAR lt_xekbe2.

            ENDIF.
          ENDIF.
        WHEN OTHERS.
      ENDCASE.
    ENDLOOP.

*     입고문서 & 송장문서 append
    LOOP AT lt_xekbe WHERE bewtp = 'E'.
*        CLEAR gw_main_all.
*        MOVE-CORRESPONDING gw_po_tmp TO gw_main_all.
*          gw_main_all-gjahr_gr = lt_xekbe-gjahr.
*          gw_main_all-belnr_gr = lt_xekbe-belnr.
*          gw_main_all-buzei_gr = lt_xekbe-buzei.
*          gw_main_all-budat_gr = lt_xekbe-budat.
*      p_menge_gr = p_menge_gr + lt_xekbe-menge.
*          gw_main_all-meins_gr = gw_po_tmp-meins_po.
      p_wrbtr_gr = p_wrbtr_gr + lt_xekbe-wrbtr.
*      p_waers_gr = lt_xekbe-waers.
    ENDLOOP.

    CLEAR ls_xekbe2.
    LOOP AT lt_xekbe INTO ls_xekbe2
                     WHERE
*      lfgja = lt_xekbe-gjahr
*                       AND lfbnr = lt_xekbe-belnr
*                       AND lfpos = lt_xekbe-buzei
                       ( bewtp = 'Q' OR bewtp = 'T').
*            gw_main_all-gjahr_iv = ls_xekbe2-gjahr.
*            gw_main_all-belnr_iv = ls_xekbe2-belnr.
*            gw_main_all-buzei_iv = ls_xekbe2-buzei.
*      p_menge_iv = p_menge_iv + ls_xekbe2-menge.
*            gw_main_all-meins_iv = gw_po_tmp-meins_po.
      p_wrbtr_iv = p_wrbtr_iv + ls_xekbe2-wrbtr.
*      p_waers_iv = ls_xekbe2-waers.
*            APPEND gw_main_all TO gt_main_all.
    ENDLOOP.
*        IF sy-subrc EQ 4.
*          APPEND gw_main_all TO gt_main_all.
*        ENDIF.
  ELSE.

  ENDIF.

ENDFORM.                    " SELECT_GR_AND_IV
*&---------------------------------------------------------------------*
*&      Form  VALIDATION_CHECK
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_GV_CHECK  text
*----------------------------------------------------------------------*
FORM validation_check  USING p_vaild.

*  DATA: lv_regi LIKE ztmm0017-region.
*
*  LOOP AT lt_temp.
**** 운송비 지원금 단가.
*    SELECT SINGLE danga
*    FROM ztmm0166
*    INTO lv_regi
*    WHERE werks EQ lt_temp-werks
*         AND lifnr EQ lt_temp-lifnr
*         AND lvorm EQ ''
**         AND matnr EQ gt_main-matnr
*         AND datab GE ( SELECT MAX( datab )
*                                  FROM ztmm0166
*                                  WHERE werks EQ lt_temp-werks
**                                       AND matnr EQ gt_main-matnr
*                                       AND lifnr EQ lt_temp-lifnr )
*         AND datai LE ( SELECT MAX( datai )
*                                  FROM ztmm0166
*                                  WHERE werks EQ lt_temp-werks
**                                       AND matnr EQ gt_main-matnr
*                                       AND lifnr EQ lt_temp-lifnr ).
*
*    IF lv_regi IS NOT INITIAL.
*      IF lt_temp-region NE lv_regi.   "실적의 지역코드와 지원금 단가 마스터의 지역코드가 다를 경우.
*        p_vaild = 'X'.
*      ENDIF.
*    ENDIF.
*
**** 다중 입력으로 입고 시에 한 건이라도 지역코드가 다르면 입고대상으로 보지 않음.
*    IF p_vaild EQ 'X'.
*      CONTINUE.
*    ENDIF.
*  ENDLOOP.

ENDFORM.                    " VALIDATION_CHECK
*&---------------------------------------------------------------------*
*&      Form  GET_INCENTIVE_0229
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      <--P_GT_MAIN_DANGA_0229  text
*----------------------------------------------------------------------*
FORM get_incentive_0229  CHANGING p_danga_0229.

  DATA: lv_cnt(1) TYPE n.
  DATA: lv_zmenge LIKE ztmm0229-zmenge.
  DATA: lv_loop(1) TYPE n.
*** U1. 정기지급인 경우 저장된 단가 표시.
  DATA: lv_danga LIKE ztmm0237-danga_0229.
  DATA: lv_zlvl LIKE ztmm0238-zlvl_0229.

  SELECT SINGLE danga_0229
  FROM ztmm0237
  INTO lv_danga
  WHERE zgno EQ gt_main-zgno.

*** 지원금 단가 선택 시 우선 등급선택기준을 통해 적용등급 선택.
*** 선택 기준이 1 = 검수등급. 2 = 판정등급.
  SELECT SINGLE zlvl_0229
  FROM ztmm0238
  INTO lv_zlvl
  WHERE werks EQ gt_main-werks
      AND datab LE gt_main-budat
      AND datai GE gt_main-budat
      AND lvorm EQ ''.
*      AND zgubun EQ ''.

*  SELECT *
*  FROM ztmm0229
*  INTO CORRESPONDING FIELDS OF TABLE gt_0229
*  WHERE werks EQ gt_main-werks
*       AND lifnr EQ gt_main-lifnr
*       AND ( zlevel1 EQ gt_main-zlevel
*         OR zlevel2 EQ gt_main-zlevel
*         OR zlevel3 EQ gt_main-zlevel
*         OR zlevel4 EQ gt_main-zlevel
*         OR zlevel5 EQ gt_main-zlevel
*         OR zlevel6 EQ gt_main-zlevel
*         OR zlevel7 EQ gt_main-zlevel )
*        AND datab LE gt_main-budat
*        AND datai GE gt_main-budat
*        AND lvorm EQ ''.
*
*  DESCRIBE TABLE gt_0229 LINES lv_cnt.
*
*  IF lv_cnt GE 2.
*    SORT gt_0229 DESCENDING BY datab.
*    READ TABLE gt_0229 INDEX 1.
*    p_danga_0229 = gt_0229-danga.
*  ELSEIF lv_cnt EQ 1.
*    READ TABLE gt_0229 INDEX 1.
*    p_danga_0229 = gt_0229-danga.
*  ELSE.
*    CLEAR p_danga_0229.
*  ENDIF.
  IF lv_zlvl EQ '1'.   "검수등급.
    SELECT *
    FROM ztmm0229
    INTO CORRESPONDING FIELDS OF TABLE gt_0229
    WHERE werks EQ gt_main-werks
         AND lifnr EQ gt_main-lifnr
         AND ( zlevel1 EQ gt_main-ztype
           OR zlevel2 EQ gt_main-ztype
           OR zlevel3 EQ gt_main-ztype
           OR zlevel4 EQ gt_main-ztype
           OR zlevel5 EQ gt_main-ztype
           OR zlevel6 EQ gt_main-ztype
           OR zlevel7 EQ gt_main-ztype )
          AND datab LE gt_main-budat
          AND datai GE gt_main-budat
          AND lvorm EQ ''.
  ELSEIF lv_zlvl EQ '2'.    "판정등급.
    SELECT *
    FROM ztmm0229
    INTO CORRESPONDING FIELDS OF TABLE gt_0229
    WHERE werks EQ gt_main-werks
         AND lifnr EQ gt_main-lifnr
         AND ( zlevel1 EQ gt_main-zlevel
           OR zlevel2 EQ gt_main-zlevel
           OR zlevel3 EQ gt_main-zlevel
           OR zlevel4 EQ gt_main-zlevel
           OR zlevel5 EQ gt_main-zlevel
           OR zlevel6 EQ gt_main-zlevel
           OR zlevel7 EQ gt_main-zlevel )
          AND datab LE gt_main-budat
          AND datai GE gt_main-budat
          AND lvorm EQ ''.
  ENDIF.

  DESCRIBE TABLE gt_0229 LINES lv_cnt.

  IF lv_cnt GE 2.
    SORT gt_0229 DESCENDING BY datab.
    READ TABLE gt_0229 INDEX 1.
*** U1. 정기지급이면 저장된 단가 표시.
    IF gt_0229-zpacond EQ '2'.
      p_danga_0229 = lv_danga.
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

*** 입고리스트에서는 더해서 표시해줄 필요 없음.
      lv_zmenge = gt_0229-zmenge." + gt_main-menge.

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
*** U1. 정기지급이면 저장된 단가 표시.
    IF gt_0229-zpacond EQ '2'.
      p_danga_0229 = lv_danga.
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

*** 입고리스트에서는 더해서 표시해줄 필요 없음.
      lv_zmenge = gt_0229-zmenge." + gt_main-menge.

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
*** U1 입고리스트에서는 아무것도 못가져올 때 저장된 지원금 표시.
*    CLEAR p_danga_0229.
    p_danga_0229 = lv_danga.
  ENDIF.

  CLEAR lv_danga.

ENDFORM.                    " GET_INCENTIVE_0229
*&---------------------------------------------------------------------*
*&      Form  GET_INCENTIVE_0230
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      <--P_GT_MAIN_DANGA_0230  text
*----------------------------------------------------------------------*
FORM get_incentive_0230  CHANGING p_danga_0230.
*** U2. 평균물량유지 변경.
*** 평균과 비교 아닌 제한량과 비교로 단가 표시.

  DATA: lv_cnt(1) TYPE n.
*** U1. 정기지급인 경우 저장된 단가 표시.
  DATA: lv_danga LIKE ztmm0237-danga_0230.

*** 저장 단가 select.
  SELECT SINGLE danga_0230
  FROM ztmm0237
  INTO lv_danga
  WHERE zgno EQ gt_main-zgno.
*** End.

  SELECT *
  FROM ztmm0230
  INTO CORRESPONDING FIELDS OF TABLE gt_0230
  WHERE werks EQ gt_main-werks
       AND lifnr EQ gt_main-lifnr
        AND datab LE gt_main-budat
        AND datai GE gt_main-budat
*        AND zgubun EQ ''
        AND lvorm EQ ''.

  DESCRIBE TABLE gt_0230 LINES lv_cnt.

*** U2. 평균물량유지 변경.
*** 평균과 비교 아닌 제한량과 비교로 단가 표시.
  IF lv_cnt GE 2.
    SORT gt_0230 DESCENDING BY datab.
    READ TABLE gt_0230 INDEX 1.
*** U1. 정기지급이면 저장된 단가 표시.
    IF gt_0230-zpacond EQ '2'.
      p_danga_0230 = lv_danga.
    ELSE.
*      IF gt_0230-amenge GE gt_0230-bmenge. U2.
      IF gt_0230-zmenge GE gt_0230-bmenge. "U2.
        p_danga_0230 = gt_0230-danga.
      ELSE.
        CLEAR p_danga_0230.
      ENDIF.
    ENDIF.
  ELSEIF lv_cnt EQ 1.
*** U1. 정기지급이면 저장된 단가 표시.
    READ TABLE gt_0230 INDEX 1.
    IF gt_0230-zpacond EQ '2'.
      p_danga_0230 = lv_danga.
    ELSE.
*      IF gt_0230-amenge GE gt_0230-bmenge. U2.
      IF gt_0230-zmenge GE gt_0230-bmenge. "U2.
        p_danga_0230 = gt_0230-danga.
      ENDIF.
    ENDIF.
  ELSE.
*** U1 입고리스트에서는 아무것도 못가져올 때 저장된 지원금 표시.
*    CLEAR p_danga_0230.
    p_danga_0230 = lv_danga.
  ENDIF.

  CLEAR lv_danga.

ENDFORM.                    " GET_INCENTIVE_0230
*&---------------------------------------------------------------------*
*&      Form  GET_INCENTIVE_0231
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      <--P_GT_MAIN_DANGA_0231  text
*----------------------------------------------------------------------*
FORM get_incentive_0231  CHANGING p_danga_0231.

  DATA: lv_cnt(1) TYPE n.
  DATA: lv_cnt2(1) TYPE n.
  DATA: lv_lifnr2 LIKE lfa1-lifnr.

  DATA: lt_0231 LIKE gt_0231 OCCURS 0 WITH HEADER LINE.
*** U1. 정기지급인 경우 저장된 단가 표시.
  DATA: lv_danga LIKE ztmm0237-danga_0231.
  DATA: lv_zlvl LIKE ztmm0238-zlvl_0229.

*** 저장 단가 select.
  SELECT SINGLE danga_0231
  FROM ztmm0237
  INTO lv_danga
  WHERE zgno EQ gt_main-zgno.
*** End.

*** 지원금 단가 선택 시 우선 등급선택기준을 통해 적용등급 선택.
*** 선택 기준이 1 = 검수등급. 2 = 판정등급.
  SELECT SINGLE zlvl_0231
  FROM ztmm0238
  INTO lv_zlvl
  WHERE werks EQ gt_main-werks
      AND datab LE gt_main-budat
      AND datai GE gt_main-budat
      AND lvorm EQ ''.
*      AND zgubun EQ ''.

  IF lv_zlvl EQ '1'.
    SELECT *
    FROM ztmm0231
    INTO CORRESPONDING FIELDS OF TABLE gt_0231
    WHERE werks EQ gt_main-werks
         AND lifnr EQ gt_main-lifnr
         AND zlevel EQ gt_main-ztype
         AND datab LE gt_main-budat
         AND datai GE gt_main-budat
         AND lvorm EQ ''.
  ELSEIF lv_zlvl EQ '2'.
    SELECT *
    FROM ztmm0231
    INTO CORRESPONDING FIELDS OF TABLE gt_0231
    WHERE werks EQ gt_main-werks
         AND lifnr EQ gt_main-lifnr
         AND zlevel EQ gt_main-zlevel
         AND datab LE gt_main-budat
         AND datai GE gt_main-budat
         AND lvorm EQ ''.
  ENDIF.

  DESCRIBE TABLE gt_0231 LINES lv_cnt.

  IF lv_cnt GE 2.   "2개 이상이면 우선 실공급업체 동일한 항목 검색.
    LOOP AT gt_0231 WHERE lifnr2 = gt_main-lifnr2.
      MOVE-CORRESPONDING gt_0231 TO lt_0231.
      APPEND lt_0231.
    ENDLOOP.

    IF lt_0231[] IS NOT INITIAL.   "실공급업체 동일 데이터 존재.
      DESCRIBE TABLE lt_0231 LINES lv_cnt2.
      IF lv_cnt2 GE 2.   "실공급업체 동일 데이터 2개 이상이면 가장 최근 등록분.
        SORT lt_0231 DESCENDING BY datab.
        READ TABLE lt_0231 INDEX 1.
*** U1. 정기지급이면 저장된 단가 표시.
        IF lt_0231-zpacond EQ '2'.
          p_danga_0231 = lv_danga.
        ELSE.
*** 지급조건과 감가 기준으로 단가 선택.
          IF gt_main-zmwgt LE lt_0231-zmwgt.
            p_danga_0231 = lt_0231-danga.
          ELSE.
            CLEAR p_danga_0231.
          ENDIF.
        ENDIF.
      ELSE.
*** 1개면 해당 건 단가 적용.
        READ TABLE lt_0231 INDEX 1.
*** U1. 정기지급이면 저장된 단가 표시.
        IF lt_0231-zpacond EQ '2'.
          p_danga_0231 = lv_danga.
        ELSE.
*** 지급조건과 감가 기준으로 단가 선택.
          IF gt_main-zmwgt LE lt_0231-zmwgt.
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
*** U1. 정기지급이면 저장된 단가 표시.
        IF gt_0231-zpacond EQ '2'.
          p_danga_0231 = lv_danga.
        ELSE.
          IF gt_main-zmwgt LE gt_0231-zmwgt.
            p_danga_0231 = gt_0231-danga.
          ELSE.
            CLEAR p_danga_0231.
          ENDIF.
        ENDIF.
      ELSE.
*** 1개면 해당 건 단가 적용.
        READ TABLE gt_0231 INDEX 1.
*** U1. 정기지급이면 저장된 단가 표시.
        IF gt_0231-zpacond EQ '2'.
          p_danga_0231 = lv_danga.
        ELSE.
*** 지급조건과 감가 기준으로 단가 선택.
          IF gt_main-zmwgt LE gt_0231-zmwgt.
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
*** U1. 정기지급이면 저장된 단가 표시.
    IF gt_0231-zpacond EQ '2'.
      p_danga_0231 = lv_danga.
    ELSE.
*** 지급조건과 감가 기준으로 단가 선택.
      IF gt_main-zmwgt LE gt_0231-zmwgt.
        p_danga_0231 = gt_0231-danga.
      ELSE.
        CLEAR p_danga_0231.
      ENDIF.
    ENDIF.
  ELSE.
*** U1 입고리스트에서는 아무것도 못가져올 때 저장된 지원금 표시.
*    CLEAR p_danga_0231.
    p_danga_0231 = lv_danga.
  ENDIF.

  CLEAR lv_danga.

ENDFORM.                    " GET_INCENTIVE_0231
*&---------------------------------------------------------------------*
*&      Form  GET_INCENTIVE_0232
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      <--P_GT_MAIN_DANGA_0232  text
*----------------------------------------------------------------------*
FORM get_incentive_0232  CHANGING p_danga_0232.

  DATA: lv_cnt(1) TYPE n.
*** U1. 정기지급인 경우 저장된 단가 표시.
  DATA: lv_danga LIKE ztmm0237-danga_0232.
  DATA: lv_zlvl LIKE ztmm0238-zlvl_0229.

*** 저장 단가 select.
  SELECT SINGLE danga_0232
  FROM ztmm0237
  INTO lv_danga
  WHERE zgno EQ gt_main-zgno.
*** End.

*** 지원금 단가 선택 시 우선 등급선택기준을 통해 적용등급 선택.
*** 선택 기준이 1 = 검수등급. 2 = 판정등급.
  SELECT SINGLE zlvl_0232
  FROM ztmm0238
  INTO lv_zlvl
  WHERE werks EQ gt_main-werks
      AND datab LE gt_main-budat
      AND datai GE gt_main-budat
      AND lvorm EQ ''.
*      AND zgubun EQ ''.

  IF lv_zlvl EQ '1'.
*** 하치장지원 등급 입력 여부로 나뉨.
    SELECT *
    FROM ztmm0232
    INTO CORRESPONDING FIELDS OF TABLE gt_0232
    WHERE werks EQ gt_main-werks
         AND lifnr EQ gt_main-lifnr
         AND zlevel EQ gt_main-ztype
         AND datab LE gt_main-budat
         AND datai GE gt_main-budat
         AND lvorm EQ ''.
  ELSEIF lv_zlvl EQ '2'.
    SELECT *
    FROM ztmm0232
    INTO CORRESPONDING FIELDS OF TABLE gt_0232
    WHERE werks EQ gt_main-werks
         AND lifnr EQ gt_main-lifnr
         AND zlevel EQ gt_main-zlevel
         AND datab LE gt_main-budat
         AND datai GE gt_main-budat
         AND lvorm EQ ''.
  ENDIF.

*** 동일한 등급의 마스터가 없을 경우 등급없는 마스터를 대상으로.
  IF gt_0232[] IS INITIAL.
    SELECT *
    FROM ztmm0232
    INTO CORRESPONDING FIELDS OF TABLE gt_0232
    WHERE werks EQ gt_main-werks
         AND lifnr EQ gt_main-lifnr
         AND datab LE gt_main-budat
         AND datai GE gt_main-budat
         AND lvorm EQ ''.
  ENDIF.

  DESCRIBE TABLE gt_0232 LINES lv_cnt.

  IF lv_cnt GE 2.
    SORT gt_0232 DESCENDING BY datab.
    READ TABLE gt_0232 INDEX 1.
*** U1. 정기지급이면 저장된 단가 표시.
    IF gt_0232-zpacond EQ '2'.
      p_danga_0232 = lv_danga.
    ELSE.
      IF gt_main-lifnr2 EQ gt_0232-lifnr.
        IF gt_0232-danga IS NOT INITIAL.
          p_danga_0232 = gt_0232-danga.
        ENDIF.
      ELSE.
        CLEAR p_danga_0232.
      ENDIF.
    ENDIF.
  ELSEIF lv_cnt EQ 1.
    READ TABLE gt_0232 INDEX 1.
*** U1. 정기지급이면 저장된 단가 표시.
    IF gt_0232-zpacond EQ '2'.
      p_danga_0232 = lv_danga.
    ELSE.
      IF gt_main-lifnr2 EQ gt_0232-lifnr.
        IF gt_0232-danga IS NOT INITIAL.
          p_danga_0232 = gt_0232-danga.
        ENDIF.
      ELSE.
        CLEAR p_danga_0232.
      ENDIF.
    ENDIF.
  ELSE.
*** U1 입고리스트에서는 아무것도 못가져올 때 저장된 지원금 표시.
*    CLEAR p_danga_0232.
    p_danga_0232 = lv_danga.
  ENDIF.

  CLEAR lv_danga.

ENDFORM.                    " GET_INCENTIVE_0232
*&---------------------------------------------------------------------*
*&      Form  GET_INCENTIVE_0233
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      <--P_GT_MAIN_DANGA_0233  text
*----------------------------------------------------------------------*
FORM get_incentive_0233  CHANGING p_danga_0233.

  DATA: lv_cnt(1) TYPE n.
  DATA: lv_cnt2(1) TYPE n.
  DATA: lv_menge LIKE ztmm0233-bmenge.
**************************************************
  DATA: lt_0233 LIKE gt_0233 OCCURS 0 WITH HEADER LINE.

*** U1. 정기지급인 경우 저장된 단가 표시.
  DATA: lv_danga LIKE ztmm0237-danga_0233.
  DATA: lv_danga_m LIKE ztmm0237-danga_0233.
  DATA: lv_zlvl LIKE ztmm0238-zlvl_0229.

*** 저장 단가 select.
  SELECT SINGLE danga_0233
  FROM ztmm0237
  INTO lv_danga
  WHERE zgno EQ gt_main-zgno.
*** End.

*** U8. 기간목표는 월말과 정기지급이 동시 존재.
  SELECT SINGLE danga_0233
  FROM ztmm0239
  INTO lv_danga_m
  WHERE zgno EQ gt_main-zgno.

  lv_danga = lv_danga + lv_danga_m.

*** 지원금 단가 선택 시 우선 등급선택기준을 통해 적용등급 선택.
*** 선택 기준이 1 = 검수등급. 2 = 판정등급.
  SELECT SINGLE zlvl_0233
  FROM ztmm0238
  INTO lv_zlvl
  WHERE werks EQ gt_main-werks
      AND datab LE gt_main-budat
      AND datai GE gt_main-budat
      AND lvorm EQ ''.
*      AND zgubun EQ ''.

  IF lv_zlvl EQ '1'.
    SELECT *
    FROM ztmm0233
    INTO CORRESPONDING FIELDS OF TABLE gt_0233
    WHERE werks EQ gt_main-werks
         AND lifnr EQ gt_main-lifnr
         AND ( zlevel1 EQ gt_main-ztype
           OR zlevel2 EQ gt_main-ztype
           OR zlevel3 EQ gt_main-ztype
           OR zlevel4 EQ gt_main-ztype
           OR zlevel5 EQ gt_main-ztype
           OR zlevel6 EQ gt_main-ztype
           OR zlevel7 EQ gt_main-ztype )
          AND datab LE gt_main-budat
          AND datai GE gt_main-budat
          AND lvorm EQ ''.
  ELSEIF lv_zlvl EQ '2'.
    SELECT *
    FROM ztmm0233
    INTO CORRESPONDING FIELDS OF TABLE gt_0233
    WHERE werks EQ gt_main-werks
         AND lifnr EQ gt_main-lifnr
         AND ( zlevel1 EQ gt_main-zlevel
           OR zlevel2 EQ gt_main-zlevel
           OR zlevel3 EQ gt_main-zlevel
           OR zlevel4 EQ gt_main-zlevel
           OR zlevel5 EQ gt_main-zlevel
           OR zlevel6 EQ gt_main-zlevel
           OR zlevel7 EQ gt_main-zlevel )
          AND datab LE gt_main-budat
          AND datai GE gt_main-budat
          AND lvorm EQ ''.
  ENDIF.

  DESCRIBE TABLE gt_0233 LINES lv_cnt.

  IF lv_cnt GE 2.   "2개 이상이면 우선 실공급업체 동일한 항목 검색.
    LOOP AT gt_0233 WHERE lifnr2 = gt_main-lifnr2.
      MOVE-CORRESPONDING gt_0233 TO lt_0233.
      APPEND lt_0233.
    ENDLOOP.

    IF lt_0233[] IS NOT INITIAL.   "실공급업체 동일 데이터 존재.
      DESCRIBE TABLE lt_0233 LINES lv_cnt2.
      IF lv_cnt2 GE 2.   "실공급업체 동일 데이터 2개 이상이면 가장 최근 등록분.
        SORT lt_0233 DESCENDING BY datab.
        READ TABLE lt_0233 INDEX 1.
*** U1. 정기지급이면 저장된 단가 표시.
        IF lt_0233-zpacond EQ '2'.
          p_danga_0233 = lv_danga.
        ELSE.
*** 입고량+누적량이 목표량을 넘어서면 지원금 X.
          IF lt_0233-zuse EQ 'X'.
            lv_menge = lt_0233-zmenge + gt_main-menge.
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
*** U1. 정기지급이면 저장된 단가 표시.
        IF lt_0233-zpacond EQ '2'.
          p_danga_0233 = lv_danga.
        ELSE.
*** 지급조건과 감가 기준으로 단가 선택.
          IF lt_0233-zuse EQ 'X'.
            lv_menge = lt_0233-zmenge + gt_main-menge.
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
*** U1. 정기지급이면 저장된 단가 표시.
        IF gt_0233-zpacond EQ '2'.
          p_danga_0233 = lv_danga.
        ELSE.
          IF gt_0233-zuse EQ 'X'.
            lv_menge = gt_0233-zmenge + gt_main-menge.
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
*** U1. 정기지급이면 저장된 단가 표시.
        IF gt_0233-zpacond EQ '2'.
          p_danga_0233 = lv_danga.
        ELSE.
          IF gt_0233-zuse EQ 'X'.
            lv_menge = gt_0233-zmenge + gt_main-menge.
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
*** U1. 정기지급이면 저장된 단가 표시.
    IF gt_0233-zpacond EQ '2'.
      p_danga_0233 = lv_danga.
    ELSE.
      IF gt_0233-zuse EQ 'X'.
        lv_menge = gt_0233-zmenge + gt_main-menge.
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
*** U1 입고리스트에서는 아무것도 못가져올 때 저장된 지원금 표시.
*    CLEAR p_danga_0233.
    p_danga_0233 = lv_danga.
  ENDIF.

  CLEAR lv_danga.

ENDFORM.                    " GET_INCENTIVE_0233
*&---------------------------------------------------------------------*
*&      Form  GET_INCENTIVE_0166
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      <--P_GT_MAIN_DANGA_0166  text
*----------------------------------------------------------------------*
FORM get_incentive_0166  CHANGING p_danga_0166.

  DATA: lv_cnt(1) TYPE n.
  DATA: lv_cnt2(1) TYPE n.
**** 고철 업체관리 마스터 상 지역코드.
*  DATA: lv_zcode LIKE ztmm0219-zcode1.
**** 고철 업체관리 마스터 상 지역코드.
*  DATA: lv_zcode2 LIKE ztmm0219-zcode2.
  DATA: lv_index LIKE sy-tabix.
  DATA: lv_cal LIKE ztmm0015-danga VALUE '0.01'.

  DATA: lt_0166 LIKE gt_0166 OCCURS 0 WITH HEADER LINE.

*** U1. 정기지급인 경우 저장된 단가 표시.
  DATA: lv_danga LIKE ztmm0237-danga_0166.

*** 저장 단가 select.
  SELECT SINGLE danga_0166
  FROM ztmm0237
  INTO lv_danga
  WHERE zgno EQ gt_main-zgno.
*** End.
*
**** 16.02.22 기존 지역코드가 -> 상세지역코드로 변경.
**** 고철 업체정보 마스터의 지역코드 Select.
**  SELECT SINGLE zcode1
*  SELECT SINGLE zcode2
*  FROM ztmm0219
*  INTO lv_zcode2
*  WHERE werks EQ gt_main-werks
*       AND lifnr1 EQ gt_main-lifnr
*       AND lifnr2 EQ gt_main-lifnr2.
**       AND zgubun EQ 'X'.
*
*** 운송비 지원금 단가.
  SELECT *
  FROM ztmm0166
  INTO CORRESPONDING FIELDS OF TABLE gt_0166
  WHERE werks EQ gt_main-werks
       AND lifnr EQ gt_main-lifnr
       AND datab LE gt_main-budat
       AND datai GE gt_main-budat
       AND zldrvdis LE gt_main-zdrvdis
       AND zhdrvdis GE gt_main-zdrvdis
*       AND zgubun EQ ''
       AND lvorm EQ ''.

  DESCRIBE TABLE gt_0166 LINES lv_cnt.

  IF lv_cnt GE 2.   "중복되는 항목 존재.
*    LOOP AT gt_0166 WHERE zcode2 IS NOT INITIAL.
*      MOVE-CORRESPONDING gt_0166 TO lt_0166.
*      APPEND lt_0166.
*    ENDLOOP.
*
*    IF lt_0166[] IS NOT INITIAL.   "미스터에 지역코드 존재.
*
**** 16.02.22. 원거리할증 상세지역으로 변경.
***** 원거리할증 마스터에 지역코드 있을 시 실공급업체 마스터의 지역코드와 비교
**      LOOP AT lt_0166.
**        lv_index = sy-tabix.
**        IF lt_0166-region LT 10.
**          CONCATENATE '0' lt_0166-region INTO lt_0166-region.
**        ENDIF.
**        IF lt_0166-region NE lv_zcode.
**          DELETE lt_0166 INDEX lv_index.
**        ENDIF.
**        CLEAR: lt_0166, lv_index.
**      ENDLOOP.
*      LOOP AT lt_0166 WHERE zcode2 <> lv_zcode2.
*        DELETE lt_0166 INDEX sy-tabix.
*      ENDLOOP.
*
*      DESCRIBE TABLE lt_0166 LINES lv_cnt2.
*      IF lv_cnt2 GE 2.   "지역코드 동일 데이터 2개 이상이면 가장 최근 등록분.
*        SORT lt_0166 DESCENDING BY datab.
*        READ TABLE lt_0166 INDEX 1.
**** U1. 정기지급이면 저장된 단가 표시.
*        IF lt_0166-zpacond EQ '2'.
*          p_danga_0166 = lv_danga.
*        ELSE.
*          p_danga_0166 = lt_0166-danga.
*        ENDIF.
*      ELSEIF lv_cnt2 EQ 1.
**** U1. 정기지급이면 저장된 단가 표시.
*        IF lt_0166-zpacond EQ '2'.
*          p_danga_0166 = lv_danga.
*        ELSE.
*          p_danga_0166 = lt_0166-danga.
*        ENDIF.
*      ELSE.
**** 1개면 해당 건 단가 적용.
*        READ TABLE lt_0166 INDEX 1.
**** U1. 정기지급이면 저장된 단가 표시.
*        IF lt_0166-zpacond EQ '2'.
*          p_danga_0166 = lv_danga.
*        ELSE.
*          CLEAR p_danga_0166.
*        ENDIF.
*      ENDIF.
*
*    ELSE.   "마스터에 지역코드가 없음.
*      DESCRIBE TABLE gt_0166 LINES lv_cnt2.
*      IF lv_cnt2 GE 2.
*        SORT gt_0166 DESCENDING BY datab.
*        READ TABLE gt_0166 INDEX 1.
**** U1. 정기지급이면 저장된 단가 표시.
*        IF gt_0166-zpacond EQ '2'.
*          p_danga_0166 = lv_danga.
*        ELSE.
*          p_danga_0166 = gt_0166-danga.
*        ENDIF.
*      ELSEIF lv_cnt2 EQ 1.
**** U1. 정기지급이면 저장된 단가 표시.
*        IF gt_0166-zpacond EQ '2'.
*          p_danga_0166 = lv_danga.
*        ELSE.
*          p_danga_0166 = gt_0166-danga.
*        ENDIF.
*      ELSE.
**** 1개면 해당 건 단가 적용.
*        READ TABLE gt_0166 INDEX 1.
**** U1. 정기지급이면 저장된 단가 표시.
*        IF gt_0166-zpacond EQ '2'.
*          p_danga_0166 = lv_danga.
*        ELSE.
*          CLEAR p_danga_0166.
*        ENDIF.
*      ENDIF.
*    ENDIF.

    IF lv_danga GE lv_cal.
      p_danga_0166 = lv_danga.
    ELSE.
      LOOP AT gt_0166 WHERE zgubun NE 'X'.   "마감 안된 건.
        MOVE-CORRESPONDING gt_0166 TO lt_0166.
        APPEND lt_0166.
      ENDLOOP.

      READ TABLE lt_0166 INDEX 1.

      IF lt_0166-zbdmno IS INITIAL.
        p_danga_0166 = lt_0166-danga.
      ELSE.
        IF lt_0166-zbdmno EQ gt_main-zbdmno_lo.
          p_danga_0166 = lt_0166-danga.
        ELSE.
          CLEAR p_danga_0166.
        ENDIF.
      ENDIF.
    ENDIF.

  ELSEIF lv_cnt EQ 1.
    READ TABLE gt_0166 INDEX 1.
*** U1. 정기지급이면 저장된 단가 표시.
    IF gt_0166-zpacond EQ '2'.
      p_danga_0166 = lv_danga.
    ELSE.
      IF gt_0166-zbdmno IS INITIAL.
        p_danga_0166 = gt_0166-danga.
      ELSE.
*        IF gt_0166-region LT 10.
*          CONCATENATE '0' gt_0166-region INTO gt_0166-region.
*        ENDIF.
        IF gt_0166-zbdmno EQ gt_main-zbdmno_lo.
          p_danga_0166 = gt_0166-danga.
        ELSE.
          CLEAR p_danga_0166.
        ENDIF.
      ENDIF.
    ENDIF.
  ELSE.
*** U1 입고리스트에서는 아무것도 못가져올 때 저장된 지원금 표시.
*    CLEAR p_danga_0229.
    p_danga_0166 = lv_danga.
  ENDIF.

  CLEAR lv_danga.

ENDFORM.                    " GET_INCENTIVE_0166
*&---------------------------------------------------------------------*
*&      Form  DATA_CHANGED
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_GT_MAIN  text
*      -->P_0871   text
*      -->P_ER_DATA_CHANGED  text
*----------------------------------------------------------------------*
FORM data_changed  TABLES   p_gt_itab
                                    USING   p_dynnr
                           p_er_data_changed
                           TYPE REF TO cl_alv_changed_data_protocol.

*-- 입력된 데이타의 오류여부만 CHECK
  DATA : ls_mod_cells  TYPE lvc_s_modi,
         ls_lvc_t_moce TYPE lvc_s_moce,
         lv_row_cnt    LIKE sy-loopc,
         lv_status     LIKE ztmm0149-status.

*  CASE p_dynnr.
*    WHEN '100'.
*      LOOP AT p_er_data_changed->mt_good_cells INTO ls_mod_cells.
**    CLEAR: ls_zsmm0112.
*        READ TABLE p_gt_itab INDEX ls_mod_cells-row_id INTO gs_main_tmp.
*      ENDLOOP.
**    WHEN .
*    WHEN OTHERS.
*  ENDCASE.

ENDFORM.                    " DATA_CHANGED
*&---------------------------------------------------------------------*
*&      Form  GET_GR_AND_IV
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      <--P_GT_MAIN_DANGA_GR  text
*      <--P_GT_MAIN_DANGA_IV  text
*----------------------------------------------------------------------*
FORM get_gr_and_iv  CHANGING p_danga_gr
                             p_danga_iv p_belnr_chk p_dmbtr.

  DATA : lt_xekbe  LIKE ekbe OCCURS 0 WITH HEADER LINE,
         lt_xekbe2 LIKE ekbe OCCURS 0 WITH HEADER LINE,
         lt_xekbes LIKE ekbes OCCURS 0 WITH HEADER LINE.

  DATA: lv_dmbtr1_sum LIKE ekbe-dmbtr.   "입고금액 합계.
  DATA: lv_dmbtr2_sum LIKE ekbe-dmbtr.   "물대 송장 합계.
  DATA: lv_dmbtr3_sum LIKE ekbe-dmbtr.   "추가 차후차변 합계.
  DATA: lv_dmbtr_iv_sum LIKE ekbe-dmbtr.   "추가 차후차변 합계.

  CALL FUNCTION 'ME_READ_HISTORY'
    EXPORTING
      ebeln  = gt_main-ebeln
      ebelp  = gt_main-ebelp
      webre  = ''
    TABLES
      xekbe  = lt_xekbe                   "구매문서별 이력
      xekbes = lt_xekbes.                 "구매오더이력의 품목총계

*** 국내고철은 PO1 = GR1 = IV+n 관계. 취소 시 PO 및 GR이 삭제 되므로
*** 취소 분을 고려하지 않아도 됨.
  LOOP AT lt_xekbe.
    CASE lt_xekbe-vgabe.
      WHEN '1'.  "입고.
        IF lt_xekbe-shkzg EQ 'S'.
          lv_dmbtr1_sum = lv_dmbtr1_sum + lt_xekbe-dmbtr.
        ELSEIF lt_xekbe-shkzg EQ 'H'.
          lv_dmbtr1_sum = lv_dmbtr1_sum - lt_xekbe-dmbtr.
        ENDIF.
      WHEN '2'.  "물대 송장.
        IF lt_xekbe-shkzg EQ 'S'.
          lv_dmbtr2_sum = lv_dmbtr2_sum + lt_xekbe-dmbtr.
        ELSEIF lt_xekbe-shkzg EQ 'H'.
          lv_dmbtr2_sum = lv_dmbtr2_sum - lt_xekbe-dmbtr.
        ENDIF.
      WHEN '3'.  "추가금 차후차변.
        IF lt_xekbe-shkzg EQ 'S'.
          lv_dmbtr3_sum = lv_dmbtr3_sum + lt_xekbe-dmbtr.
          p_belnr_chk = 'X'.
        ELSEIF lt_xekbe-shkzg EQ 'H'.
          lv_dmbtr3_sum = lv_dmbtr3_sum - lt_xekbe-dmbtr.
        ENDIF.
      WHEN OTHERS.
    ENDCASE.
  ENDLOOP.

  lv_dmbtr_iv_sum = lv_dmbtr2_sum + lv_dmbtr3_sum.
  p_dmbtr = lv_dmbtr1_sum.
  p_danga_gr = lv_dmbtr1_sum / lt_xekbe-menge.
  IF lv_dmbtr_iv_sum IS NOT INITIAL.
    p_danga_iv = lv_dmbtr_iv_sum / lt_xekbe-menge.
  ENDIF.


ENDFORM.                    " GET_GR_AND_IV
*&---------------------------------------------------------------------*
*&      Form  GET_INCENTIVE_0234
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      <--P_GT_MAIN_DANGA_0234  text
*----------------------------------------------------------------------*
FORM get_incentive_0234  CHANGING p_danga_0234.

  DATA: lv_cnt(1) TYPE n.
  DATA: lv_zmenge LIKE ztmm0234-zmenge.

*** U1. 정기지급인 경우 저장된 단가 표시.
  DATA: lv_danga LIKE ztmm0237-danga_0234.
  DATA: lv_zlvl LIKE ztmm0238-zlvl_0229.
*** U5.
  DATA: lv_chk(1) TYPE c.
  DATA: lv_loop(1) TYPE n.

  CLEAR lv_chk.

*** 저장 단가 select.
  SELECT SINGLE danga_0234
  FROM ztmm0237
  INTO lv_danga
  WHERE zgno EQ gt_main-zgno.
*** End.

*** 지원금 단가 선택 시 우선 등급선택기준을 통해 적용등급 선택.
*** 선택 기준이 1 = 검수등급. 2 = 판정등급.
  SELECT SINGLE zlvl_0234
  FROM ztmm0238
  INTO lv_zlvl
  WHERE werks EQ gt_main-werks
      AND datab LE gt_main-budat
      AND datai GE gt_main-budat
      AND lvorm EQ ''.
*      AND zgubun EQ ''.

*** U4. 16.03.17. 수량인센티브의 등급은 예외 등급으로 변경.
* - 수량인센티브의 등급을 찾으면 지원금 미적용.
* - 못찾았을 경우 지원금 적용.

*** 수량인센티브는 등급이 존재하는 인티와 그렇지 않은 인티로 구분해서 태움.
*** 마스터 상에 등급이 존재하는 인티를 우선 탐색.
  IF lv_zlvl EQ '1'.
    SELECT *
    FROM ztmm0234
    INTO CORRESPONDING FIELDS OF TABLE gt_0234
    WHERE werks EQ gt_main-werks
         AND lifnr EQ gt_main-lifnr
         AND ( zlevel1 EQ gt_main-ztype
           OR zlevel2 EQ gt_main-ztype
           OR zlevel3 EQ gt_main-ztype
           OR zlevel4 EQ gt_main-ztype
           OR zlevel5 EQ gt_main-ztype
           OR zlevel6 EQ gt_main-ztype )
          AND datab LE gt_main-budat
          AND datai GE gt_main-budat
          AND lvorm EQ ''.
  ELSEIF lv_zlvl EQ '2'.
    SELECT *
    FROM ztmm0234
    INTO CORRESPONDING FIELDS OF TABLE gt_0234
    WHERE werks EQ gt_main-werks
         AND lifnr EQ gt_main-lifnr
         AND ( zlevel1 EQ gt_main-zlevel
           OR zlevel2 EQ gt_main-zlevel
           OR zlevel3 EQ gt_main-zlevel
           OR zlevel4 EQ gt_main-zlevel
           OR zlevel5 EQ gt_main-zlevel
           OR zlevel6 EQ gt_main-zlevel )
          AND datab LE gt_main-budat
          AND datai GE gt_main-budat
          AND lvorm EQ ''.
  ENDIF.

  IF gt_0234[] IS INITIAL. "존재하지 않으면 등급이 없는 인티 탐색.
    SELECT *
    FROM ztmm0234
    INTO CORRESPONDING FIELDS OF TABLE gt_0234
    WHERE werks EQ gt_main-werks
         AND lifnr EQ gt_main-lifnr
          AND datab LE gt_main-budat
          AND datai GE gt_main-budat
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
*** U1. 정기지급이면 저장된 단가 표시.
    IF gt_0234-zpacond EQ '2'.
      p_danga_0234 = lv_danga.
    ELSE.
      lv_zmenge = gt_0234-zmenge + gt_main-menge.
*      IF ( lv_zmenge GE gt_0234-bmenge1 AND lv_zmenge LT gt_0234-bmenge2 ).
*        p_danga_0234 = gt_0234-danga1.
*      ELSEIF ( lv_zmenge GE gt_0234-bmenge2 AND lv_zmenge LT gt_0234-bmenge3 ).
*        p_danga_0234 = gt_0234-danga2.
*      ELSEIF ( lv_zmenge GE gt_0234-bmenge3 AND lv_zmenge LT gt_0234-bmenge4 ).
*        p_danga_0234 = gt_0234-danga3.
*      ELSEIF ( lv_zmenge GE gt_0234-bmenge4 AND lv_zmenge LT gt_0234-bmenge5 ).
*        p_danga_0234 = gt_0234-danga4.
*      ELSEIF ( lv_zmenge GE gt_0234-bmenge5 AND lv_zmenge LT gt_0234-bmenge6 ).
*        p_danga_0234 = gt_0234-danga5.
*      ELSEIF ( lv_zmenge GE gt_0234-bmenge6 AND lv_zmenge LT gt_0234-bmenge7 ).
*        p_danga_0234 = gt_0234-danga6.
*      ELSEIF lv_zmenge GE gt_0234-bmenge7.
*        p_danga_0234 = gt_0234-danga7.
*      ENDIF.
*** 목표량이 몇 건 등록된지 체크.
      IF gt_0234-bmenge1 > 0 AND gt_0234-bmenge2 < 1.
        lv_loop = 1.
      ELSEIF gt_0234-bmenge2 > 0 AND gt_0234-bmenge3 < 1.
        lv_loop = 2.
      ELSEIF gt_0234-bmenge3 > 0 AND gt_0234-bmenge4 < 1.
        lv_loop = 3.
      ELSEIF gt_0234-bmenge4 > 0 AND gt_0234-bmenge5 < 1.
        lv_loop = 4.
      ELSEIF gt_0234-bmenge5 > 0 AND gt_0234-bmenge6 < 1.
        lv_loop = 5.
      ELSEIF gt_0234-bmenge6 > 0 AND gt_0234-bmenge7 < 1.
        lv_loop = 6.
      ELSEIF gt_0234-bmenge7 > 0.
        lv_loop = 7.
      ENDIF.

      CASE lv_loop.
        WHEN 1.
          IF lv_zmenge GE gt_0234-bmenge1.
            p_danga_0234 = gt_0234-danga1.
          ENDIF.
        WHEN 2.
          IF ( lv_zmenge GE gt_0234-bmenge1 AND lv_zmenge LT gt_0234-bmenge2 ).
            p_danga_0234 = gt_0234-danga1.
          ELSEIF lv_zmenge GE gt_0234-bmenge2.
            p_danga_0234 = gt_0234-danga2.
          ENDIF.
        WHEN 3.
          IF ( lv_zmenge GE gt_0234-bmenge1 AND lv_zmenge LT gt_0234-bmenge2 ).
            p_danga_0234 = gt_0234-danga1.
          ELSEIF ( lv_zmenge GE gt_0234-bmenge2 AND lv_zmenge LT gt_0234-bmenge3 ).
            p_danga_0234 = gt_0234-danga2.
          ELSEIF lv_zmenge GE gt_0234-bmenge3.
            p_danga_0234 = gt_0234-danga3.
          ENDIF.
        WHEN 4.
          IF ( lv_zmenge GE gt_0234-bmenge1 AND lv_zmenge LT gt_0234-bmenge2 ).
            p_danga_0234 = gt_0234-danga1.
          ELSEIF ( lv_zmenge GE gt_0234-bmenge2 AND lv_zmenge LT gt_0234-bmenge3 ).
            p_danga_0234 = gt_0234-danga2.
          ELSEIF ( lv_zmenge GE gt_0234-bmenge3 AND lv_zmenge LT gt_0234-bmenge4 ).
            p_danga_0234 = gt_0234-danga3.
          ELSEIF lv_zmenge GE gt_0234-bmenge4.
            p_danga_0234 = gt_0234-danga4.
          ENDIF.
        WHEN 5.
          IF ( lv_zmenge GE gt_0234-bmenge1 AND lv_zmenge LT gt_0234-bmenge2 ).
            p_danga_0234 = gt_0234-danga1.
          ELSEIF ( lv_zmenge GE gt_0234-bmenge2 AND lv_zmenge LT gt_0234-bmenge3 ).
            p_danga_0234 = gt_0234-danga2.
          ELSEIF ( lv_zmenge GE gt_0234-bmenge3 AND lv_zmenge LT gt_0234-bmenge4 ).
            p_danga_0234 = gt_0234-danga3.
          ELSEIF ( lv_zmenge GE gt_0234-bmenge4 AND lv_zmenge LT gt_0234-bmenge5 ).
            p_danga_0234 = gt_0234-danga4.
          ELSEIF lv_zmenge GE gt_0234-bmenge5.
            p_danga_0234 = gt_0234-danga5.
          ENDIF.
        WHEN 6.
          IF ( lv_zmenge GE gt_0234-bmenge1 AND lv_zmenge LT gt_0234-bmenge2 ).
            p_danga_0234 = gt_0234-danga1.
          ELSEIF ( lv_zmenge GE gt_0234-bmenge2 AND lv_zmenge LT gt_0234-bmenge3 ).
            p_danga_0234 = gt_0234-danga2.
          ELSEIF ( lv_zmenge GE gt_0234-bmenge3 AND lv_zmenge LT gt_0234-bmenge4 ).
            p_danga_0234 = gt_0234-danga3.
          ELSEIF ( lv_zmenge GE gt_0234-bmenge4 AND lv_zmenge LT gt_0234-bmenge5 ).
            p_danga_0234 = gt_0234-danga4.
          ELSEIF ( lv_zmenge GE gt_0234-bmenge5 AND lv_zmenge LT gt_0234-bmenge6 ).
            p_danga_0234 = gt_0234-danga5.
          ELSEIF lv_zmenge GE gt_0234-bmenge6.
            p_danga_0234 = gt_0234-danga6.
          ENDIF.
        WHEN 7.
          IF ( lv_zmenge GE gt_0234-bmenge1 AND lv_zmenge LT gt_0234-bmenge2 ).
            p_danga_0234 = gt_0234-danga1.
          ELSEIF ( lv_zmenge GE gt_0234-bmenge2 AND lv_zmenge LT gt_0234-bmenge3 ).
            p_danga_0234 = gt_0234-danga2.
          ELSEIF ( lv_zmenge GE gt_0234-bmenge3 AND lv_zmenge LT gt_0234-bmenge4 ).
            p_danga_0234 = gt_0234-danga3.
          ELSEIF ( lv_zmenge GE gt_0234-bmenge4 AND lv_zmenge LT gt_0234-bmenge5 ).
            p_danga_0234 = gt_0234-danga4.
          ELSEIF ( lv_zmenge GE gt_0234-bmenge5 AND lv_zmenge LT gt_0234-bmenge6 ).
            p_danga_0234 = gt_0234-danga5.
          ELSEIF ( lv_zmenge GE gt_0234-bmenge6 AND lv_zmenge LT gt_0234-bmenge7 ).
            p_danga_0234 = gt_0234-danga6.
          ELSEIF lv_zmenge GE gt_0234-bmenge7.
            p_danga_0234 = gt_0234-danga7.
          ENDIF.
        WHEN OTHERS.
      ENDCASE.
    ENDIF.
  ELSEIF lv_cnt EQ 1.
    READ TABLE gt_0234 INDEX 1.
*** U1. 정기지급이면 저장된 단가 표시.
    IF gt_0234-zpacond EQ '2'.
      p_danga_0234 = lv_danga.
    ELSE.
      lv_zmenge = gt_0234-zmenge + gt_main-menge.
*      IF ( lv_zmenge GE gt_0234-bmenge1 AND lv_zmenge LT gt_0234-bmenge2 ).
*        p_danga_0234 = gt_0234-danga1.
*      ELSEIF ( lv_zmenge GE gt_0234-bmenge2 AND lv_zmenge LT gt_0234-bmenge3 ).
*        p_danga_0234 = gt_0234-danga2.
*      ELSEIF ( lv_zmenge GE gt_0234-bmenge3 AND lv_zmenge LT gt_0234-bmenge4 ).
*        p_danga_0234 = gt_0234-danga3.
*      ELSEIF ( lv_zmenge GE gt_0234-bmenge4 AND lv_zmenge LT gt_0234-bmenge5 ).
*        p_danga_0234 = gt_0234-danga4.
*      ELSEIF ( lv_zmenge GE gt_0234-bmenge5 AND lv_zmenge LT gt_0234-bmenge6 ).
*        p_danga_0234 = gt_0234-danga5.
*      ELSEIF ( lv_zmenge GE gt_0234-bmenge6 AND lv_zmenge LT gt_0234-bmenge7 ).
*        p_danga_0234 = gt_0234-danga6.
*      ELSEIF lv_zmenge GE gt_0234-bmenge7.
*        p_danga_0234 = gt_0234-danga7.
*      ENDIF.
*** 목표량이 몇 건 등록된지 체크.
      IF gt_0234-bmenge1 > 0 AND gt_0234-bmenge2 < 1.
        lv_loop = 1.
      ELSEIF gt_0234-bmenge2 > 0 AND gt_0234-bmenge3 < 1.
        lv_loop = 2.
      ELSEIF gt_0234-bmenge3 > 0 AND gt_0234-bmenge4 < 1.
        lv_loop = 3.
      ELSEIF gt_0234-bmenge4 > 0 AND gt_0234-bmenge5 < 1.
        lv_loop = 4.
      ELSEIF gt_0234-bmenge5 > 0 AND gt_0234-bmenge6 < 1.
        lv_loop = 5.
      ELSEIF gt_0234-bmenge6 > 0 AND gt_0234-bmenge7 < 1.
        lv_loop = 6.
      ELSEIF gt_0234-bmenge7 > 0.
        lv_loop = 7.
      ENDIF.

      CASE lv_loop.
        WHEN 1.
          IF lv_zmenge GE gt_0234-bmenge1.
            p_danga_0234 = gt_0234-danga1.
          ENDIF.
        WHEN 2.
          IF ( lv_zmenge GE gt_0234-bmenge1 AND lv_zmenge LT gt_0234-bmenge2 ).
            p_danga_0234 = gt_0234-danga1.
          ELSEIF lv_zmenge GE gt_0234-bmenge2.
            p_danga_0234 = gt_0234-danga2.
          ENDIF.
        WHEN 3.
          IF ( lv_zmenge GE gt_0234-bmenge1 AND lv_zmenge LT gt_0234-bmenge2 ).
            p_danga_0234 = gt_0234-danga1.
          ELSEIF ( lv_zmenge GE gt_0234-bmenge2 AND lv_zmenge LT gt_0234-bmenge3 ).
            p_danga_0234 = gt_0234-danga2.
          ELSEIF lv_zmenge GE gt_0234-bmenge3.
            p_danga_0234 = gt_0234-danga3.
          ENDIF.
        WHEN 4.
          IF ( lv_zmenge GE gt_0234-bmenge1 AND lv_zmenge LT gt_0234-bmenge2 ).
            p_danga_0234 = gt_0234-danga1.
          ELSEIF ( lv_zmenge GE gt_0234-bmenge2 AND lv_zmenge LT gt_0234-bmenge3 ).
            p_danga_0234 = gt_0234-danga2.
          ELSEIF ( lv_zmenge GE gt_0234-bmenge3 AND lv_zmenge LT gt_0234-bmenge4 ).
            p_danga_0234 = gt_0234-danga3.
          ELSEIF lv_zmenge GE gt_0234-bmenge4.
            p_danga_0234 = gt_0234-danga4.
          ENDIF.
        WHEN 5.
          IF ( lv_zmenge GE gt_0234-bmenge1 AND lv_zmenge LT gt_0234-bmenge2 ).
            p_danga_0234 = gt_0234-danga1.
          ELSEIF ( lv_zmenge GE gt_0234-bmenge2 AND lv_zmenge LT gt_0234-bmenge3 ).
            p_danga_0234 = gt_0234-danga2.
          ELSEIF ( lv_zmenge GE gt_0234-bmenge3 AND lv_zmenge LT gt_0234-bmenge4 ).
            p_danga_0234 = gt_0234-danga3.
          ELSEIF ( lv_zmenge GE gt_0234-bmenge4 AND lv_zmenge LT gt_0234-bmenge5 ).
            p_danga_0234 = gt_0234-danga4.
          ELSEIF lv_zmenge GE gt_0234-bmenge5.
            p_danga_0234 = gt_0234-danga5.
          ENDIF.
        WHEN 6.
          IF ( lv_zmenge GE gt_0234-bmenge1 AND lv_zmenge LT gt_0234-bmenge2 ).
            p_danga_0234 = gt_0234-danga1.
          ELSEIF ( lv_zmenge GE gt_0234-bmenge2 AND lv_zmenge LT gt_0234-bmenge3 ).
            p_danga_0234 = gt_0234-danga2.
          ELSEIF ( lv_zmenge GE gt_0234-bmenge3 AND lv_zmenge LT gt_0234-bmenge4 ).
            p_danga_0234 = gt_0234-danga3.
          ELSEIF ( lv_zmenge GE gt_0234-bmenge4 AND lv_zmenge LT gt_0234-bmenge5 ).
            p_danga_0234 = gt_0234-danga4.
          ELSEIF ( lv_zmenge GE gt_0234-bmenge5 AND lv_zmenge LT gt_0234-bmenge6 ).
            p_danga_0234 = gt_0234-danga5.
          ELSEIF lv_zmenge GE gt_0234-bmenge6.
            p_danga_0234 = gt_0234-danga6.
          ENDIF.
        WHEN 7.
          IF ( lv_zmenge GE gt_0234-bmenge1 AND lv_zmenge LT gt_0234-bmenge2 ).
            p_danga_0234 = gt_0234-danga1.
          ELSEIF ( lv_zmenge GE gt_0234-bmenge2 AND lv_zmenge LT gt_0234-bmenge3 ).
            p_danga_0234 = gt_0234-danga2.
          ELSEIF ( lv_zmenge GE gt_0234-bmenge3 AND lv_zmenge LT gt_0234-bmenge4 ).
            p_danga_0234 = gt_0234-danga3.
          ELSEIF ( lv_zmenge GE gt_0234-bmenge4 AND lv_zmenge LT gt_0234-bmenge5 ).
            p_danga_0234 = gt_0234-danga4.
          ELSEIF ( lv_zmenge GE gt_0234-bmenge5 AND lv_zmenge LT gt_0234-bmenge6 ).
            p_danga_0234 = gt_0234-danga5.
          ELSEIF ( lv_zmenge GE gt_0234-bmenge6 AND lv_zmenge LT gt_0234-bmenge7 ).
            p_danga_0234 = gt_0234-danga6.
          ELSEIF lv_zmenge GE gt_0234-bmenge7.
            p_danga_0234 = gt_0234-danga7.
          ENDIF.
        WHEN OTHERS.
      ENDCASE.
    ENDIF.
  ELSE.
*** U1 입고리스트에서는 아무것도 못가져올 때 저장된 지원금 표시.
*    CLEAR p_danga_0234.
    p_danga_0234 = lv_danga.
  ENDIF.
  CLEAR lv_zmenge.
  CLEAR: lv_danga, lv_loop.

ENDFORM.                    " GET_INCENTIVE_0234
*&---------------------------------------------------------------------*
*&      Form  GET_INCENTIVE_0235
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      <--P_GT_MAIN_DANGA_0235  text
*----------------------------------------------------------------------*
FORM get_incentive_0235  CHANGING p_danga_0235.

  DATA: lv_cnt(1) TYPE n.
*** U1. 정기지급인 경우 저장된 단가 표시.
  DATA: lv_danga LIKE ztmm0237-danga_0235.

*** 저장 단가 select.
  SELECT SINGLE danga_0235
  FROM ztmm0237
  INTO lv_danga
  WHERE zgno EQ gt_main-zgno.
*** End.

  SELECT *
  FROM ztmm0235
  INTO CORRESPONDING FIELDS OF TABLE gt_0235
  WHERE werks EQ gt_main-werks
       AND lifnr EQ gt_main-lifnr
       AND datab LE gt_main-budat
       AND datai GE gt_main-budat
*       AND zgubun EQ ''     "마감되지 않은 건.
       AND lvorm EQ ''.

  DESCRIBE TABLE gt_0235 LINES lv_cnt.

  IF lv_cnt GE 2.
    SORT gt_0235 DESCENDING BY datab.
    READ TABLE gt_0235 INDEX 1.
*** U1. 정기지급이면 저장된 단가 표시.
    IF gt_0235-zpacond EQ '2'.
      p_danga_0235 = lv_danga.
    ELSE.
      p_danga_0235 = gt_0235-danga.
    ENDIF.
  ELSEIF lv_cnt EQ 1.
    READ TABLE gt_0235 INDEX 1.
*** U1. 정기지급이면 저장된 단가 표시.
    IF gt_0235-zpacond EQ '2'.
      p_danga_0235 = lv_danga.
    ELSE.
      p_danga_0235 = gt_0235-danga.
    ENDIF.
  ELSE.
*** U1 입고리스트에서는 아무것도 못가져올 때 저장된 지원금 표시.
*    CLEAR p_danga_0235.
    p_danga_0235 = lv_danga.
  ENDIF.

  CLEAR lv_danga.

ENDFORM.                    " GET_INCENTIVE_0235
*&---------------------------------------------------------------------*
*&      Form  GET_INCENTIVE_0236
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      <--P_GT_MAIN_DANGA_0236  text
*----------------------------------------------------------------------*
FORM get_incentive_0236  CHANGING p_danga_0236.

*** 수량인센티브 추정은 입고리스트에서 참고 값으로만 활용 되므로 로직 불필요.
*** -> 수량인센티브 추정에서 일일 수량인센티브로 변경.
  DATA: lv_cnt(1) TYPE n.
  DATA: lv_zmenge LIKE ztmm0234-zmenge.
*** U1. 정기지급인 경우 저장된 단가 표시.
  DATA: lv_danga LIKE ztmm0237-danga_0236.

*** 저장 단가 select.
  SELECT SINGLE danga_0234
  FROM ztmm0237
  INTO lv_danga
  WHERE zgno EQ gt_main-zgno.
*** End.

  SELECT *
  FROM ztmm0236
  INTO CORRESPONDING FIELDS OF TABLE gt_0236
  WHERE werks EQ gt_main-werks
       AND lifnr EQ gt_main-lifnr
       AND datab LE gt_main-budat
       AND datai GE gt_main-budat
       AND lvorm EQ ''.
*       AND zgubun EQ ''.

  DESCRIBE TABLE gt_0236 LINES lv_cnt.

  IF lv_cnt GE 2.
    SORT gt_0236 DESCENDING BY datab.
    READ TABLE gt_0236 INDEX 1.
    IF gt_0236-zpacond EQ '2'.
      p_danga_0236 = lv_danga.
    ELSE.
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
    ENDIF.
  ELSEIF lv_cnt EQ 1.
    READ TABLE gt_0236 INDEX 1.
    IF gt_0236-zpacond EQ '2'.
      p_danga_0236 = lv_danga.
    ELSE.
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
    ENDIF.
  ELSE.
    p_danga_0236 = lv_danga.
  ENDIF.
  CLEAR lv_danga.
  CLEAR lv_zmenge.

ENDFORM.                    " GET_INCENTIVE_0236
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

  DATA: lv_url(300)     TYPE c.

  CLEAR : gs_main.
  READ TABLE gt_main INDEX e_row INTO gs_main.
  CHECK sy-subrc  = 0.

  CASE e_column.

    WHEN 'EBELN' OR 'EBELP'.   "구매오더(PO) 번호
*       구매오더(PO) 번호에 해당하는 상세정보 조회
      IF NOT gs_main-ebeln IS INITIAL.
        SET PARAMETER ID 'BES' FIELD gs_main-ebeln. "구매오더(PO) 번호
        CALL TRANSACTION 'ME23N' AND SKIP FIRST SCREEN.                    "구매오더 조회화면
      ENDIF.

    WHEN 'BELNR_GR'.   "입고문서 번호 (=자재문서 번호)
      IF NOT gs_main-mblnr IS INITIAL.
        SET PARAMETER ID 'MBN' FIELD gs_main-mblnr.  "입고문서 번호
        SET PARAMETER ID 'MJA' FIELD gs_main-mjahr.  "입고문서 년도
*         입고 번호에 해당하는 상세정보 조회
        CALL FUNCTION 'MIGO_DIALOG'
          EXPORTING
            i_action            = 'A04'
            i_refdoc            = 'R02'
            i_notree            = 'X'
*           i_no_auth_check     =
            i_skip_first_screen = 'X'
*           i_deadend           = 'X'
            i_okcode            = 'OK_GO'
*           i_leave_after_post  =
*           i_new_rollarea      = 'X'
*           i_sytcode           =
*           i_ebeln             =
*           i_ebelp             =
            i_mblnr             = gs_main-mblnr
            i_mjahr             = gs_main-mjahr
*           i_zeile             = gs_main-buzei_gr
          EXCEPTIONS
            illegal_combination = 1
            OTHERS              = 2.
      ENDIF.

    WHEN 'ZVHNO'.   "차량번호 클릭 시 차량관제 화면 링크.
      CLEAR lv_url.
      CONCATENATE 'http://stms.dongkuksteel.com:8088/stms/monitoring/overall/detail/'
                  gs_main-zcamano
             INTO lv_url.

      CALL FUNCTION 'CALL_BROWSER'
        EXPORTING
          url                    = lv_url
          new_window             = 'X'
          browser_type           = ' '
          contextstring          = 'Business Browser'
        EXCEPTIONS
          frontend_not_supported = 1
          frontend_error         = 2
          prog_not_found         = 3
          no_batch               = 4
          unspecified_error      = 5
          OTHERS                 = 6.

    WHEN  OTHERS.
*        do nothing
  ENDCASE.

ENDFORM.                    " DOUBLE_CLICK
*&---------------------------------------------------------------------*
*&      Form  GET_INCENTIVE_0241
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      <--P_GT_MAIN_DANGA_DSME  text
*----------------------------------------------------------------------*
FORM get_incentive_0241  CHANGING p_danga_dsme.

  DATA: lv_cnt(10) TYPE n.

  SELECT *
  FROM ztmm0241
  INTO CORRESPONDING FIELDS OF TABLE gt_0241
  WHERE werks EQ gt_main-werks
       AND lifnr EQ gt_main-lifnr
       AND ( zlevel1 EQ gt_main-zlevel
         OR zlevel2 EQ gt_main-zlevel
         OR zlevel3 EQ gt_main-zlevel
         OR zlevel4 EQ gt_main-zlevel
         OR zlevel5 EQ gt_main-zlevel
         OR zlevel6 EQ gt_main-zlevel
         OR zlevel7 EQ gt_main-zlevel )
        AND datab LE gt_main-budat
        AND datai GE gt_main-budat
        AND zgubun EQ ''
        AND lvorm EQ ''.

  DESCRIBE TABLE gt_0241 LINES lv_cnt.
  IF lv_cnt GT 2.
    SORT gt_0241 DESCENDING BY datab.
    READ TABLE gt_0241 INDEX 1.
    IF gt_0241-zpacond EQ '2'.
      p_danga_dsme = gt_0241-danga.
    ELSE.
      CLEAR p_danga_dsme.
    ENDIF.
  ELSEIF lv_cnt EQ 1.
*** 1개면 해당 건 단가 적용.
    READ TABLE gt_0241 INDEX 1.
    IF gt_0241-zpacond EQ '2'.
      p_danga_dsme = gt_0241-danga.
    ELSE.
      CLEAR p_danga_dsme.
    ENDIF.
  ELSE.   "없음.
    CLEAR  p_danga_dsme.
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  GET_FLEXIBLE_EXTRA
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      <--P_GT_MAIN_DANGA_A01  text
*      <--P_GT_MAIN_DANGA_A02  text
*      <--P_GT_MAIN_DANGA_A03  text
*      <--P_GT_MAIN_DANGA_A04  text
*      <--P_GT_MAIN_DANGA_A05  text
*      <--P_GT_MAIN_DANGA_A06  text
*      <--P_GT_MAIN_DANGA_A07  text
*      <--P_GT_MAIN_DANGA_A08  text
*      <--P_GT_MAIN_DANGA_A09  text
*      <--P_GT_MAIN_DANGA_A10  text
*      <--P_GT_MAIN_DANGA_A11  text
*      <--P_GT_MAIN_DANGA_A12  text
*      <--P_GT_MAIN_DANGA_A13  text
*----------------------------------------------------------------------*
FORM get_flexible_extra  CHANGING p_danga_a01
                                              p_danga_a02
                                              p_danga_a03
                                              p_danga_a04
                                              p_danga_a05
                                              p_danga_a06
                                              p_danga_a07
                                              p_danga_a08
                                              p_danga_a09
                                              p_danga_a10
                                              p_danga_a11
                                              p_danga_a12
                                              p_danga_a13
                                              p_danga_a14
                                              p_danga_a15
                                              p_danga_a16
                                              p_netpr.


  DATA: lv_chk(1) TYPE c.
  DATA: lv_gubun(1).
  DATA: lv_zscexnp LIKE ztmm0269-zscexnp.
  DATA: lv_danga LIKE ztmm0269-danga.
  DATA: lv_netpr LIKE ztmm0269-zfixed.
  DATA: lv_a01 LIKE ztmm0237-danga_a01,
        lv_a02 LIKE ztmm0237-danga_a02,
        lv_a03 LIKE ztmm0237-danga_a03,
        lv_a04 LIKE ztmm0237-danga_a04,
        lv_a05 LIKE ztmm0237-danga_a05,
        lv_a06 LIKE ztmm0237-danga_a06,
        lv_a07 LIKE ztmm0237-danga_a07,
        lv_a08 LIKE ztmm0237-danga_a08,
        lv_a09 LIKE ztmm0237-danga_a09,
        lv_a10 LIKE ztmm0237-danga_a10,
        lv_a11 LIKE ztmm0237-danga_a11,
        lv_a12 LIKE ztmm0237-danga_a12,
        lv_a13 LIKE ztmm0237-danga_a13,
        lv_a14 LIKE ztmm0237-danga_a14,   "품질단가
        lv_a15 LIKE ztmm0237-danga_a15,
        lv_a16 LIKE ztmm0237-danga_a16,
        lv_sum LIKE ztmm0237-danga_a15.


  DATA: BEGIN OF lt_danga OCCURS 0,
          zgno LIKE ztmm0237-zgno,
          a01  LIKE ztmm0237-danga_a01,
          a02  LIKE ztmm0237-danga_a02,
          a03  LIKE ztmm0237-danga_a03,
          a04  LIKE ztmm0237-danga_a04,
          a05  LIKE ztmm0237-danga_a05,
          a06  LIKE ztmm0237-danga_a06,
          a07  LIKE ztmm0237-danga_a07,
          a08  LIKE ztmm0237-danga_a08,
          a09  LIKE ztmm0239-danga_a09,   "ztmm0237-danga_a09,
          a10  LIKE ztmm0237-danga_a10,
          a11  LIKE ztmm0237-danga_a11,
          a12  LIKE ztmm0237-danga_a12,
          a13  LIKE ztmm0239-danga_a13,     "ztmm0237-danga_a13
          a14  LIKE ztmm0237-danga_a14,
          a15  LIKE ztmm0237-danga_a15,
          a16  LIKE ztmm0237-danga_a16,
        END OF lt_danga.

  DATA: lv_appst1   LIKE ztmm0242-appst1.

  SELECT *
  INTO CORRESPONDING FIELDS OF TABLE gt_0268
  FROM ztmm0268
  WHERE werks EQ gt_main-werks
       AND datab LE gt_main-budat
       AND datbi GE gt_main-budat
       AND lifnr EQ gt_main-lifnr      "공급업체 같은 건.
       AND lvorm EQ ''.   "삭제지시자
*       AND zgubun EQ ''.   "대상은 마감이랑 상관없이.
*       AND zpacond EQ '2'.   "정기지급 건만.

*** Cross납품 추가단가 정보 Get
  IF gt_main-werks = '2000'.
    SELECT *
    APPENDING CORRESPONDING FIELDS OF TABLE gt_0268
      FROM ztmm0268
     WHERE zscextt EQ 'A03'
       AND werks   EQ '3000'
       AND datab   LE gt_main-budat
       AND datbi   GE gt_main-budat
       AND lifnr   EQ gt_main-lifnr  "공급업체 같은 건.
       AND lvorm   EQ ''       "삭제지시자
       AND zgubun  EQ ''       "마감지시자.
       AND zpacond EQ '1'      "정기지급 건만.
       AND zcrssfg EQ 'X'.     "Cross납품 지시자

  ELSEIF gt_main-werks = '3000'.
    SELECT *
    APPENDING CORRESPONDING FIELDS OF TABLE gt_0268
      FROM ztmm0268
     WHERE zscextt EQ 'A03'
       AND werks   EQ '2000'
       AND datab   LE gt_main-budat
       AND datbi   GE gt_main-budat
       AND lifnr   EQ gt_main-lifnr  "공급업체 같은 건.
       AND lvorm   EQ ''       "삭제지시자
       AND zgubun  EQ ''       "마감지시자.
       AND zpacond EQ '1'      "정기지급 건만.
       AND zcrssfg EQ 'X'.     "Cross납품 지시자
  ENDIF.

*** 해당 추가단가 들 중 실공급업체가 존재하는 건들은
*** 실공급업체가 동일하지 않을 시 삭제.
  LOOP AT gt_0268.

    CLEAR: lv_zscexnp, lv_danga, lv_chk,
    lv_a01, lv_a02, lv_a03, lv_a04, lv_a05, lv_a06,
    lv_a07, lv_a08, lv_a09, lv_a10, lv_a11, lv_a12,
    lv_a13, lv_a14, lv_a15, lv_a16, lv_sum.

    "디버깅 포인트

*** 우선 해당 건의 지급조건에 따라 저장된 단가를 우선 Select.
*** 지급조건에 의해 정기지급인 경우는 무조건 저장단가를 표시.
*** 월마감인 경우는 저장단가(ZTMM0239에 X) 없을 경우 계산해서.
    "(220907_바로위 로직때문에  월마감시 추가단가를 지워서 0으로 되어있늕것을 가져올때
    "               단가썸이 0원이라서 스크랩단가를 계산해서 가져오게 되어있다.
    "              즉,  입고리스트에서는 저장단가가 All 0원이니 0원으로 나와야 하는게 맞다.
    "                    해당 로직은 22.1월에 추가된로직으로 확인된다.
    "               변경(9/7) _(현업 한찬정차장 최종확인)
    "               프로그램은 그대로이니 이런케이스가 없었던거 맞다고 함(로직 수정이 맞음)
    "정리)현재     월말추가단가가 하나라도 ztmm0239에 있으면 그대로 입고리스트에서 보여주고
    "                                        하나라도 ztmm02398에 없다면 Func으로 계산해서 보여줌.
**** 22.09.19_위의 주석해놓은 로직을 아래와 같은 사유로 조회조건에 Option으로 프로그램 수정함
    "기존에 담당자들이 0285에서 월말지급송장 처리시 0285조회후 다운로드해서 입고단가에 는
    "표시되어있지 않은  월말추가단가 표시된 부분을 가지고 월말을 줄지를 엑셀로 계산해서 대상을 선정한다고 함.
    "즉, 위의 로직대로 수정해놨더니 방금설명한 부분의 현업작업이 안되는 문제가 발생한다고 함(From.이다미)
    "그래서 전산에서 제안을 했고 아래와 같이 로직 변경하기로 함(WIth.이다미&한찬정)
    "확정전 => 처리한 월말추가단가가 0원이나  0원이더라도 추가단가가 맞으면 표시를 해줌(단, 입고단가에는 합이 안된다.)
    "확정후 => 처리한 월말추가단가가  0원이면 입고리스트에 표시를 안해줌(실제 처리한게 있을때만 표시를 하게 하는 기능)(
    IF gt_0268-zpacond EQ '1'.
      SELECT
        zgno
        danga_a01 AS a01
        danga_a02 AS a02
        danga_a03 AS a03
        danga_a04 AS a04
        danga_a05 AS a05
        danga_a06 AS a06
        danga_a07 AS a07
        danga_a08 AS a08
        danga_a09 AS a09
        danga_a10 AS a10
        danga_a11 AS a11
        danga_a12 AS a12
        danga_a13 AS a13
        danga_a14 AS a14    "품질단가
        danga_a15 AS a15    "계약구매(조건)
        danga_a16 AS a16
      INTO CORRESPONDING FIELDS OF TABLE lt_danga
      FROM ztmm0239
      WHERE zgno EQ gt_main-zgno.

      READ TABLE lt_danga INDEX 1.
      lv_sum = lt_danga-a01 + lt_danga-a02 +
               lt_danga-a03 + lt_danga-a04 +
               lt_danga-a05 +
               lt_danga-a06 + lt_danga-a07 +
               lt_danga-a08 + lt_danga-a09 +
               lt_danga-a10 + lt_danga-a11 +
               lt_danga-a12 + lt_danga-a13 +
               lt_danga-a14 + lt_danga-a15 +
               lt_danga-a16.

      IF lt_danga[] IS INITIAL OR lv_sum IS INITIAL.                               "220907-----------------------*(10개)
        "*******************************************************************************
        IF p_con = 'X'.  "  확정전(즉, 월마감송장처리전 월중에는 추가단가(0238)을 바라본다)
          IF gt_0268-lifnr2 IS NOT INITIAL.  "실공급업체가 존재할 때.
            IF gt_0268-lifnr2 EQ gt_main-lifnr2.  "실공급업체가 같으면.
*** 단가 적용 Function call.
              IF gt_0268-zgubun IS INITIAL.
                CALL FUNCTION 'Z_MM_GET_SCRAP_EXTRA_DANGA'
                  EXPORTING
                    i_zscexno   = gt_0268-zscexno
                    i_zscextt   = gt_0268-zscextt
                    i_werks     = gt_0268-werks
                    i_zlvuse    = gt_0268-zlvuse
                    i_zgruse    = gt_0268-zgruse
                    i_zspop     = gt_0268-zspop
                    i_lock_in   = gt_0268-lock_in
                    i_menge     = gt_main-menge
*                   i_zlevel    = gt_main-zlevel  "계약등급 X.
                    i_zlevel    = gt_main-ztype "검수등급.
                    i_lifnr     = gt_main-lifnr
                    i_budat     = gt_main-budat
                    i_zsdnm     = gt_main-zsdnm
                    i_zsggnm    = gt_main-zsggnm
                    i_lifnr2    = gt_main-lifnr2
                    i_zbdmno_lo = gt_main-zbdmno_lo
                    i_zbdmno_ca = gt_main-zbdmno_ca
                    i_zmwgt     = gt_main-zmwgt             "200611 감량 추가(품질단가)
                    i_rtfg      = gt_main-rtfg                     "퇴송여부
                    i_zcut_type = gt_main-zcut_type  "절단방법
                  IMPORTING
                    e_zscexnp   = lv_zscexnp
                    e_danga     = lv_danga.
              ENDIF.
            ENDIF.
          ELSE.   "실공급업체가 존재하지 않을 때.
*** 단가 적용 Function call.
            IF gt_0268-zgubun IS INITIAL.
              CALL FUNCTION 'Z_MM_GET_SCRAP_EXTRA_DANGA'
                EXPORTING
                  i_zscexno   = gt_0268-zscexno
                  i_zscextt   = gt_0268-zscextt
                  i_werks     = gt_0268-werks
                  i_zlvuse    = gt_0268-zlvuse
                  i_zgruse    = gt_0268-zgruse
                  i_zspop     = gt_0268-zspop
                  i_lock_in   = gt_0268-lock_in
                  i_menge     = gt_main-menge
*                 i_zlevel    = gt_main-zlevel  "계약등급 X.
                  i_zlevel    = gt_main-ztype "검수등급.
                  i_lifnr     = gt_main-lifnr
                  i_budat     = gt_main-budat
                  i_zsdnm     = gt_main-zsdnm
                  i_zsggnm    = gt_main-zsggnm
                  i_lifnr2    = gt_main-lifnr2
                  i_zbdmno_lo = gt_main-zbdmno_lo
                  i_zbdmno_ca = gt_main-zbdmno_ca
                  i_zmwgt     = gt_main-zmwgt             "200611 감량 추가(품질단가)
                  i_rtfg      = gt_main-rtfg                     "퇴송여부
                  i_zcut_type = gt_main-zcut_type  "절단방법
                IMPORTING
                  e_zscexnp   = lv_zscexnp
                  e_danga     = lv_danga.
            ENDIF.
          ENDIF.

          IF lv_danga IS NOT INITIAL.
            IF gt_0268-zscextt EQ 'A01'.
              p_danga_a01 = lv_danga.
            ELSEIF gt_0268-zscextt EQ 'A02'.
              p_danga_a02 = lv_danga.
            ELSEIF gt_0268-zscextt EQ 'A03'.
              p_danga_a03 = lv_danga.
            ELSEIF gt_0268-zscextt EQ 'A04'.
              p_danga_a04 = lv_danga.
            ELSEIF gt_0268-zscextt EQ 'A05'.
              p_danga_a05 = lv_danga.
            ELSEIF gt_0268-zscextt EQ 'A06'.
              p_danga_a06 = lv_danga.
            ELSEIF gt_0268-zscextt EQ 'A07'.
              p_danga_a07 = lv_danga.
            ELSEIF gt_0268-zscextt EQ 'A08'.
              p_danga_a08 = lv_danga.
            ELSEIF gt_0268-zscextt EQ 'A09'.
              p_danga_a09 = lv_danga.
            ELSEIF gt_0268-zscextt EQ 'A10'.
              p_danga_a10 = lv_danga.
            ELSEIF gt_0268-zscextt EQ 'A11'.
              p_danga_a11 = lv_danga.
            ELSEIF gt_0268-zscextt EQ 'A12'.
              p_danga_a12 = lv_danga.
            ELSEIF gt_0268-zscextt EQ 'A13'.
              p_danga_a13 = lv_danga.
            ELSEIF gt_0268-zscextt EQ 'A14'.
              p_danga_a14 = lv_danga.
            ELSEIF gt_0268-zscextt EQ 'A15'.
              p_danga_a15 = lv_danga.
            ELSEIF gt_0268-zscextt EQ 'A16'.
              p_danga_a16 = lv_danga.
            ENDIF.
          ENDIF.

*      ELSEIF lt_danga[] IS NOT INITIAL AND lv_sum IS INITIAL.
*
*        IF gt_0268-lifnr2 IS NOT INITIAL.  "실공급업체가 존재할 때.
*          IF gt_0268-lifnr2 EQ gt_main-lifnr2.  "실공급업체가 같으면.
**** 단가 적용 Function call.
*            IF gt_0268-zgubun IS INITIAL.
*              CALL FUNCTION 'Z_MM_GET_SCRAP_EXTRA_DANGA'
*                EXPORTING
*                  i_zscexno   = gt_0268-zscexno
*                  i_zscextt   = gt_0268-zscextt
*                  i_werks     = gt_0268-werks
*                  i_zlvuse    = gt_0268-zlvuse
*                  i_zgruse    = gt_0268-zgruse
*                  i_zspop     = gt_0268-zspop
*                  i_lock_in   = gt_0268-lock_in
*                  i_menge     = gt_main-menge
**                 i_zlevel    = gt_main-zlevel  "계약등급 X.
*                  i_zlevel    = gt_main-ztype "검수등급.
*                  i_lifnr     = gt_main-lifnr
*                  i_budat     = gt_main-budat
*                  i_zsdnm     = gt_main-zsdnm
*                  i_zsggnm    = gt_main-zsggnm
*                  i_lifnr2    = gt_main-lifnr2
*                  i_zbdmno_lo = gt_main-zbdmno_lo
*                  i_zbdmno_ca = gt_main-zbdmno_ca
*                  i_zmwgt     = gt_main-zmwgt             "200611 감량 추가(품질단가)
*                  i_rtfg      = gt_main-rtfg                     "퇴송여부
*                IMPORTING
*                  e_zscexnp   = lv_zscexnp
*                  e_danga     = lv_danga.
*            ENDIF.
*          ENDIF.
*        ELSE.   "실공급업체가 존재하지 않을 때.
**** 단가 적용 Function call.
*          IF gt_0268-zgubun IS INITIAL.
*            CALL FUNCTION 'Z_MM_GET_SCRAP_EXTRA_DANGA'
*              EXPORTING
*                i_zscexno   = gt_0268-zscexno
*                i_zscextt   = gt_0268-zscextt
*                i_werks     = gt_0268-werks
*                i_zlvuse    = gt_0268-zlvuse
*                i_zgruse    = gt_0268-zgruse
*                i_zspop     = gt_0268-zspop
*                i_lock_in   = gt_0268-lock_in
*                i_menge     = gt_main-menge
**               i_zlevel    = gt_main-zlevel  "계약등급 X.
*                i_zlevel    = gt_main-ztype "검수등급.
*                i_lifnr     = gt_main-lifnr
*                i_budat     = gt_main-budat
*                i_zsdnm     = gt_main-zsdnm
*                i_zsggnm    = gt_main-zsggnm
*                i_lifnr2    = gt_main-lifnr2
*                i_zbdmno_lo = gt_main-zbdmno_lo
*                i_zbdmno_ca = gt_main-zbdmno_ca
*                i_zmwgt     = gt_main-zmwgt             "200611 감량 추가(품질단가)
*                i_rtfg      = gt_main-rtfg                     "퇴송여부
*              IMPORTING
*                e_zscexnp   = lv_zscexnp
*                e_danga     = lv_danga.
*          ENDIF.
*        ENDIF.
*
*        IF gt_0268-zscextt EQ 'A01'.
*          p_danga_a01 = lv_danga.
*        ELSEIF gt_0268-zscextt EQ 'A02'.
*          p_danga_a02 = lv_danga.
*        ELSEIF gt_0268-zscextt EQ 'A03'.
*          p_danga_a03 = lv_danga.
*        ELSEIF gt_0268-zscextt EQ 'A04'.
*          p_danga_a04 = lv_danga.
*        ELSEIF gt_0268-zscextt EQ 'A05'.
*          p_danga_a05 = lv_danga.
*        ELSEIF gt_0268-zscextt EQ 'A06'.
*          p_danga_a06 = lv_danga.
*        ELSEIF gt_0268-zscextt EQ 'A07'.
*          p_danga_a07 = lv_danga.
*        ELSEIF gt_0268-zscextt EQ 'A08'.
*          p_danga_a08 = lv_danga.
*        ELSEIF gt_0268-zscextt EQ 'A09'.
*          p_danga_a09 = lv_danga.
*        ELSEIF gt_0268-zscextt EQ 'A10'.
*          p_danga_a10 = lv_danga.
*        ELSEIF gt_0268-zscextt EQ 'A11'.
*          p_danga_a11 = lv_danga.
*        ELSEIF gt_0268-zscextt EQ 'A12'.
*          p_danga_a12 = lv_danga.
*        ELSEIF gt_0268-zscextt EQ 'A13'.
*          p_danga_a13 = lv_danga.
*        ELSEIF gt_0268-zscextt EQ 'A14'.
*          p_danga_a14 = lv_danga.
*        ELSEIF gt_0268-zscextt EQ 'A15'.
*          p_danga_a15 = lv_danga.
*        ELSEIF gt_0268-zscextt EQ 'A16'.
*          p_danga_a16 = lv_danga.
*        ENDIF.
        ENDIF.
        "*******************************************************************************


      ELSE.    "월말 추가단가 지급해서 저장된 단가가 있음.
        READ TABLE lt_danga INDEX 1.

        IF lt_danga-a01 IS NOT INITIAL.
          p_danga_a01 = lt_danga-a01.
        ENDIF.
        IF lt_danga-a02 IS NOT INITIAL.
          p_danga_a02 = lt_danga-a02.
        ENDIF.
        IF lt_danga-a03 IS NOT INITIAL.
          p_danga_a03 = lt_danga-a03.
        ENDIF.
        IF lt_danga-a04 IS NOT INITIAL.
          p_danga_a04 = lt_danga-a04.
        ENDIF.
        IF lt_danga-a05 IS NOT INITIAL.
          p_danga_a05 = lt_danga-a05.
        ENDIF.
        IF lt_danga-a06 IS NOT INITIAL.
          p_danga_a06 = lt_danga-a06.
        ENDIF.
        IF lt_danga-a07 IS NOT INITIAL.
          p_danga_a07 = lt_danga-a07.
        ENDIF.
        IF lt_danga-a08 IS NOT INITIAL.
          p_danga_a08 = lt_danga-a08.
        ENDIF.
        IF lt_danga-a09 IS NOT INITIAL.
          p_danga_a09 = lt_danga-a09.
        ENDIF.
        IF lt_danga-a10 IS NOT INITIAL.
          p_danga_a10 = lt_danga-a10.
        ENDIF.

        IF lt_danga-a11 IS NOT INITIAL.
          IF gt_0268-zscextt EQ 'A11'.
            IF gt_0268-lifnr2 EQ gt_main-lifnr2.  "실공급업체가 같으면.
              p_danga_a11 = lt_danga-a11.
            ELSEIF gt_0268-lifnr2 IS INITIAL.     "실공급업체가 없을 때.
              p_danga_a11 = lt_danga-a11.
            ENDIF.
          ENDIF.
        ENDIF.

        IF lt_danga-a12 IS NOT INITIAL.
          p_danga_a12 = lt_danga-a12.
        ENDIF.
        IF lt_danga-a13 IS NOT INITIAL.
          p_danga_a13 = lt_danga-a13.
        ENDIF.
        IF lt_danga-a14 IS NOT INITIAL.
          p_danga_a14 = lt_danga-a14.
        ENDIF.
        IF lt_danga-a15 IS NOT INITIAL.
          p_danga_a15 = lt_danga-a15.
        ENDIF.

        IF lt_danga-a16 IS NOT INITIAL.
          IF gt_0268-zscextt EQ 'A16'.
            IF gt_0268-lifnr2 EQ gt_main-lifnr2.  "실공급업체가 같으면.
              p_danga_a16 = lt_danga-a16.
            ELSEIF gt_0268-lifnr2 IS INITIAL.     "실공급업체가 없을 때.
              p_danga_a16 = lt_danga-a16.
            ENDIF.
          ENDIF.
        ENDIF.

      ENDIF.


*** 정기지급인 경우는 무조건 저장된 단가로 return.
    ELSEIF gt_0268-zpacond EQ '2'.
      SELECT SINGLE
        danga_a01
        danga_a02
        danga_a03
        danga_a04
        danga_a05
        danga_a06
        danga_a07
        danga_a08
        danga_a09
        danga_a10
        danga_a11
        danga_a12
        danga_a13
        danga_a14    "품질단가
        danga_a16
*        DANGA_A15
      INTO (lv_a01,
                lv_a02,
                lv_a03,
                lv_a04,
                lv_a05,
                lv_a06,
                lv_a07,
                lv_a08,
                lv_a09,
                lv_a10,
                lv_a11,
                lv_a12,
                lv_a13,
                lv_a14,
                lv_a16)    "품질단가
*                LV_A15)
      FROM ztmm0237
      WHERE zgno EQ gt_main-zgno.

      IF lv_a01 IS NOT INITIAL.
        p_danga_a01 = lv_a01.
      ENDIF.
      IF lv_a02 IS NOT INITIAL.
        p_danga_a02 = lv_a02.
      ENDIF.
      IF lv_a03 IS NOT INITIAL.
        p_danga_a03 = lv_a03.
      ENDIF.
      IF lv_a04 IS NOT INITIAL.
        p_danga_a04 = lv_a04.
      ENDIF.
      IF lv_a05 IS NOT INITIAL.
        p_danga_a05 = lv_a05.
      ENDIF.
      IF lv_a06 IS NOT INITIAL.
        p_danga_a06 = lv_a06.
      ENDIF.
      IF lv_a07 IS NOT INITIAL.
        p_danga_a07 = lv_a07.
      ENDIF.
      IF lv_a08 IS NOT INITIAL.
        p_danga_a08 = lv_a08.
      ENDIF.
      IF lv_a09 IS NOT INITIAL.
        p_danga_a09 = lv_a09.
      ENDIF.
      IF lv_a10 IS NOT INITIAL.
        p_danga_a10 = lv_a10.
      ENDIF.

      IF lv_a11 IS NOT INITIAL.
        IF gt_0268-zscextt EQ 'A11'.
          IF gt_0268-lifnr2 EQ gt_main-lifnr2.  "실공급업체가 같으면.
            p_danga_a11 = lv_a11.
          ELSEIF gt_0268-lifnr2 IS INITIAL.     "실공급업체가 없을 때.
            p_danga_a11 = lv_a11.
          ENDIF.
        ENDIF.
      ENDIF.

      IF lv_a12 IS NOT INITIAL.
        p_danga_a12 = lv_a12.
      ENDIF.
      IF lv_a13 IS NOT INITIAL.
        p_danga_a13 = lv_a13.
      ENDIF.
      IF lv_a14 IS NOT INITIAL.
        p_danga_a14 = lv_a14.
      ENDIF.
*      IF LV_A15 IS NOT INITIAL.
*        P_DANGA_A15 = LV_A15.
*      ENDIF.
      IF lv_a16 IS NOT INITIAL.
        IF gt_0268-zscextt EQ 'A16'.
          IF gt_0268-lifnr2 EQ gt_main-lifnr2.  "실공급업체가 같으면.
            p_danga_a16 = lv_a16.
          ELSEIF gt_0268-lifnr2 IS INITIAL.     "실공급업체가 없을 때.
            p_danga_a16 = lv_a16.
          ENDIF.
        ENDIF.
      ENDIF.
    ELSEIF gt_0268-zpacond EQ '3'.
      CLEAR lv_gubun.
      IF gt_0268-zscrdno IS NOT INITIAL.
        SELECT SINGLE appst1
          INTO lv_appst1
          FROM ztmm0242
         WHERE zscrdno EQ gt_0268-zscrdno.

        IF lv_appst1 NE '승인'.
          CONTINUE.
        ENDIF.
      ELSE.
        CONTINUE.
      ENDIF.

      IF gt_main-zgubun EQ 'A15'.
        IF gt_0268-lifnr2 IS NOT INITIAL.  "실공급업체가 존재할 때.
          IF gt_0268-lifnr2 EQ gt_main-lifnr2.  "실공급업체가 같으면.
*** 단가 적용 Function call.
            IF gt_0268-zgubun IS INITIAL.
              CALL FUNCTION 'Z_MM_GET_SCRAP_EXTRA_DANGA'
                EXPORTING
                  i_zscexno   = gt_0268-zscexno
                  i_zscextt   = gt_0268-zscextt
                  i_werks     = gt_0268-werks
                  i_zlvuse    = gt_0268-zlvuse
                  i_zgruse    = gt_0268-zgruse
                  i_zspop     = gt_0268-zspop
                  i_bmenge    = gt_0268-bmenge   "A15
                  i_zmenge    = gt_0268-zmenge   "A15
                  i_fr        = gt_0268-zrate_fr "A15
                  i_to        = gt_0268-zrate_to "A15
                  i_zchk      = gt_0268-zchk     "A15
                  i_zchk2     = gt_main-zchk     "A15
                  i_lifnr3    = gt_0268-lifnr2   "A15
                  i_menge     = gt_main-menge
*                 i_zlevel    = gt_main-zlevel  "계약등급 X.
                  i_zlevel    = gt_main-ztype "검수등급.
                  i_lifnr     = gt_main-lifnr
                  i_budat     = gt_main-budat
                  i_zsdnm     = gt_main-zsdnm
                  i_zsggnm    = gt_main-zsggnm
                  i_lifnr2    = gt_main-lifnr2
                  i_zbdmno_lo = gt_main-zbdmno_lo
                  i_zbdmno_ca = gt_main-zbdmno_ca
                  i_zmwgt     = gt_main-zmwgt             "200611 감량 추가(품질단가)
                  i_rtfg      = gt_main-rtfg                     "퇴송여부
                  i_zcut_type = gt_main-zcut_type  "절단방법
                IMPORTING
                  e_zscexnp   = lv_zscexnp
                  e_danga     = lv_danga
                  e_netpr     = lv_netpr
                  e_gubun     = lv_gubun.

              IF lv_danga IS NOT INITIAL.
                p_danga_a15 = lv_danga.
              ENDIF.

              IF lv_netpr GT 0.
                p_netpr     = lv_netpr.
              ENDIF.

              IF lv_gubun EQ 'O'.
                gt_main-zlevel_txt = '계약가'.
              ELSEIF lv_gubun EQ 'X'.
                gt_main-zlevel_txt = '계약확'.
              ENDIF.

            ENDIF.
          ENDIF.
        ENDIF.
      ENDIF.
    ENDIF.

**** 현재 타이틀에 대해서 입고(or 송장) 단가가 있으면 skip,
*    IF gt_0268-zscextt EQ 'A01'.
*      IF lv_a01 IS NOT INITIAL.
*        lv_danga = lv_a01.
*        lv_chk = 'X'.
*      ENDIF.
*    ELSEIF gt_0268-zscextt EQ 'A02'.
*      IF lv_a02 IS NOT INITIAL.
*        lv_danga = lv_a02.
*        lv_chk = 'X'.
*      ENDIF.
*    ELSEIF gt_0268-zscextt EQ 'A03'.
*      IF lv_a03 IS NOT INITIAL.
*        lv_danga = lv_a03.
*        lv_chk = 'X'.
*      ENDIF.
*    ELSEIF gt_0268-zscextt EQ 'A04'.
*      IF lv_a04 IS NOT INITIAL.
*        lv_danga = lv_a04.
*        lv_chk = 'X'.
*      ENDIF.
*    ELSEIF gt_0268-zscextt EQ 'A05'.
*      IF lv_a05 IS NOT INITIAL.
*        lv_danga = lv_a05.
*        lv_chk = 'X'.
*      ENDIF.
*    ELSEIF gt_0268-zscextt EQ 'A06'.
*      IF lv_a06 IS NOT INITIAL.
*        lv_danga = lv_a06.
*        lv_chk = 'X'.
*      ENDIF.
*    ELSEIF gt_0268-zscextt EQ 'A07'.
*      IF lv_a07 IS NOT INITIAL.
*        lv_danga = lv_a07.
*        lv_chk = 'X'.
*      ENDIF.
*    ELSEIF gt_0268-zscextt EQ 'A08'.
*      IF lv_a08 IS NOT INITIAL.
*        lv_danga = lv_a08.
*        lv_chk = 'X'.
*      ENDIF.
*    ELSEIF gt_0268-zscextt EQ 'A09'.
*      IF lv_a09 IS NOT INITIAL.
*        lv_danga = lv_a09.
*        lv_chk = 'X'.
*      ENDIF.
*    ELSEIF gt_0268-zscextt EQ 'A10'.
*      IF lv_a10 IS NOT INITIAL.
*        lv_danga = lv_a10.
*        lv_chk = 'X'.
*      ENDIF.
*    ENDIF.

  ENDLOOP.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  DANGA_MANUAL
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      <--P_GT_MAIN_DANGA_A01  text
*      <--P_GT_MAIN_DANGA_A02  text
*      <--P_GT_MAIN_DANGA_A03  text
*      <--P_GT_MAIN_DANGA_A04  text
*      <--P_GT_MAIN_DANGA_A05  text
*      <--P_GT_MAIN_DANGA_A06  text
*      <--P_GT_MAIN_DANGA_A07  text
*      <--P_GT_MAIN_DANGA_A08  text
*      <--P_GT_MAIN_DANGA_A09  text
*      <--P_GT_MAIN_DANGA_A10  text
*      <--P_GT_MAIN_DANGA_A11  text
*      <--P_GT_MAIN_DANGA_A12  text
*      <--P_GT_MAIN_DANGA_A13  text
*      <--P_GT_MAIN_DANGA_A14  text
*      <--P_GT_MAIN_DANGA_A15  text
*      <--P_GT_MAIN_DANGA_A16  text
*----------------------------------------------------------------------*
FORM danga_manual  CHANGING p_danga_a01 p_danga_a02
                            p_danga_a03 p_danga_a04
                            p_danga_a05 p_danga_a06
                            p_danga_a07 p_danga_a08
                            p_danga_a09 p_danga_a10
                            p_danga_a11 p_danga_a12
                            p_danga_a13 p_danga_a14
                            p_danga_a15 p_danga_a16.

  DATA ls_0237 LIKE ztmm0237.

  CLEAR ls_0237.
  SELECT SINGLE *
    FROM ztmm0237
    INTO CORRESPONDING FIELDS OF ls_0237
   WHERE zgno = gt_main-zgno.

  IF p_danga_a01 IS INITIAL AND ls_0237-danga_a01 IS NOT INITIAL.
    p_danga_a01 = ls_0237-danga_a01.
  ENDIF.

  IF p_danga_a02 IS INITIAL AND ls_0237-danga_a02 IS NOT INITIAL.
    p_danga_a02 = ls_0237-danga_a02.
  ENDIF.

  IF p_danga_a03 IS INITIAL AND ls_0237-danga_a03 IS NOT INITIAL.
    p_danga_a03 = ls_0237-danga_a03.
  ENDIF.

  IF p_danga_a04 IS INITIAL AND ls_0237-danga_a04 IS NOT INITIAL.
    p_danga_a04 = ls_0237-danga_a04.
  ENDIF.

  IF p_danga_a05 IS INITIAL AND ls_0237-danga_a05 IS NOT INITIAL.
    p_danga_a05 = ls_0237-danga_a05.
  ENDIF.

  IF p_danga_a06 IS INITIAL AND ls_0237-danga_a06 IS NOT INITIAL.
    p_danga_a06 = ls_0237-danga_a06.
  ENDIF.

  IF p_danga_a07 IS INITIAL AND ls_0237-danga_a07 IS NOT INITIAL.
    p_danga_a07 = ls_0237-danga_a07.
  ENDIF.

  IF p_danga_a08 IS INITIAL AND ls_0237-danga_a08 IS NOT INITIAL.
    p_danga_a08 = ls_0237-danga_a08.
  ENDIF.

  IF p_danga_a09 IS INITIAL AND ls_0237-danga_a09 IS NOT INITIAL.
    p_danga_a09 = ls_0237-danga_a09.
  ENDIF.

  IF p_danga_a10 IS INITIAL AND ls_0237-danga_a10 IS NOT INITIAL.
    p_danga_a10 = ls_0237-danga_a10.
  ENDIF.

  IF p_danga_a11 IS INITIAL AND ls_0237-danga_a11 IS NOT INITIAL.
    p_danga_a11 = ls_0237-danga_a11.
  ENDIF.

  IF p_danga_a12 IS INITIAL AND ls_0237-danga_a12 IS NOT INITIAL.
    p_danga_a12 = ls_0237-danga_a12.
  ENDIF.

  IF p_danga_a13 IS INITIAL AND ls_0237-danga_a13 IS NOT INITIAL.
    p_danga_a13 = ls_0237-danga_a13.
  ENDIF.

  IF p_danga_a14 IS INITIAL AND ls_0237-danga_a14 IS NOT INITIAL.
    p_danga_a14 = ls_0237-danga_a14.
  ENDIF.

  IF p_danga_a15 IS INITIAL AND ls_0237-danga_a15 IS NOT INITIAL.
    p_danga_a15 = ls_0237-danga_a15.
  ENDIF.

  IF p_danga_a16 IS INITIAL AND ls_0237-danga_a16 IS NOT INITIAL.
    p_danga_a16 = ls_0237-danga_a16.
  ENDIF.

ENDFORM.