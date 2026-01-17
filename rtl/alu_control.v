//------------------------------------------------------------------------------
// alu_control.v
//------------------------------------------------------------------------------
// Purpose:
//   ALU control unit. Takes the coarse alu_op from the main control unit and
//   the funct field for R-type instructions and produces a 4-bit alu_ctrl
//   signal used by the ALU.
//
// Interface:
//   Inputs:
//     - alu_op[1:0]  : from main control (00=add, 01=sub, 10=R-type)
//     - funct[5:0]   : low 6 bits of instruction for R-type
//   Outputs:
//     - alu_ctrl[3:0]: selects specific ALU operation
//
// Assumptions:
//   - ALU operation encodings:
//       0000 : AND
//       0001 : OR
//       0010 : ADD
//       0110 : SUB
//       0111 : SLT
//   - Funct encodings (MIPS):
//       100000 : ADD
//       100010 : SUB
//       100100 : AND
//       100101 : OR
//       101010 : SLT
//------------------------------------------------------------------------------

`timescale 1ns/1ps

module alu_control (
    input  wire [1:0] alu_op,
    input  wire [5:0] funct,
    output reg  [3:0] alu_ctrl
);

    // Match operation encodings in alu.v
    localparam ALU_AND = 4'b0000;
    localparam ALU_OR  = 4'b0001;
    localparam ALU_ADD = 4'b0010;
    localparam ALU_SUB = 4'b0110;
    localparam ALU_SLT = 4'b0111;

    // Funct codes (MIPS)
    localparam FUNCT_ADD = 6'b100000;
    localparam FUNCT_SUB = 6'b100010;
    localparam FUNCT_AND = 6'b100100;
    localparam FUNCT_OR  = 6'b100101;
    localparam FUNCT_SLT = 6'b101010;

    always @(*) begin
        case (alu_op)
            2'b00: alu_ctrl = ALU_ADD; // lw, sw, addi
            2'b01: alu_ctrl = ALU_SUB; // beq
            2'b10: begin               // R-type
                case (funct)
                    FUNCT_ADD: alu_ctrl = ALU_ADD;
                    FUNCT_SUB: alu_ctrl = ALU_SUB;
                    FUNCT_AND: alu_ctrl = ALU_AND;
                    FUNCT_OR : alu_ctrl = ALU_OR;
                    FUNCT_SLT: alu_ctrl = ALU_SLT;
                    default  : alu_ctrl = ALU_ADD; // treat as add / NOP-friendly
                endcase
            end
            default: alu_ctrl = ALU_ADD;
        endcase
    end

endmodule















