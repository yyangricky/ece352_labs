// ---------------------------------------------------------------------
// Copyright (c) 2007 by University of Toronto ECE 243 development team 
// ---------------------------------------------------------------------
//
// Major Functions:	a simple processor which operates basic mathematical
//					operations as follow:
//					(1)loading, (2)storing, (3)adding, (4)subtracting,
//					(5)shifting, (6)oring, (7)branch if zero,
//					(8)branch if not zero, (9)branch if positive zero
//					 
// Input(s):		1. KEY0(reset): clear all values from registers,
//									reset flags condition, and reset
//									control FSM
//					2. KEY1(clock): manual clock controls FSM and all
//									synchronous components at every
//									positive clock edge
//
//
// Output(s):		1. HEX Display: display registers value K3 to K1
//									in hexadecimal format
//
//					** For more details, please refer to the document
//					   provided with this implementation
//
// ---------------------------------------------------------------------

module multicycle
(
SW, KEY, HEX0, HEX1, HEX2, HEX3,
HEX4, HEX5, LEDR
);

// ------------------------ PORT declaration ------------------------ //
input	[1:0] KEY;
input [4:0] SW;
output	[6:0] HEX0, HEX1, HEX2, HEX3;
output	[6:0] HEX4, HEX5;
output reg [17:0] LEDR;

// ------------------------- Registers/Wires ------------------------ //
wire	clock, reset;
wire	IRLoad, MDRLoad, MemRead, MemWrite, PCWrite, RegIn, AddrSel;
wire	ALU1, ALUOutWrite, FlagWrite, R1R2Load, R1Sel, RFWrite;
wire	[7:0] R2wire, PCwire, R1wire, RFout1wire, RFout2wire;
wire	[7:0] ALU1wire, ALU2wire, ALUwire, ALUOut, MDRwire, MEMwire;
wire	[7:0] IR, SE4wire, ZE5wire, ZE3wire, AddrWire, RegWire;
wire	[7:0] reg0, reg1, reg2, reg3;
wire	[7:0] constant;
wire	[2:0] ALUOp, ALU2;
wire	[1:0] R1_in;
wire	Nwire, Zwire;
reg		N, Z;

// -------- new registers and wires ----- //
// control signals for the new datapath
wire R2Sel, R1Ld, R2Ld; // Keep R1R2Load but it's now useless
wire IR1Load, IR2Load; // keep IRLoad but it's now useless
wire VRFWrite, X1Load, X2Load, T0Ld, T1Ld, T2Ld, T3Ld, VoutSel;
wire [2:0] MemIn, VALUOp; // Selecting the memory input, and Opcodes for the ALUs in the vector datapath

// data signals
wire [7:0] Mem_in_wire;
wire [31:0] X1wire, X2wire, X1out, X2out;
wire [7:0] R2in, R2addout;
wire [7:0] ALU0out, ALU1out, ALU2out, ALU3out, T0wire, T1wire, T2wire, T3wire, T0out, T1out, T2out, T3out;
wire [31:0] vdataw_in = {T0out, T1out, T2out, T3out};
wire [31:0] vreg0, vreg1, vreg2, vreg3, vreg4, vreg5, vreg6, vreg7, vreg8, vreg9, vreg10, vreg11, vreg12, vreg13, vreg14, vreg15; // Debug channels for vector registers
wire [7:0] IR1, IR2; // keep IR but it's now useless


// ---- performance counter ---- //

wire count_en; // enables performance counter
reg [15:0] curCycleCount; // for performance counter
// reg [15:0] lastCycleCount; // for performance counter


// ------------------------ Input Assignment ------------------------ //
assign	clock = KEY[1];
assign	reset =  ~KEY[0]; // KEY is active high


// ------------------- DE2 compatible HEX display ------------------- //
wire [7:0] hex_in0, hex_in1;

