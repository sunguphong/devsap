* 조회일 2026-11-27 srd-abap
*&---------------------------------------------------------------------*
*&  Include           ZRMM0621O01
*&---------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*&      Form  prepare_field_catalog
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      <--P_GT_FIELDCAT  text
*----------------------------------------------------------------------*
FORM prepare_field_catalog USING p_dynnr
                            CHANGING p_fieldcat  TYPE lvc_t_fcat.

  CASE p_dynnr.
    WHEN 100.
      CLEAR   : gt_fieldcat_100.
      REFRESH : gt_fieldcat_100.     "필드 속성 저장하고 있는 itab

      PERFORM  fill_field_catalogs_100
       TABLES  gt_fieldcat_100
        USING :

           'S'  'FIELDNAME'    'WERKS',
           ' '  'COLTEXT'      '플랜트',
           ' '  'COL_POS'      '4',
           ' '  'JUST'         'C',
*           ' '  'FIX_COLUMN'   'X',
           ' '  'KEY'          'X',
*           ' '   'EMPHASIZE'   'C400',
           'E'  'OUTPUTLEN'    '4',

           'S'  'FIELDNAME'    'MATNR',
           ' '  'COLTEXT'      '자재코드',
           ' '  'COL_POS'      '5',
           ' '  'JUST'         'C',
*           ' '  'FIX_COLUMN'   'X',
           ' '  'KEY'          'X',
*           ' '   'EMPHASIZE'   'C400',
           'E'  'OUTPUTLEN'    '18',

           'S'  'FIELDNAME'    'LIFNR',
           ' '  'COLTEXT'      '공급업체',
           ' '  'COL_POS'      '6',
*           ' '  'F4AVAILABL'   'X',           "Search Help 지원
*          ' '  'REF_TABLE'    'ZTMM0180',
*           ' '  'REF_FIELD'    'ZEQRTCD',
*           ' '  'FIX_COLUMN'   'X',
           ' '  'KEY'          'X',
*           ' '   'EDIT'         'X',
           'E'  'OUTPUTLEN'    '10',

           'S'  'FIELDNAME'    'NAME1',
           ' '  'COLTEXT'      '공급업체명',
           ' '  'COL_POS'      '7',
           ' '  'JUST'         'C',
*           ' '  'FIX_COLUMN'   'X',
           ' '  'KEY'          'X',
*           ' '   'EMPHASIZE'   'C400',
           'E'  'OUTPUTLEN'    '20',


           'S'  'FIELDNAME'    'LIFNR2',
           ' '  'COLTEXT'      '실공급업체',
           ' '  'COL_POS'      '8',
*           ' '  'F4AVAILABL'   'X',           "Search Help 지원
*          ' '  'REF_TABLE'    'ZTMM0180',
*           ' '  'REF_FIELD'    'ZEQRTCD',
*           ' '  'FIX_COLUMN'   'X',
*           ' '  'KEY'          'X',
*           ' '   'EDIT'         'X',
           'E'  'OUTPUTLEN'    '10',

           'S'  'FIELDNAME'    'NAME2',
           ' '  'COLTEXT'      '실공급업체명',
           ' '  'COL_POS'      '9',
*           ' '  'KEY'          'X',
*           ' '  'EDIT'         'X',
*           ' '   'EMPHASIZE'   'C400',
           'E'  'OUTPUTLEN'    '20',

           'S'  'FIELDNAME'    'MENGE',
           ' '  'COLTEXT'      '입고량',
           ' '  'COL_POS'      '10',
           ' '  'JUST'         'C',
           ' '  'QUANTITY'     'KG',
           ' '  'KEY'          'X',
*           ' '  'EDIT'         'X',
*           ' '   'EMPHASIZE'   'C400',
           'E'  'OUTPUTLEN'    '14',

           'S'  'FIELDNAME'    'ZGNO',
           ' '  'COLTEXT'      '계근번호',
           ' '  'COL_POS'      '3',
*           ' '  'JUST'         'C',
*           ' '  'FIX_COLUMN'   'X',
           ' '  'KEY'          'X',
*           ' '   'EMPHASIZE'   'C400',
           'E'  'OUTPUTLEN'    '12',

           'S'  'FIELDNAME'    'ZMWGT',
           ' '  'COLTEXT'      '감량',
           ' '  'COL_POS'      '11',
*           ' '  'JUST'         'C',
*           ' '  'FIX_COLUMN'   'X',
*           ' '  'KEY'          'X',
*            ' '   'EMPHASIZE'   'C400',
           'E'  'OUTPUTLEN'    '8',

           'S'  'FIELDNAME'    'ZGAMGA',
           ' '  'COLTEXT'      '감가',
           ' '  'COL_POS'      '22',
*           ' '  'JUST'         'C',
*           ' '  'FIX_COLUMN'   'X',
*           ' '  'KEY'          'X',
*           ' '   'EMPHASIZE'   'C400',
           'E'  'OUTPUTLEN'    '8',

           'S'  'FIELDNAME'    'ZLEVEL',
           ' '  'COLTEXT'      '판정등급',
*           ' '  'KEY'          'X',
           ' '  'COL_POS'      '12',
*           ' '  'FIX_COLUMN'   'X',
*           ' '  'KEY'          'X',
*           ' '   'EMPHASIZE'   'C400',
           'E'  'OUTPUTLEN'    '5',

           'S'  'FIELDNAME'    'ZLEVEL_TXT',
           ' '  'COLTEXT'      '판정등급명',
*           ' '  'KEY'          'X',
           ' '  'COL_POS'      '13',
*           ' '  'FIX_COLUMN'   'X',
*           ' '  'KEY'          'X',
*           ' '   'EMPHASIZE'   'C400',
           'E'  'OUTPUTLEN'    '5',

           'S'  'FIELDNAME'    'ZTYPE',
           ' '  'COLTEXT'      '검수등급',
           ' '  'COL_POS'      '14',
*           ' '  'JUST'         'C',
*           ' '  'FIX_COLUMN'   'X',
*           ' '  'KEY'          'X',
*           ' '   'EMPHASIZE'   'C400',
           'E'  'OUTPUTLEN'    '5',

           'S'  'FIELDNAME'    'ZTYPE_TXT',
           ' '  'COLTEXT'      '검수등급명',
           ' '  'COL_POS'      '15',
