; NEXUS ARPA - Academic Risk & Performance Analyzer
; COAL Project | 16-bit 8086 Assembly | EMU8086-compatible source
; Features: add, list, search, grade calculation, and risk summary
; Validation: 1-999 unique roll numbers; 0-100 numeric fields;
;            non-empty names; maximum 11 stored name characters.
; Input lines are consumed through ENTER; invalid numeric input is rejected.
; Records are stored in memory only and are not saved after program exit.

.MODEL SMALL
.STACK 200H




.DATA

    MAX_STUDENTS EQU 20
    MAX_NAME_LEN EQU 12

    student_rollno      DW MAX_STUDENTS DUP(0)
    student_attendance  DW MAX_STUDENTS DUP(0)
    student_urdu        DW MAX_STUDENTS DUP(0)
    student_english     DW MAX_STUDENTS DUP(0)
    student_math        DW MAX_STUDENTS DUP(0)
    student_science     DW MAX_STUDENTS DUP(0)
    student_social      DW MAX_STUDENTS DUP(0)
    student_total       DW MAX_STUDENTS DUP(0)
    student_percentage  DW MAX_STUDENTS DUP(0)

    student_grade       DB MAX_STUDENTS DUP(0)
    student_status      DB MAX_STUDENTS DUP(0)
    student_name_len    DB MAX_STUDENTS DUP(0)

    student_name        DB MAX_STUDENTS * MAX_NAME_LEN DUP(0)
    student_count       DB 0


    title_str   DB 13,10
                DB "  +-----------------------------------------------------------------------+",13,10 
                DB "  |                        N E X U S   A R P A                            |",13,10
                DB "  |              Academic Risk & Performance Analyzer System              |",13,10
                DB "  |              [ EMU8086 / COAL Student Management System ]             |",13,10
                DB "  +-----------------------------------------------------------------------+",13,10 
                DB 13,10,"$"

    menu_str    DB "  +--------------------------------------------------+",13,10
                DB "  |                  M A I N   M E N U               |",13,10
                DB "  |--------------------------------------------------|",13,10
                DB "  |  [1]  Add New Student Entry                      |",13,10
                DB "  |  [2]  View All Students Report                   |",13,10
                DB "  |  [3]  Search Student Record by Roll No           |",13,10
                DB "  |  [4]  Academic Risk Analysis Summary             |",13,10
                DB "  |  [5]  Exit System Safely                         |",13,10
                DB "  +--------------------------------------------------+",13,10
                DB 13,10
                DB "  Enter your choice [1-5]: $"

    ; Input 
    pr_rollno   DB 13,10,"  ? Enter Roll No      (1-999)  : $"
    pr_name     DB "  ? Enter Student Name (Max 11) : $"
    pr_attend   DB "  ? Attendance %       (0-100)  : $"
    pr_urdu     DB "  ? Urdu Marks         (0-100)  : $"
    pr_english  DB "  ? English Marks      (0-100)  : $"
    pr_math     DB "  ? Math Marks         (0-100)  : $"
    pr_science  DB "  ? Science Marks      (0-100)  : $"
    pr_social   DB "  ? Social St. Marks   (0-100)  : $"
    pr_search   DB 13,10,"  ?? Enter Roll Number to Search: $"

    ; System Notification Messages
    msg_ok      DB 13,10,"  [?] SUCCESS: Student data has been saved successfully!",13,10,"$"
    msg_range   DB 13,10,"  [?] ERROR: Input value out of range! Record discarded.",13,10,"$"
    msg_nodata  DB 13,10,"  [i] INFO: No student records found in the system database.",13,10,"$"
    msg_full    DB 13,10,"  [?] WARNING: System storage full! Cannot exceed 20 records.",13,10,"$"
    msg_nofind  DB 13,10,"  [?] NOT FOUND: Roll number does not exist in our system.",13,10,"$"
    msg_duplicate DB 13,10,"  [!] ERROR: This roll number already exists.",13,10,"$"
    msg_emptyname DB 13,10,"  [!] ERROR: Student name cannot be blank.",13,10,"$"
    msg_anykey  DB 13,10,13,10,"  Press any key to return to Main Menu... $"
    msg_adding  DB 13,10,"  --- Input Mode: Enter New Student Details ---",13,10,13,10,"$"

    ; Grade Report Grid Table
    tbl_top DB 13,10
            DB "  +-------------------------------------------------------------------+",13,10,"$"
    tbl_hdr DB "  |RNo |Name       |Atd%|Urdu|Eng |Math|Sci |Soc |Total| %  |Gr|Status|",13,10,"$"
    tbl_sep DB "  +----+-----------+----+----+----+----+----+----+-----+----+--+------|",13,10,"$"
    tbl_bot DB "  +-------------------------------------------------------------------+",13,10,"$"

    ; Risk Analysis Summary Screen Dashboard
    risk_top  DB 13,10
              DB "  +---------------------------------------------------------------+",13,10 
              DB "  |                     R I S K   A N A L Y S I S                 |",13,10
              DB "  |---------------------------------------------------------------|",13,10,"$" 
    risk_safeL DB "  |  [?] SAFE      Students Total : $"
    risk_warnL DB "  |  [?] WARNING   Students Total : $"
    risk_critL DB "  |  [??] CRITICAL  Students Total : $"
    risk_totL  DB "  |  [S] TOTAL     Students Matrix: $"
    risk_bot   DB "  +---------------------------------------------------------------+",13,10,"$" 

    newline    DB 13,10,"$"

    digit_buf  DB 6 DUP(0)
    w_off      DW 0
    nm_base    DW 0
    pad_w      DW 0
    safe_cnt   DB 0
    warn_cnt   DB 0
    crit_cnt   DB 0



