`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 25.12.2026 09:27:42
// Design Name: 
// Module Name: stage_ma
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


module stage_ma(
    input             clk,
    input  wire [32:1] aluresult_in,
    input  wire [5:1]  rd_in,
    input  wire [32:1] op1, op2, imm,
    input             islw, issw,
    output reg  [5:1]  rd_write,
    output reg  [32:1] datamem_write,
    output reg  [5:1]  rd_read,
    output reg  [32:1] datamem_read,
    output wire [32:1] memread_ad_out,
    output wire [32:1] memwrite_ad_out
);
    reg[32:1]memread_ad_out_reg;
    reg[32:1]memwrite_ad_out_reg;
    
    assign memread_ad_out=memread_ad_out_reg;
    assign memwrite_ad_out=memwrite_ad_out_reg;
    
    wire[32:1]datamem_in;
    reg[32:1] datamem_out;
    
  
    always @ (*) begin 
       if(islw) begin
           memread_ad_out_reg  = op1 + op2;
           datamem_write       = datamem_in;
           rd_write            = rd_in;
           rd_read             = 0;
           datamem_read        = datamem_in;
           memwrite_ad_out_reg = 0;
           datamem_out         = 0;
       end
       else if(issw) begin
           memwrite_ad_out_reg = op1 + imm;
           memread_ad_out_reg  = 0;
           datamem_out         = op2;
           datamem_write       = 0;
           rd_write            = 0;
           rd_read             = 0;
           datamem_read        = 0;
       end
       else begin
           datamem_write       = 0;
           memread_ad_out_reg  = 0;
           rd_write            = 0;
           rd_read             = 0;
           datamem_read        = 0;
           memwrite_ad_out_reg = 0;
           datamem_out         = 0;
       end
    end
    
datamemfetch   datafetch(clk,issw,memread_ad_out,memwrite_ad_out,datamem_out,datamem_in);    
    
endmodule