*           ' '  'JUST'         'C',
*           ' '  'FIX_COLUMN'   'X',
*           ' '  'KEY'          'X',
*           ' '   'EMPHASIZE'   'C400',
           'E'  'OUTPUTLEN'    '5',

           'S'  'FIELDNAME'    'REGION',
           ' '  'COLTEXT'      '지역코드',
           ' '  'COL_POS'      '16',
*           ' '  'JUST'         'C',
*           ' '  'FIX_COLUMN'   'X',
*           ' '  'KEY'          'X',
*           ' '   'EMPHASIZE'   'C400',
           'E'  'OUTPUTLEN'    '5',

           'S'  'FIELDNAME'    'ABLAD',
           ' '  'COLTEXT'      '하역지점',
*           ' '  'KEY'          'X',
           ' '  'COL_POS'      '17',
*           ' '  'JUST'         'C',
*           ' '  'FIX_COLUMN'   'X',
*           ' '  'KEY'          'X',
*           ' '  'EDIT'         'X',
           'E'  'OUTPUTLEN'    '5',

           'S'  'FIELDNAME'    'ZVHNO',
           ' '  'COLTEXT'      '차량번호',
*           ' '  'KEY'          'X',
           ' '  'COL_POS'      '18',
*           ' '  'JUST'         'C',
*           ' '  'FIX_COLUMN'   'X',
*           ' '  'KEY'          'X',
*           ' '  'EDIT'         'X',
           'E'  'OUTPUTLEN'    '5',

           'S'  'FIELDNAME'    'BUDAT',
           ' '  'COLTEXT'      '전기일',
           ' '  'COL_POS'      '19',
*           ' '  'CURRENCY'     'KRW',
*           ' '  'KEY'          'X',
*           ' '  'EDIT'         'X',
*           ' '   'EMPHASIZE'   'C400',
           'E'  'OUTPUTLEN'    '10',

           'S'  'FIELDNAME'    'RTFG',
           ' '  'COLTEXT'      '퇴송여부',
           ' '  'COL_POS'      '20',
*           ' '  'QUANTITY'     'KG',
*           ' '  'CFIELDNAME'   'WAERS',
*           ' '  'KEY'          'X',
*           ' '  'EDIT'         'X',
           'E'  'OUTPUTLEN'    '4',

           'S'  'FIELDNAME'    'NETPR',
           ' '  'COLTEXT'      '기본단가',
           ' '  'COL_POS'      '21',
           ' '  'CURRENCY'     'KRW',
*           ' '  'REF_TABLE'    'ZTMM0140',
*           ' '  'REF_FIELD'    'NOMOJ',
*           ' '  'EDIT'         'X',
           'E'  'OUTPUTLEN'    '13',

           'S'  'FIELDNAME'    'DANGA_A01',
           ' '  'COLTEXT'      '지역단가2',  "기존 경합지역 구매단가
           ' '  'COL_POS'      '22',
*           ' '  'EDIT'         'X',
           ' '  'CURRENCY'     'KRW',
           ' '   'EMPHASIZE'   'C500',
           'E'  'OUTPUTLEN'    '13',

           'S'  'FIELDNAME'    'DMBTR_A01',
           ' '  'COLTEXT'      '지역단가2 금액', "경합지역 구매 금액
           ' '  'COL_POS'      '23',
*           ' '  'EDIT'         'X',
           ' '  'CURRENCY'     'KRW',
           ' '   'EMPHASIZE'   'C500',
           'E'  'OUTPUTLEN'    '13',

           'S'  'FIELDNAME'    'DANGA_A02',
           ' '  'COLTEXT'      '전략 구매 단가',
           ' '  'COL_POS'      '24',
*           ' '  'EDIT'         'X',
           ' '  'CURRENCY'     'KRW',
           ' '   'EMPHASIZE'   'C500',
           'E'  'OUTPUTLEN'    '13',

           'S'  'FIELDNAME'    'DMBTR_A02',
           ' '  'COLTEXT'      '전략 구매 금액',
           ' '  'COL_POS'      '25',
*           ' '  'EDIT'         'X',
           ' '  'CURRENCY'     'KRW',
           ' '   'EMPHASIZE'   'C500',
           'E'  'OUTPUTLEN'    '13',

           'S'  'FIELDNAME'    'DANGA_A03',
           ' '  'COLTEXT'      '육성 증대 단가'," 기존 납품계획 달성
           ' '  'COL_POS'      '26',
*           ' '  'EDIT'         'X',
           ' '  'CURRENCY'     'KRW',
           ' '   'EMPHASIZE'   'C500',
           'E'  'OUTPUTLEN'    '13',

           'S'  'FIELDNAME'    'DMBTR_A03',
           ' '  'COLTEXT'      '육성 증대 금액'," 기존 납품계획 달성
           ' '  'COL_POS'      '27',
*           ' '  'EDIT'         'X',
           ' '  'CURRENCY'     'KRW',
           ' '   'EMPHASIZE'   'C500',
           'E'  'OUTPUTLEN'    '13',

           'S'  'FIELDNAME'    'DANGA_A04',
           ' '  'COLTEXT'      '납품지속 기여 단가',
           ' '  'COL_POS'      '28',
*           ' '  'EDIT'         'X',
           ' '  'CURRENCY'     'KRW',
           ' '   'EMPHASIZE'   'C500',
           'E'  'OUTPUTLEN'    '13',

           'S'  'FIELDNAME'    'DMBTR_A04',
           ' '  'COLTEXT'      '납품지속 기여 금액',
           ' '  'COL_POS'      '29',
*           ' '  'EDIT'         'X',
           ' '  'CURRENCY'     'KRW',
           ' '   'EMPHASIZE'   'C500',
           'E'  'OUTPUTLEN'    '13',

           'S'  'FIELDNAME'    'DANGA_A07',
           ' '  'COLTEXT'      '지역단가',
           ' '  'COL_POS'      '30',
*           ' '  'EDIT'         'X',
           ' '  'CURRENCY'     'KRW',
           ' '   'EMPHASIZE'   'C500',
           'E'  'OUTPUTLEN'    '13',

           'S'  'FIELDNAME'    'DMBTR_A07',
           ' '  'COLTEXT'      '지역단가 금액',
           ' '  'COL_POS'      '31',
*           ' '  'EDIT'         'X',
           ' '  'CURRENCY'     'KRW',
           ' '   'EMPHASIZE'   'C500',
           'E'  'OUTPUTLEN'    '13',

           'S'  'FIELDNAME'    'DANGA_A08',
           ' '  'COLTEXT'      '기간목표3 단가',   "구)금융비용 단가
           ' '  'COL_POS'      '32',
