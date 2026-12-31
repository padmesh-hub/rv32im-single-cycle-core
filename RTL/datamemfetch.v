module datamemfetch (
    input  wire        clk,
    input  wire        mem_we,           // Connect to issw from control_unit
    input  wire [32:1] memread_ad_in,
    input  wire [32:1] memwrite_ad_in,
    input  wire [32:1] data,
    output wire [32:1] datamem
);
    // 256 x 32-bit Data Memory (synthesizes cleanly on Basys 3)
    reg [32:1] dmem [0:255];

    // Word index extraction for byte-addressed RISC-V (drop lower 2 byte-offset bits [2:1])
    // (If your addresses are already word-indexed, use [8:1] instead of [10:3])
    wire [7:0] r_idx = memread_ad_in[10:3];
    wire [7:0] w_idx = memwrite_ad_in[10:3];

    // Synchronous write on clock edge for SW
    always @(posedge clk) begin
        if (mem_we) begin
            dmem[w_idx] <= data;
        end
    end

    // Combinational read for single-cycle LW
    assign datamem = dmem[r_idx];

endmodule
