; COAL Project Phase 1
; Muhammad Moosa (24L-0561)
; Muhammad Aqib (24L-0830)
; Muhammad Ibrahim (24L-0713)

[org 0x0100]

jmp start

;-----------------------------------------------------------------
;--------------------------DATA SECTION---------------------------
;-----------------------------------------------------------------

; Balloon Contents
randomState: dw 0
balloonLocations: dw 0, 0, 0, 0, 0
balloonAttChar: dw 0, 0, 0, 0, 0

movementDelay: dw 0

; Score Contents:
scoreText: db 'Score: '
scoreTextLength: dw 7
scoreXPos: dw 1
scoreYPos: dw 10
score: dw 0

; Health Contents
healthText: db 'Health: '
healthTextLength: dw 8
healthXPos: dw 1
healthYPos: dw 12
health: dw 5

;Level Contents
levelText: db 'Level: '
levelTextLength: dw 7
levelXPos: dw 1
levelYPos: dw 13
level: dw 1

; Timer Contents:
timer: dw 0
timerText: db 'Time: '
timerTextLength: dw 6
timerXPos: dw 1
timerYPos: dw 11
timerTrack: dw 0

;Gameover screen content

GameoverAttri:db 0x0F
Row:dw 8
Col:dw 10
gameovertxt: db 'GAMEOVER', 0
gameovertxtsize: dw 8

pressR:dw 'Press R To Restart',0
pressRsize:dw 18


; VGA content
startPalette: db 'st1PL.bin', 0
startPixels: db 'st1PX.bin', 0
startPalette2: db 'st2PL.bin', 0
startPixels2: db 'st2PX.bin', 0

pausePalette: db 'psPL.bin', 0
pausePixels: db 'psPX.bin', 0

endPalette: db 'end1PL.bin', 0
endPixels: db 'end1PX.bin', 0
endPalette2: db 'end2PL.bin', 0
endPixels2: db 'end2PX.bin', 0

endTimer: dw 0

fileHandle: dw 0

startScreensTimer: dw 0
startScreensFlag: db 0

paletteBuffer: times 768 db 0

oldisr: dd 0

keyMap:
  db 0x1E, 'A', 0x30, 'B', 0x2E, 'C', 0x20, 'D', 0x12, 'E'
    db 0x21, 'F', 0x22, 'G', 0x23, 'H', 0x17, 'I', 0x24, 'J'
    db 0x25, 'K', 0x26, 'L', 0x32, 'M', 0x31, 'N', 0x18, 'O'
    db 0x19, 'P', 0x10, 'Q', 0x13, 'R', 0x1F, 'S', 0x14, 'T'
    db 0x16, 'U', 0x2F, 'V', 0x11, 'W', 0x2D, 'X', 0x15, 'Y'
    db 0x2C, 'Z'
    db 0 ; Null terminator

bgMusic:
    dw 262, 4   ; C4
    dw 330, 4   ; E4
    dw 392, 4   ; G4
    dw 523, 8   ; C5
    dw 392, 4   ; G4
    dw 330, 4   ; E4
    dw 262, 8   ; C4
    dw 0, 0     ; End of Song

; Variables for the Engine
musicPtr:       dw 0    
noteDuration:   dw 0    
isMusicOn:      db 1    
oldTimerISR:    dd 0    

sadTune:
    dw 600, 3000   
    dw 500, 3000   
    dw 400, 3000   
    dw 300, 6000   
    dw 0, 0        

;-----------------------------------------------------------------
;--------------------------DRAW SECTION---------------------------
;-----------------------------------------------------------------

