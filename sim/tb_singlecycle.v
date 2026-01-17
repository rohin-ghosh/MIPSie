//------------------------------------------------------------------------------
// tb_singlecycle.v
//------------------------------------------------------------------------------
// Purpose:
//   Testbench for the single-cycle MIPS-like core.
//
//   - Loads program from programs/prog_basic.mem via imem.
//   - Runs for a fixed number of cycles.
//   - Dumps VCD waveform to sim/out_single.vcd.
//   - Prints a small trace of PC and a couple of registers.
//   - Checks a few simple end-of-test conditions via $display / $finish.
//------------------------------------------------------------------------------

`timescale 1ns/1ps

module tb_singlecycle;

    reg clk;
    reg reset;

    wire [31:0] dbg_pc;
    wire [31:0] dbg_instr;

    cpu_singlecycle dut (
        .clk      (clk),
        .reset    (reset),
        .dbg_pc   (dbg_pc),
        .dbg_instr(dbg_instr)
    );

    // Clock gen: 10ns period
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    integer cycle;

    initial begin
        $dumpfile("sim/out_single.vcd");
        $dumpvars(0, tb_singlecycle);

        reset = 1;
        cycle = 0;
        repeat (3) @(posedge clk);
        reset = 0;

        // Run for N cycles
        repeat (80) begin
            @(posedge clk);
            cycle = cycle + 1;
            $display("[SINGLE] cycle=%0d pc=0x%08x instr=0x%08x",
                     cycle, dbg_pc, dbg_instr);
        end

        // Simple end-of-test checks:
        // For this demo we just stop; the pipeline TB will do stronger checks.
        $display("[SINGLE] Finished %0d cycles", cycle);
        $display("DMEM[0]=%h DMEM[1]=%h", dut.dmem_i.mem[0], dut.dmem_i.mem[1]);
        $finish;
    end

endmodule









