START:
	CALL TABLE
	MOV R0, #51h; адрес начала массива       
	MOV R1, #0Ah;счётчик          
	CALL INPUT
	DEC R0 ;адрес конца массива (#5Bh)
	MOV R1, #0Ah;счётчик
	MOV R2, #00h;сумма чисел
	CALL CALCULATE;нахождение суммы отрицательных чисел < -10
	CALL PrepareR2ToUART
	CALL OUTPUT_UART

	CALL PrepareR2ToSSI
	MOV A, R2
	JNZ OUTPUT
	CALL ERR
OUTPUT: 
	CALL OutputSSI	
	JMP OUTPUT
;------------------------
INPUT:
	JNB P2.0, $
	JB P2.0, $ 
	CLR P3.6
	SETB P3.6

	JB P3.2, $

	CLR P3.7
	MOV @R0,P2
	INC R0
	SETB P3.7
	SETB P3.2
	DJNZ R1, INPUT
	RET   
;------------------------      
CALCULATE: 
	MOV A, @R0      
	DEC R0
	JNB ACC.7, NEXT ;больше 0    
	
	MOV R3, A
	ADD A, #10 

	JNB ACC.7,NEXT ;A+10>0        
	MOV A, R2
	ADD A, R3
	MOV R2, A 
       
NEXT:
	DJNZ R1, CALCULATE
	RET
;-------------------------------
PrepareR2ToUART:
	MOV A, R2
	JZ	its0
	
	MOV R0, #46H

	SWAP A
	ANL A,#00001111b
	ADD A, #5FH
	MOV R1,A
	MOV A,@R1
	MOV @R0,A
	inc R0

	MOV A,R2
	ANL A,#00001111b
	ADD A, #5FH
	MOV R1,A
	MOV A,@R1
	MOV @R0,A

	inc R0
	MOV @R0,#0H
	MOV R0, #46H
	JMP finish
its0:
	MOV R0, #40H
finish:
RET
;-------------------------------
PrepareR2ToSSI:
	MOV A,R2
	SWAP A
	ANL A,#00001111b
	ADD A, #70H
	MOV R1,A ;R1-старшая часть

	MOV A,R2
	ANL A,#00001111b
	ADD A, #70H
	MOV R0,A ;R0-младшая часть
	RET
;-------------------------------
OUTPUT_UART:
	CLR SM0		
	SETB SM1		
	MOV A, PCON
	SETB ACC.7
	MOV PCON, A	
	MOV TMOD, #20H
	MOV TH1, #0FDh	
	MOV TL1, #0FDh	
	SETB 	TR1		

again_UART:
	MOV A, @R0
	JZ finish_UART
	MOV C,	 P
	MOV ACC.7, C
	MOV SBUF, A
	INC R0
	JNB TI,	 $
	CLR TI
	JMP 	again_UART
	
finish_UART:
	RET		
;-------------------------------
OutputSSI:
	CLR P3.4
	CLR P3.3 ;выбор ССИ 0
	MOV P1, @R0 ;подача младшего символа
	MOV P1,#0FFh ;гашение символа
	SETB P3.3 ;выбор ССИ 1
	MOV P1, @R1 ;подача старшего символа
	MOV P1,#0FFh ;гашение символа
	ret
TABLE:
	MOV 70H, #11000000b;0
	MOV 71H, #11111001b;1
	MOV 72H, #10100100b;2
	MOV 73H, #10110000b;3
	MOV 74H, #10011001b;4
	MOV 75H, #10010010b;5
	MOV 76H, #10000010b;6
	MOV 77H, #11111000b;7
	MOV 78H, #10000000b;8
	MOV 79H, #10010000b;9
	MOV 7AH, #10001000b;A
	MOV 7BH, #10000011b;b
	MOV 7CH, #11000110b;C
	MOV 7DH, #10100001b;d
	MOV 7EH, #10000110b;E
	MOV 7FH, #10001110b;F

	MOV 40H, #'E'
	MOV 41H, #'R'
	MOV 42H, #'R'
	MOV 43H, #'O'
	MOV 44H, #'R'
	MOV 45H, #0

	MOV 5FH, #'0'
	MOV 60H, #'1'
	MOV 61H, #'2'
	MOV 62H, #'3'
	MOV 63H, #'4'
	MOV 64H, #'5'
	MOV 65H, #'6'
	MOV 66H, #'7'
	MOV 67H, #'8'
	MOV 68H, #'9'
	MOV 69H, #'A'
	MOV 6AH, #'B'
	MOV 6BH, #'C'
	MOV 6CH, #'D'
	MOV 6DH, #'E'
	MOV 6EH, #'F'
	RET
;-------------------------------  
ERR:
	CLR P3.3
	SETB P3.4
	MOV P1, #86h
	MOV P1, #0FFh
	CLR P3.4
	SETB P3.3
	MOV P1, #0AFh
	MOV P1, #0FFh
	CLR P3.3
	MOV P1, #0AFh
	MOV P1, #0FFh
	JMP ERR
	RET