; function to load image from disk directly to VRAM
loadImage:

  push bp
  mov bp, sp

  ; Open Palette File
  mov ah, 0x3D
  mov al, 0
  mov dx, [bp + 6]
  int 0x21
  jc loadError
  mov [fileHandle], ax
  
  ; Read Palette
  mov ah, 0x3F
  mov bx, [fileHandle]
  mov cx, 768
  mov dx, paletteBuffer
  int 0x21

  ; Close Palette File
  mov ah, 0x3E
  mov bx, [fileHandle]
  int 0x21

  ; Apply Palette
  mov dx, 0x3C8
  mov al, 0
  out dx, al
  inc dx
  mov si, paletteBuffer
  mov cx, 768
  rep outsb

  ; Open pixel file
  mov ah, 0x3D
  mov al, 0
  mov dx, [bp + 4]
  int 0x21
  jc loadError
  mov [fileHandle], ax

  ; Read Pixels Directly to Video Memory
  push ds

  mov ax, 0xA000
  mov ds, ax
  xor dx, dx

  mov cx, 64000
  mov bx, [cs:fileHandle]
  mov ah, 0x3F
  int 0x21

  pop ds

  ; Close pixel file
  mov ah, 0x3E
  mov bx, [fileHandle]
  int 0x21

  pop bp
ret 4

; --- ERROR HANDLER ---
loadError:

  mov ax, 0x0003
  int 0x10

  ; If file is missing, turn the screen RED
  mov ax, 0xB800
  mov es, ax
  mov di, 0
  mov cx, 2000
  mov ax, 0x4020      ; Red background
  rep stosw
  
  ; Infinite loop so you can see the error
  jmp $
ret

; function to clear the screen with the background
clrscr:
  push ax
  push cx
  push di
  push es

  mov ax, 0xB800
  mov es, ax
  xor di, di

  mov cx, 2000
  mov ax, 0x3020

  cld
  rep stosw

 ; call drawTree
  call drawSun
  call drawGround

  pop es
  pop di
  pop cx
  pop ax
ret

; function to draw trees
drawTree:
  push ax
  push cx
  push dx
  push di

  xor di, di
  mov ax, 80
  mov dl, 17
  mul dl
  add ax, 4
  push ax

  loopDrawTree:
    shl ax, 1
    mov di, ax

    mov cx, 3
    push cx
    mov ax, 0x2020

    cld
    rep stosw

    add di, 154
    pop cx
    rep stosw
    add di, 156
    mov ax, 0x6020
    mov cx, 2

    loopBranch:
      mov [es:di], ax
      add di, 160
    loop loopBranch

    pop ax
    add ax, 10
    push ax
    cmp ax, 1440
  jl loopDrawTree

  pop ax
  
  pop di
  pop dx
  pop cx
  pop ax
ret

; function to draw the Sun
drawSun:
  push ax
  push cx
  push dx
  push di

  xor di, di
  mov ax, 0xE020
  mov dx, 7

  loop:
    mov cx, 14
    rep stosw
    add di, 4
    mov cx, 2

    push ax
    mov ax, 0x3FC4
    rep stosw

    pop ax
    add di, 160
    sub di, 36
    dec dx
    jnz loop

  add di, 160
  mov cx, 14
  mov ax, 0x3FB3
  rep stosw

  pop di
  pop dx
  pop cx
  pop ax
ret

; function to draw the ground
drawGround:
  push ax
  push cx
  push dx
  push di

  mov al, 80
  mov dl, 21
  mul dl
  shl ax, 1
  mov di, ax

  mov cx, 80
  mov ax, 0x2020

  cld
  rep stosw

  mov cx, 240
  mov ax, 0x6020

  rep stosw

  pop di
  pop dx
  pop cx
  pop ax
ret