.CODE





SET_WIDX MACRO
    MOV BX, SI
    ADD BX, BX
    MOV w_off, BX
ENDM






SET_NMBASE MACRO
    MOV AX, SI
    MOV BX, MAX_NAME_LEN
    MUL BX
    MOV nm_base, AX
ENDM




PRINT_STRING PROC
    PUSH AX
    MOV AH, 09H
    INT 21H
    POP AX
    RET
PRINT_STRING ENDP




PRINT_CHAR PROC
    PUSH AX
    MOV AH, 02H
    INT 21H
    POP AX
    RET
PRINT_CHAR ENDP





PRINT_NUMBER PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI

    MOV BX, 10
    XOR CX, CX

    ; Zero has no digits to extract, so print it explicitly.
    CMP AX, 0
    JNE PN_EXTRACT
    MOV DL, '0'
    CALL PRINT_CHAR
    JMP PN_EXIT

PN_EXTRACT:
    XOR DX, DX
    DIV BX
    ADD DL, '0'

    MOV SI, CX
    MOV digit_buf[SI], DL
    INC CX

    CMP AX, 0
    JNE PN_EXTRACT

    MOV SI, CX
    DEC SI

PN_PRINT_LOOP:
    CMP SI, 0
    JL  PN_EXIT
    MOV DL, digit_buf[SI]
    CALL PRINT_CHAR
    DEC SI
    JMP PN_PRINT_LOOP

PN_EXIT:
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
PRINT_NUMBER ENDP




PRINT_PADDED PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX


    XOR CX, CX
    MOV BX, AX
    CMP BX, 0
    JNE PP_COUNT_LOOP
    MOV CX, 1
    JMP PP_DO_PAD

PP_COUNT_LOOP:
    CMP BX, 0
    JE  PP_DO_PAD
    PUSH AX
    MOV AX, BX
    XOR DX, DX
    MOV BX, 10
    DIV BX
    MOV BX, AX
    POP AX
    INC CX
    JMP PP_COUNT_LOOP

PP_DO_PAD:

    MOV BX, pad_w
    SUB BX, CX

PP_PAD_LOOP:
    CMP BX, 0
    JLE PP_PRINT_NUM
    MOV DL, ' '
    CALL PRINT_CHAR
    DEC BX
    JMP PP_PAD_LOOP

