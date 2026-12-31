`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 24.12.2026 15:28:11
// Design Name: 
// Module Name: stage_if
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


module stage_if(input clk,rst,
        input wire[32:1]instif_in, wire[32:1]branchpc ,wire isbranchtaken,
        output wire[32:1]instif_out,
        output reg[32:1]pc,
        input wire[32:1]jalout_in,wire[32:1]jalrpc_in,
        input isjaltaken,input isjalrtaken
    );

always @ (posedge clk) begin
       if(rst) pc<=32'b0;
       else if(isjaltaken) pc<=jalout_in;
       else if(isjalrtaken) pc<=jalrpc_in;
       else if (isbranchtaken) pc<=branchpc;
       else pc<=pc+4;
end    
    
assign instif_out=instif_in;    
    
endmodule
