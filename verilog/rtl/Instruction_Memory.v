`default_nettype none

module Instruction_Memory (
    input  wire        clk,
    
    // --- C?NG GHI: Dành cho RISC-V (Wishbone) n?p code ---
    input  wire        wb_we,    // Write Enable t? Wishbone
    input  wire [31:0] wb_addr,  // ??a ch? t? Wishbone
    input  wire [31:0] wb_data,  // D? li?u mã máy (32-bit l?nh)
    
    // --- C?NG ??C: Dành cho ARM Fetch l?nh ---
    input  wire [31:0] A,        // Program Counter (PC)
    output wire [31:0] RD        // L?nh tr? v? cho ARM
);

    // =========================================================================
    // X? LÝ TÍN HI?U ?I?U KHI?N (SRAM Macro dùng tích c?c m?c th?p - Active Low)
    // =========================================================================
    
    // Port 0 (Dành cho Wishbone n?p code)
    wire csb0 = ~wb_we;           // Chip Select Port 0: Ch? b?t khi Wishbone ra l?nh ghi
    wire web0 = ~wb_we;           // Write Enable: 0 = Ghi, 1 = ??c
    wire [3:0] wmask0 = 4'b1111;  // Write Mask: Ghi ??ng th?i c? 4 byte (32-bit)
    
    // Port 1 (Dành cho ARM Fetch l?nh)
    wire csb1 = 1'b0;             // Chip Select Port 1: Luôn b?t ?? ARM lúc nào c?ng ??c ???c l?nh

    // =========================================================================
    // G?I MACRO SRAM V?T LÝ C?A SKYWATER 130nm
    // =========================================================================
    sky130_sram_1kbyte_1rw1r_32x256_8 sram_macro (
`ifdef USE_POWER_PINS
        .vccd1(vccd1),  // Ngu?n 1.8V
        .vssd1(vssd1),  // ??t
`endif

        // --- PORT 0: ??ng b? theo xung nh?p d??ng ?? Wishbone ghi code ---
        .clk0  (clk),
        .csb0  (csb0),
        .web0  (web0),
        .wmask0(wmask0),
        .addr0 (wb_addr[9:2]),
        .din0  (wb_data),
        .dout0 (),              // B? tr?ng vì Wishbone không c?n ??c ng??c ra

        // --- PORT 1: ??ng b? theo s??n ÂM ?? c?u ki?n trúc Single-Cycle ---
        // (??c l?nh ? gi?a chu k?, ?? ARM có d? li?u x? lý tr??c nh?p clock ti?p theo)
        .clk1  (~clk),          
        .csb1  (csb1),
        .addr1 (A[9:2]),
        .dout1 (RD)
    );

endmodule
`default_nettype wire