; function to draw Balloons
drawBalloons:
  push ax
  push bx
  push cx
  push dx
  push si
  push di
  push es

  mov ax, 0xB800
  mov es, ax

  mov dx, 5
  mov si, 0

  balloonDrawLoop:
    ; Check if balloon is dead (0,0)
    cmp word [balloonLocations + si], 0
    je skipDrawingBalloon

    mov ch, [balloonLocations + si]      ; row
    mov cl, [balloonLocations + si + 1]  ; col
    mov bl, [balloonAttChar + si]        ; Char
    mov bh, [balloonAttChar + si + 1]    ; Color

    mov al, 80
    mul ch          
    
    xor ch, ch      
    add ax, cx          
    shl ax, 1       
    mov di, ax     

    ; top row
    mov byte [es:di], 0xDA
    mov byte [es:di + 1], bh
    mov byte [es:di + 2], 0xC4
    mov byte [es:di + 3], bh
    mov byte [es:di + 4], 0xBF
    mov byte [es:di + 5], bh

    ; middle row
    add di, 160
    mov byte [es:di], 0xB3
    mov byte [es:di + 1], bh
    mov byte [es:di + 2], bl
    mov byte [es:di + 3], 0x30
    mov byte [es:di + 4], 0xB3
    mov byte [es:di + 5], bh

    ; bottom row
    add di, 160
    mov byte [es:di], 0xC0
    mov byte [es:di + 1], bh
    mov byte [es:di + 2], 0xC2
    mov byte [es:di + 3], bh
    mov byte [es:di + 4], 0xD9
    mov byte [es:di + 5], bh

    add di, 160
    mov byte [es:di + 3], bh 
    mov byte [es:di + 2], 0xB3
    add di, 160
    mov byte [es:di + 3], bh
    mov byte [es:di + 2], 0xBE

    skipDrawingBalloon:
    add si, 2
    dec dx
  jnz balloonDrawLoop

  pop es
  pop di
  pop si
  pop dx
  pop cx
  pop bx
  pop ax
ret


; function to draw score
drawScore:
  push ax
  push bx
  push cx
  push dx
  push di
  push es

  mov ax, 0xB800
  mov es, ax

  mov ax, 80
  mov bx, [scoreYPos]
  mul bx
  add ax, [scoreXPos]
  shl ax, 1

  mov di, ax
  mov ah, 0x30
  mov cx, [scoreTextLength]
  mov si, scoreText

  cld
  getNextChar:
    lodsb
    stosw
  loop getNextChar

  mov ax, 80
  mov bx, [scoreYPos]
  mul bx
  add ax, [scoreXPos]
  add ax, [scoreTextLength]
  shl ax, 1
  mov di, ax

  mov ax, [score]
  mov bx, 10
  mov cx, 0

  nextDigit:
    mov dx, 0
    div bx
    add dl, 0x30
    push dx
    inc cx
    cmp ax, 0
  jnz nextDigit

  nextPos:
    pop dx
    mov dh, 0x30
    mov [es:di], dx
    add di, 2
    loop nextPos

  pop es
  pop di
  pop dx
  pop cx
  pop bx
  pop ax
ret

; function to draw health
drawHealth:
  push ax
  push bx
  push cx
  push dx
  push di
  push es

  mov ax, 0xB800
  mov es, ax

  mov ax, 80
  mov bx, [healthYPos]
  mul bx
  add ax, [healthXPos]
  shl ax, 1

  mov di, ax
  mov ah, 0x30
  mov cx, [healthTextLength]
  mov si, healthText

  cld
  gethealthNextChar:
    lodsb
    stosw
  loop gethealthNextChar

  mov ax, 80
  mov bx, [healthYPos]
  mul bx
  add ax, [healthXPos]
  add ax, [healthTextLength]
  shl ax, 1
  mov di, ax

  mov ax, [health]
  mov bx, 10
  mov cx, 0

  nexthealthDigit:
    mov dx, 0
    div bx
    add dl, 0x30
    push dx
    inc cx
    cmp ax, 0
  jnz nexthealthDigit

  nexthealthPos:
    pop dx
    mov dh, 0x30
    mov [es:di], dx
    add di, 2
    loop nexthealthPos

  pop es
  pop di
  pop dx
  pop cx
  pop bx
  pop ax
ret

; function to draw level
drawLevel:
  push ax
  push bx
  push cx
  push dx
  push di
  push es

  mov ax, 0xB800
  mov es, ax

  mov ax, 80
  mov bx, [levelYPos]
  mul bx
  add ax, [levelXPos]
  shl ax, 1

  mov di, ax
  mov ah, 0x30
  mov cx, [levelTextLength]
  mov si, levelText

  cld
  getlevelNextChar:
    lodsb
    stosw
  loop getlevelNextChar

  mov ax, 80
  mov bx, [levelYPos]
  mul bx
  add ax, [levelXPos]
  add ax, [levelTextLength]
  shl ax, 1
  mov di, ax

  mov ax, [level]
  mov bx, 10
  mov cx, 0

  nextlevelDigit:
    mov dx, 0
    div bx
    add dl, 0x30
    push dx
    inc cx
    cmp ax, 0
  jnz nextlevelDigit

  nextlevelPos:
    pop dx
    mov dh, 0x30
    mov [es:di], dx
    add di, 2
    loop nextlevelPos

  pop es
  pop di
  pop dx
  pop cx
  pop bx
  pop ax
