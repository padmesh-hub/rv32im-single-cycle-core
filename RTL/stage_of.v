`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 24.12.2026 15:37:26
// Design Name: 
// Module Name: stage_of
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


module stage_of(input clk,
    input wire[32:1]instof_in,
    output reg[32:1]op1,op2,imm,
    output reg[5:1]rd,
    input we,
    input wire[5:1]addr_write,
          wire[32:1]data_write,
    output wire[32:1]ra1
    );
 wire[7:1]opcode;
 assign opcode=instof_in[7:1];
 assign ra1=op1+imm;
 wire [32:1] rs1_data, rs2_data;
 
regfile readwriteport(clk,we,          // write enable (from control unit)
    instof_in[20:16],    // 5-bit read port 1 address (0..31)
    instof_in[25:21],    // 5-bit read port 2 address (0..31)
    addr_write,     // 5-bit write address (0..31)
    data_write,          // 32-bit write data
    rs1_data,    // 32-bit read data 1
    rs2_data     // 32-bit read data 2
);
    
always @ (*) begin
      case (opcode)
      7'b0110011: begin
      op1=rs1_data;
      op2=rs2_data;
      rd=instof_in[12:8];
      imm=0;
      end
      
      7'b0010011, 7'b0000011, 7'b1100111: begin
      op1=rs1_data;
      op2={{20{instof_in[32]}},instof_in[32:21]};
      rd=instof_in[12:8];
      imm={{20{instof_in[32]}},instof_in[32:21]};
      end
      
      7'b0100011: begin
      imm={{20{instof_in[32]}},instof_in[32:26],instof_in[12:8]};
      op1=rs1_data;
      op2=rs2_data;
      rd=0;
      end
      
      7'b0110111: begin
      rd=instof_in[12:8];
      imm={instof_in[32:13],{12{instof_in[32]}}};
      op1=0;
      op2=0;
      end
      
      7'b1100011: begin
      op1=rs1_data;
      op2=rs2_data;
      imm={{20{instof_in[32]}},instof_in[8],instof_in[31:26],instof_in[12:9],1'b0};
      rd=0;
      end
      
      7'b1101111: begin
      rd=instof_in[12:8];
      imm={{12{instof_in[32]}},instof_in[20:13],instof_in[21],instof_in[31:22],1'b0};
      op1=0;
      op2=0;
      end
      
      default: begin
        op1=0;
        op2=0;
        imm=0;
        rd=0;
      end
      
      endcase
  
end
    
endmodule