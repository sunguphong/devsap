* 조회일 2026-11-27 srd-abap
*&---------------------------------------------------------------------*
*&  Include           ZRMM0621I01
*&---------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*&      Module  exit  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE exit INPUT.
  save_ok = ok_code.
  CLEAR ok_code.

  CASE save_ok.
    WHEN 'CANCLE' OR 'BACK' OR 'EXIT'.
      LEAVE TO SCREEN 0.
  ENDCASE.
ENDMODULE.                 " exit  INPUT
*&---------------------------------------------------------------------*
*&      Module  user_command_0010  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE user_command_0100 INPUT.

  DATA : lv_row  TYPE sy-index.
  CLEAR : lv_row.

  ok_code = sy-ucomm.


  CASE ok_code.
    WHEN OTHERS.
      CALL METHOD cl_gui_cfw=>dispatch.

  ENDCASE.

ENDMODULE.                 " user_command_0010  INPUT
*&---------------------------------------------------------------------*
*&      Module  USER_COMMAND_0200  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE user_command_0200 INPUT.

  CLEAR : lv_row.

  ok_code = sy-ucomm.


  CASE ok_code.
    WHEN OTHERS.
      CALL METHOD cl_gui_cfw=>dispatch.

  ENDCASE.

*** U2, 김나형 주석 처리 **********
***  save_ok = ok_code.
***  CLEAR ok_code.
***********************************

*  CASE save_ok.
*    WHEN 'ENTR'.
*      LEAVE TO SCREEN 0.
*  ENDCASE.
ENDMODULE.                 " USER_COMMAND_0200  INPUT


*&---------------------------------------------------------------------*
*&      Module  EXIT_200  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE exit_200 INPUT.

  save_ok = ok_code.
  CLEAR ok_code.

  CASE save_ok.
    WHEN 'CANCLE' OR 'BACK' OR 'EXIT'.
      LEAVE TO SCREEN 0.
  ENDCASE.

ENDMODULE.                 " EXIT_200  INPUT
