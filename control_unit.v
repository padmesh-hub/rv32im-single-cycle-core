`timescale 1ns / 1ps

module control_unit (
    input  wire [32:1] instcontrol_in,

    output reg         reg_we,         // Register File Write Enable
    output reg         isset,
    output reg         issetu,
    output reg         isadd,
    output reg         issub,
    output reg         iscomp_eq,
    output reg         iscomp_neq,
    output reg         iscomp_lt,
    output reg         iscomp_ge,
    output reg         iscomp_ltu,
    output reg         iscomp_geu,
    output reg         ismul,
    output reg         isdiv,
    output reg         isrem,
    output reg         isand,
    output reg         isor,
    output reg         isxor,
    output reg         issll,
    output reg         issrl,
    output reg         issra,
    output reg         isjal,
    output reg         isjalr,
    output reg         islw,
    output reg         issw
);

    // Strictly 1-indexed instruction field extraction
    wire [7:1] opcode = instcontrol_in[7:1];
    wire [3:1] funct3 = instcontrol_in[15:13];
    wire [7:1] funct7 = instcontrol_in[32:26];

    always @(*) begin
        // Safe defaults: prevents latches and resets every cycle
        reg_we        = 1'b0;
       
        isset         = 1'b0;
        issetu        = 1'b0;
        isadd         = 1'b0;
        issub         = 1'b0;
        iscomp_eq     = 1'b0;
        iscomp_neq    = 1'b0;
        iscomp_lt     = 1'b0;
        iscomp_ge     = 1'b0;
        iscomp_ltu    = 1'b0;
        iscomp_geu    = 1'b0;
        ismul         = 1'b0;
        isdiv         = 1'b0;
        isrem         = 1'b0;
        isand         = 1'b0;
        isor          = 1'b0;
        isxor         = 1'b0;
        issll         = 1'b0;
        issrl         = 1'b0;
        issra         = 1'b0;
        isjal         = 1'b0;
        isjalr        = 1'b0;
        islw          = 1'b0;
        issw          = 1'b0;

        case (opcode)
            // ------------------------------------------------
            // R-Type: RV32I ALU + RV32M (opcode = 7'b0110011)
            // ------------------------------------------------
            7'b0110011: begin
                if (funct7 == 7'b0000001) begin
                    // M-extension (MUL / DIV / REM)
                    case (funct3)
                        3'b000, 3'b001, 3'b010, 3'b011: ismul = 1'b1; // MUL, MULH, MULHSU, MULHU
                        3'b100, 3'b101:                 isdiv = 1'b1; // DIV, DIVU
                        3'b110, 3'b111:                 isrem = 1'b1; // REM, REMU
                        default: ;
                    endcase
                end else begin
                    // Base RV32I R-type
                    case (funct3)
                        3'b000: begin
                            if (funct7 == 7'b0100000)
                                issub = 1'b1; // SUB
                            else if (funct7 == 7'b0000000)
                                isadd = 1'b1; // ADD
                        end
                        3'b001: if (funct7 == 7'b0000000) issll  = 1'b1; // SLL
                        3'b010: if (funct7 == 7'b0000000) isset  = 1'b1; // SLT
                        3'b011: if (funct7 == 7'b0000000) issetu = 1'b1; // SLTU
                        3'b100: if (funct7 == 7'b0000000) isxor  = 1'b1; // XOR
                        3'b101: begin
                            if (funct7 == 7'b0100000)
                                issra = 1'b1; // SRA
                            else if (funct7 == 7'b0000000)
                                issrl = 1'b1; // SRL
                        end
                        3'b110: if (funct7 == 7'b0000000) isor   = 1'b1; // OR
                        3'b111: if (funct7 == 7'b0000000) isand  = 1'b1; // AND
                        default: ;
                    endcase
                end
            end

            // ------------------------------------------------
            // I-Type ALU (opcode = 7'b0010011)
            // ------------------------------------------------
            7'b0010011: begin
                case (funct3)
                    3'b000: isadd  = 1'b1; // ADDI
                    3'b010: isset  = 1'b1; // SLTI
                    3'b011: issetu = 1'b1; // SLTIU
                    3'b100: isxor  = 1'b1; // XORI
                    3'b110: isor   = 1'b1; // ORI
                    3'b111: isand  = 1'b1; // ANDI
                    3'b001: if (funct7 == 7'b0000000) issll = 1'b1; // SLLI
                    3'b101: begin
                        if (funct7 == 7'b0100000)
                            issra = 1'b1; // SRAI
                        else if (funct7 == 7'b0000000)
                            issrl = 1'b1; // SRLI
                    end
                    default: ;
                endcase
            end

            // ------------------------------------------------
            // Loads (opcode = 7'b0000011)
            // ------------------------------------------------
            7'b0000011: begin
                case (funct3)
                    3'b010: islw = 1'b1; // LW
                    default: ;
                endcase
            end

            // ------------------------------------------------
            // Stores (opcode = 7'b0100011)
            // ------------------------------------------------
            7'b0100011: begin
                case (funct3)
                    3'b010: issw = 1'b1; // SW
                    default: ;
                endcase
            end

            // ------------------------------------------------
            // Branches (opcode = 7'b1100011)
            // ------------------------------------------------
            7'b1100011: begin
                case (funct3)
                    3'b000: iscomp_eq  = 1'b1; // BEQ
                    3'b001: iscomp_neq = 1'b1; // BNE
                    3'b100: iscomp_lt  = 1'b1; // BLT
                    3'b101: iscomp_ge  = 1'b1; // BGE
                    3'b110: iscomp_ltu = 1'b1; // BLTU
                    3'b111: iscomp_geu = 1'b1; // BGEU
                    default: ;
                endcase
            end

            // ------------------------------------------------
            // Jumps
            // ------------------------------------------------
            7'b1101111: begin // JAL
                isjal         = 1'b1;
          
            end

            7'b1100111: begin // JALR
                if (funct3 == 3'b000) begin
                    isjalr        = 1'b1;
           
                end
            end

            default: ; // All outputs remain safely at 0
        endcase

        // Assert reg_we for any valid decoded instruction that writes to rd
        reg_we = isadd | issub | isset | issetu |
                 ismul | isdiv | isrem |
                 isand | isor  | isxor |
                 issll | issrl | issra |
                 islw  | isjal | isjalr;
    end

endmodule