*           ' '  'EDIT'         'X',
           ' '  'CURRENCY'     'KRW',
           ' '   'EMPHASIZE'   'C500',
           'E'  'OUTPUTLEN'    '13',

           'S'  'FIELDNAME'    'DMBTR_A08',
           ' '  'COLTEXT'      '금용비용 금액',
           ' '  'COL_POS'      '33',
*           ' '  'EDIT'         'X',
           ' '  'CURRENCY'     'KRW',
           ' '   'EMPHASIZE'   'C500',
           'E'  'OUTPUTLEN'    '13'.


      READ TABLE gt_main INDEX 1 INTO gs_main.
*   IF gs_main-budat >= '20260810'.                        "20260721'.
      IF sy-datum  <  '20260810'.                           "20260721'.
        PERFORM  fill_field_catalogs_100
               TABLES  gt_fieldcat_100
                USING :
                   'S'  'FIELDNAME'    'DANGA_A09',
                   ' '  'COLTEXT'      '월 수량달성 단가',
                   ' '  'COL_POS'      '34',
*           ' '  'EDIT'         'X',
              ' '  'CURRENCY'     'USD',
                   ' '   'EMPHASIZE'   'C500',
                   'E'  'OUTPUTLEN'    '13'.
      ELSE.
        PERFORM  fill_field_catalogs_100
            TABLES  gt_fieldcat_100
             USING :
                'S'  'FIELDNAME'    'DANGA_A09',
                ' '  'COLTEXT'      '월 수량달성 단가',
                ' '  'COL_POS'      '34',
*           ' '  'EDIT'         'X',
               ' '  'CURRENCY'     'USD',
                ' '   'EMPHASIZE'   'C500',
                'E'  'OUTPUTLEN'    '13'.
      ENDIF.

      PERFORM  fill_field_catalogs_100
             TABLES  gt_fieldcat_100
              USING :
                 'S'  'FIELDNAME'    'DMBTR_A09',
                 ' '  'COLTEXT'      '월 수량달성 금액',
                 ' '  'COL_POS'      '35',
*           ' '  'EDIT'         'X',
                 ' '  'CURRENCY'     'KRW',
                 ' '   'EMPHASIZE'   'C500',
                 'E'  'OUTPUTLEN'    '13',

                 'S'  'FIELDNAME'    'DANGA_A10',
                 ' '  'COLTEXT'      '하치장 구매 단가',
                 ' '  'COL_POS'      '36',
*           ' '  'EDIT'         'X',
                 ' '  'CURRENCY'     'KRW',
                 ' '   'EMPHASIZE'   'C500',
                 'E'  'OUTPUTLEN'    '13',

                 'S'  'FIELDNAME'    'DMBTR_A10',
                 ' '  'COLTEXT'      '하치장 구매 금액',
                 ' '  'COL_POS'      '37',
*           ' '  'EDIT'         'X',
                 ' '  'CURRENCY'     'KRW',
                 ' '   'EMPHASIZE'   'C500',
                 'E'  'OUTPUTLEN'    '13',

                 'S'  'FIELDNAME'    'DANGA_A11',
                 ' '  'COLTEXT'      '기간목표 구매 단가',
                 ' '  'COL_POS'      '38',
*           ' '  'EDIT'         'X',
                 ' '  'CURRENCY'     'KRW',
                 ' '   'EMPHASIZE'   'C500',
                 'E'  'OUTPUTLEN'    '13',

                 'S'  'FIELDNAME'    'DMBTR_A11',
                 ' '  'COLTEXT'      '기간목표 구매 금액',
                 ' '  'COL_POS'      '39',
*           ' '  'EDIT'         'X',
                 ' '  'CURRENCY'     'KRW',
                 ' '   'EMPHASIZE'   'C500',
                 'E'  'OUTPUTLEN'    '13',

                 'S'  'FIELDNAME'    'DANGA_A12',
                 ' '  'COLTEXT'      '하치장 가공 단가', "기존 중소업체육성비
                 ' '  'COL_POS'      '40',
*           ' '  'EDIT'         'X',
                 ' '  'CURRENCY'     'KRW',
                 ' '   'EMPHASIZE'   'C500',
                 'E'  'OUTPUTLEN'    '13',

                 'S'  'FIELDNAME'    'DMBTR_A12',
                 ' '  'COLTEXT'      '하치장 가공 금액', " 기존 중소업체 육성비
                 ' '  'COL_POS'      '41',
*           ' '  'EDIT'         'X',
                 ' '  'CURRENCY'     'KRW',
                 ' '   'EMPHASIZE'   'C500',
                 'E'  'OUTPUTLEN'    '13'.

*   IF gs_main-budat >= '20260810'.                        "20260721'.
      IF sy-datum  <  '20260810'.                           "20260721'.
        PERFORM  fill_field_catalogs_100
             TABLES  gt_fieldcat_100
              USING :
                 'S'  'FIELDNAME'    'DANGA_A13',
                 ' '  'COLTEXT'      '납품지속기여(주간) 단가',
                 ' '  'COL_POS'      '38',
*           ' '  'EDIT'         'X',
                ' '  'CURRENCY'     'USD',
                 ' '   'EMPHASIZE'   'C500',
                 'E'  'OUTPUTLEN'    '13'.
      ELSE.
        PERFORM  fill_field_catalogs_100
             TABLES  gt_fieldcat_100
              USING :
                 'S'  'FIELDNAME'    'DANGA_A13',
                 ' '  'COLTEXT'      '납품지속기여(주간) 단가',
                 ' '  'COL_POS'      '38',
*           ' '  'EDIT'         'X',
*           ' '  'CURRENCY'     'KRW',
                 ' '  'CURRENCY'     'USD',
                 ' '   'EMPHASIZE'   'C500',
                 'E'  'OUTPUTLEN'    '13'.
      ENDIF.

      PERFORM  fill_field_catalogs_100
                   TABLES  gt_fieldcat_100
                    USING :
                     'S'  'FIELDNAME'    'DMBTR_A13',
                       ' '  'COLTEXT'      '납품지속기여(주간) 금액',
                       ' '  'COL_POS'      '39',
*           ' '  'EDIT'         'X',
                       ' '  'CURRENCY'     'KRW',
                       ' '   'EMPHASIZE'   'C500',
                       'E'  'OUTPUTLEN'    '13',


                       "-------------------------------------- "품질단가
                       'S'  'FIELDNAME'    'DANGA_A14',
                       ' '  'COLTEXT'      '품질단가',
                       ' '  'COL_POS'      '40',
