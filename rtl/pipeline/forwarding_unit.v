//------------------------------------------------------------------------------
// forwarding_unit.v
//------------------------------------------------------------------------------
// Purpose:
//   Simple forwarding unit for 5-stage MIPS-like pipeline.
//
//   Handles EX hazards:
//     - Forward from EX/MEM and MEM/WB back to EX stage inputs.
//
// Interface:
//   Inputs:
//     - ex_rs, ex_rt          : source registers in EX stage
//     - mem_reg_write         : EX/MEM RegWrite
//     - mem_write_reg[4:0]    : EX/MEM destination register
//     - wb_reg_write          : MEM/WB RegWrite
//     - wb_write_reg[4:0]     : MEM/WB destination register
//   Outputs:
//     - forward_a[1:0]        :
//         00 -> use ID/EX register value
//         10 -> use EX/MEM forwarded value
//         01 -> use MEM/WB forwarded value
//     - forward_b[1:0]        : same encoding for second operand
//------------------------------------------------------------------------------

`timescale 1ns/1ps

module forwarding_unit (
    input  wire [4:0] ex_rs,
    input  wire [4:0] ex_rt,
    input  wire       mem_reg_write,
    input  wire [4:0] mem_write_reg,
    input  wire       wb_reg_write,
    input  wire [4:0] wb_write_reg,
    output reg  [1:0] forward_a,
    output reg  [1:0] forward_b
);

    always @(*) begin
        // Defaults: no forwarding
        forward_a = 2'b00;
        forward_b = 2'b00;

        // EX hazard A: from MEM stage
        if (mem_reg_write && (mem_write_reg != 5'd0) &&
            (mem_write_reg == ex_rs)) begin
            forward_a = 2'b10;
        end
        // EX hazard A: from WB stage
        else if (wb_reg_write && (wb_write_reg != 5'd0) &&
                 (wb_write_reg == ex_rs)) begin
            forward_a = 2'b01;
        end

        // EX hazard B: from MEM stage
        if (mem_reg_write && (mem_write_reg != 5'd0) &&
            (mem_write_reg == ex_rt)) begin
            forward_b = 2'b10;
        end
        // EX hazard B: from WB stage
        else if (wb_reg_write && (wb_write_reg != 5'd0) &&
                 (wb_write_reg == ex_rt)) begin
            forward_b = 2'b01;
        end
    end

endmodule















