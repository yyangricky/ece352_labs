// ---------------------------------------------------------------------
// Copyright (c) 2007 by University of Toronto ECE 243 development team 
// ---------------------------------------------------------------------
//
// Major Functions:	control processor's datapath
// 
// Input(s):	1. instr: input is used to determine states
//				2. N: if branches, input is used to determine if
//					  negative condition is true
//				3. Z: if branches, input is used to determine if 
//					  zero condition is true
//
// Output(s):	control signals
//
//				** More detail can be found on the course note under
//				   "Multi-Cycle Implementation: The Control Unit"
//
// ---------------------------------------------------------------------

module FSM
(
reset, instr, clock,
N, Z,
PCwrite, AddrSel, MemRead,
MemWrite, IRload, R1Sel, MDRload,
R1R2Load, ALU1, ALU2, ALUop,
ALUOutWrite, RFWrite, RegIn, FlagWrite,//, state
count_en, // for STOP and NOP
R1Ld, R2Ld, R2Sel,  // for R2 modifications
IR1Load, IR2Load, // for IR modifications
VRFWrite, X1Load, X2Load, T0Ld, T1Ld, T2Ld, T3Ld, MemIn, VoutSel, VALUOp // for vector extension
);
	input	[7:0] instr; // IR1
	input	N, Z;
	input	reset, clock;
	output	PCwrite, AddrSel, MemRead, MemWrite, IRload, R1Sel, MDRload;
	output	R1R2Load, ALU1, ALUOutWrite, RFWrite, RegIn, FlagWrite;
	output	[2:0] ALU2, ALUop;
	output reg count_en; // enables performance counter
	//output	[3:0] state;
	output R1Ld, R2Ld, R2Sel; // for R2 modifications
	output IR1Load, IR2Load; // for IR modifications
	output VRFWrite, X1Load, X2Load, T0Ld, T1Ld, T2Ld, T3Ld, VoutSel; // for vector extension
	output [2:0] MemIn, VALUOp;
	
	reg [5:0]	state;
	reg	PCwrite, AddrSel, MemRead, MemWrite, IRload, R1Sel, MDRload;
	reg	R1R2Load, ALU1, ALUOutWrite, RFWrite, RegIn, FlagWrite;
	reg	[2:0] ALU2, ALUop;
	reg R1Ld, R2Ld, R2Sel; // for R2 modifications
	reg IR1Load, IR2Load; // for IR modifications
	reg VRFWrite, X1Load, X2Load, T0Ld, T1Ld, T2Ld, T3Ld, VoutSel; // for vector extension
	reg	[2:0] MemIn, VALUOp;
	
	
	// state constants (note: asn = add/sub/nand, asnsh = add/sub/nand/shift)
	parameter [5:0] reset_s = 0, c1 = 1, c2 = 2, c3_asn = 3,
					c4_asnsh = 4, c3_shift = 5, c3_ori = 6,
					c4_ori = 7, c5_ori = 8, c3_load = 9, c4_load = 10,
					c3_store = 11, c3_bpz = 12, c3_bz = 13, c3_bnz = 14, c3_stop = 15, c3_nop = 16,
					c3_vload = 17, c4_vload = 18, c5_vload = 19, c6_vload = 20, c7_vload = 21,
					c3_vstore = 22, c4_vstore = 23, c5_vstore = 24, c6_vstore = 25, c7_vstore = 26, c3_movi = 27, c3_vaddmul = 28, c4_vaddmul = 29, c5_vaddmul = 30;
					// remember to add to for VADD VMUL MOVI
	
	// determines the next state based upon the current state; supports
	// asynchronous reset
	always @(posedge clock or posedge reset)
	begin
		
		if (reset) state = reset_s;
		else
		begin
			case(state)
				reset_s:	state = c1; 		// reset state
				c1:			state = c2; 		// cycle 1
				c2:			begin				// cycle 2
								if(instr[3:0] == 4'b0100 | instr[3:0] == 4'b0110 | instr[3:0] == 4'b1000) state = c3_asn;
								else if( instr[2:0] == 3'b011 ) state = c3_shift;
								else if( instr[2:0] == 3'b111 ) state = c3_ori;
								else if( instr[3:0] == 4'b0000 ) state = c3_load;
								else if( instr[3:0] == 4'b0010 ) state = c3_store;
								else if( instr[3:0] == 4'b1101 ) state = c3_bpz;
								else if( instr[3:0] == 4'b0101 ) state = c3_bz;
								else if( instr[3:0] == 4'b1001 ) state = c3_bnz;
								
								else if( instr[5:0] == 6'b001110 ) state = c3_movi;
								else if( instr[3:0] == 4'b1010 ) begin // Vector Instructions
									if (instr[7:6] == 2'b00) state = c3_vload; // VLOAD
									else if (instr[7:6] == 2'b01) state = c3_vstore; // VSTORE
									else if (instr[7:6] == 2'b10 || instr[7:6] == 2'b11) state = c3_vaddmul; // VADD/VMUL
								end

								else if( instr == 8'b00000001 ) state = c3_stop;
								else if( instr == 8'b10000001 ) state = c3_nop;
								else state = 0;
							end
				c3_asn:		state = c4_asnsh;	// cycle 3: ADD SUB NAND
				c4_asnsh:	state = c1;			// cycle 4: ADD SUB NAND/SHIFT
				c3_shift:	state = c4_asnsh;	// cycle 3: SHIFT
				c3_ori:		state = c4_ori;		// cycle 3: ORI
				c4_ori:		state = c5_ori;		// cycle 4: ORI
				c5_ori:		state = c1;			// cycle 5: ORI
				c3_load:	state = c4_load;	// cycle 3: LOAD
				c4_load:	state = c1; 		// cycle 4: LOAD
				c3_store:	state = c1; 		// cycle 3: STORE
				c3_bpz:		state = c1; 		// cycle 3: BPZ
				c3_bz:		state = c1; 		// cycle 3: BZ
				c3_bnz:		state = c1; 		// cycle 3: BNZ

				c3_stop:	state = c3_stop;	// cycle 3: STOP
				c3_nop:		state = c1;			// cycle 3: NOP

				c3_movi: state = c1;
				c3_vaddmul: state = c4_vaddmul;
				c4_vaddmul: state = c5_vaddmul;
				c5_vaddmul: state = c1;

				c3_vload: state = c4_vload; // cycle 3: VLOAD
				c4_vload: state = c5_vload; // cycle 4: VLOAD
				c5_vload: state = c6_vload; // cycle 5: VLOAD
				c6_vload: state = c7_vload; // cycle 6: VLOAD
				c7_vload: state = c1; // cycle 7: VLOAD

				c3_vstore: state = c4_vstore; // cycle 3: VSTORE
				c4_vstore: state = c5_vstore; // cycle 4: VSTORE
				c5_vstore: state = c6_vstore; // cycle 5: VSTORE
				c6_vstore: state = c7_vstore; // cycle 6: VSTORE
				c7_vstore: state = c1; // cycle 7: VSTORE

			endcase
		end
	end

	// sets the control sequences based upon the current state and instruction
	always @(*)
	begin
		count_en = 1; // enable performance counter by default
		case (state)
			reset_s:	//control = 19'b0000000000000000000;
				begin
					PCwrite = 0;
					AddrSel = 0;
					MemRead = 0;
					MemWrite = 0;
					IRload = 0;
					R1Sel = 0;
					MDRload = 0;
					R1R2Load = 0;
					ALU1 = 0;
					ALU2 = 3'b000;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 0;

					// New Signals
					R1Ld = 0;
					R2Ld = 0;
					IR1Load = 0;
					IR2Load = 0;
					R2Sel = 0;
					VRFWrite = 0;
					X1Load = 0;
					X2Load = 0;
					T0Ld = 0;
					T1Ld = 0;
					T2Ld = 0;
					T3Ld = 0;
					VoutSel = 0;
					MemIn = 3'b100; // Use 3'b100 as default for all non-vector instructions (store from R1)
					VALUOp = 3'b000;
				end					
			c1: 		//control = 19'b1110100000010000000;
				begin
					PCwrite = 1;
					AddrSel = 1;
					MemRead = 1;
					MemWrite = 0;
					IRload = 1;
					R1Sel = 0;
					MDRload = 0;
					R1R2Load = 0;
					ALU1 = 0;
					ALU2 = 3'b001;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 0;

					// New Signals
					R1Ld = 0;
					R2Ld = 0;
					IR1Load = 1; // Load instruction into IR1
					IR2Load = 0;
					R2Sel = 0;
					VRFWrite = 0;
					X1Load = 0;
					X2Load = 0;
					T0Ld = 0;
					T1Ld = 0;
					T2Ld = 0;
					T3Ld = 0;
					VoutSel = 0;
					MemIn = 3'b100;
					VALUOp = 3'b000;
				end	
			c2: 		//control = 19'b0000000100000000000;
				begin
					PCwrite = 0;
					AddrSel = 0;
					MemRead = 0;
					MemWrite = 0;
					IRload = 0;
					R1Sel = 0;
					MDRload = 0;
					R1R2Load = 1;
					ALU1 = 0;
					ALU2 = 3'b000;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 0;

					// New Signals
					R1Ld = 1;
					R2Ld = 1; // Load data into both R1 and R2
					IR1Load = 0;
					IR2Load = 0;
					R2Sel = 0;
					VRFWrite = 0;
					X1Load = 0;
					X2Load = 0;
					T0Ld = 0;
					T1Ld = 0;
					T2Ld = 0;
					T3Ld = 0;
					VoutSel = 0;
					MemIn = 3'b100;
					VALUOp = 3'b000;

					if (instr == 8'b00000001) begin // STOP instruction
						count_en = 0; // disable performance counter when STOP instruction is executed
					end else if (instr[3:0] == 4'b1010) begin // Vector instructions VLOAD, VSTORE, VADD, VMUL
						MemRead = 1;
						IR2Load = 1; // Load Byte 2 of instruction from MEM for vector instructions
						PCwrite = 1; // Increment PC since we have 2 byte instruction
						AddrSel = 1; // PC points to Byte 2 of Instruction for Vector
						ALU1 = 0;
						ALU2 = 3'b001;
						ALUop = 3'b000; // ADD
					end else if (instr[5:0] == 6'b001110) begin // MOVI
					// consider using MDR to get Imm8 from Mem which is the second byte of the instruction
					// Also remember to increment PC and use AddrSel = 1
						MemRead = 1;
						MDRload = 1;
						PCwrite = 1; // Increment PC since we have 2 byte instruction
						AddrSel = 1; // PC points to Byte 2 of Instruction for Vector
						ALU1 = 0;
						ALU2 = 3'b001;
						ALUop = 3'b000; // ADD
					end	

				end
			c3_asn:		begin
							if ( instr[3:0] == 4'b0100 ) 		// add
								//control = 19'b0000000010000001001;
							begin
								PCwrite = 0;
								AddrSel = 0;
								MemRead = 0;
								MemWrite = 0;
								IRload = 0;
								R1Sel = 0;
								MDRload = 0;
								R1R2Load = 0;
								ALU1 = 1;
								ALU2 = 3'b000;
								ALUop = 3'b000;
								ALUOutWrite = 1;
								RFWrite = 0;
								RegIn = 0;
								FlagWrite = 1;

								// New Signals
								R1Ld = 0;
								R2Ld = 0;
								IR1Load = 0;
								IR2Load = 0;
								R2Sel = 0;
								VRFWrite = 0;
								X1Load = 0;
								X2Load = 0;
								T0Ld = 0;
								T1Ld = 0;
								T2Ld = 0;
								T3Ld = 0;
								VoutSel = 0;
								MemIn = 3'b100;
								VALUOp = 3'b000;
							end	
							else if ( instr[3:0] == 4'b0110 ) 	// sub
								//control = 19'b0000000010000011001;
							begin
								PCwrite = 0;
								AddrSel = 0;
								MemRead = 0;
								MemWrite = 0;
								IRload = 0;
								R1Sel = 0;
								MDRload = 0;
								R1R2Load = 0;
								ALU1 = 1;
								ALU2 = 3'b000;
								ALUop = 3'b001;
								ALUOutWrite = 1;
								RFWrite = 0;
								RegIn = 0;
								FlagWrite = 1;

								// New Signals
								R1Ld = 0;
								R2Ld = 0;
								IR1Load = 0;
								IR2Load = 0;
								R2Sel = 0;
								VRFWrite = 0;
								X1Load = 0;
								X2Load = 0;
								T0Ld = 0;
								T1Ld = 0;
								T2Ld = 0;
								T3Ld = 0;
								VoutSel = 0;
								MemIn = 3'b100;
								VALUOp = 3'b000;
							end
							else 							// nand
								//control = 19'b0000000010000111001;
							begin
								PCwrite = 0;
								AddrSel = 0;
								MemRead = 0;
								MemWrite = 0;
								IRload = 0;
								R1Sel = 0;
								MDRload = 0;
								R1R2Load = 0;
								ALU1 = 1;
								ALU2 = 3'b000;
								ALUop = 3'b011;
								ALUOutWrite = 1;
								RFWrite = 0;
								RegIn = 0;
								FlagWrite = 1;

								// New Signals
								R1Ld = 0;
								R2Ld = 0;
								IR1Load = 0;
								IR2Load = 0;
								R2Sel = 0;
								VRFWrite = 0;
								X1Load = 0;
								X2Load = 0;
								T0Ld = 0;
								T1Ld = 0;
								T2Ld = 0;
								T3Ld = 0;
								VoutSel = 0;
								MemIn = 3'b100;
								VALUOp = 3'b000;
							end
				   		end
			c4_asnsh: 	//control = 19'b0000000000000000100;
				begin
					PCwrite = 0;
					AddrSel = 0;
					MemRead = 0;
					MemWrite = 0;
					IRload = 0;
					R1Sel = 0;
					MDRload = 0;
					R1R2Load = 0;
					ALU1 = 0;
					ALU2 = 3'b000;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 1;
					RegIn = 0;
					FlagWrite = 0;

					// New Signals
					R1Ld = 0;
					R2Ld = 0;
					IR1Load = 0;
					IR2Load = 0;
					R2Sel = 0;
					VRFWrite = 0;
					X1Load = 0;
					X2Load = 0;
					T0Ld = 0;
					T1Ld = 0;
					T2Ld = 0;
					T3Ld = 0;
					VoutSel = 0;
					MemIn = 3'b100;
					VALUOp = 3'b000;
				end
			c3_shift: 	//control = 19'b0000000011001001001;
				begin
					PCwrite = 0;
					AddrSel = 0;
					MemRead = 0;
					MemWrite = 0;
					IRload = 0;
					R1Sel = 0;
					MDRload = 0;
					R1R2Load = 0;
					ALU1 = 1;
					ALU2 = 3'b100;
					ALUop = 3'b100;
					ALUOutWrite = 1;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 1;

					// New Signals
					R1Ld = 0;
					R2Ld = 0;
					IR1Load = 0;
					IR2Load = 0;
					R2Sel = 0;
					VRFWrite = 0;
					X1Load = 0;
					X2Load = 0;
					T0Ld = 0;
					T1Ld = 0;
					T2Ld = 0;
					T3Ld = 0;
					VoutSel = 0;
					MemIn = 3'b100;
					VALUOp = 3'b000;
				end
			c3_ori: 	//control = 19'b0000010100000000000;
				begin
					PCwrite = 0;
					AddrSel = 0;
					MemRead = 0;
					MemWrite = 0;
					IRload = 0;
					R1Sel = 1;
					MDRload = 0;
					R1R2Load = 1;
					ALU1 = 0;
					ALU2 = 3'b000;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 0;

					// New Signals
					R1Ld = 1; // Load R1 for ORI c3
					R2Ld = 0;
					IR1Load = 0;
					IR2Load = 0;
					R2Sel = 0;
					VRFWrite = 0;
					X1Load = 0;
					X2Load = 0;
					T0Ld = 0;
					T1Ld = 0;
					T2Ld = 0;
					T3Ld = 0;
					VoutSel = 0;
					MemIn = 3'b100;
					VALUOp = 3'b000;
				end
			c4_ori: 	//control = 19'b0000000010110101001;
				begin
					PCwrite = 0;
					AddrSel = 0;
					MemRead = 0;
					MemWrite = 0;
					IRload = 0;
					R1Sel = 0;
					MDRload = 0;
					R1R2Load = 0;
					ALU1 = 1;
					ALU2 = 3'b011;
					ALUop = 3'b010;
					ALUOutWrite = 1;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 1;

					// New Signals
					R1Ld = 0;
					R2Ld = 0;
					IR1Load = 0;
					IR2Load = 0;
					R2Sel = 0;
					VRFWrite = 0;
					X1Load = 0;
					X2Load = 0;
					T0Ld = 0;
					T1Ld = 0;
					T2Ld = 0;
					T3Ld = 0;
					VoutSel = 0;
					MemIn = 3'b100;
					VALUOp = 3'b000;
				end
			c5_ori: 	//control = 19'b0000010000000000100;
				begin
					PCwrite = 0;
					AddrSel = 0;
					MemRead = 0;
					MemWrite = 0;
					IRload = 0;
					R1Sel = 1;
					MDRload = 0;
					R1R2Load = 0;
					ALU1 = 0;
					ALU2 = 3'b000;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 1;
					RegIn = 0;
					FlagWrite = 0;

					// New Signals
					R1Ld = 0;
					R2Ld = 0;
					IR1Load = 0;
					IR2Load = 0;
					R2Sel = 0;
					VRFWrite = 0;
					X1Load = 0;
					X2Load = 0;
					T0Ld = 0;
					T1Ld = 0;
					T2Ld = 0;
					T3Ld = 0;
					VoutSel = 0;
					MemIn = 3'b100;
					VALUOp = 3'b000;
				end
			c3_load: 	//control = 19'b0010001000000000000;
				begin
					PCwrite = 0;
					AddrSel = 0;
					MemRead = 1;
					MemWrite = 0;
					IRload = 0;
					R1Sel = 0;
					MDRload = 1;
					R1R2Load = 0;
					ALU1 = 0;
					ALU2 = 3'b000;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 0;

					// New Signals
					R1Ld = 0;
					R2Ld = 0;
					IR1Load = 0;
					IR2Load = 0;
					R2Sel = 0;
					VRFWrite = 0;
					X1Load = 0;
					X2Load = 0;
					T0Ld = 0;
					T1Ld = 0;
					T2Ld = 0;
					T3Ld = 0;
					VoutSel = 0;
					MemIn = 3'b100;
					VALUOp = 3'b000;
				end
			c4_load: 	//control = 19'b0000000000000001110;
				begin
					PCwrite = 0;
					AddrSel = 0;
					MemRead = 0;
					MemWrite = 0;
					IRload = 0;
					R1Sel = 0;
					MDRload = 0;
					R1R2Load = 0;
					ALU1 = 0;
					ALU2 = 3'b000;
					ALUop = 3'b000;
					ALUOutWrite = 1;
					RFWrite = 1;
					RegIn = 1;
					FlagWrite = 0;

					// New Signals
					R1Ld = 0;
					R2Ld = 0;
					IR1Load = 0;
					IR2Load = 0;
					R2Sel = 0;
					VRFWrite = 0;
					X1Load = 0;
					X2Load = 0;
					T0Ld = 0;
					T1Ld = 0;
					T2Ld = 0;
					T3Ld = 0;
					VoutSel = 0;
					MemIn = 3'b100;
					VALUOp = 3'b000;
				end
			c3_store: 	//control = 19'b0001000000000000000;
				begin
					PCwrite = 0;
					AddrSel = 0;
					MemRead = 0;
					MemWrite = 1;
					IRload = 0;
					R1Sel = 0;
					MDRload = 0;
					R1R2Load = 0;
					ALU1 = 0;
					ALU2 = 3'b000;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 0;

					// New Signals
					R1Ld = 0;
					R2Ld = 0;
					IR1Load = 0;
					IR2Load = 0;
					R2Sel = 0;
					VRFWrite = 0;
					X1Load = 0;
					X2Load = 0;
					T0Ld = 0;
					T1Ld = 0;
					T2Ld = 0;
					T3Ld = 0;
					VoutSel = 0;
					MemIn = 3'b100;
					VALUOp = 3'b000;
				end
			c3_bpz: 	//control = {~N,18'b000000000100000000};
				begin
					PCwrite = ~N;
					AddrSel = 0;
					MemRead = 0;
					MemWrite = 0;
					IRload = 0;
					R1Sel = 0;
					MDRload = 0;
					R1R2Load = 0;
					ALU1 = 0;
					ALU2 = 3'b010;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 0;

					// New Signals
					R1Ld = 0;
					R2Ld = 0;
					IR1Load = 0;
					IR2Load = 0;
					R2Sel = 0;
					VRFWrite = 0;
					X1Load = 0;
					X2Load = 0;
					T0Ld = 0;
					T1Ld = 0;
					T2Ld = 0;
					T3Ld = 0;
					VoutSel = 0;
					MemIn = 3'b100;
					VALUOp = 3'b000;
				end
			c3_bz: 		//control = {Z,18'b000000000100000000};
				begin
					PCwrite = Z;
					AddrSel = 0;
					MemRead = 0;
					MemWrite = 0;
					IRload = 0;
					R1Sel = 0;
					MDRload = 0;
					R1R2Load = 0;
					ALU1 = 0;
					ALU2 = 3'b010;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 0;

					// New Signals
					R1Ld = 0;
					R2Ld = 0;
					IR1Load = 0;
					IR2Load = 0;
					R2Sel = 0;
					VRFWrite = 0;
					X1Load = 0;
					X2Load = 0;
					T0Ld = 0;
					T1Ld = 0;
					T2Ld = 0;
					T3Ld = 0;
					VoutSel = 0;
					MemIn = 3'b100;
					VALUOp = 3'b000;
				end
			c3_bnz: 	//control = {~Z,18'b000000000100000000};
				begin
					PCwrite = ~Z;
					AddrSel = 0;
					MemRead = 0;
					MemWrite = 0;
					IRload = 0;
					R1Sel = 0;
					MDRload = 0;
					R1R2Load = 0;
					ALU1 = 0;
					ALU2 = 3'b010;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 0;

					// New Signals
					R1Ld = 0;
					R2Ld = 0;
					IR1Load = 0;
					IR2Load = 0;
					R2Sel = 0;
					VRFWrite = 0;
					X1Load = 0;
					X2Load = 0;
					T0Ld = 0;
					T1Ld = 0;
					T2Ld = 0;
					T3Ld = 0;
					VoutSel = 0;
					MemIn = 3'b100;
					VALUOp = 3'b000;
				end
			c3_stop: 	//control = 19'b0000000000000000000;
				begin
					PCwrite = 0;
					AddrSel = 0;
					MemRead = 0;
					MemWrite = 0;
					IRload = 0;
					R1Sel = 0;
					MDRload = 0;
					R1R2Load = 0;
					ALU1 = 0;
					ALU2 = 3'b000;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 0;

					// New Signals
					R1Ld = 0;
					R2Ld = 0;
					IR1Load = 0;
					IR2Load = 0;
					R2Sel = 0;
					VRFWrite = 0;
					X1Load = 0;
					X2Load = 0;
					T0Ld = 0;
					T1Ld = 0;
					T2Ld = 0;
					T3Ld = 0;
					VoutSel = 0;
					MemIn = 3'b100;
					VALUOp = 3'b000;
					count_en = 0; // disable performance counter when STOP instruction is executed
				end
			c3_nop: 	//control = 19'b0000000000000000000;
				begin
					PCwrite = 0;
					AddrSel = 0;
					MemRead = 0;
					MemWrite = 0;
					IRload = 0;
					R1Sel = 0;
					MDRload = 0;
					R1R2Load = 0;
					ALU1 = 0;
					ALU2 = 3'b000;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 0;

					// New Signals
					R1Ld = 0;
					R2Ld = 0;
					IR1Load = 0;
					IR2Load = 0;
					R2Sel = 0;
					VRFWrite = 0;
					X1Load = 0;
					X2Load = 0;
					T0Ld = 0;
					T1Ld = 0;
					T2Ld = 0;
					T3Ld = 0;
					VoutSel = 0;
					MemIn = 3'b100;
					VALUOp = 3'b000;
				end

			c3_vload: 	
				begin
					PCwrite = 0;
					AddrSel = 0; // Use R2 as address for VLOAD. R2 was loaded in C2 with IR1[7:6] which is B
					MemRead = 1; // Read from memory for VLOAD
					MemWrite = 0;
					IRload = 0;
					R1Sel = 0;
					MDRload = 0;
					R1R2Load = 0;
					ALU1 = 0;
					ALU2 = 3'b000;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 0;

					// New Signals
					R1Ld = 0;
					R2Ld = 1; // Load R2 + 1 into R2
					IR1Load = 0;
					IR2Load = 0;
					R2Sel = 1; // Load R2 + 1 into R2
					VRFWrite = 0;
					X1Load = 0;
					X2Load = 0;
					T0Ld = 1; // Load first byte into T0
					T1Ld = 0;
					T2Ld = 0;
					T3Ld = 0;
					VoutSel = 1; // Select Mem data to be written to T
					MemIn = 3'b100;
					VALUOp = 3'b000;
				end

			c4_vload: 	
				begin
					PCwrite = 0;
					AddrSel = 0; // Use incremented R2 as address for VLOAD
					MemRead = 1; // Read from memory for VLOAD
					MemWrite = 0;
					IRload = 0;
					R1Sel = 0;
					MDRload = 0;
					R1R2Load = 0;
					ALU1 = 0;
					ALU2 = 3'b000;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 0;

					// New Signals
					R1Ld = 0;
					R2Ld = 1; // Load R2 + 1 into R2
					IR1Load = 0;
					IR2Load = 0;
					R2Sel = 1; // Load R2 + 1 into R2
					VRFWrite = 0;
					X1Load = 0;
					X2Load = 0;
					T0Ld = 0; 
					T1Ld = 1; // Load second byte into T1
					T2Ld = 0;
					T3Ld = 0;
					VoutSel = 1; // Select Mem data to be written to T
					MemIn = 3'b100;
					VALUOp = 3'b000;
				end
			
			c5_vload: 	
				begin
					PCwrite = 0;
					AddrSel = 0; // Use incremented R2 as address for VLOAD
					MemRead = 1; // Read from memory for VLOAD
					MemWrite = 0;
					IRload = 0;
					R1Sel = 0;
					MDRload = 0;
					R1R2Load = 0;
					ALU1 = 0;
					ALU2 = 3'b000;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 0;

					// New Signals
					R1Ld = 0;
					R2Ld = 1; // Load R2 + 1 into R2
					IR1Load = 0;
					IR2Load = 0;
					R2Sel = 1; // Load R2 + 1 into R2
					VRFWrite = 0;
					X1Load = 0;
					X2Load = 0;
					T0Ld = 0; 
					T1Ld = 0; 
					T2Ld = 1; // Load third byte into T2
					T3Ld = 0;
					VoutSel = 1; // Select Mem data to be written to T
					MemIn = 3'b100;
					VALUOp = 3'b000;
				end

			c6_vload: 	
				begin
					PCwrite = 0;
					AddrSel = 0; // Use incremented R2 as address for VLOAD
					MemRead = 1; // Read from memory for VLOAD
					MemWrite = 0;
					IRload = 0;
					R1Sel = 0;
					MDRload = 0;
					R1R2Load = 0;
					ALU1 = 0;
					ALU2 = 3'b000;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 0;

					// New Signals
					R1Ld = 0;
					R2Ld = 1; // Load R2 + 1 into R2
					IR1Load = 0;
					IR2Load = 0;
					R2Sel = 1; // Load R2 + 1 into R2
					VRFWrite = 0;
					X1Load = 0;
					X2Load = 0;
					T0Ld = 0; 
					T1Ld = 0; 
					T2Ld = 0; 
					T3Ld = 1; // Load fourth byte into T3
					VoutSel = 1; // Select Mem data to be written to T
					MemIn = 3'b100;
					VALUOp = 3'b000;
				end

			c7_vload: 	
				begin
					PCwrite = 0;
					AddrSel = 0; 
					MemRead = 0; 
					MemWrite = 0;
					IRload = 0;
					R1Sel = 0;
					MDRload = 0;
					R1R2Load = 0;
					ALU1 = 0;
					ALU2 = 3'b000;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 0;

					// New Signals
					R1Ld = 0;
					R2Ld = 0; 
					IR1Load = 0;
					IR2Load = 0;
					R2Sel = 0; 
					VRFWrite = 1; // Write T0-T3 to V[A] as regw is IR2[7:4]
					X1Load = 0;
					X2Load = 0;
					T0Ld = 0; 
					T1Ld = 0; 
					T2Ld = 0; 
					T3Ld = 0; 
					VoutSel = 0; 
					MemIn = 3'b100;
					VALUOp = 3'b000;
				end


			c3_vstore: 	
				begin
					PCwrite = 0;
					AddrSel = 1; 
					MemRead = 0; 
					MemWrite = 0;
					IRload = 0;
					R1Sel = 0;
					MDRload = 0;
					R1R2Load = 0;
					ALU1 = 0;
					ALU2 = 3'b000;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 0;

					// New Signals
					R1Ld = 0;
					R2Ld = 0; 
					IR1Load = 0;
					IR2Load = 0;
					R2Sel = 0; 
					VRFWrite = 0; 
					X1Load = 1; // Load into X1 from V[A] for VSTORE. Need this cycle to get stable A from R2[7:4]
					X2Load = 0;
					T0Ld = 0; 
					T1Ld = 0; 
					T2Ld = 0; 
					T3Ld = 0; 
					VoutSel = 0; 
					MemIn = 3'b100;
					VALUOp = 3'b000;
				end

			c4_vstore: 	
				begin
					PCwrite = 0;
					AddrSel = 0; // Use R2 as address for VSTORE. R2 was loaded in C2 with IR1[7:6] which is B
					MemRead = 0; 
					MemWrite = 1; // Write to memory for VSTORE
					IRload = 0;
					R1Sel = 0;
					MDRload = 0;
					R1R2Load = 0;
					ALU1 = 0;
					ALU2 = 3'b000;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 0;

					// New Signals
					R1Ld = 0;
					R2Ld = 1; // Load R2 + 1 into R2
					IR1Load = 0;
					IR2Load = 0;
					R2Sel = 1; // Load R2 + 1 into R2
					VRFWrite = 0;
					X1Load = 0;
					X2Load = 0;
					T0Ld = 0; 
					T1Ld = 0;
					T2Ld = 0;
					T3Ld = 0;
					VoutSel = 0; 
					MemIn = 3'b011; // Store fourth byte of X1 to memory; This is the first byte of the register due to endianness
					VALUOp = 3'b000;
				end

			c5_vstore: 	
				begin
					PCwrite = 0;
					AddrSel = 0; // Use incremented R2 as address for VSTORE
					MemRead = 0; 
					MemWrite = 1; // Write to memory for VSTORE
					IRload = 0;
					R1Sel = 0;
					MDRload = 0;
					R1R2Load = 0;
					ALU1 = 0;
					ALU2 = 3'b000;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 0;

					// New Signals
					R1Ld = 0;
					R2Ld = 1; // Load R2 + 1 into R2
					IR1Load = 0;
					IR2Load = 0;
					R2Sel = 1; // Load R2 + 1 into R2
					VRFWrite = 0;
					X1Load = 0;
					X2Load = 0;
					T0Ld = 0; 
					T1Ld = 0;
					T2Ld = 0;
					T3Ld = 0;
					VoutSel = 0; 
					MemIn = 3'b010; // Store third byte of X1 to memory; This is the second byte of the register due to endianness
					VALUOp = 3'b000;
				end

			c6_vstore: 	
				begin
					PCwrite = 0;
					AddrSel = 0; // Use incremented R2 as address for VSTORE
					MemRead = 0; 
					MemWrite = 1; // Write to memory for VSTORE
					IRload = 0;
					R1Sel = 0;
					MDRload = 0;
					R1R2Load = 0;
					ALU1 = 0;
					ALU2 = 3'b000;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 0;

					// New Signals
					R1Ld = 0;
					R2Ld = 1; // Load R2 + 1 into R2
					IR1Load = 0;
					IR2Load = 0;
					R2Sel = 1; // Load R2 + 1 into R2
					VRFWrite = 0;
					X1Load = 0;
					X2Load = 0;
					T0Ld = 0; 
					T1Ld = 0;
					T2Ld = 0;
					T3Ld = 0;
					VoutSel = 0; 
					MemIn = 3'b001; // Store second byte of X1 to memory; This is the third byte of the register due to endianness
					VALUOp = 3'b000;
				end

			c7_vstore: 	
				begin
					PCwrite = 0;
					AddrSel = 0; // Use incremented R2 as address for VSTORE
					MemRead = 0; 
					MemWrite = 1; // Write to memory for VSTORE
					IRload = 0;
					R1Sel = 0;
					MDRload = 0;
					R1R2Load = 0;
					ALU1 = 0;
					ALU2 = 3'b000;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 0;

					// New Signals
					R1Ld = 0;
					R2Ld = 1; // Load R2 + 1 into R2
					IR1Load = 0;
					IR2Load = 0;
					R2Sel = 1; // Load R2 + 1 into R2
					VRFWrite = 0;
					X1Load = 0;
					X2Load = 0;
					T0Ld = 0; 
					T1Ld = 0;
					T2Ld = 0;
					T3Ld = 0;
					VoutSel = 0; 
					MemIn = 3'b000; // Store first byte of X1 to memory; This is the fourth byte of the register due to endianness
					VALUOp = 3'b000;
				end
			
			c3_vaddmul:
				begin
					PCwrite = 0;
					AddrSel = 0; 
					MemRead = 0; 
					MemWrite = 0;
					IRload = 0;
					R1Sel = 0;
					MDRload = 0;
					R1R2Load = 0;
					ALU1 = 0;
					ALU2 = 3'b000;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 0;

					// New Signals
					R1Ld = 0;
					R2Ld = 0; 
					IR1Load = 0;
					IR2Load = 0;
					R2Sel = 0; 
					VRFWrite = 0;
					X1Load = 1; 
					X2Load = 1; 
					T0Ld = 0; 
					T1Ld = 0; 
					T2Ld = 0; 
					T3Ld = 0; 
					VoutSel = 0; // Select ALU output to be written to VRF
					MemIn = 3'b100; // Not used for VADDMUL
					VALUOp = 3'b001; 
				end

			c4_vaddmul:
				begin
					PCwrite = 0;
					AddrSel = 0; 
					MemRead = 0; 
					MemWrite = 0;
					IRload = 0;
					R1Sel = 0;
					MDRload = 0;
					R1R2Load = 0;
					ALU1 = 0;
					ALU2 = 3'b000;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 0;

					// New Signals
					R1Ld = 0;
					R2Ld = 0; 
					IR1Load = 0;
					IR2Load = 0;
					R2Sel = 0; 
					VRFWrite = 0;
					X1Load = 0; 
					X2Load = 0; 
					T0Ld = 1; 
					T1Ld = 1; 
					T2Ld = 1; 
					T3Ld = 1; 
					VoutSel = 0; // Select ALU output to be written to VRF
					MemIn = 3'b100; // Not used for VADDMUL
					VALUOp = (instr[7:4] == 4'b1000)? 0 : 5; 
				end

			c5_vaddmul:
				begin
					PCwrite = 0;
					AddrSel = 0; 
					MemRead = 0; 
					MemWrite = 0;
					IRload = 0;
					R1Sel = 0;
					MDRload = 0;
					R1R2Load = 0;
					ALU1 = 0;
					ALU2 = 3'b000;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 0;

					// New Signals
					R1Ld = 0;
					R2Ld = 0; 
					IR1Load = 0;
					IR2Load = 0;
					R2Sel = 0; 
					VRFWrite = 1; // Write result to VRF
					X1Load = 0; 
					X2Load = 0; 
					T0Ld = 0; 
					T1Ld = 0; 
					T2Ld = 0; 
					T3Ld = 0; 
					VoutSel = 0; // Select ALU output to be written to VRF
					MemIn = 3'b100; // Not used for VADDMUL
					VALUOp = 0; 
				end

			c3_movi:
				begin
					PCwrite = 0;
					AddrSel = 0; 
					MemRead = 0; 
					MemWrite = 0;
					IRload = 0;
					R1Sel = 0;
					MDRload = 0;
					R1R2Load = 0;
					ALU1 = 0; 
					ALU2 = 3'b000; 
					ALUop = 3'b000; 
					ALUOutWrite = 0; 
					RFWrite = 1; // Write to RF
					RegIn = 1; //This selects MDR as the input of dataw
					FlagWrite = 0;

					// New Signals
					R1Ld = 0;
					R2Ld = 0; 
					IR1Load = 0;
					IR2Load = 0;
					R2Sel = 0; 
					VRFWrite = 0; 
					X1Load = 0; 
					X2Load = 0; 
					T0Ld = 0; 
					T1Ld = 0; 
					T2Ld = 0; 
					T3Ld = 0; 
					VoutSel = 0; // Not used for MOVI
					MemIn = 3'b100; // Not used for MOVI
					VALUOp = 3'b000; // Not used for MOVI
				end

			default:	//control = 19'b0000000000000000000;
				begin
					PCwrite = 0;
					AddrSel = 0;
					MemRead = 0;
					MemWrite = 0;
					IRload = 0;
					R1Sel = 0;
					MDRload = 0;
					R1R2Load = 0;
					ALU1 = 0;
					ALU2 = 3'b000;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 0;

					// New Signals
					R1Ld = 0;
					R2Ld = 0;
					IR1Load = 0;
					IR2Load = 0;
					R2Sel = 0;
					VRFWrite = 0;
					X1Load = 0;
					X2Load = 0;
					T0Ld = 0;
					T1Ld = 0;
					T2Ld = 0;
					T3Ld = 0;
					VoutSel = 0;
					MemIn = 3'b100; // Use 3'b100 as default for all non-vector instructions (store from R1)
					VALUOp = 3'b000;
				end
		endcase
	end
	
endmodule
