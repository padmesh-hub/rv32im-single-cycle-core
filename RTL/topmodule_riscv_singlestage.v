`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 25.12.2026 14:32:59
// Design Name: 
// Module Name: topmodule_riscv_singlestage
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


module topmodule_riscv_singlestage(input clk,rst,
    input wire[32:1]inst_in,
    output wire[32:1]pc,
    output wire[32:1]memread_ad_in,output wire[32:1]memwrite_ad_in,output wire[32:1]data_out,
    input wire[32:1]data_in
    );
    
wire [32:1]instif_out;  
wire [32:1]op1,op2,imm;
wire[5:1]rd; 
wire compeq,compneq,complt,compge,compltu,compgeu;
wire isbranchtaken,isset,issetu,isadd,
     iscomp_eq,iscomp_neq,iscomp_lt,iscomp_ge,
     iscomp_ltu,iscomp_geu,ismul,isdiv,isrem,isand,
     isor,isxor,issll,issrl,issra,isjal,isjalr,islw,issw;
wire issub,reg_we;
    
 
 wire [32:1]jalout_in,jalrpc_in;
 wire isjaltaken,isjalrtaken;
wire[32:1] branchpc_out;
wire [32:1]alu_result;
wire we;
wire[5:1]addr_write;
wire[32:1]data_write;
wire [32:1]ra1;
wire [32:1]pc_out;

assign pc = pc_out;

// 1.IF Stage 
        stage_if  ifstage(clk,rst,
        inst_in, branchpc_out ,isbranchtaken,
        instif_out,
        pc_out,
        jalout_in,jalrpc_in,
        isjaltaken,isjalrtaken
    );
    
// 2.OF Stage
    stage_of ofstage(clk,
    instif_out,
    op1,op2,imm,
    rd,we,addr_write,data_write,ra1
    );
    
// 3.ALU
    alu alustage(clk,
    op1,op2,imm,
    rd,
    isadd,issub,isset,issetu,iscomp_eq,iscomp_neq,iscomp_lt,iscomp_ge,
    iscomp_ltu,iscomp_geu,ismul,isdiv,isrem,isand,isor,isxor,issll,issrl,issra,
    alu_result,
    compeq,compneq,complt,compge,compltu,compgeu
    );
    
// 4.Branch unit
    branch_unit stagebranch(
    clk,compeq,compneq,complt,compge,compltu,compgeu,isjal,isjalr,pc_out, 
    imm,ra1,
    isbranchtaken,branchpc_out,jalout_in,
    jalrpc_in,
    isjaltaken,isjalrtaken
    );
    
wire [5:1]  rd_write_ma;
wire [32:1] datamem_write_ma;

// 5.MA stage
    stage_ma stagema(clk, alu_result,
    rd, op1, op2, imm,
    islw, issw,
    rd_write_ma, datamem_write_ma,
    , data_out,
    memread_ad_in, memwrite_ad_in
    );

// 7.select address
    selectaddress select(
    .clk(clk),
    .isjal(isjal),
    .isjalr(isjalr),
    .islw(islw),
    .reg_we(reg_we),
    .pc_in(pc_out),
    .imm(imm),
    .aluresult_in(alu_result),
    .datamem_write(datamem_write_ma),
    .rd(rd),
    .rd_write(rd_write_ma),
    .we(we),
    .addr_write(addr_write),
    .data_write(data_write)
);
// 6. datamemfetch

  /* datamemfetch  fetch(clk,
    issw,           // Connect to issw from control_unit
    memread_ad_in,
    memwrite_ad_in,
    data_in,   
);  */
    
// 7.select address

   /* selectaddress select(clk,
    isjal,islw,reg_we,
    pc_out,imm,alu_result,datamem_write,
    rd,inst_in[12:8],
    we,addr_write,data_write 
); */
// 8.Control Unit

    control_unit controlstage(
    instif_out,
    reg_we,
    isset,
    issetu,
    isadd,
    issub,
    iscomp_eq,
    iscomp_neq,
    iscomp_lt,
    iscomp_ge,
    iscomp_ltu,
    iscomp_geu,
    ismul,
    isdiv,
    isrem,
    isand,
    isor,
    isxor,
    issll,
    issrl,
    issra,
    isjal,
    isjalr,
    islw,
    issw
);

    
endmodule