PP_PRINT_NUM:
    CALL PRINT_NUMBER

    POP DX
    POP CX
    POP BX
    POP AX
    RET
PRINT_PADDED ENDP





INPUT_NUM PROC
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH DI
    PUSH BP

    XOR DI, DI          ; numeric accumulator
    XOR CX, CX          ; accepted digit count
    XOR BP, BP          ; invalid-input flag

IN_LOOP:
    MOV AH, 01H
    INT 21H

    CMP AL, 13
    JE  IN_DONE

    CMP AL, '0'
    JB  IN_BAD_CHAR
    CMP AL, '9'
    JA  IN_BAD_CHAR

    CMP CX, 3
    JAE IN_TOO_MANY

    SUB AL, '0'
    XOR AH, AH
    MOV BX, AX          ; current digit

    MOV AX, DI
    MOV DX, 10
    MUL DX              ; accumulator * 10
    ADD AX, BX
    MOV DI, AX

    INC CX
    JMP IN_LOOP

IN_BAD_CHAR:
    MOV BP, 1
    JMP IN_LOOP

IN_TOO_MANY:
    MOV BP, 1
    JMP IN_LOOP

IN_DONE:
    CMP CX, 0
    JNE IN_CHECK_VALID
    MOV BP, 1           ; empty input is invalid

IN_CHECK_VALID:
    CMP BP, 0
    JNE IN_INVALID
    MOV AX, DI
    JMP IN_NEWLINE

IN_INVALID:
    MOV AX, 0FFFFH      ; caller range checks reject this sentinel

IN_NEWLINE:
    MOV DL, 13
    CALL PRINT_CHAR
    MOV DL, 10
    CALL PRINT_CHAR

    POP BP
    POP DI
    POP DX
    POP CX
    POP BX
    RET
INPUT_NUM ENDP









INPUT_NAME PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX


    SET_NMBASE

    XOR CX, CX

IN_NM_LOOP:
    MOV AH, 01H
    INT 21H

    CMP AL, 13
    JE  IN_NM_DONE

    CMP CX, 11
    JAE IN_NM_LOOP      ; discard excess characters but consume the line

    CMP AL, ' '
    JE  IN_NM_STORE

    CMP AL, 'A'
    JB  IN_NM_LOOP
    CMP AL, 'Z'
    JLE IN_NM_STORE
    CMP AL, 'a'
    JB  IN_NM_LOOP
    CMP AL, 'z'
    JA  IN_NM_LOOP

IN_NM_STORE:

    PUSH AX


    MOV BX, nm_base
    ADD BX, CX

    POP AX
    MOV student_name[BX], AL

    INC CX
    JMP IN_NM_LOOP

IN_NM_DONE:

    MOV BX, SI
    MOV student_name_len[BX], CL


    MOV BX, nm_base
    ADD BX, CX
    MOV BYTE PTR student_name[BX], 0

    MOV DL, 13
    CALL PRINT_CHAR
    MOV DL, 10
    CALL PRINT_CHAR

    POP DX
    POP CX
    POP BX
    POP AX
    RET
INPUT_NAME ENDP








CALCULATE_MARKS PROC
    PUSH AX
    PUSH BX
    PUSH DX

    SET_WIDX

    MOV BX, w_off
    MOV AX, student_urdu[BX]
    ADD AX, student_english[BX]
    ADD AX, student_math[BX]
    ADD AX, student_science[BX]
    ADD AX, student_social[BX]

    MOV student_total[BX], AX


    XOR DX, DX
    MOV BX, 5
    DIV BX

    SET_WIDX
    MOV BX, w_off
    MOV student_percentage[BX], AX

    POP DX
    POP BX
    POP AX
    RET
CALCULATE_MARKS ENDP




CALCULATE_GRADE PROC
    CMP AX, 80
    JGE A
    CMP AX, 70
    JGE B
    CMP AX, 60
    JGE C
    CMP AX, 50
    JGE D
    MOV AL, 'F'
    RET

A: MOV AL, 'A'
 RET
B: MOV AL, 'B'
 RET
