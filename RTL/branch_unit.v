`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 24.12.2026 22:11:25
// Design Name: 
// Module Name: branch_unit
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


module branch_unit(
    input clk,compeq,compneq,complt,compge,compltu,compgeu,isjal,isjalr,wire[32:1]pc_in, 
    wire[32:1]imm,wire[32:1]ra_in,
    output reg isbranchtaken_out, wire[32:1]branchpc_out, wire[32:1]jalout,
    wire[32:1]jalrpc,
    output isjaltaken_out,isjalrtaken_out
    );

    always @ (compeq,compneq,complt,compge,compltu,compgeu) begin
           if(compeq) isbranchtaken_out=1'b1;
           else if (compneq) isbranchtaken_out=1'b1;
           else if (complt) isbranchtaken_out=1'b1;
           else if (compge) isbranchtaken_out=1'b1;
           else if (compltu) isbranchtaken_out=1'b1;
           else if (compgeu) isbranchtaken_out=1'b1;
           else isbranchtaken_out=1'b0;
    end
    
    assign branchpc_out= (isjalr!=1)?(imm+pc_in):jalrpc ;
    
    assign isjaltaken_out=(isjal)? 1'b1:1'b0;
    assign jalwe=(isjal)? 1'b1: 1'b0;
    assign jalout= (pc_in)+imm;
    assign jal_addr=(isjal)? 5'b00001: 5'b0;
    
    assign isjalrtaken_out=(isjalr)? 1'b1:1'b0;
    assign jalrpc= {ra_in[32:2],1'b0};
    
endmodule