*           ' '  'EDIT'         'X',
                       ' '  'CURRENCY'     'KRW',
                       ' '   'EMPHASIZE'   'C500',
                       'E'  'OUTPUTLEN'    '13',

                     'S'  'FIELDNAME'    'DMBTR_A14',
                       ' '  'COLTEXT'      '품질단가 금액',
                       ' '  'COL_POS'      '41',
*           ' '  'EDIT'         'X',
                       ' '  'CURRENCY'     'KRW',
                       ' '   'EMPHASIZE'   'C500',
                       'E'  'OUTPUTLEN'    '13',
                       "--------------------------------------

                       "-------------------------------------- "계약구매(조건)
                       'S'  'FIELDNAME'    'DANGA_A15',
                       ' '  'COLTEXT'      '계약구매(조건)_입고단가 미포함',
                       ' '  'COL_POS'      '42',
*           ' '  'EDIT'         'X',
                       ' '  'CURRENCY'     'KRW',
                       ' '   'EMPHASIZE'   'C500',
                       'E'  'OUTPUTLEN'    '13',

                     'S'  'FIELDNAME'    'DMBTR_A15',
                       ' '  'COLTEXT'      '계약구매(조건) 금액',
                       ' '  'COL_POS'      '43',
*           ' '  'EDIT'         'X',
                       ' '  'CURRENCY'     'KRW',
                       ' '   'EMPHASIZE'   'C500',
                       'E'  'OUTPUTLEN'    '13',
                       "--------------------------------------

                       'S'  'FIELDNAME'    'DANGA_A16',
                       ' '  'COLTEXT'      '기간목표2 구매 단가',
                       ' '  'COL_POS'      '38',
*           ' '  'EDIT'         'X',
                       ' '  'CURRENCY'     'KRW',
                       ' '   'EMPHASIZE'   'C500',
                       'E'  'OUTPUTLEN'    '13',

                       'S'  'FIELDNAME'    'DMBTR_A16',
                       ' '  'COLTEXT'      '기간목표2 구매 금액',
                       ' '  'COL_POS'      '39',
*           ' '  'EDIT'         'X',
                       ' '  'CURRENCY'     'KRW',
                       ' '   'EMPHASIZE'   'C500',
                       'E'  'OUTPUTLEN'    '13',

                       "-------------------------------------- "210415_상생지원금
                       'S'  'FIELDNAME'    'DANGA_WIN',
                       ' '  'COLTEXT'      '상생협력금 단가',     "220705_명칭변경
                       ' '  'COL_POS'      '44',
*           ' '  'EDIT'         'X',
                       ' '  'CURRENCY'     'KRW',
                       ' '   'EMPHASIZE'   'C500',
                       'E'  'OUTPUTLEN'    '13',

                       'S'  'FIELDNAME'    'DMBTR_WIN',
                       ' '  'COLTEXT'      '상생협력금 금액',
                       ' '  'COL_POS'      '45',
*           ' '  'EDIT'         'X',
                       ' '  'CURRENCY'     'KRW',
                       ' '   'EMPHASIZE'   'C500',
                       'E'  'OUTPUTLEN'    '13',
                       "--------------------------------------


                       'S'  'FIELDNAME'    'DANGA_0229',
                       ' '  'COLTEXT'      '(구)등급비율입고',
                       ' '  'COL_POS'      '46',
*           ' '  'EDIT'         'X',
                       ' '  'CURRENCY'     'KRW',
                       ' '   'EMPHASIZE'   'C500',
                       'E'  'OUTPUTLEN'    '13',

                       'S'  'FIELDNAME'    'DMBTR_0229',
                       ' '  'COLTEXT'      '(구)등급비율입고 금액',
                       ' '  'COL_POS'      '47',
*           ' '  'EDIT'         'X',
                       ' '  'CURRENCY'     'KRW',
                       ' '   'EMPHASIZE'   'C500',
                       'E'  'OUTPUTLEN'    '13',

                       'S'  'FIELDNAME'    'DANGA_0230',
                       ' '  'COLTEXT'      '(구)현금월말조건',
                       ' '  'COL_POS'      '48',
*           ' '  'JUST'         'C',
*           ' '  'EDIT'         'X',
                       ' '  'CURRENCY'     'KRW',
                       ' '   'EMPHASIZE'   'C500',
                       'E'  'OUTPUTLEN'    '13',

                       'S'  'FIELDNAME'    'DMBTR_0230',
                       ' '  'COLTEXT'      '(구)현금월말조건 금액',
                       ' '  'COL_POS'      '49',
*           ' '  'JUST'         'C',
*           ' '  'EDIT'         'X',
                       ' '  'CURRENCY'     'KRW',
                       ' '   'EMPHASIZE'   'C500',
                       'E'  'OUTPUTLEN'    '13',

                       'S'  'FIELDNAME'    'DANGA_0231',
                       ' '  'COLTEXT'      '(구)품질보증달성',
                       ' '  'COL_POS'      '50',
                       ' '  'CURRENCY'     'KRW',
*           ' '  'EDIT'         'X',
                       ' '   'EMPHASIZE'   'C500',
                       'E'  'OUTPUTLEN'    '13',

                       'S'  'FIELDNAME'    'DMBTR_0231',
                       ' '  'COLTEXT'      '(구)품질보증달성 금액',
                       ' '  'COL_POS'      '51',
                       ' '  'CURRENCY'     'KRW',
*           ' '  'EDIT'         'X',
                       ' '   'EMPHASIZE'   'C500',
                       'E'  'OUTPUTLEN'    '13',

                       'S'  'FIELDNAME'    'DANGA_0232',
                       ' '  'COLTEXT'      '(구)하치장지원',
                       ' '  'COL_POS'      '52',
                       ' '  'CURRENCY'     'KRW',
*           ' '  'EDIT'         'X',
                       ' '   'EMPHASIZE'   'C500',
                       'E'  'OUTPUTLEN'    '13',

                       'S'  'FIELDNAME'    'DMBTR_0232',
                       ' '  'COLTEXT'      '(구)하치장지원 금액',
                       ' '  'COL_POS'      '53',
                       ' '  'CURRENCY'     'KRW',