C: MOV AL, 'C'
RET
D: MOV AL, 'D'
RET
CALCULATE_GRADE ENDP





DETERMINE_RISK PROC
    CMP AX, 50
    JL  DR_CRIT
    CMP BX, 30
    JL  DR_CRIT
    CMP AX, 75
    JL  DR_WARN
    CMP BX, 50
    JL  DR_WARN
    MOV AL, 0
    RET
DR_WARN:
    MOV AL, 1
    RET
DR_CRIT:
    MOV AL, 2
    RET
DETERMINE_RISK ENDP







ADD_STUDENT PROC
    PUSH AX
    PUSH BX
    PUSH SI
    PUSH CX
    PUSH DX

    MOV AL, student_count
    CMP AL, MAX_STUDENTS
    JGE AS_FULL

    XOR AH, AH
    MOV SI, AX

    LEA DX, msg_adding
    CALL PRINT_STRING


    LEA DX, pr_rollno
    CALL PRINT_STRING
    CALL INPUT_NUM
    CMP AX, 1
    JB  AS_INVALID
    CMP AX, 999
    JA  AS_INVALID

    ; Roll numbers are unique across all records already stored.
    MOV DX, AX
    XOR CX, CX

AS_DUP_CHECK:
    MOV AL, student_count
    XOR AH, AH
    CMP CX, AX
    JAE AS_ROLL_UNIQUE

    MOV BX, CX
    SHL BX, 1
    MOV AX, student_rollno[BX]
    CMP AX, DX
    JE  AS_DUPLICATE

    INC CX
    JMP AS_DUP_CHECK

AS_ROLL_UNIQUE:
    MOV AX, DX
    SET_WIDX
    MOV BX, w_off
    MOV student_rollno[BX], AX


    LEA DX, pr_name
    CALL PRINT_STRING
    CALL INPUT_NAME

    MOV AL, student_name_len[SI]
    CMP AL, 0
    JE  AS_EMPTY_NAME

    LEA DX, pr_attend
    CALL PRINT_STRING
    CALL INPUT_NUM
    CMP AX, 100
    JA  AS_INVALID
    SET_WIDX
    MOV BX, w_off
    MOV student_attendance[BX], AX


    LEA DX, pr_urdu
    CALL PRINT_STRING
    CALL INPUT_NUM
    CMP AX, 100
    JA  AS_INVALID
    SET_WIDX
    MOV BX, w_off
    MOV student_urdu[BX], AX


    LEA DX, pr_english
    CALL PRINT_STRING
    CALL INPUT_NUM
    CMP AX, 100
    JA  AS_INVALID
    SET_WIDX
    MOV BX, w_off
    MOV student_english[BX], AX


    LEA DX, pr_math
    CALL PRINT_STRING
    CALL INPUT_NUM
    CMP AX, 100
    JA  AS_INVALID
    SET_WIDX
    MOV BX, w_off
    MOV student_math[BX], AX


    LEA DX, pr_science
    CALL PRINT_STRING
    CALL INPUT_NUM
    CMP AX, 100
    JA  AS_INVALID
    SET_WIDX
    MOV BX, w_off
    MOV student_science[BX], AX


    LEA DX, pr_social
    CALL PRINT_STRING
    CALL INPUT_NUM
    CMP AX, 100
    JA  AS_INVALID
    SET_WIDX
    MOV BX, w_off
    MOV student_social[BX], AX


    CALL CALCULATE_MARKS

    SET_WIDX
    MOV BX, w_off

MOV AX, student_percentage[BX]
CALL CALCULATE_GRADE
MOV student_grade[SI], AL

SET_WIDX
MOV BX, w_off
MOV AX, student_attendance[BX]

MOV BX, student_percentage[BX]


CALL DETERMINE_RISK
MOV student_status[SI], AL

    INC student_count

    LEA DX, msg_ok
    CALL PRINT_STRING
    JMP AS_DONE

AS_INVALID:
    LEA DX, msg_range
    CALL PRINT_STRING
    JMP AS_DONE

AS_DUPLICATE:
    LEA DX, msg_duplicate
    CALL PRINT_STRING
    JMP AS_DONE

