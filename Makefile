UVM_HOME  ?= $(HOME)/tools/uvm-verilator/src
VERILATOR ?= $(shell if [ -x "$(HOME)/tools/oss-cad-suite/bin/verilator" ]; then echo "$(HOME)/tools/oss-cad-suite/bin/verilator"; else echo "verilator"; fi)
TOP       ?= tb_top
VCD       ?= adder.vcd

VERILATOR_FLAGS = \
	--binary \
	-j $(shell nproc) \
	--trace \
	--timing \
	-Wno-fatal \
	+incdir+$(UVM_HOME) \
	+define+UVM_NO_DPI \
	--top-module $(TOP)

SRCS = \
	$(UVM_HOME)/uvm_pkg.sv \
	rtl/adder.sv \
	tb/adder_if.sv \
	tb/adder_pkg.sv \
	tb/tb_top.sv

.PHONY: all compile run wave clean

all: run

compile:
	$(VERILATOR) $(VERILATOR_FLAGS) $(SRCS)

run: compile
	./obj_dir/V$(TOP) +UVM_TESTNAME=adder_test

wave:
	surfer $(VCD)

clean:
	rm -rf obj_dir $(VCD)
