* 조회일 2026-11-27 srd-abap
FUNCTION Z_OMS_ORDER_ASSIGN_SANGCHA
  IMPORTING
    I_VBELN TYPE VBELN
    I_POSNR TYPE POSNR
  TABLES
    ET_ITAB LIKE ZSOMS0762.




  DATA: lt_lips LIKE TABLE OF lips,
        ls_lips LIKE lips.

  DATA: l_werks TYPE werks_d.

  DATA: lv_load_ordno TYPE zelono.

  CLEAR: et_itab[], et_itab.

  IF i_vbeln+0(2) = '48'.
    SELECT SINGLE werks
      INTO l_werks
      FROM ztoms0010
     WHERE vbeln = i_vbeln
       AND posnr = i_posnr.
  ELSE.
    SELECT SINGLE werks
      INTO l_werks
      FROM vbap
     WHERE vbeln = i_vbeln
       AND posnr = i_posnr.
  ENDIF.

  CHECK l_werks IS NOT INITIAL.

  SELECT p~vgbel                          " 주문번호
         p~vgpos                          " 주문행번
         p~vbeln                          " 납품요청번호
         p~posnr                          " 납품요청행번
         p~erdat                          " 납품생성일
         p~erzet                          " 납품시간
         p~lfimg
    FROM lips AS p
    INTO CORRESPONDING FIELDS OF TABLE lt_lips
   WHERE p~vgbel  =    i_vbeln
     AND p~vgpos  =    i_posnr
     AND p~vbeln  LIKE '50%'.            " 납품요청번호

  DATA: l_sql   TYPE string,
        l_field TYPE string,
        l_query TYPE string.
  DATA: l_con_ref TYPE REF TO cl_sql_connection.

  CLEAR: orde131_itab[].

  LOOP AT lt_lips INTO ls_lips.

    IF l_werks(1) = '3'.
      CALL FUNCTION 'Z_DMES_INCHEON_LZOMS1100U05' DESTINATION 'ZSAPBC'
        EXPORTING
          vbeln     = ls_lips-vbeln
          posnr     = ls_lips-posnr
        TABLES
          ztsapbc01 = orde131_itab.
    ELSE.
      CALL FUNCTION 'Z_DMES_POHANG_LZOMS1100U05' DESTINATION 'ZSAPBC'
        EXPORTING
          vbeln     = ls_lips-vbeln
          posnr     = ls_lips-posnr
        TABLES
          ztsapbc01 = orde131_itab.
    ENDIF.
    LOOP AT orde131_itab.
      CLEAR lv_load_ordno.

      SELECT SINGLE load_ordno
        INTO lv_load_ordno
        FROM ztle0033
       WHERE load_ordno = orde131_itab-load_ord_no       "상차지시번호
         AND vbeln = orde131_itab-delivery_order_no      "납품요청번호
         AND posnr = orde131_itab-delivery_order_line_no "납품요청행번
         AND loekz = ''.                                 "삭제표시

      IF sy-subrc = 0.
        et_itab-vbeln      = i_vbeln.
        et_itab-posnr      = i_posnr.
        et_itab-load_ordno = orde131_itab-load_ord_no.
        APPEND et_itab.
      ENDIF.
    ENDLOOP.
  ENDLOOP.

  SORT et_itab BY load_ordno.
ENDFUNCTION.