AS_EMPTY_NAME:
    LEA DX, msg_emptyname
    CALL PRINT_STRING
    JMP AS_DONE

AS_FULL:
    LEA DX, msg_full
    CALL PRINT_STRING

AS_DONE:
    POP DX
    POP CX
    POP SI
    POP BX
    POP AX
    RET
ADD_STUDENT ENDP












PRINT_NAME_COL PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH BP


    SET_NMBASE
    MOV BP, nm_base


    MOV BX, SI
    MOV CL, student_name_len[BX]
    XOR CH, CH
    CMP CX, 11
    JLE PNC_LEN_OK
    MOV CX, 11

PNC_LEN_OK:
    PUSH CX
    XOR BX, BX

PNC_CHAR_LOOP:
    CMP BX, CX
    JGE PNC_PAD_START


    MOV AX, BP
    ADD AX, BX
    PUSH BX
    MOV BX, AX
    MOV DL, student_name[BX]
    POP BX

    CALL PRINT_CHAR
    INC BX
    JMP PNC_CHAR_LOOP

PNC_PAD_START:
    POP CX

    MOV AX, 11
    SUB AX, CX

PNC_PAD_LOOP:
    CMP AX, 0
    JLE PNC_DONE
    MOV DL, ' '
    CALL PRINT_CHAR
    DEC AX
    JMP PNC_PAD_LOOP

PNC_DONE:
    POP BP
    POP DX
    POP CX
    POP BX
    POP AX
    RET
PRINT_NAME_COL ENDP












PRINT_ROW PROC
    PUSH AX
    PUSH BX
    PUSH DX


    SET_WIDX
    MOV BX, w_off


    MOV DL, 13
    CALL PRINT_CHAR
    MOV DL, 10
    CALL PRINT_CHAR
    MOV DL, ' '
    CALL PRINT_CHAR
    MOV DL, ' '
    CALL PRINT_CHAR
    MOV DL, '|'
    CALL PRINT_CHAR


    MOV AX, student_rollno[BX]
    MOV pad_w, 3
    CALL PRINT_PADDED
    MOV DL, '|'
    CALL PRINT_CHAR


    CALL PRINT_NAME_COL
    MOV DL, '|'
    CALL PRINT_CHAR


    SET_WIDX
    MOV BX, w_off


    MOV AX, student_attendance[BX]
    MOV pad_w, 3
    CALL PRINT_PADDED
    MOV DL, '%'
    CALL PRINT_CHAR
    MOV DL, '|'
    CALL PRINT_CHAR


    MOV AX, student_urdu[BX]
    MOV pad_w, 3
    CALL PRINT_PADDED
    MOV DL, ' '
    CALL PRINT_CHAR
    MOV DL, '|'
    CALL PRINT_CHAR


    MOV AX, student_english[BX]
    MOV pad_w, 3
    CALL PRINT_PADDED
    MOV DL, ' '
    CALL PRINT_CHAR
    MOV DL, '|'
    CALL PRINT_CHAR


    MOV AX, student_math[BX]
    MOV pad_w, 3
    CALL PRINT_PADDED
    MOV DL, ' '
    CALL PRINT_CHAR
    MOV DL, '|'
    CALL PRINT_CHAR


    MOV AX, student_science[BX]
    MOV pad_w, 3
    CALL PRINT_PADDED
    MOV DL, ' '
    CALL PRINT_CHAR
    MOV DL, '|'
    CALL PRINT_CHAR


    MOV AX, student_social[BX]
    MOV pad_w, 3
    CALL PRINT_PADDED
    MOV DL, ' '
    CALL PRINT_CHAR
    MOV DL, '|'
    CALL PRINT_CHAR


    MOV AX, student_total[BX]
    MOV pad_w, 4
    CALL PRINT_PADDED
    MOV DL, ' '
    CALL PRINT_CHAR
    MOV DL, '|'
    CALL PRINT_CHAR


    MOV AX, student_percentage[BX]
    MOV pad_w, 3
    CALL PRINT_PADDED
    MOV DL, '%'
    CALL PRINT_CHAR
    MOV DL, '|'
    CALL PRINT_CHAR


    MOV DL, ' '
    CALL PRINT_CHAR
    MOV AL, student_grade[SI]
    MOV DL, AL
    CALL PRINT_CHAR
    MOV DL, '|'
    CALL PRINT_CHAR


    MOV DL, ' '
    CALL PRINT_CHAR
    MOV AL, student_status[SI]

    CMP AL, 0
    JE  PR_SAFE
    CMP AL, 1
    JE  PR_WARN


    MOV DL, 'C'
    CALL PRINT_CHAR
    MOV DL, 'R'
    CALL PRINT_CHAR
    MOV DL, 'I'
    CALL PRINT_CHAR
    MOV DL, 'T'
    CALL PRINT_CHAR
    JMP PR_STAT_END