ret



; function to draw time
drawTime:
  push ax
  push bx
  push cx
  push dx
  push di
  push es
  
  mov ah, 0x00
  int 0x1A
  
  cmp word [timerTrack], 0
  jne timerTrackNext
    mov [timerTrack], dx

  timerTrackNext:
    mov ah, 0x00
    int 0x1A
    sub dx, [timerTrack]
    cmp dx, 18
  jb drawTimeCont

  mov word [timerTrack], 0
  inc word [timer]

  drawTimeCont:

  mov ax, 0xB800
  mov es, ax
  
  mov ax, 80
  mov bx, [timerYPos]
  mul bx
  add ax, [timerXPos]
  shl ax, 1

  mov di, ax
  mov ah, 0x30
  mov cx, [timerTextLength]
  mov si, timerText
  cld

  printCharT:
    lodsb
    stosw
  loop printCharT

  mov ax, 80
  mov bx, [timerYPos]
  mul bx
  add ax, [timerXPos]
  add ax, [timerTextLength]
  shl ax, 1
  mov di, ax

  mov ax, [timer]
  mov bx, 10
  mov cx, 0

  nextDigitT:
    mov dx, 0
    div bx
    add dl, 0x30
    push dx
    inc cx
    cmp ax, 0
  jnz nextDigitT

  nextPosT:
    pop dx
    mov dh, 0x30
    mov [es:di], dx
    add di, 2
    loop nextPosT

  pop es
  pop di
  pop dx
  pop cx
  pop bx
  pop ax
ret


DisplayGameOver:
	mov ax, 0x0001
	int 0x10
	
	pusha
	
	mov ax, 0xB800
    mov es, ax
	
	mov ax,40 ;40x25
	mov bx,[Row]
	mul bx
	add ax,[Col]
	shl ax,1
	mov di,ax
	mov si,gameovertxt
	mov cx,[gameovertxtsize]
	mov ah,[GameoverAttri] 
	cld
GameOverPrint:
	lodsb
	stosw
	loop GameOverPrint
	
	popa

DisplayScoreGameover:
	pusha
	mov ax, 0xB800
    mov es, ax
	mov di,0
	
	mov ax,40 ;40x25
	mov bx,[Row]
	add bx,2; moving to the next row

	mul bx
	add ax,[Col]
	shl ax,1
	
	mov di,ax
	mov si,scoreText
	mov cx,[scoreTextLength]
	mov ah,[GameoverAttri] 
	cld
ScorePrint:
	lodsb
	stosw
	loop ScorePrint
	
	popa
	
	;DIGIT printing of score
Score:
	pusha
	mov ax, 0xB800
    mov es, ax
	mov di,0
	
	mov ax,40 ;40x25
	mov bx,[Row]
	add bx,2; moving to the next row

	mul bx
	add ax,[Col]
	add ax,[scoreTextLength]
	shl ax,1
	
	mov di,ax
	
	mov ax,[score]
	mov bx, 10 
	mov cx, 0 
	
Scorenextdigit: 
	mov dx, 0 
	div bx 
	add dl, 0x30 
	push dx 
	inc cx 
	cmp ax, 0
	jnz Scorenextdigit 
	
Scorenextpos: 
	 pop dx 
	 mov dh, [GameoverAttri] 
	 mov [es:di], dx 
	 add di, 2 
	 loop Scorenextpos
	
	 popa
	