// assign hex_in0 = SW[2] ? lastCycleCount : reg0; // Use SW[2] to select between cycle count and reg0 for HEX display
assign hex_in0 = SW[2] ? curCycleCount[7:0] : reg0; // Use SW[2] to select between cycle count and reg0 for HEX display
assign hex_in1 = SW[2] ? curCycleCount[15:8] : reg1; // Use SW[2] to select between cycle count and reg1 for HEX display

HEXs	HEX_display(
	.in0(hex_in0),.in1(hex_in1),.in2(reg2),.in3(reg3),.selH(SW[0]),
	.out0(HEX0),.out1(HEX1),.out2(HEX2),.out3(HEX3),
	.out4(HEX4),.out5(HEX5)
);
// ----------------- END DE2 compatible HEX display ----------------- //

/*
// ------------------- DE1 compatible HEX display ------------------- //
chooseHEXs	HEX_display(
	.in0(reg0),.in1(reg1),.in2(reg2),.in3(reg3),
	.out0(HEX0),.out1(HEX1),.select(SW[1:0])
);
// turn other HEX display off
assign HEX2 = 7'b1111111;
assign HEX3 = 7'b1111111;
assign HEX4 = 7'b1111111;
assign HEX5 = 7'b1111111;
assign HEX6 = 7'b1111111;
assign HEX7 = 7'b1111111;
// ----------------- END DE1 compatible HEX display ----------------- //
*/

FSM		Control(
	.reset(reset),.clock(clock),.N(N),.Z(Z),.instr(IR1[7:0]),
	.PCwrite(PCWrite),.AddrSel(AddrSel),.MemRead(MemRead),.MemWrite(MemWrite),
	.IRload(IRLoad),.R1Sel(R1Sel),.MDRload(MDRLoad),.R1R2Load(R1R2Load),
	.ALU1(ALU1),.ALUOutWrite(ALUOutWrite),.RFWrite(RFWrite),.RegIn(RegIn),
	.FlagWrite(FlagWrite),.ALU2(ALU2),.ALUop(ALUOp), .count_en(count_en),
	.R1Ld(R1Ld), .R2Ld(R2Ld), .R2Sel(R2Sel), // R2 implementation changes
	.IR1Load(IR1Load), .IR2Load(IR2Load), // IR implementation changes
	.VRFWrite(VRFWrite), .X1Load(X1Load), .X2Load(X2Load),
	.T0Ld(T0Ld), .T1Ld(T1Ld), .T2Ld(T2Ld), .T3Ld(T3Ld), .MemIn(MemIn), .VoutSel(VoutSel),
	.VALUOp(VALUOp) // Vector extension control signals
);

memory	DataMem(
	.MemRead(MemRead),.wren(MemWrite),.clock(clock),
	.address(AddrWire),.data(Mem_in_wire),.q(MEMwire)
);

ALU		ALU(
	.in1(ALU1wire),.in2(ALU2wire),.out(ALUwire),
	.ALUOp(ALUOp),.N(Nwire),.Z(Zwire)
);