PR_SAFE:
    MOV DL, 'S'
    CALL PRINT_CHAR
    MOV DL, 'A'
    CALL PRINT_CHAR
    MOV DL, 'F'
    CALL PRINT_CHAR
    MOV DL, 'E'
    CALL PRINT_CHAR
    JMP PR_STAT_END

PR_WARN:
    MOV DL, 'W'
    CALL PRINT_CHAR
    MOV DL, 'A'
    CALL PRINT_CHAR
    MOV DL, 'R'
    CALL PRINT_CHAR
    MOV DL, 'N'
    CALL PRINT_CHAR

PR_STAT_END:
    MOV DL, ' '
    CALL PRINT_CHAR
    MOV DL, '|'
    CALL PRINT_CHAR

    POP DX
    POP BX
    POP AX
    RET
PRINT_ROW ENDP




VIEW_ALL PROC
    PUSH AX
    PUSH SI

    MOV AL, student_count
    CMP AL, 0
    JE  VA_EMPTY

    LEA DX, tbl_top
    CALL PRINT_STRING
    LEA DX, tbl_hdr
    CALL PRINT_STRING
    LEA DX, tbl_sep
    CALL PRINT_STRING

    XOR SI, SI

VA_LOOP:
    MOV AL, student_count
    XOR AH, AH
    CMP SI, AX
    JGE VA_END

    CALL PRINT_ROW
    INC SI
    JMP VA_LOOP

VA_END:
    LEA DX, newline
    CALL PRINT_STRING
    LEA DX, tbl_bot
    CALL PRINT_STRING
    JMP VA_RET

VA_EMPTY:
    LEA DX, msg_nodata
    CALL PRINT_STRING

VA_RET:
    POP SI
    POP AX
    RET
VIEW_ALL ENDP






SEARCH_STUDENT PROC
    PUSH AX
    PUSH BX
    PUSH DX
    PUSH SI

    LEA DX, pr_search
    CALL PRINT_STRING

    CALL INPUT_NUM
    MOV DX, AX

    XOR SI, SI

SS_LOOP:
    MOV AL, student_count
    XOR AH, AH
    CMP SI, AX
    JGE SS_NOT_FOUND

    SET_WIDX
    MOV BX, w_off
    MOV AX, student_rollno[BX]

    CMP AX, DX
    JE SS_FOUND

    INC SI
    JMP SS_LOOP

SS_FOUND:
    LEA DX, tbl_top
    CALL PRINT_STRING
    LEA DX, tbl_hdr
    CALL PRINT_STRING
    LEA DX, tbl_sep
    CALL PRINT_STRING

    CALL PRINT_ROW

    LEA DX, newline
    CALL PRINT_STRING
    LEA DX, tbl_bot
    CALL PRINT_STRING
    JMP SS_DONE

SS_NOT_FOUND:
    LEA DX, msg_nofind
    CALL PRINT_STRING

SS_DONE:
    POP SI
    POP DX
    POP BX
    POP AX
    RET
SEARCH_STUDENT ENDP




RISK_ANALYSIS PROC
    PUSH AX
    PUSH SI

    MOV AL, student_count
    CMP AL, 0
    JE  RA_EMPTY

    MOV safe_cnt, 0
    MOV warn_cnt, 0
    MOV crit_cnt, 0
    XOR SI, SI