*           ' '  'EDIT'         'X',
                       ' '   'EMPHASIZE'   'C500',
                       'E'  'OUTPUTLEN'    '13',

                       'S'  'FIELDNAME'    'DANGA_0233',
                       ' '  'COLTEXT'      '(구)기간목표달성',
                       ' '  'COL_POS'      '54',
                       ' '  'CURRENCY'     'KRW',
*           ' '  'EDIT'         'X',
                       ' '   'EMPHASIZE'   'C500',
                       'E'  'OUTPUTLEN'    '13',

                       'S'  'FIELDNAME'    'DMBTR_0233',
                       ' '  'COLTEXT'      '(구)기간목표달성 금액',
                       ' '  'COL_POS'      '55',
                       ' '  'CURRENCY'     'KRW',
*           ' '  'EDIT'         'X',
                       ' '   'EMPHASIZE'   'C500',
                       'E'  'OUTPUTLEN'    '13',

                       'S'  'FIELDNAME'    'DANGA_0166',
                       ' '  'COLTEXT'      '(구)원거리할증',
                       ' '  'COL_POS'      '56',
                       ' '  'CURRENCY'     'KRW',
*           ' '  'EDIT'         'X',
                       ' '   'EMPHASIZE'   'C500',
                       'E'  'OUTPUTLEN'    '13',

                       'S'  'FIELDNAME'    'DMBTR_0166',
                       ' '  'COLTEXT'      '(구)원거리할증 금액',
                       ' '  'COL_POS'      '57',
                       ' '  'CURRENCY'     'KRW',
*           ' '  'EDIT'         'X',
                       ' '   'EMPHASIZE'   'C500',
                       'E'  'OUTPUTLEN'    '13',

                       'S'  'FIELDNAME'    'DANGA_0234',
                       ' '  'COLTEXT'      '(구)수량인센티브',
                       ' '  'COL_POS'      '58',
                       ' '  'CURRENCY'     'KRW',
*           ' '  'EDIT'         'X',
                       ' '   'EMPHASIZE'   'C500',
                       'E'  'OUTPUTLEN'    '13',

                       'S'  'FIELDNAME'    'DMBTR_0234',
                       ' '  'COLTEXT'      '(구)수량인센티브 금액',
                       ' '  'COL_POS'      '59',
                       ' '  'CURRENCY'     'KRW',
*           ' '  'EDIT'         'X',
                       ' '   'EMPHASIZE'   'C500',
                       'E'  'OUTPUTLEN'    '13',

                       'S'  'FIELDNAME'    'DANGA_0235',
                       ' '  'COLTEXT'      '(구)금융지원비',
                       ' '  'COL_POS'      '60',
                       ' '  'CURRENCY'     'KRW',
*           ' '  'EDIT'         'X',
                       ' '   'EMPHASIZE'   'C500',
                       'E'  'OUTPUTLEN'    '13',

                       'S'  'FIELDNAME'    'DMBTR_0235',
                       ' '  'COLTEXT'      '(구)금융지원비 금액',
                       ' '  'COL_POS'      '61',
                       ' '  'CURRENCY'     'KRW',
*           ' '  'EDIT'         'X',
                       ' '   'EMPHASIZE'   'C500',
                       'E'  'OUTPUTLEN'    '13',

                       'S'  'FIELDNAME'    'DANGA_0236',
                       ' '  'COLTEXT'      '(구)일일 수량인센티브',
                       ' '  'COL_POS'      '62',
                       ' '  'CURRENCY'     'KRW',
*           ' '  'EDIT'         'X',
                       ' '   'EMPHASIZE'   'C500',
                       'E'  'OUTPUTLEN'    '13',

                       'S'  'FIELDNAME'    'DMBTR_0236',
                       ' '  'COLTEXT'      '(구)일일 수량인센티브 금액',
                       ' '  'COL_POS'      '63',
                       ' '  'CURRENCY'     'KRW',
*           ' '  'EDIT'         'X',
                       ' '   'EMPHASIZE'   'C500',
                       'E'  'OUTPUTLEN'    '13',

                       'S'  'FIELDNAME'    'DANGA_SUM',
                       ' '  'COLTEXT'      '마감단가',
                       ' '  'COL_POS'      '64',
                       ' '  'CURRENCY'     'KRW',
*           ' '  'EDIT'         'X',
                       ' '   'EMPHASIZE'   'C600',
                       'E'  'OUTPUTLEN'    '13',

                       'S'  'FIELDNAME'    'EBELN',
                       ' '  'COLTEXT'      '구매오더번호',
                       ' '  'COL_POS'      '1',
*           ' '  'CURRENCY'     'KRW',
*           ' '  'EDIT'         'X',
*           ' '   'EMPHASIZE'   'C400',
                       ' '  'KEY'          'X',
                       'E'  'OUTPUTLEN'    '10',

                       'S'  'FIELDNAME'    'MBLNR',
                       ' '  'COLTEXT'      '입고문서번호',
                       ' '  'COL_POS'      '2',
*           ' '  'CURRENCY'     'KRW',
*           ' '  'EDIT'         'X',
*           ' '   'EMPHASIZE'   'C400',
                       ' '  'KEY'          'X',
                       'E'  'OUTPUTLEN'    '13',

                       'S'  'FIELDNAME'    'DANGA_GR',
                       ' '  'COLTEXT'      '입고시단가',
                       ' '  'COL_POS'      '65',
                       ' '  'CURRENCY'     'KRW',
*           ' '  'EDIT'         'X',
*           ' '   'EMPHASIZE'   'C400',
                       'E'  'OUTPUTLEN'    '13',

                       'S'  'FIELDNAME'    'DMBTR',
                       ' '  'COLTEXT'      '입고금액',
                       ' '  'COL_POS'      '66',
                       ' '  'CURRENCY'     'KRW',
*           ' '  'EDIT'         'X',
*           ' '   'EMPHASIZE'   'C400',
                       'E'  'OUTPUTLEN'    '13',

                       'S'  'FIELDNAME'    'DANGA_CAL',
                       ' '  'COLTEXT'      '입고검증단가',
                       ' '  'COL_POS'      '67',
                       ' '  'CURRENCY'     'KRW',
*           ' '  'EDIT'         'X',
*           ' '   'EMPHASIZE'   'C400',
                       'E'  'OUTPUTLEN'    '13',

                       'S'  'FIELDNAME'    'DANGA_CON',
                       ' '  'COLTEXT'      '계약단가',
                       ' '  'COL_POS'      '68',
                       ' '  'CURRENCY'     'KRW',
