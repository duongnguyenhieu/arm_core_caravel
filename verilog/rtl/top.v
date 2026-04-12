`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: top
// Description: Top level module k?t n?i Datapath và Control Unit
//              ?ã l??c b? các output debug ?? t?i ?u cho vi?c n?p FPGA
//////////////////////////////////////////////////////////////////////////////////

module top (
    input  clk,
    input  reset,
    output [31:0] ALUResult,
    output [31:0] PC_out,   
    
    input         wb_imem_we,
    input  [31:0] wb_imem_addr,
    input  [31:0] wb_imem_data
    
);

    // --- Internal wires ---
    wire         PCSrc, MemtoReg, MemWrite, RegWrite, ALUSrc;
    wire [1:0]   ALUControl, ImmSrc, RegSrc;
    wire [31:0]  Instr, PC, WriteData, ReadData;
    wire [31:0]  SrcA, SrcB, ExtImm, RD1, RD2;
    wire         N, Z, C, V;
    wire [3:0]   Cond, Rd;
    wire [1:0]   Op;
    wire [5:0]   Funct;

    // Output assignments
    assign PC_out = PC;

    // --- Instantiate Datapath ---
    Datapath datapath_inst (
        .clk(clk),
        .reset(reset),
        .PCSrc(PCSrc),
        .MemtoReg(MemtoReg),
        .MemWrite(MemWrite),
        .ALUSrc(ALUSrc),
        .ALUControl(ALUControl),
        .ImmSrc(ImmSrc),
        .RegWrite(RegWrite),
        .RegSrc(RegSrc),
        .Instr(Instr),
        .N(N), .Z(Z), .C(C), .V(V),
        .PC(PC),
        .ALUResult(ALUResult), // Nối thẳng vào Output của module top
        .WriteData(WriteData),
        .ReadData(ReadData),
        .SrcA(SrcA),
        .SrcB(SrcB),
        .ExtImm(ExtImm),
        .RD1(RD1),
        .RD2(RD2), // �?ảm bảo KHÔNG có dấu phẩy ở đây
        
        //Input wishbone
        .wb_imem_we(wb_imem_we),    // Write Enable t? Wishbone
        .wb_imem_addr(wb_imem_addr),  // ??a ch? t? Wishbone
        .wb_imem_data(wb_imem_data)
    );
    
    // ... (phần dưới giữ nguyên) ...
    // --- Decode instruction fields to feed Control_Unit ---
    assign Cond  = Instr[31:28];
    assign Op    = Instr[27:26];
    assign Funct = { Instr[25], Instr[24:21], Instr[20] }; // {I, CMD[3:0], S}
    assign Rd    = Instr[15:12];

    // --- Instantiate Control Unit ---
    Control_Unit control_inst (
        .clk(clk),
        .reset(reset),
        .Rd(Rd),
        .Op(Op),
        .Funct(Funct),
        .Cond(Cond),
        .N(N), .Z(Z), .C(C), .V(V),
        .PCSrc(PCSrc),
        .MemtoReg(MemtoReg),
        .MemWrite(MemWrite),
        .ALUControl(ALUControl),
        .ImmSrc(ImmSrc),
        .RegWrite(RegWrite),
        .ALUSrc(ALUSrc),
        .RegSrc(RegSrc)
    );
endmodule