ALU		R2Adder( // Add 1 to R2
	.in1(R2wire),.in2(constant[7:0]),.out(R2addout),
	.ALUOp(3'b000),.N(),.Z()
);

RF		RF_block(
	.clock(clock),.reset(reset),.RFWrite(RFWrite),
	.dataw(RegWire),.reg1(R1_in),.reg2(IR1[5:4]),
	.regw(R1_in),.data1(RFout1wire),.data2(RFout2wire),
	.r0(reg0),.r1(reg1),.r2(reg2),.r3(reg3)
);

// new components start
// Memory is Big Endian (LSB -> MSB) while VRF, X1, X2, T0-T4 are indexed as if Little Endian (MSB -> LSB)
VRF		VRF_block(
	.clock(clock),.reset(reset),.VRFWrite(VRFWrite),
	.vdataw(vdataw_in),.vreg1(IR2[7:4]),.vreg2(IR2[3:0]),
	.vregw(IR2[7:4]),.vdata1(X1wire),.vdata2(X2wire),
	.vr0(vreg0),.vr1(vreg1),.vr2(vreg2),.vr3(vreg3),
	.vr4(vreg4),.vr5(vreg5),.vr6(vreg6),.vr7(vreg7),
	.vr8(vreg8),.vr9(vreg9),.vr10(vreg10),.vr11(vreg11),
	.vr12(vreg12),.vr13(vreg13),.vr14(vreg14),.vr15(vreg15)
);

register_32bit	X1(
	.clock(clock),.aclr(reset),.enable(X1Load),
	.data(X1wire),.q(X1out)
);

register_32bit	X2(
	.clock(clock),.aclr(reset),.enable(X2Load),
	.data(X2wire),.q(X2out)
);

ALU		ALUV0(
	.in1(X1out[31:24]),.in2(X2out[31:24]),.out(ALU0out),
	.ALUOp(VALUOp),.N(),.Z() // Use VALUOp so we can choose between ADD and MUL
);

ALU		ALUV1(
	.in1(X1out[23:16]),.in2(X2out[23:16]),.out(ALU1out),
	.ALUOp(VALUOp),.N(),.Z()
);

ALU		ALUV2(
	.in1(X1out[15:8]),.in2(X2out[15:8]),.out(ALU2out),
	.ALUOp(VALUOp),.N(),.Z()
);

ALU		ALUV3(
	.in1(X1out[7:0]),.in2(X2out[7:0]),.out(ALU3out),
	.ALUOp(VALUOp),.N(),.Z()
);

mux2to1_8bit		MUX_T0(
	.data0x(ALU0out),.data1x(MEMwire), .sel(VoutSel),.result(T0wire)
);

mux2to1_8bit		MUX_T1(
	.data0x(ALU1out),.data1x(MEMwire), .sel(VoutSel),.result(T1wire)
);

mux2to1_8bit		MUX_T2(
	.data0x(ALU2out),.data1x(MEMwire), .sel(VoutSel),.result(T2wire)
);

mux2to1_8bit		MUX_T3(
	.data0x(ALU3out),.data1x(MEMwire), .sel(VoutSel),.result(T3wire)
);

register_8bit	T0(
	.clock(clock),.aclr(reset),.enable(T0Ld),
	.data(T0wire),.q(T0out)
);

register_8bit	T1(
	.clock(clock),.aclr(reset),.enable(T1Ld),
	.data(T1wire),.q(T1out)
);

register_8bit	T2(
	.clock(clock),.aclr(reset),.enable(T2Ld),
	.data(T2wire),.q(T2out)
);

register_8bit	T3(
	.clock(clock),.aclr(reset),.enable(T3Ld),
	.data(T3wire),.q(T3out)
);

mux5to1_8bit		MUX_MEM_IN(
	.data0x(X1out[31:24]),.data1x(X1out[23:16]),.data2x(X1out[15:8]),.data3x(X1out[7:0]),.data4x(R1wire), // must match endianness with X1: X1out[31:24] is MSB
	.sel(MemIn),.result(Mem_in_wire)
);

register_8bit	IR1_reg(
	.clock(clock),.aclr(reset),.enable(IR1Load),
	.data(MEMwire),.q(IR1)
);

register_8bit	IR2_reg(
	.clock(clock),.aclr(reset),.enable(IR2Load),
	.data(MEMwire),.q(IR2)
);

register_8bit	MDR_reg(
	.clock(clock),.aclr(reset),.enable(MDRLoad),
	.data(MEMwire),.q(MDRwire)
);

register_8bit	PC(
	.clock(clock),.aclr(reset),.enable(PCWrite),
	.data(ALUwire),.q(PCwire)
);

register_8bit	R1(
	.clock(clock),.aclr(reset),.enable(R1Ld), // changed from R1R2Load
	.data(RFout1wire),.q(R1wire)
);

register_8bit	R2(
	.clock(clock),.aclr(reset),.enable(R2Ld), // changed from R1R2Load
	.data(R2in),.q(R2wire)
);

register_8bit	ALUOut_reg(
	.clock(clock),.aclr(reset),.enable(ALUOutWrite),
	.data(ALUwire),.q(ALUOut)
);

mux2to1_2bit		R1Sel_mux(
	.data0x(IR1[7:6]),.data1x(constant[1:0]),
	.sel(R1Sel),.result(R1_in)
);

mux2to1_8bit 		AddrSel_mux(
	.data0x(R2wire),.data1x(PCwire),
	.sel(AddrSel),.result(AddrWire)
);

mux2to1_8bit 		RegMux(
	.data0x(ALUOut),.data1x(MDRwire),
	.sel(RegIn),.result(RegWire)
);

mux2to1_8bit 		R2Sel_mux( // selects between data2 and R2 + 1
	.data0x(RFout2wire),.data1x(R2addout), 
	.sel(R2Sel),.result(R2in)
);

mux2to1_8bit 		ALU1_mux(
	.data0x(PCwire),.data1x(R1wire),
	.sel(ALU1),.result(ALU1wire)
);

mux5to1_8bit 		ALU2_mux(
	.data0x(R2wire),.data1x(constant),.data2x(SE4wire),
	.data3x(ZE5wire),.data4x(ZE3wire),.sel(ALU2),.result(ALU2wire)
);

sExtend		SE4(.in(IR1[7:4]),.out(SE4wire));
zExtend		ZE3(.in(IR1[5:3]),.out(ZE3wire));
zExtend		ZE5(.in(IR1[7:3]),.out(ZE5wire));
// define parameter for the data size to be extended
defparam	SE4.n = 4;
defparam	ZE3.n = 3;
defparam	ZE5.n = 5;

always@(posedge clock or posedge reset)
begin
if (reset)
	begin
	N <= 0;
	Z <= 0;
	end
else
if (FlagWrite)
	begin
	N <= Nwire;
	Z <= Zwire;
	end
end

// ------------------------ Assign Constant 1 ----------------------- //
assign	constant = 1;

// ------------------------- LEDs Indicator ------------------------- //
always @ (*)
begin

    case({SW[4],SW[3]})
    2'b00:
    begin
      LEDR[9] = 0;
      LEDR[8] = 0;
      LEDR[7] = PCWrite;
      LEDR[6] = AddrSel;
      LEDR[5] = MemRead;
      LEDR[4] = MemWrite;
      LEDR[3] = IR1Load;
      LEDR[2] = R1Sel;
      LEDR[1] = MDRLoad;
      LEDR[0] = R1R2Load;
    end

    2'b01:
    begin
      LEDR[9] = ALU1;
      LEDR[8:6] = ALU2[2:0];
      LEDR[5:3] = ALUOp[2:0];
      LEDR[2] = ALUOutWrite;
      LEDR[1] = RFWrite;
      LEDR[0] = RegIn;
    end

    2'b10:
    begin
      LEDR[9] = 0;
      LEDR[8] = 0;
      LEDR[7] = FlagWrite;
      LEDR[6:2] = constant[7:3];
      LEDR[1] = N;
      LEDR[0] = Z;
    end

    2'b11:
    begin
      LEDR[9:0] = 10'b0;
    end
  endcase
end

// ------------------------- Performance Counter ------------------------- //
always @(posedge clock or posedge reset) begin
	if (reset) begin
		curCycleCount <= 16'b0;
		// lastCycleCount <= 16'b0;
	end else if (count_en) begin // counter enabled (IR is not STOP)
		// lastCycleCount <= curCycleCount; // IRLoad indicates the start of a new instruction, so we store the last cycle count
		// curCycleCount <= 16'b1; // reset current cycle count after storing. When IRLoad = 1 we are at Cycle 1
		curCycleCount <= curCycleCount + 1;	
	end
end
endmodule
