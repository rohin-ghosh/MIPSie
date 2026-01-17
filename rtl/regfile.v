//------------------------------------------------------------------------------
// regfile.v
//------------------------------------------------------------------------------
// Purpose:
//   32 x 32-bit register file for MIPS-like core.
//
// Interface:
//   Inputs:
//     - clk          : clock
//     - we           : write enable (active high)
//     - waddr[4:0]   : write address
//     - wdata[31:0]  : write data
//     - raddr1[4:0]  : read address port 1
//     - raddr2[4:0]  : read address port 2
//   Outputs:
//     - rdata1[31:0] : read data port 1
//     - rdata2[31:0] : read data port 2
//
// Assumptions:
//   - Synchronous write, asynchronous read.
//   - Register 0 is hard-wired to 0 (writes to $0 are ignored).
//------------------------------------------------------------------------------

`timescale 1ns/1ps

module regfile (
    input  wire        clk,
    input  wire        we,
    input  wire [4:0]  waddr,
    input  wire [31:0] wdata,
    input  wire [4:0]  raddr1,
    input  wire [4:0]  raddr2,
    output wire [31:0] rdata1,
    output wire [31:0] rdata2
);

    reg [31:0] regs[0:31];

    integer i;
    initial begin
        for (i = 0; i < 32; i = i + 1) begin
            regs[i] = 32'd0;
        end
    end

    // Synchronous write, ignore writes to $0
    always @(posedge clk) begin
        if (we && (waddr != 5'd0)) begin
            regs[waddr] <= wdata;
        end
    end

    // Asynchronous reads, $0 always reads as 0
    assign rdata1 = (raddr1 == 5'd0) ? 32'd0 : regs[raddr1];
    assign rdata2 = (raddr2 == 5'd0) ? 32'd0 : regs[raddr2];

endmodule