DisplayTimeGamover:
	pusha
	mov ax, 0xB800
    mov es, ax
	mov di,0
	
	mov ax,40 ;40x25
	mov bx,[Row]
	add bx,4; moving to the next row

	mul bx
	add ax,[Col]
	shl ax,1
	
	mov di,ax
	mov si,timerText
	mov cx,[timerTextLength]
	mov ah,[GameoverAttri] 
	cld
TimePrint:
	lodsb
	stosw
	loop TimePrint
	
	popa
	
;DIGIT printing of time	
Time:
	pusha
	mov ax, 0xB800
    mov es, ax
	mov di,0
	
	mov ax,40 ;40x25
	mov bx,[Row]
	add bx,4

	mul bx
	add ax,[Col]
	add ax,[timerTextLength]
	shl ax,1
	
	mov di,ax
	
	mov ax,[timer]
	mov bx, 10 
	mov cx, 0 
	
Timenextdigit: 
	mov dx, 0 
	div bx
	add dl, 0x30
	push dx
	inc cx
	cmp ax, 0 
	jnz Timenextdigit 
	
Timenextpos: 
	 pop dx 
	 mov dh, [GameoverAttri] 
	 mov [es:di], dx
	 add di, 2 ; 
	 loop Timenextpos

	mov ah,[GameoverAttri]
	mov al,'s'
	mov [es:di],ax
	
	popa	

;REstart display on ending screen
DisplayRestart:
	pusha

	mov ax, 0xB800
    mov es, ax
	mov di,0
	
	mov ax,40 ;40x25
	mov bx,[Row]
	add bx,6; moving to the next row after Score

	mul bx
	add ax,[Col]
	shl ax,1
	
	mov di,ax
	mov si,pressR
	mov cx,[pressRsize]
	mov ah,0x8C
	cld
RestartPrint:
	lodsb
	stosw
	loop RestartPrint
	
	popa
	
	ret

;-----------------------------------------------------------------
;--------------------------UPDATE SECTION-------------------------
;-----------------------------------------------------------------

; function to randomize the balloon location and characters
randomizeBalloonLocations:
  push ax
  push bx
  push cx
  push dx
  push si
  push di

  mov si, 0                 
  mov di, balloonAttChar    
  mov cx, 5                 ; Loop 5 times

  nextBalloonLoop:
    
    mov ax, [balloonLocations + si]
    
    cmp ax, 0 
    jne skipGeneration

    mov bp, 100 
    
    generateCandidate:
      dec bp
      jz saveBalloon 
            
      call randomNumberGenerator
      push cx              
      mov ax, [randomState]
      mov cx, 59
      xor dx, dx
      div cx                
      mov al, dl
      add al, 17            
      pop cx                
      
      push ax               

      mov al, 16            

      mov dl, al            
      pop ax                
      mov dh, al           

    
    cmp si, 0
    je saveBalloon         

    push bx                 
    xor bx, bx            

    checkOverlapLoop:
      cmp bx, si            
      je checkPassed       

      mov ax, [balloonLocations + bx] 

      push ax
      sub al, dl
      jns posRow
      neg al
      posRow:
      cmp al, 2            
      pop ax
      ja safeDistance       

      ; Check X Distance
      sub ah, dh
      jns posCol
      neg ah
      posCol:
      cmp ah, 6           
      jl collisionDetected 

      safeDistance:
      add bx, 2
      jmp checkOverlapLoop

    collisionDetected:
      pop bx                
      jmp generateCandidate

    checkPassed:
    pop bx

    saveBalloon:
    mov [balloonLocations + si], dl     
    mov [balloonLocations + si + 1], dh 

  
    push cx
    call randomNumberGenerator
    mov ax, [randomState]
    mov cx, 26
    xor dx, dx
    div cx
    mov al, dl
    add al, 'A'
    mov [di], al

    call randomNumberGenerator
    mov ax, [randomState]
    mov cx, 5
    xor dx, dx
    div cx
    mov al, dl
    add al, 0x34
    mov [di + 1], al
    pop cx

    skipGeneration:
    
    add si, 2
    add di, 2
    
    dec cx
    jnz nextBalloonLoop_jmp
    jmp endRandomizer

    nextBalloonLoop_jmp:
    jmp nextBalloonLoop

  endRandomizer:
  pop di
  pop si
  pop dx
  pop cx
  pop bx
  pop ax