*           ' '  'EDIT'         'X',
*           ' '   'EMPHASIZE'   'C400',
                       'E'  'OUTPUTLEN'    '13',

                       'S'  'FIELDNAME'    'DANGA_CON_CAL',
                       ' '  'COLTEXT'      '기본-계약단가',
                       ' '  'COL_POS'      '69',
                       ' '  'CURRENCY'     'KRW',
*           ' '  'EDIT'         'X',
*           ' '   'EMPHASIZE'   'C400',
                       'E'  'OUTPUTLEN'    '13',

                       'S'  'FIELDNAME'    'DANGA_INC',
                       ' '  'COLTEXT'      '추가금단가합',
                       ' '  'COL_POS'      '70',
                       ' '  'CURRENCY'     'KRW',
*           ' '  'EDIT'         'X',
*           ' '   'EMPHASIZE'   'C400',
                       'E'  'OUTPUTLEN'    '13',

                       'S'  'FIELDNAME'    'DANGA_IV',
                       ' '  'COLTEXT'      '송장처리단가',
                       ' '  'COL_POS'      '71',
                       ' '  'CURRENCY'     'KRW',
*           ' '  'EDIT'         'X',
*           ' '   'EMPHASIZE'   'C400',
                       'E'  'OUTPUTLEN'    '13',


*** U3. DSME 고철 입고.
                       'S'  'FIELDNAME'    'ZMWGT_DSME',
                       ' '  'COLTEXT'      'DSME보정량',
                       ' '  'COL_POS'      '72',
                       ' '  'NO_OUT'        'X',
                       ' '  'QUANTITY'     'KG',
*           ' '  'EDIT'         'X',
*           ' '   'EMPHASIZE'   'C400',
                       'E'  'OUTPUTLEN'    '13',

                       'S'  'FIELDNAME'    'DANGA_DSME',
                       ' '  'COLTEXT'      'DSME단가',
                       ' '  'COL_POS'      '73',
                       ' '  'NO_OUT'        'X',
                       ' '  'CURRENCY'     'KRW',
*           ' '  'EDIT'         'X',
*           ' '   'EMPHASIZE'   'C400',
                       'E'  'OUTPUTLEN'    '13',

                       'S'  'FIELDNAME'    'ZSDNM',
                       ' '  'COLTEXT'      '시도명',
                       ' '  'COL_POS'      '74',
                       'E'  'OUTPUTLEN'    '40',

                       'S'  'FIELDNAME'    'ZSGGNM',
                       ' '  'COLTEXT'      '시군구명',
                       ' '  'COL_POS'      '75',
                       'E'  'OUTPUTLEN'    '40',

                       'S'  'FIELDNAME'    'FLAG_SHIP',
                       ' '  'COLTEXT'      '해상스크랩',
                       ' '  'JUST'          'C',
                       ' '  'COL_POS'      '76',
                       'E'  'OUTPUTLEN'    '20',

                       'S'  'FIELDNAME'    'DMBTR_IV',      "230720
                       ' '  'COLTEXT'      '송장처리 금액',
                       ' '  'COL_POS'      '77',
                       ' '  'CURRENCY'     'KRW',
                       'E'  'OUTPUTLEN'    '13',

                           'S'  'FIELDNAME'    'ZFLAG_SC',
                       ' '  'COLTEXT'      '스크랩샵입고분',
                       ' '  'COL_POS'      '78',
                       ' '  'JUST'         'C',
                       'E'  'OUTPUTLEN'    '1'.

    WHEN 200.
      CLEAR   : gt_fieldcat_200.
      REFRESH : gt_fieldcat_200.     "필드 속성 저장하고 있는 itab

      PERFORM  fill_field_catalogs_200
       TABLES  gt_fieldcat_200
        USING :

           'S'  'FIELDNAME'    'LIFNR',
           ' '  'COLTEXT'      '공급업체코드',
           ' '  'COL_POS'      '1',
           ' '  'JUST'         'C',
           'E'  'OUTPUTLEN'    '12',

           'S'  'FIELDNAME'    'NAME1',
           ' '  'COLTEXT'      '공급업체명',
           ' '  'COL_POS'      '2',
           'E'  'OUTPUTLEN'    '18',

           'S'  'FIELDNAME'    'LIFNR2',
           ' '  'COLTEXT'      '실공급업체코드',
           ' '  'COL_POS'      '3',
           ' '  'JUST'         'C',
           'E'  'OUTPUTLEN'    '12',

           'S'  'FIELDNAME'    'NAME2',
           ' '  'COLTEXT'      '실공급업체명',
           ' '  'COL_POS'      '4',
           'E'  'OUTPUTLEN'    '18',

           'S'  'FIELDNAME'    'ZVHNO',
           ' '  'COLTEXT'      '차량번호',
           ' '  'COL_POS'      '5',
           'E'  'OUTPUTLEN'    '14',

           'S'  'FIELDNAME'    'ZGNO',
           ' '  'COLTEXT'      '계근번호',
           ' '  'COL_POS'      '6',
           ' '  'JUST'         'C',
           'E'  'OUTPUTLEN'    '14',

           'S'  'FIELDNAME'    'MATNR',
           ' '  'COLTEXT'      '자재',
           ' '  'COL_POS'      '7',
           ' '  'JUST'         'C',
           'E'  'OUTPUTLEN'    '12',

           'S'  'FIELDNAME'    'ZLEVEL',
           ' '  'COLTEXT'      '고철등급',
           ' '  'COL_POS'      '8',
           ' '  'JUST'         'C',
           'E'  'OUTPUTLEN'    '4',

            'S'  'FIELDNAME'    'BTEXT',
           ' '  'COLTEXT'      '고철등급명',
           ' '  'COL_POS'      '9',
           'E'  'OUTPUTLEN'    '10',

           'S'  'FIELDNAME'    'ABLAD',
           ' '  'COLTEXT'      '하역지점',
           ' '  'COL_POS'      '10',
           ' '  'JUST'         'C',
           'E'  'OUTPUTLEN'    '3',

           'S'  'FIELDNAME'    'REGION_TXT',
           ' '  'COLTEXT'      '지역',
           ' '  'COL_POS'      '11',
           ' '  'JUST'         'C',
           'E'  'OUTPUTLEN'    '3',

           'S'  'FIELDNAME'    'BUDAT',
           ' '  'COLTEXT'      '입고일',
           ' '  'COL_POS'      '12',
           ' '  'JUST'         'C',
           'E'  'OUTPUTLEN'    '10',

           'S'  'FIELDNAME'    'MBLNR',
           ' '  'COLTEXT'      '입고문서',
           ' '  'COL_POS'      '13',
           ' '  'JUST'         'C',
           'E'  'OUTPUTLEN'    '10',

           'S'  'FIELDNAME'    'EBELN',
           ' '  'COLTEXT'      '구매문서',
           ' '  'COL_POS'      '14',
           ' '  'JUST'         'C',
           'E'  'OUTPUTLEN'    '10',

           'S'  'FIELDNAME'    'MENGE',
           ' '  'COLTEXT'      '입고수량',
           ' '  'COL_POS'      '15',
           ' '  'QUANTITY'     'KG',
           'E'  'OUTPUTLEN'    '12',

           'S'  'FIELDNAME'    'MEINS',
           ' '  'COLTEXT'      '단위',
           ' '  'COL_POS'      '16',
           'E'  'OUTPUTLEN'    '3',

           'S'  'FIELDNAME'    'WRBTR_GR',
           ' '  'COLTEXT'      '입고금액',
           ' '  'COL_POS'      '17',
           ' '  'CURRENCY'     'KRW',
           'E'  'OUTPUTLEN'    '13',

           'S'  'FIELDNAME'    'WRBTR_IV',
           ' '  'COLTEXT'      '실송장금액',
           ' '  'COL_POS'      '18',
           ' '  'CURRENCY'     'KRW',
           'E'  'OUTPUTLEN'    '50',

           'S'  'FIELDNAME'    'WRBTR_SUP',
           ' '  'COLTEXT'      '운송지원비',
           ' '  'COL_POS'      '19',
           ' '  'CURRENCY'     'KRW',
           'E'  'OUTPUTLEN'    '50',

           'S'  'FIELDNAME'    'WRBTR_MIN',
           ' '  'COLTEXT'      '물대-운송지원비',
           ' '  'COL_POS'      '20',
           ' '  'CURRENCY'     'KRW',
           'E'  'OUTPUTLEN'    '13',

           'S'  'FIELDNAME'    'REGR_FLAG',
           ' '  'COLTEXT'      '재입고 처리여부',
           ' '  'COL_POS'      '21',
           ' '  'JUST'         'C',
           'E'  'OUTPUTLEN'    '3',

           'S'  'FIELDNAME'    'WRBTR_IV',                  "230720
           ' '  'COLTEXT'      '송장처리 금액',
           ' '  'COL_POS'      '22',
           ' '  'CURRENCY'     'KRW',
           'E'  'OUTPUTLEN'    '13'.

  ENDCASE.
