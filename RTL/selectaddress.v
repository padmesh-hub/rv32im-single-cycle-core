`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 27.12.2026 13:52:10
// Design Name: 
// Module Name: selectaddress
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


module selectaddress(input clk,
    input isjal,isjalr,islw,reg_we,
    input wire[32:1]pc_in,imm,aluresult_in,datamem_write,
    input wire[5:1]rd,rd_write,
    output reg we, reg[5:1]addr_write,reg[32:1]data_write 
);

always @ (*) begin
    if(islw) begin
        we         = 1'b1;
        addr_write = rd_write;
        data_write = datamem_write;
    end
    else if(isjal || isjalr) begin
        we         = 1'b1;
        addr_write = rd;
        data_write = pc_in + 4;
    end
    else if(reg_we) begin
        we         = 1'b1;
        addr_write = rd;
        data_write = aluresult_in;
    end
    else begin
        we         = 1'b0;
        addr_write = 5'b00000;
        data_write = 0;
    end
end

endmodule
