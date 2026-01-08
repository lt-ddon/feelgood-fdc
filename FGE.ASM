;;852
;;FEEL GOOD INC. w E na FDC
;;25.12.2023 DDON

;;Warto˜ci staˆe:
BOOT_SEG		equ	0x07c0	;Segment kodu rozruchowego
STACK_SEG		equ	0x0060	;Segment stosu
STACK_OFS		equ	0x03fc	;Ofset stosu

;;Warto˜ci zmienne:
PIT_DETECT		equ	0x0200	;[1]Wykrycie IRQ czasomierza

;;Sektor 0
;;Kod rozruchowy:
cli
mov ax, STACK_SEG
mov ss, ax
mov sp, STACK_OFS
sti
jmp BOOT_SEG:boot_init

;;Inicjalizacja kodu rozruchowego.
boot_init:
	call pit_init
	call fdc_init
	
	mov dx, 0x03f2
	mov al, 0b00011100
	out dx, al
	
	call fdc_calibrate
	
	
	;E2 500ms 750ms
	mov ax, 0x0a02
	call fdc_setTransfer
	mov al, 40
	call fdc_setCylinder
	mov cx, 750
	call pit_delay
	
	;E2 250ms 250ms
	mov al, 30
	call fdc_setCylinder
	mov cx, 250
	call pit_delay
	
	;F#2 250ms 250ms
	mov ax, 0x0500
	call fdc_setTransfer
	mov al, 3
	call fdc_setCylinder
	call pit_delay
	
	;G2 250ms 500ms
	mov ax, 0x0600
	call fdc_setTransfer
	mov al, 27
	call fdc_setCylinder
	mov cx, 500
	call pit_delay
	
	;C3 250ms 500ms
	mov ax, 0x0103
	call fdc_setTransfer
	mov al, 60
	call fdc_setCylinder
	call pit_delay
	
	;B2 500ms 750ms
	mov ax, 0x0800
	call fdc_setTransfer
	mov al, 0
	call fdc_setCylinder
	mov cx, 1750
	call pit_delay
	
	;- 1000ms
	;A2 500ms 750ms
	mov ax, 0x0700
	call fdc_setTransfer
	mov al, 55
	call fdc_setCylinder
	mov cx, 750
	call pit_delay
	
	;A2 250ms 250ms
	mov al, 28
	call fdc_setCylinder
	mov cx, 250
	call pit_delay
	
	;C3 250ms 250ms
	mov ax, 0x0103
	call fdc_setTransfer
	mov al, 60
	call fdc_setCylinder
	call pit_delay
	
	;B2 250ms 500ms
	mov ax, 0x0800
	call fdc_setTransfer
	mov al, 30
	call fdc_setCylinder
	mov cx, 500
	call pit_delay
	
	;G2 250ms 500ms
	mov ax, 0x0600
	call fdc_setTransfer
	mov al, 54
	call fdc_setCylinder
	mov cx, 500
	call pit_delay
	
	;E2 500ms 750ms
	mov ax, 0x0a02
	call fdc_setTransfer
	mov al, 0
	call fdc_setCylinder


	mov cx, 2000
	call pit_delay
	
	mov dx, 0x03f2
	mov al, 0b00001100
	out dx, al
	
	
	xor ah, ah
	int 0x16
	jmp boot_init
	
	
;;Zatrzymanie kodu.
boot_halt:
	cli
	hlt
	jmp boot_halt

;;Inicjalizacja czasomierza.
pit_init:
	xor ax, ax
	mov es, ax
	mov di, 4*8
	cli
	mov ax, pit_isr
	stosw
	mov ax, BOOT_SEG
	stosw
	sti
	mov al, 0b00110000
	out 0x0043, al
	mov byte[cs:PIT_DETECT], 0
	ret

;;Funkcja obsˆugi przerwania IRQ0.
pit_isr:
	push ax
	mov byte[cs:PIT_DETECT], 1
	mov al, 0x20
	out 0x20, al
	pop ax
	iret

;;Op¢«nienie milisekundowe.
;CX <- Liczba milisekund
pit_delay:
	jcxz .skip
	push ax
	push cx
	.next:
		mov byte[cs:PIT_DETECT], 0
		mov ax, 1193
		out 0x0040, al
		mov al, ah
		out 0x0040, al
		.checkDetect:
			cmp byte[cs:PIT_DETECT], 0
			jz .checkDetect
		loop .next
	pop cx
	pop ax
.skip:
	ret

;;Inicjalizacja kontrolera dyskietek.
fdc_init:
	;mov ax, 0x0201
	;mov bx, 0x8000
	;mov es, bx
	;xor bx, bx
	;mov cx, 1
	;xor dx, dx
	;int 0x13
	;xor ax, ax
	;int 0x13
	mov es, ax
	mov di, 4*6+4*8
	cli
	mov ax, fdc_isr
	stosw
	mov ax, BOOT_SEG
	stosw
	sti
	mov ax, 0x0d00
	call fdc_setTransfer
	ret

;;Wysyˆanie danych kontrolnych do FDC.
;AH <- Dane do wysˆania
fdc_send:
	push ax
	mov dx, 0x03f4
	.testMSR:
		in al, dx
		test al, 0x80
		jz .testMSR
	mov dx, 0x03f5
	mov al, ah
	out dx, al
	pop ax
	ret

;;Odbieranie danych kontrolnych z FDC.
;AL -> Odebrane dane
fdc_recv:
	mov dx, 0x03f4
	.testMSR:
		in al, dx
		test al, 0x80
		jz .testMSR
	mov dx, 0x03f5
	in al, dx
	ret

;;Ustawienie pr©dko˜ci pracy FDC.
;AH <- Pr©dko˜† kroku
;AL <- Warto˜† transferu
fdc_setTransfer:
	push ax
	mov dx, 0x03f7
	and al, 3
	out dx, al
	mov al, ah
	mov ah, 3
	call fdc_send
	mov ah, al
	shl ah, 4
	or ah, 8
	call fdc_send
	mov ah, 0x80
	call fdc_send
	pop ax
	ret

;;Kalibracja nap©du.
fdc_calibrate:
	push cx
	mov cx, 500
	call pit_delay
	mov ah, 7
	call fdc_send
	mov ah, 0
	call fdc_send
	mov cx, 500
	call pit_delay
	pop cx
	ret

;;Ustawianie pozycji gˆowicy na dany cylinder.
;AL <- Numer cylindra
fdc_setCylinder:
	push ax
	mov ah, 15
	call fdc_send
	mov ah, 0
	call fdc_send
	mov ah, al
	call fdc_send
	pop ax
	ret

;;Funkcja obsˆugi przerwania IRQ6.
fdc_isr:
	push ax
	call fdc_recv
	mov al, 0x20
	out 0x20, al
	pop ax
	iret

;;Wypeˆnienie zerami:
times 512-($-$$)-64-2 db 0
;;Pierwszy wpis tablicy partycji:
db 0x80					;Flaga rozruchu
db 0, 2, 0				;Adres startowy CHS partycji
db 0x01					;Typ partycji(ustawiony FAT12)
db 0, 63, 0				;Adres koäcowy CHS
dd 1					;Adres startowy LBA partycji
dd 61					;Dˆugo˜† LBA
;Pozostaˆe 3 puste wpisy:
dq 0, 0, 0, 0, 0, 0
;Magiczna warto˜† sektora 0:
dw 0xaa55
	
	