ENDFORM.                    " prepare_field_catalog
*&---------------------------------------------------------------------*
*&      Form  prepare_layout
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      <--P_GS_LAYOUT  text
*----------------------------------------------------------------------*
FORM prepare_layout USING p_dynnr
                    CHANGING p_layout TYPE lvc_s_layo.

  CLEAR: p_layout.

  p_layout-cwidth_opt = 'X'.
*  p_layout-no_rowmark = ' '.
*  p_layout-zebra = 'X'.
  p_layout-sel_mode = 'A'.
*  p_layout-stylefname = 'CELLTAB'.
*  p_layout-smalltitle = 'X'.
*  p_layout-ctab_fname = 'CELLCOLORS'.
*  p_layout-box_fname = 'MARK'.

ENDFORM.                    " prepare_layout
*&---------------------------------------------------------------------*
*&      Module  status_0010  OUTPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE status_0100 OUTPUT.

  SET PF-STATUS 'STATUS_100'.
  SET TITLEBAR 'TITLE_100'.

* 맨처음으로 프로그램을 실행하였을 경우만 OBJECT 생성
  IF g_container_100 IS INITIAL.
*--- Create the custom container
    PERFORM create_cust_container CHANGING g_container_100
                                           g_custom_control_name_100.

    PERFORM consist_control_100.

*   Send Buffered Automation Queue to Frontend
    CALL METHOD cl_gui_cfw=>flush
      EXCEPTIONS
        cntl_system_error = 1
        cntl_error        = 2
        OTHERS            = 3.
  ELSE.
    PERFORM set_cell_attribute_100 TABLES gt_main.
    PERFORM refresh_table_display USING g_alvgrid_100.
  ENDIF.

ENDMODULE.                 " status_0010  OUTPUT
*&---------------------------------------------------------------------*
*&      Module  STATUS_0105  OUTPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE status_0200 OUTPUT.

  SET PF-STATUS 'STATUS_200'.
  SET TITLEBAR 'TITLE_200'.

* 맨처음으로 프로그램을 실행하였을 경우만 OBJECT 생성
  IF g_container_200 IS INITIAL.
*--- Create the custom container
    PERFORM create_cust_container CHANGING g_container_200
                                           g_custom_control_name_200.

    PERFORM consist_control_200.

*   Send Buffered Automation Queue to Frontend
    CALL METHOD cl_gui_cfw=>flush
      EXCEPTIONS
        cntl_system_error = 1
        cntl_error        = 2
        OTHERS            = 3.
  ELSE.
    PERFORM set_cell_attribute_200 TABLES gt_list.
    PERFORM refresh_table_display USING g_alvgrid_200.
  ENDIF.

ENDMODULE.                 " STATUS_0104  OUTPUT
**&---------------------------------------------------------------------*
**&      Module  STATUS_0100  OUTPUT
**&---------------------------------------------------------------------*
**       text
**----------------------------------------------------------------------*
*module STATUS_0100 output.
*
*endmodule.                 " STATUS_0100  OUTPUT
*&---------------------------------------------------------------------*
*&      Form  BUILD_SORT_FIELD
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM build_sort_field USING p_dynnr
                    CHANGING p_gt_sort TYPE lvc_t_sort.

  CLEAR gs_sort.
  gs_sort-fieldname = 'ZGNO'.         "관리업체
*  gs_sort-spos      = '1'.                     "정렬 순서 : 1
  gs_sort-up        = 'X'.
  gs_sort-down      = ''.
  gs_sort-subtot = 'X'.
  APPEND gs_sort TO gt_sort.

*  gs_sort-fieldname = 'COMAG_NM'.         "소유업체
**  gs_sort-spos      = '1'.                     "정렬 순서 : 1
*  gs_sort-up        = 'X'.
*  gs_sort-down      = ''.
*  APPEND gs_sort TO gt_sort.