ret

seedRandomNumber:
  push ax

  mov ah, 0x00
  int 0x1A

  mov [randomState], dx

  pop ax
ret

randomNumberGenerator:
  push ax
  push bx
  push dx

  mov ax, [randomState]
  mov bx, 0x6255
  mul bx
  add ax, 0x3611
  mov [randomState], ax

  pop dx
  pop bx
  pop ax
ret

limit30fps:
    pusha
    mov cx, 2
    
  vloop:
    mov dx, 0x3DA

    wait_end:
      in al, dx
      test al, 0x08
      jnz wait_end

    wait_start:
      in al, dx
      test al, 0x08
      jz wait_start

  loop vloop

  popa
ret

BalloonMovement:
    pusha

    mov al, [level]
    cmp al, 1
    jne nextLevelCheck
    mov ax, 29
    jmp endLevelCheck
    
    nextLevelCheck:
      cmp al, 2
      jne nextLevelCheck2
      mov ax, 25
      jmp endLevelCheck
    
    nextLevelCheck2:
      cmp al, 3
      jne nextLevelCheck3
      mov ax, 22
      jmp endLevelCheck

    nextLevelCheck3:
      cmp al, 4
      jne endLevelCheck
      mov ax, 15

    endLevelCheck:

    inc word [movementDelay]
    test word [movementDelay], ax
    jnz skipMovementThisFrame
    
    mov si, balloonLocations
    mov cx, 5               
    
balloonMovementloop:
    ; 1. If balloon is 0,0 (Dead), ignore it
    cmp word [si], 0
    je nextBalloon

    ; 2. Move Up
    dec byte [si]           

    ; 3. Check Top Boundary
    cmp byte [si], -3        
    jg nextBalloon          
    
    ; 4. Kill Balloon (Randomizer will respawn it next frame)
    sub word [health], 1
    mov word [si], 0x0000

nextBalloon:
    add si, 2    
    loop balloonMovementloop

skipMovementThisFrame:
    popa 
    ret

; Keyboard interrupt
kbisr:
  push ax
  push bx
  push cx
  push si
  push di
  push ds
  push es

  push cs
  pop ds

  in al, 0x60

  test al, 0x80
  jnz exitISR

  mov bx, keyMap
  mov ah, 0

  scanLoop:
    cmp byte [bx], 0
    je exitISR

    cmp [bx], al
    je foundKey

    add bx, 2
    jmp scanLoop

  foundKey:
    mov ah, [bx + 1]

  mov si, 0
  mov cx, 5

  checkBalloonPopLoop:
    mov bx, [balloonLocations + si]
    cmp bx, 0
    je nextPopCheck

    mov bl, [balloonAttChar + si]
    cmp bl, ah
    jne nextPopCheck

    mov word [balloonLocations + si], 0
    add word [score], 10

    jmp exitISR

  nextPopCheck:
    add si, 2
    loop checkBalloonPopLoop

  exitISR:
    mov al, 0x20
    out 0x20, al

    pop es
    pop ds
    pop di
    pop si
    pop cx
    pop bx
    pop ax
    iret

pauseGame:
  pusha

  xor ax, ax
  mov es, ax

  cli
  mov ax, [oldisr]
  mov [es:9*4], ax
  mov ax, [oldisr+2]
  mov [es:9*4+2], ax
  sti

  mov ax, 0x0013
  int 0x10

  push pausePalette
  push pausePixels
  call loadImage

  pauseLoop:
  mov ax, 0x10
  int 0x16

  cmp al, 27
  jne pauseLoop

  xor ax, ax
  mov es, ax

  mov ax, [es:9*4]
  mov [oldisr], ax
  mov ax, [es:9*4+2]
  mov [oldisr+2], ax

  cli
  mov word [es:9*4], kbisr
  mov word [es:9*4+2], cs
  sti

  mov ah, 0x00
  int 0x1A
  mov [timerTrack], dx

  pauseBufferLoop:
    in al, 0x60
    cmp al, 0x01 
    je pauseBufferLoop

  mov cx, 0x2000
  pauseDelay:
    loop pauseDelay

  mov ax, 0x0003
  int 0x10

  mov ax, 0x1003
  mov bl, 0
  int 0x10

  popa
