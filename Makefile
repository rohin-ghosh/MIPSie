IVFLAGS = -g2012
TOP_SINGLE = sim/tb_singlecycle.v
TOP_PIPE   = sim/tb_pipeline.v
RTL_SRCS = \
	rtl/alu.v \
	rtl/regfile.v \
	rtl/control.v \
	rtl/alu_control.v \
	rtl/imem.v \
	rtl/dmem.v \
	rtl/cpu_singlecycle.v \
	rtl/pipeline/if_id.v \
	rtl/pipeline/id_ex.v \
	rtl/pipeline/ex_mem.v \
	rtl/pipeline/mem_wb.v \
	rtl/pipeline/hazard_unit.v \
	rtl/pipeline/forwarding_unit.v \
	rtl/cpu_pipeline.v

all: sim_single sim_pipe

sim_single: sim/out_single.vcd

sim_pipe: sim/out_pipe.vcd

sim/out_single.vcd: $(RTL_SRCS) $(TOP_SINGLE) programs/prog_basic.mem
	@mkdir -p sim
	iverilog $(IVFLAGS) -o sim/singlecycle.out $(RTL_SRCS) $(TOP_SINGLE)
	vvp sim/singlecycle.out

sim/out_pipe.vcd: $(RTL_SRCS) $(TOP_PIPE) programs/prog_basic.mem
	@mkdir -p sim
	iverilog $(IVFLAGS) -o sim/pipeline.out $(RTL_SRCS) $(TOP_PIPE)
	vvp sim/pipeline.out

wave_single: sim/out_single.vcd
	gtkwave sim/out_single.vcd &

wave_pipe: sim/out_pipe.vcd
	gtkwave sim/out_pipe.vcd &

clean:
	rm -rf sim/*.out sim/*.vcd

.PHONY: all sim_single sim_pipe wave_single wave_pipe clean


