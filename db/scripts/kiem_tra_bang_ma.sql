SET DEFINE OFF
SET SERVEROUTPUT ON

DECLARE
  l_input_text VARCHAR2(100 CHAR) := 'Tiếng Việt';
  l_expected_text VARCHAR2(100 CHAR) := UNISTR('\0054\0069\1EBF\006E\0067\0020\0056\0069\1EC7\0074');
BEGIN
  IF l_input_text <> l_expected_text THEN
    RAISE_APPLICATION_ERROR(
      -20001,
      'SQL*Plus client charset is not UTF-8. Start it with NLS_LANG=AMERICAN_AMERICA.AL32UTF8.'
    );
  END IF;

  DBMS_OUTPUT.PUT_LINE('SQL*Plus client charset: UTF-8 OK');
END;
/