ret

timerISR:
    push ax
    push bx
    push ds
    push si

    ; Load Data Segment (Critical for ISRs)
    push cs
    pop ds 

   ; Check if music is enabled
    cmp byte [isMusicOn], 1
    jne exitTimerISR

    cmp word [noteDuration], 0
    jg decrementDuration

    mov si, [musicPtr]
    
    ; Check for End of Song (0,0)
    cmp word [si], 0
    jne playNextNote
    
    ; Loop Song: Reset pointer to start
    mov si, bgMusic
    mov [musicPtr], si
    jmp playNextNote

    decrementDuration:
        dec word [noteDuration]
        jmp exitTimerISR

    playNextNote:
        ; Load Frequency
        mov bx, [si]        ; Freq
        
        ; If Freq is 0 (Rest), turn off speaker
        cmp bx, 0
        je silence

        ; Calculate Divisor (1193180 / Freq)
        mov ax, 0x34DC
        mov dx, 0x0012
        div bx              ; AX = Divisor

        ; Send to Speaker Port 0x42
        out 0x42, al
        mov al, ah
        out 0x42, al

        ; Turn Speaker ON
        in al, 0x61
        or al, 3
        out 0x61, al
        jmp setDuration

    silence:
        ; Turn Speaker OFF
        in al, 0x61
        and al, 0xFC
        out 0x61, al

    setDuration:
        ; Load Duration from array
        mov bx, [si+2]
        mov [noteDuration], bx
        
        add word [musicPtr], 4

exitTimerISR:
    pop si
    pop ds
    pop bx
    pop ax

    jmp far [cs:oldTimerISR]

hookTimer:
    push ax
    push es
    
    xor ax, ax
    mov es, ax

    ; Save Old ISR (INT 0x1C)
    mov ax, [es:0x1C*4]
    mov [oldTimerISR], ax
    mov ax, [es:0x1C*4+2]
    mov [oldTimerISR+2], ax

    ; Install New ISR
    cli
    mov word [es:0x1C*4], timerISR
    mov [es:0x1C*4+2], cs
    sti

    ; Initialize Music Pointer
    mov word [musicPtr], bgMusic
    mov word [noteDuration], 1

    pop es
    pop ax
    ret

unhookTimer:
    push ax
    push es
    
    xor ax, ax
    mov es, ax

    cli
    mov ax, [oldTimerISR]
    mov [es:0x1C*4], ax
    mov ax, [oldTimerISR+2]
    mov [es:0x1C*4+2], ax
    sti
    
    ; Ensure Speaker is OFF
    in al, 0x61
    and al, 0xFC
    out 0x61, al

    pop es
    pop ax
    ret

playGameOverSound:
    pusha

    mov si, sadTune     ; Point to the song

    nextSadNote:
        ; 1. Load Freq
        mov ax, [si]
        cmp ax, 0
        je endSadSong   ; If 0, we are done

        ; 2. Prepare Speaker
        mov bx, ax
        mov ax, 0x34DC
        mov dx, 0x0012
        div bx          ; AX = Divisor
        
        out 0x42, al
        mov al, ah
        out 0x42, al

        ; 3. ON
        in al, 0x61
        or al, 3
        out 0x61, al

        ; 4. Wait (Duration)
        mov cx, [si+2]
        sadDelay:
            push cx
            mov cx, 0x800   ; Inner delay
            sadInner:
            loop sadInner
            pop cx
        loop sadDelay

        ; 5. Gap (Silence between notes)
        in al, 0x61
        and al, 0xFC    ; OFF
        out 0x61, al
        
        mov cx, 0xF000
        gapSad:
        loop gapSad

        add si, 4
        jmp nextSadNote

    endSadSong:
    ; Ensure speaker is OFF
    in al, 0x61
    and al, 0xFC
    out 0x61, al

    popa
    ret

