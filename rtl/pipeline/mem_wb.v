//------------------------------------------------------------------------------
// mem_wb.v
//------------------------------------------------------------------------------
// Purpose:
//   MEM/WB pipeline register.
//
//   Carries memory read data / ALU result and write-back control to WB stage.
//------------------------------------------------------------------------------

`timescale 1ns/1ps

module mem_wb (
    input  wire        clk,
    input  wire        reset,

    // Control from MEM
    input  wire        mem_mem_to_reg,
    input  wire        mem_reg_write,

    // Data from MEM
    input  wire [31:0] mem_read_data,
    input  wire [31:0] mem_alu_result,
    input  wire [4:0]  mem_write_reg,

    // Latched control to WB
    output reg         wb_mem_to_reg,
    output reg         wb_reg_write,

    // Latched data to WB
    output reg  [31:0] wb_read_data,
    output reg  [31:0] wb_alu_result,
    output reg  [4:0]  wb_write_reg
);

    always @(posedge clk) begin
        if (reset) begin
            wb_mem_to_reg <= 1'b0;
            wb_reg_write  <= 1'b0;
            wb_read_data  <= 32'd0;
            wb_alu_result <= 32'd0;
            wb_write_reg  <= 5'd0;
        end else begin
            wb_mem_to_reg <= mem_mem_to_reg;
            wb_reg_write  <= mem_reg_write;
            wb_read_data  <= mem_read_data;
            wb_alu_result <= mem_alu_result;
            wb_write_reg  <= mem_write_reg;
        end
    end

endmodule















