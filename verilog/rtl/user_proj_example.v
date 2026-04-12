// SPDX-FileCopyrightText: 2020 Efabless Corporation
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//      http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.
// SPDX-License-Identifier: Apache-2.0

//`default_nettype none

module user_proj_example (
`ifdef USE_POWER_PINS
    inout vccd1,    // User area 1 1.8V supply
    inout vssd1,    // User area 1 digital ground
`endif

    // Wishbone Slave ports (WB MI A)
    input wb_clk_i,
    input wb_rst_i,
    input wbs_stb_i,
    input wbs_cyc_i,
    input wbs_we_i,
    input [3:0] wbs_sel_i,
    input [31:0] wbs_dat_i,
    input [31:0] wbs_adr_i,
    output wbs_ack_o,
    output [31:0] wbs_dat_o,

    // Logic Analyzer Signals
    input  [127:0] la_data_in,
    output [127:0] la_data_out,
    input  [127:0] la_oenb,

    // IOs
    input  [37:0] io_in,
    output [37:0] io_out,
    output [37:0] io_oeb,

    // IRQ
    output [2:0] irq
);

    // =======================================================
    // 1. LOGIC GIAO TI?P WISHBONE BUS
    // =======================================================
    wire valid = wbs_cyc_i & wbs_stb_i; // Bus h?p l? khi c? Cyc và Stb ??u b?t
    wire is_write = valid & wbs_we_i;   // L?nh GHI h?p l?

    // T?o tín hi?u ACK: Tr? 1 chu k? xung nh?p ?? ch? RAM ghi xong
    reg ack_reg;
    always @(posedge wb_clk_i or posedge wb_rst_i) begin
        if (wb_rst_i) begin
            ack_reg <= 1'b0;
        end else begin
            // Ch? b?t ACK 1 nh?p khi có valid, sau ?ó t? t?t ?? tránh dính chu k?
            ack_reg <= valid & !ack_reg; 
        end
    end
    assign wbs_ack_o = ack_reg;

    // Kéo d? li?u ??c t? Wishbone xu?ng 0 vì b?n ch?a có nhu c?u ??c ng??c t? ARM ra RISC-V
    assign wbs_dat_o = 32'b0; 

    // =======================================================
    // 2. GIAO TI?P V?I CÁC CHÂN NGO?I VI (IO PADS & IRQ)
    // =======================================================
    assign io_out = 38'b0;          // Không xu?t tín hi?u ra IO ngoài
    assign io_oeb = {38{1'b1}};     // C?u hình t?t c? chân IO là Input (M?c 1 là Disable Output)
    assign irq = 3'b000;            // Ch?a dùng ng?t

    // =======================================================
    // 3. LOGIC ANALYZER ?? DEBUG
    // =======================================================
    wire [31:0] arm_alu_res;
    wire [31:0] arm_pc_out;
    
    // ??y PC ra LA[63:32] và ALUResult ra LA[31:0], ph?n còn l?i nh?i s? 0
    assign la_data_out = {64'b0, arm_pc_out, arm_alu_res};

    // =======================================================
    // 4. INSTANTIATE LÕI ARM C?A B?N
    // =======================================================
    top arm_core(
        .clk(wb_clk_i),
        .reset(wb_rst_i),
        .ALUResult(arm_alu_res),
        .PC_out(arm_pc_out),   
        
        // Wishbone n?p code
        .wb_imem_we(is_write),       // S? d?ng dây is_write ?ã ???c b?o v? thay vì n?i th?ng we_i
        .wb_imem_addr(wbs_adr_i),
        .wb_imem_data(wbs_dat_i)
    );

endmodule
`default_nettype wire