levelIncrease:
  inc word [level]
  add word [score], 10
  jmp gameLoop

;-----------------------------------------------------------------
;--------------------------OTHER SECTION--------------------------
;-----------------------------------------------------------------

; start of the game
start:

  xor ax, ax
  mov es, ax

  mov ax, [es:9*4]
  mov [oldisr], ax
  mov ax, [es:9*4+2]
  mov [oldisr+2], ax

  cli
  mov word [es:9*4], kbisr
  mov word [es:9*4+2], cs
  sti

  call hookTimer

  call seedRandomNumber
  

    mov word [timer], 0
    mov word [score], 0
    mov word [health], 5
    mov word [level], 1


  mov ax, 0x0013
  int 0x10

  loopStartScreens:
    mov ah, 0x00
    int 0x1A

    cmp word [startScreensTimer], 0
    jne startScreenNext
    mov [startScreensTimer], dx

    startScreenNext:
      mov ah, 0x00
      int 0x1A
      sub dx, [startScreensTimer]
      cmp dx, 10
    jb loopStartScreens

    cmp byte [startScreensFlag], 0
    jne flipStartScreen
    push startPalette
    push startPixels
    call loadImage
    mov word [startScreensTimer], 0
    mov byte [startScreensFlag], 1
    jmp loopStartScreens

    flipStartScreen:
      push startPalette2
      push startPixels2
      call loadImage
      mov word [startScreensTimer], 0
      mov byte [startScreensFlag], 0

    in al, 0x60
    cmp al, 31
    je nextPart
  jmp loopStartScreens

  nextPart:

  mov ax, 0x0003
  int 0x10

  mov ax, 0x1003
  mov bl, 0
  int 0x10



  gameLoop:

    call limit30fps

    in al, 0x60
    cmp al, 0x01
    jne skipInput

    call pauseGame
    call clrscr

    skipInput:

    call randomizeBalloonLocations  
    call BalloonMovement

    call clrscr 
    call drawBalloons
    call drawScore
    call drawTime
    call drawHealth
    call drawLevel

    cmp word [health], 0
    je gameLoopCont

    cmp word [score], 200
    je levelIncrease
    cmp word [score], 400
    je levelIncrease
    cmp word [score], 1000
    je levelIncrease



  jmp gameLoop

  gameLoopCont:



    mov ax, 0x0013
    int 0x10
    mov word [endTimer], 0

  loopEndScreens:
    mov ah, 0x00
    int 0x1A

    cmp word [startScreensTimer], 0
    jne endScreenNext
    mov [startScreensTimer], dx

    endScreenNext:
      mov ah, 0x00
      int 0x1A
      sub dx, [startScreensTimer]
      cmp dx, 10
    jb loopEndScreens

    cmp byte [startScreensFlag], 0
    jne flipEndScreen
    push endPalette
    push endPixels
    call loadImage
    mov word [startScreensTimer], 0
    mov byte [startScreensFlag], 1
    jmp loopEndScreens

    flipEndScreen:
      push endPalette2
      push endPixels2
      call loadImage
      mov word [startScreensTimer], 0
      mov byte [startScreensFlag], 0
    
      mov ah, 0x00
      int 0x1A

      cmp word [endTimer], 0
    jne endtimerTrackNext
      mov [endTimer], dx

    endtimerTrackNext:
      mov ah, 0x00
      int 0x1A
      sub dx, [endTimer]
      cmp dx, 18
    jb loopEndScreens

    mov word [endTimer], 0

  xor ax, ax
  mov es, ax

    cli
  mov ax, [oldisr]
  mov [es:9*4], ax
  mov ax, [oldisr+2]
  mov [es:9*4+2], ax
  sti

  call playGameOverSound
  call unhookTimer

  ending:
    mov ax, 0x0003
    int 0x10

    call DisplayGameOver

    mov ax, 0
    int 0x16
    cmp al, 'r'
    je start
    cmp al, 27
    jne ending

  mov ax, 0x4C00
int 0x21


