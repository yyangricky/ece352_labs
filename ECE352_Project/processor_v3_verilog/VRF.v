// ---------------------------------------------------------------------
// Copyright (c) 2007 by University of Toronto ECE 243 development team 
// ---------------------------------------------------------------------
//
// Major Functions:	VRegisters memory stores four 4x8-bits data (compared to 8-bits data in RF.v)
//					 
// Input(s):		1. reset: 	clear registers value to zero
//					2. clock: 	data written at positive clock edge
//					3. vreg1:	indicate which register will be 
//					   			output through (output)vdata1
//					4. vreg2:	indicate which register will be 
//								output through (output)vdata2
//					5. vregw:	indicate which register will be 
//								overwritten with the data from
//								(input)vdataw
//					6. vdataw:	input data to be written into register
//					7. VRFWrite:	write enable single, allow the data to
//								be written at the positive edge
//
// Output(s):		1. vdata1:	data output of the register (input)reg1
//					2. vdata2:	data output of the register (input)reg2
//					3. vr0-vr3:	data stored by vregister0 to vregister3
//
// ---------------------------------------------------------------------

module VRF
(
clock, vreg1, vreg2, vregw,
vdataw, VRFWrite, vdata1, vdata2,
vr0, vr1, vr2, vr3, vr4, vr5, vr6, vr7, vr8, vr9, vr10, vr11, vr12, vr13, vr14, vr15, reset
);

// ------------------------ PORT declaration ------------------------ //
input clock;
input [3:0] vreg1, vreg2, vregw; // widened from 2 bits to 4 bits to support 16 registers instead of 4
input [31:0] vdataw;
input VRFWrite;
input reset;

output [31:0] vdata1, vdata2;
// 32-bit outputs for the registers. Note we never actually use these outputs in the processor, but they are here so we can see the values of v0-v3 for debugging purposes.
output [31:0] vr0, vr1, vr2, vr3;
output [31:0] vr4, vr5, vr6, vr7;
output [31:0] vr8, vr9, vr10, vr11;
output [31:0] vr12, vr13, vr14, vr15;

// ------------------------- Registers/Wires ------------------------ //
reg [31:0] v [0:15]; // register array with 16 registers, each 32 bits wide
integer i; // integer for loop iteration
// reg [31:0] data1_tmp, data2_tmp;

// Asynchronously read data from two registers
assign vdata1 = v[vreg1];
assign vdata2 = v[vreg2];

// always @(*)
// begin
// 	case (vreg1)
// 		0: data1_tmp = v0;
// 		1: data1_tmp = v1;
// 		2: data1_tmp = v2;
// 		3: data1_tmp = v3;
// 	endcase
// 	case (vreg2)
// 		0: data2_tmp = v0;
// 		1: data2_tmp = v1;
// 		2: data2_tmp = v2;
// 		3: data2_tmp = v3;
// 	endcase
// end



// Synchronously write data to the register file;
// also supports an asynchronous reset, which clears all registers
always @(posedge clock or posedge reset)
begin
	if (reset) begin
		// v0 <= 0;
		// v1 <= 0;
		// v2 <= 0;
		// v3 <= 0;
		for (i = 0; i < 16; i = i + 1) begin
            v[i] <= 32'b0;
        end
	end	else begin
		if (VRFWrite) begin
			// case (vregw)
			// 	0: v0 <= vdataw;
			// 	1: v1 <= vdataw;
			// 	2: v2 <= vdataw;
			// 	3: v3 <= vdataw;
			// endcase
			v[vregw] <= vdataw;
		end
	end
end

// Assign temporary values to the outputs
// assign vdata1 = data1_tmp;
// assign vdata2 = data2_tmp;

assign vr0 = v[0];
assign vr1 = v[1];
assign vr2 = v[2];
assign vr3 = v[3];
assign vr4 = v[4];
assign vr5 = v[5];
assign vr6 = v[6];
assign vr7 = v[7];
assign vr8 = v[8];
assign vr9 = v[9];
assign vr10 = v[10];
assign vr11 = v[11];
assign vr12 = v[12];
assign vr13 = v[13];
assign vr14 = v[14];
assign vr15 = v[15];

endmodule
