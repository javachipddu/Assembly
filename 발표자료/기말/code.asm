TITLE Assembly Bitwise Analyzer
; 32-bit x86 MASM + Irvine32
INCLUDE Irvine32.inc

.data
titleText BYTE "==============================================",0
gameTitle BYTE "          ASSEMBLY BITWISE ANALYZER",0
separator BYTE "==============================================",0
menuText BYTE 0Dh,0Ah,"1. AND operation",0Dh,0Ah,"2. OR operation",0Dh,0Ah,"3. XOR operation",0Dh,0Ah,"4. NOT operation",0Dh,0Ah,"5. Logical left shift (SHL)",0Dh,0Ah,"6. Logical right shift (SHR)",0Dh,0Ah,"7. Arithmetic right shift (SAR)",0Dh,0Ah,"0. Exit",0Dh,0Ah,"Select: ",0
promptA BYTE "Enter first 32-bit hexadecimal value (1-8 hex digits): ",0
promptB BYTE "Enter second 32-bit hexadecimal value (1-8 hex digits): ",0
promptShift BYTE "Enter shift count (0-31): ",0
invalidMenu BYTE "Invalid menu selection.",0
invalidShift BYTE "Shift count must be between 0 and 31.",0
hexLabel BYTE "Result (hex)    : ",0
binaryLabel BYTE "Result (binary) : ",0
exitText BYTE "Program terminated.",0
operandA DWORD ?
operandB DWORD ?
resultValue DWORD ?
menuChoice DWORD ?
shiftCount DWORD ?
binaryBuffer BYTE 33 DUP(0)

.code

; EAX = input value. Prints exactly 32 bits.
; SHL moves the next MSB into CF; JNC tests CF.
PrintBinary PROC USES eax ecx edx esi edi
    mov esi,eax
    mov edi,OFFSET binaryBuffer
    mov ecx,32
PrintBitLoop:
    shl esi,1
    mov al,'0'
    jnc StoreBit
    mov al,'1'
StoreBit:
    mov BYTE PTR [edi],al
    inc edi
    loop PrintBitLoop
    mov BYTE PTR [edi],0
    mov edx,OFFSET binaryBuffer
    call WriteString
    ret
PrintBinary ENDP

DisplayResult PROC USES eax edx
    mov edx,OFFSET hexLabel
    call WriteString
    mov eax,resultValue
    call WriteHex
    call Crlf
    mov edx,OFFSET binaryLabel
    call WriteString
    mov eax,resultValue
    call PrintBinary
    call Crlf
    ret
DisplayResult ENDP

main PROC
    call Clrscr
MenuLoop:
    mov edx,OFFSET titleText
    call WriteString
    call Crlf
    mov edx,OFFSET gameTitle
    call WriteString
    call Crlf
    mov edx,OFFSET separator
    call WriteString
    call Crlf
    mov edx,OFFSET menuText
    call WriteString
    call ReadInt
    mov menuChoice,eax

    cmp eax,0
    je ProgramExit
    cmp eax,1
    jb InvalidSelection
    cmp eax,7
    ja InvalidSelection
    cmp eax,4
    je DoNot
    cmp eax,5
    jae DoShift

    ; AND, OR, XOR: two operands
    mov edx,OFFSET promptA
    call WriteString
    call ReadHex
    mov operandA,eax
    mov edx,OFFSET promptB
    call WriteString
    call ReadHex
    mov operandB,eax
    mov eax,operandA
    cmp menuChoice,1
    je DoAnd
    cmp menuChoice,2
    je DoOr
    cmp menuChoice,3
    je DoXor
    jmp MenuLoop
DoAnd:
    and eax,operandB
    jmp SaveAndDisplay
DoOr:
    or eax,operandB
    jmp SaveAndDisplay
DoXor:
    xor eax,operandB
SaveAndDisplay:
    mov resultValue,eax
    call DisplayResult
    call Crlf
    jmp MenuLoop

DoNot:
    mov edx,OFFSET promptA
    call WriteString
    call ReadHex
    not eax
    mov resultValue,eax
    call DisplayResult
    call Crlf
    jmp MenuLoop

DoShift:
    mov edx,OFFSET promptA
    call WriteString
    call ReadHex
    mov operandA,eax
    mov edx,OFFSET promptShift
    call WriteString
    call ReadInt
    cmp eax,31
    ja InvalidShiftCount
    mov shiftCount,eax
    mov eax,operandA
    mov cl,BYTE PTR shiftCount
    cmp menuChoice,5
    je DoSHL
    cmp menuChoice,6
    je DoSHR
    cmp menuChoice,7
    je DoSAR
    jmp MenuLoop
DoSHL:
    shl eax,cl
    jmp SaveShiftResult
DoSHR:
    shr eax,cl
    jmp SaveShiftResult
DoSAR:
    sar eax,cl
SaveShiftResult:
    mov resultValue,eax
    call DisplayResult
    call Crlf
    jmp MenuLoop

InvalidSelection:
    mov edx,OFFSET invalidMenu
    call WriteString
    call Crlf
    jmp MenuLoop
InvalidShiftCount:
    mov edx,OFFSET invalidShift
    call WriteString
    call Crlf
    jmp MenuLoop
ProgramExit:
    mov edx,OFFSET exitText
    call WriteString
    call Crlf
    exit
main ENDP
END main
