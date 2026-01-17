//------------------------------------------------------------------------------
// control.v
//------------------------------------------------------------------------------
// Purpose:
//   Main control unit for a small MIPS-like subset.
//
//   Decodes the 6-bit opcode field and generates control signals
//   used in both the single-cycle and pipelined cores.
//
// Supported opcodes:
//   - R-type (opcode 000000): add, sub, and, or, slt
//   - addi (001000)
//   - lw   (100011)
//   - sw   (101011)
//   - beq  (000100)
//
// Interface:
//   Inputs:
//     - opcode[5:0]
//   Outputs:
//     - reg_dst   : select between rt (0) and rd (1) as destination register
//     - alu_src   : select between register rt (0) and immediate (1)
//     - mem_to_reg: select between ALU result (0) and memory (1) for write-back
//     - reg_write : register file write enable
//     - mem_read  : data memory read enable (lw)
//     - mem_write : data memory write enable (sw)
//     - branch    : branch flag (beq)
//     - alu_op[1:0]: coarse ALU operation encoding for alu_control
//
// Assumptions:
//   - alu_op encoding follows the classic MIPS single-cycle design:
//       00 -> add (for lw, sw, addi)
//       01 -> subtract (for beq)
//       10 -> use funct field (for R-type)
//------------------------------------------------------------------------------

`timescale 1ns/1ps

module control (
    input  wire [5:0] opcode,
    output reg        reg_dst,
    output reg        alu_src,
    output reg        mem_to_reg,
    output reg        reg_write,
    output reg        mem_read,
    output reg        mem_write,
    output reg        branch,
    output reg  [1:0] alu_op
);

    // Opcode encodings (MIPS)
    localparam OPC_RTYPE = 6'b000000;
    localparam OPC_ADDI  = 6'b001000;
    localparam OPC_BEQ   = 6'b000100;
    localparam OPC_LW    = 6'b100011;
    localparam OPC_SW    = 6'b101011;

    always @(*) begin
        // Default: NOP / safe values
        reg_dst   = 1'b0;
        alu_src   = 1'b0;
        mem_to_reg= 1'b0;
        reg_write = 1'b0;
        mem_read  = 1'b0;
        mem_write = 1'b0;
        branch    = 1'b0;
        alu_op    = 2'b00;

        case (opcode)
            OPC_RTYPE: begin
                reg_dst   = 1'b1;
                alu_src   = 1'b0;
                mem_to_reg= 1'b0;
                reg_write = 1'b1;
                mem_read  = 1'b0;
                mem_write = 1'b0;
                branch    = 1'b0;
                alu_op    = 2'b10; // use funct
            end

            OPC_ADDI: begin
                reg_dst   = 1'b0;  // rt
                alu_src   = 1'b1;  // immediate
                mem_to_reg= 1'b0;  // ALU result
                reg_write = 1'b1;
                mem_read  = 1'b0;
                mem_write = 1'b0;
                branch    = 1'b0;
                alu_op    = 2'b00; // add
            end

            OPC_LW: begin
                reg_dst   = 1'b0;  // rt
                alu_src   = 1'b1;  // immediate
                mem_to_reg= 1'b1;  // memory
                reg_write = 1'b1;
                mem_read  = 1'b1;
                mem_write = 1'b0;
                branch    = 1'b0;
                alu_op    = 2'b00; // add (base + offset)
            end

            OPC_SW: begin
                reg_dst   = 1'b0;  // don't care
                alu_src   = 1'b1;  // immediate
                mem_to_reg= 1'b0;  // don't care
                reg_write = 1'b0;
                mem_read  = 1'b0;
                mem_write = 1'b1;
                branch    = 1'b0;
                alu_op    = 2'b00; // add (base + offset)
            end

            OPC_BEQ: begin
                reg_dst   = 1'b0;  // don't care
                alu_src   = 1'b0;  // register
                mem_to_reg= 1'b0;  // don't care
                reg_write = 1'b0;
                mem_read  = 1'b0;
                mem_write = 1'b0;
                branch    = 1'b1;
                alu_op    = 2'b01; // subtract for beq
            end

            default: begin
                // Treated as NOP
            end
        endcase
    end

endmodule