ENDFORM.                    " BUILD_SORT_FIELD
*&---------------------------------------------------------------------*
*&      Form  TOOLBAR_PART
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_0642   text
*----------------------------------------------------------------------*
FORM toolbar_part  USING  p_t_ui_functions.

  FIELD-SYMBOLS : <table> TYPE ui_functions.
  DATA : l_table_name     LIKE feld-name.

  CONCATENATE p_t_ui_functions '[]' INTO  l_table_name.
  ASSIGN     (l_table_name)    TO <table>.

  PERFORM append_exclude_functions
        TABLES  <table>
         USING :
*                cl_gui_alv_grid=>mc_fc_excl_all. " ** 툴바 모두제거 **
                cl_gui_alv_grid=>mc_evt_delayed_change_select,
                cl_gui_alv_grid=>mc_evt_delayed_move_curr_cell,
                cl_gui_alv_grid=>mc_evt_modified,
                 cl_gui_alv_grid=>mc_fc_loc_undo, "
                 cl_gui_alv_grid=>mc_fc_auf,      " 소계확장 &AUF
                 cl_gui_alv_grid=>mc_fc_average,  " &AVERAGE
                 cl_gui_alv_grid=>mc_fc_back_classic,
                 cl_gui_alv_grid=>mc_fc_call_abc, " &ABC
                 cl_gui_alv_grid=>mc_fc_call_chain,
                 cl_gui_alv_grid=>mc_fc_call_crbatch,
                 cl_gui_alv_grid=>mc_fc_call_crweb,
                 cl_gui_alv_grid=>mc_fc_call_lineitems,
                 cl_gui_alv_grid=>mc_fc_call_master_data,
                 cl_gui_alv_grid=>mc_fc_call_more,
**                 cl_gui_alv_grid=>mc_fc_call_report,
                 cl_gui_alv_grid=>mc_fc_call_xint,
*                 cl_gui_alv_grid=>mc_fc_call_xxl,
                 cl_gui_alv_grid=>mc_fc_col_invisible,
                 cl_gui_alv_grid=>mc_fc_col_optimize,
                 cl_gui_alv_grid=>mc_fc_count,
*****                 cl_gui_alv_grid=>mc_fc_current_variant,
                 cl_gui_alv_grid=>mc_fc_data_save,
                 cl_gui_alv_grid=>mc_fc_delete_filter,
                 cl_gui_alv_grid=>mc_fc_deselect_all,
*                 cl_gui_alv_grid=>mc_fc_detail,
                 cl_gui_alv_grid=>mc_fc_expcrdata,
                 cl_gui_alv_grid=>mc_fc_expcrdesig,
                 cl_gui_alv_grid=>mc_fc_expcrtempl,
                 cl_gui_alv_grid=>mc_fc_expmdb,
                 cl_gui_alv_grid=>mc_fc_extend,
                 cl_gui_alv_grid=>mc_fc_f4,
*                 cl_gui_alv_grid=>mc_fc_filter,
*                 cl_gui_alv_grid=>mc_fc_find,
                 cl_gui_alv_grid=>mc_fc_fix_columns,
                 cl_gui_alv_grid=>mc_fc_graph,
                 cl_gui_alv_grid=>mc_fc_help,
                 cl_gui_alv_grid=>mc_fc_info,
****                 cl_gui_alv_grid=>mc_fc_load_variant,
                 cl_gui_alv_grid=>mc_fc_loc_copy,          " 행 카피
                 cl_gui_alv_grid=>mc_fc_html,
                 cl_gui_alv_grid=>mc_fc_loc_copy_row,      " 행 카피
                 cl_gui_alv_grid=>mc_fc_loc_cut,           " 가위
                 cl_gui_alv_grid=>mc_fc_loc_delete_row,    " 행삭제
                 cl_gui_alv_grid=>mc_fc_loc_insert_row,    " 행삽입
                 cl_gui_alv_grid=>mc_fc_loc_move_row,
                 cl_gui_alv_grid=>mc_fc_loc_append_row,    " 라인생성
                 cl_gui_alv_grid=>mc_fc_loc_paste,         " 겹쳐쓰기
                 cl_gui_alv_grid=>mc_fc_loc_paste_new_row, " 겹쳐쓰기
*****                 cl_gui_alv_grid=>mc_fc_maintain_variant,
                 cl_gui_alv_grid=>mc_fc_maximum,
                 cl_gui_alv_grid=>mc_fc_minimum,
*                 cl_gui_alv_grid=>mc_fc_pc_file,
                 cl_gui_alv_grid=>mc_fc_print,
                 cl_gui_alv_grid=>mc_fc_print_back,
                 cl_gui_alv_grid=>mc_fc_print_prev,
                 cl_gui_alv_grid=>mc_fc_reprep,
*****                 cl_gui_alv_grid=>mc_fc_save_variant,
                 cl_gui_alv_grid=>mc_fc_select_all,
                 cl_gui_alv_grid=>mc_fc_send,
                 cl_gui_alv_grid=>mc_fc_separator,
                 cl_gui_alv_grid=>mc_fc_sort,
*                 cl_gui_alv_grid=>mc_fc_sort_asc,
*                 cl_gui_alv_grid=>mc_fc_sort_dsc,
*                 cl_gui_alv_grid=>mc_fc_subtot,
*                 cl_gui_alv_grid=>mc_fc_sum,
                 cl_gui_alv_grid=>mc_fc_to_office,
                 cl_gui_alv_grid=>mc_fc_to_rep_tree,
                 cl_gui_alv_grid=>mc_fc_unfix_columns,
                 cl_gui_alv_grid=>mc_fc_views,
                 cl_gui_alv_grid=>mc_fc_view_crystal,
                 cl_gui_alv_grid=>mc_fc_view_excel,
                 cl_gui_alv_grid=>mc_fc_view_grid,
                 cl_gui_alv_grid=>mc_fc_word_processor,
*****                 cl_gui_alv_grid=>mc_fc_refresh,
                 cl_gui_alv_grid=>mc_fc_check,
                 cl_gui_alv_grid=>mc_fc_call_xml_export.
*                 cl_gui_alv_grid=>mc_mb_export.
*MC_MB_FILTER
*MC_MB_PASTE
*MC_MB_SUBTOT
*MC_MB_SUM
*MC_MB_VARIANT
*MC_MB_VIEW

ENDFORM.                    " TOOLBAR_PART
