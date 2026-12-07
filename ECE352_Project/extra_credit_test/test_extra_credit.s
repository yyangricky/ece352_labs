; Extra Credit Test Program
; Alan Cao, TA, ECE352
;
; This program tests the implementation of the vmul and movi instructions,
; 16 vector registers, and 2-byte encodings of vadd, vload, and vstore instructions.;
; Uses movi to load k registers, vload to load v registers.
; Computes using vadd, vmul, and writes final output using vstore.
;
; Final result should be:
; k0: 02   k1: 08    k2: 12    k3: 20
; v6: [2, 8, 12, 20] 
; v10: [82, 84, 86, 88]


	movi		k0,65		; K0 = 0x41
	movi		k1,66		; K1 = 0x42
	movi		k2,67		; K2 = 0x43
	movi		k3,68		; K3 = 0x44
	store		k0,(k0)		; MEM[41] = 41
	store		k1,(k1)		; MEM[42] = 42
	store		k2,(k2)		; MEM[43] = 43
	store		k3,(k3)		; MEM[44] = 44
	vload		v6,(k0)		; V6 = (65,66,67,68)
	vload		v10,(k0)	; V10 = (65,66,67,68)
	vadd		v10,v6		; V10 = (130,132,134,136)
	vmul		v6,v10		; V6 = (2,8,18,32), lowest 8 bits of each product
	movi		k0,80		; K0 = 0x50
	vstore		v10,(k0)	; MEM[50..53] = 82 84 86 88
	movi		k0,84		; K0 = 0x54
	vstore		v6,(k0)		; MEM[54..57] = 02 08 12 20
	movi		k1,85		; K1 = 0x55
	movi		k2,86		; K2 = 0x56
	movi		k3,87		; K3 = 0x57
	load		k0,(k0)		; K0 = 02  (V6 element 0)
	load		k1,(k1)		; K1 = 08  (V6 element 1)
	load		k2,(k2)		; K2 = 12  (V6 element 2)
	load		k3,(k3)		; K3 = 20  (V6 element 3)
	stop