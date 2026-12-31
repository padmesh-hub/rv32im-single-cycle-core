`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 24.12.2026 18:41:58
// Design Name: 
// Module Name: regfile
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module regfile (
    input  wire        clk,
    input  wire        we,          // write enable (from control unit)
    input  wire [5:1]  rs1_addr,    // 5-bit read port 1 address (0..31)
    input  wire [5:1]  rs2_addr,    // 5-bit read port 2 address (0..31)
    input  wire [5:1]  rd_addr,     // 5-bit write address (0..31)
    input  wire [32:1] wd,          // 32-bit write data
    output wire [32:1] rs1_data,    // 32-bit read data 1
    output wire [32:1] rs2_data     // 32-bit read data 2
);

    // 32 registers, indexed 1 to 32 (regs[1] corresponds to x0)
    reg [32:1] regs [1:32];

    // Map 5-bit instruction address (0..31) -> register index (1..32)
    wire [6:1] rs1_idx = rs1_addr + 6'd1;
    wire [6:1] rs2_idx = rs2_addr + 6'd1;
    wire [6:1] rd_idx  = rd_addr  + 6'd1;

    // Combinational read ports (register 1 / x0 always returns 0)
    assign rs1_data = (rs1_idx == 6'd1) ? 32'd0 : regs[rs1_idx];
    assign rs2_data = (rs2_idx == 6'd1) ? 32'd0 : regs[rs2_idx];

    // Synchronous write port (ignore writes to register 1 / x0)
    always @(posedge clk) begin
        if (we && (rd_idx != 6'd1))
            regs[rd_idx] <= wd;
    end

endmodule