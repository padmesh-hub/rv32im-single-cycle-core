`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 24.12.2026 19:35:10
// Design Name: 
// Module Name: alu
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


module alu(input clk,
    input [32:1]op1_alu,op2_alu,imm_alu,
    input [5:1]rd_alu,
    input isadd,issub,isset,issetu,iscomp_eq,iscomp_neq,iscomp_lt,iscomp_ge,
    iscomp_ltu,iscomp_geu,ismul,isdiv,isrem,isand,isor,isxor,issll,issrl,issra,
    output reg[32:1]alu_result,
    output reg compeq,compneq,complt,compge,compltu,compgeu
    );
    
always @ (*) begin
    compeq  = 1'b0;
    compneq = 1'b0;
    complt  = 1'b0;
    compge  = 1'b0;
    compltu = 1'b0;
    compgeu = 1'b0;

    if(iscomp_eq) begin
       if(op1_alu==op2_alu) compeq=1;
       else compeq=0;
    end
    
    else if(iscomp_neq) begin
       if(op1_alu!=op2_alu) compneq=1;
       else begin 
       compneq=0;
       end
    end
    
    else if(iscomp_lt) begin
    if($signed(op1_alu) < $signed(op2_alu)) complt=1; 
    else complt=0;
    end
    
    else if(iscomp_ge) begin
    if($signed(op1_alu) >= $signed(op2_alu)) compge=1; 
    else compge=0;
    end
   
    else if(iscomp_ltu) begin
    if(op1_alu < op2_alu) compltu=1; 
    else compltu=0;
    end
    
    else if(iscomp_geu) begin
   if(op1_alu >= op2_alu) compgeu=1; 
   else compgeu=0;
   end

   
end
    
always @ (*)   begin    
    
     if(isadd) alu_result=op1_alu + op2_alu;
    
    else if(issub) alu_result= op1_alu + (~op2_alu) + 1'b1;
    
    else if(isset) begin
    if($signed(op1_alu) < $signed(op2_alu)) alu_result=1; 
    else alu_result=0;
    end
    
    else if(issetu) begin
     if(op1_alu < op2_alu) alu_result=1; 
     else alu_result=0;
     end
    
    else if(ismul) alu_result= op1_alu * op2_alu;
    
    else if(isdiv) alu_result=op1_alu / op2_alu ;
    
    else if(isrem) alu_result=op1_alu % op2_alu ;
    
    else if(isand) alu_result=op1_alu & op2_alu;
    
    else if(isor) alu_result=op1_alu | op2_alu;
    
    else if(isxor) alu_result=op1_alu ^ op2_alu;
    
    else if(issll) alu_result=op1_alu << op2_alu[5:1];
    
    else if(issrl) alu_result=op1_alu >> op2_alu[5:1];
     
    else if(issra) alu_result=$signed(op1_alu) >>> op2_alu[5:1];
    
    else alu_result=0;
    
end
    
endmodule