RA_LOOP:
    MOV AL, student_count
    XOR AH, AH
    CMP SI, AX
    JGE RA_PRINT

    MOV AL, student_status[SI]
    CMP AL, 0
    JE  RA_SAFE
    CMP AL, 1
    JE  RA_WARN
    INC crit_cnt
    JMP RA_NEXT
RA_SAFE: INC safe_cnt
 JMP RA_NEXT
RA_WARN: INC warn_cnt
RA_NEXT: INC SI
JMP RA_LOOP

RA_PRINT:
    LEA DX, risk_top
    CALL PRINT_STRING

    LEA DX, risk_safeL
    CALL PRINT_STRING
    MOV AL, safe_cnt
    XOR AH, AH
    CALL PRINT_NUMBER
    LEA DX, newline
    CALL PRINT_STRING

    LEA DX, risk_warnL
    CALL PRINT_STRING
    MOV AL, warn_cnt
    XOR AH, AH
    CALL PRINT_NUMBER
    LEA DX, newline
    CALL PRINT_STRING

    LEA DX, risk_critL
    CALL PRINT_STRING
    MOV AL, crit_cnt
    XOR AH, AH
    CALL PRINT_NUMBER
    LEA DX, newline
    CALL PRINT_STRING

    LEA DX, risk_totL
    CALL PRINT_STRING
    MOV AL, student_count
    XOR AH, AH
    CALL PRINT_NUMBER
    LEA DX, newline
    CALL PRINT_STRING

    LEA DX, risk_bot
    CALL PRINT_STRING
    JMP RA_DONE

RA_EMPTY:
    LEA DX, msg_nodata
    CALL PRINT_STRING

RA_DONE:
    POP SI
    POP AX
    RET
RISK_ANALYSIS ENDP





CLEAR_SCREEN PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX

    MOV AH, 06H
    MOV AL, 0
    MOV BH, 07H
    MOV CX, 0000H
    MOV DX, 184FH
    INT 10H

    MOV AH, 02H
    MOV BH, 0
    MOV DH, 0
    MOV DL, 0
    INT 10H

    POP DX
    POP CX
    POP BX
    POP AX
    RET
CLEAR_SCREEN ENDP




MAIN PROC
    MOV AX, @DATA
    MOV DS, AX
    MOV ES, AX

MAIN_LOOP:
    CALL CLEAR_SCREEN

    LEA DX, title_str
    CALL PRINT_STRING

    LEA DX, menu_str
    CALL PRINT_STRING

    CALL INPUT_NUM

    CMP AX, 1
     JE DO_ADD
    CMP AX, 2
    JE DO_VIEW
    CMP AX, 3
    JE DO_SEARCH
    CMP AX, 4
    JE DO_RISK
    CMP AX, 5
    JE DO_EXIT

    JMP MAIN_LOOP

DO_ADD:
    CALL CLEAR_SCREEN
    CALL ADD_STUDENT
    LEA DX, msg_anykey
    CALL PRINT_STRING
    MOV AH, 08H
    INT 21H
    JMP MAIN_LOOP

DO_VIEW:
    CALL CLEAR_SCREEN
    CALL VIEW_ALL
    LEA DX, msg_anykey
    CALL PRINT_STRING
    MOV AH, 08H
    INT 21H
    JMP MAIN_LOOP

DO_SEARCH:
    CALL CLEAR_SCREEN
    CALL SEARCH_STUDENT
    LEA DX, msg_anykey
    CALL PRINT_STRING
    MOV AH, 08H
    INT 21H
    JMP MAIN_LOOP

DO_RISK:
    CALL CLEAR_SCREEN
    CALL RISK_ANALYSIS
    LEA DX, msg_anykey
    CALL PRINT_STRING
    MOV AH, 08H
    INT 21H
    JMP MAIN_LOOP

DO_EXIT:
    CALL CLEAR_SCREEN
    MOV AX, 4CH
    INT 21H

MAIN ENDP
END MAIN
