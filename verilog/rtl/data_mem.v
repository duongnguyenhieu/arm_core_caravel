`default_nettype none

module data_mem(
    input  wire        clk,
    input  wire        WE,          // Write Enable t? Control Unit [cite: 12]
    input  wire [31:0] A,           // Address [cite: 12]
    input  wire [31:0] WD,          // Write Data [cite: 12]
    output wire [31:0] ReadData     // Read Data [cite: 12]
);

    // -------------------------------------------------------------------------
    // THI?T L?P TÍN HI?U ?I?U KHI?N SRAM (Active Low)
    // -------------------------------------------------------------------------
    
    // S? d?ng Port 0 c?a Macro cho c? thao tác ??c và Ghi (1RW)
    wire csb0 = 1'b0;               // Chip Select Port 0: Luôn b?t [cite: 12]
    wire web0 = ~WE;                // Write Enable Bar: 0 khi WE=1 (Ghi), 1 khi WE=0 (??c) [cite: 12]
    wire [3:0] wmask0 = 4'b1111;    // Ghi toàn b? 32-bit (4 bytes) [cite: 13]
    
    // Port 1 c?a Macro không s? d?ng (Read-only port)
    wire csb1 = 1'b1;               // Vô hi?u hóa Port 1

    // -------------------------------------------------------------------------
    // INSTANTIATE SKY130 SRAM MACRO (1KB - 256 x 32 bits) [cite: 13, 14]
    // -------------------------------------------------------------------------
    sky130_sram_1kbyte_1rw1r_32x256_8 sram_data_macro (
`ifdef USE_POWER_PINS
        .vccd1(vccd1),
        .vssd1(vssd1),
`endif
        // S? d?ng xung nh?p ??o ?? ??m b?o d? li?u s?n sàng trong cùng chu k? Single-Cycle
        .clk0  (~clk),              
        .csb0  (csb0),
        .web0  (web0),
        .wmask0(wmask0),
        .addr0 (A[9:2]),            // ?ánh ??a ch? 256 ô (d?ch trái 2 bit) [cite: 17]
        .din0  (WD),
        .dout0 (ReadData),

        // Port 1 không dùng
        .clk1  (clk),
        .csb1  (csb1),
        .addr1 (8'b0),
        .dout1 ()
    );

endmodule
`default_nettype wire