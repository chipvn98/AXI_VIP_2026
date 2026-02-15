# QuestaSim/ModelSim Makefile for AXI UVM testbench

# Tools (override from CLI if needed, e.g. make VSIM=vsim)
VLIB ?= vlib
VMAP ?= vmap
VLOG ?= vlog
VSIM ?= vsim

# Top and source setup
TOP      ?= top
TB_FILE  ?= axi_tb_top.sv
WORK_LIB ?= work

# Runtime configuration
TEST      ?= axi_base_test
SEED      ?= 1
GUI       ?= 0
EXTRA_VLOG_FLAGS ?=
EXTRA_VSIM_FLAGS ?=

# Common flags
VLOG_FLAGS = -sv -timescale 1ns/1ps $(EXTRA_VLOG_FLAGS)
UVM_FLAGS  = +UVM_TESTNAME=$(TEST) +ntb_random_seed=$(SEED)

ifeq ($(GUI),1)
  VSIM_MODE =
else
  VSIM_MODE = -c
endif

.PHONY: all help setup compile run sim test regress clean clean-all

all: sim

help:
	@echo "AXI UVM TB - QuestaSim Makefile"
	@echo ""
	@echo "Targets:"
	@echo "  make setup                      # Create/map work library"
	@echo "  make compile                    # Compile testbench"
	@echo "  make run TEST=<testname>        # Run one test"
	@echo "  make sim TEST=<testname>        # Compile + run one test"
	@echo "  make regress                    # Run built-in regression set"
	@echo "  make clean                      # Remove transcripts/logs"
	@echo "  make clean-all                  # clean + remove work library"
	@echo ""
	@echo "Useful variables:"
	@echo "  TEST=axi_base_test|axi_write_test|axi_read_test|axi_fixed_test|axi_incr_test|axi_wrap_test"
	@echo "  SEED=<int>                      # Random seed (default: 1)"
	@echo "  GUI=0|1                         # 0: command-line, 1: GUI"
	@echo "  EXTRA_VLOG_FLAGS=\"...\"         # Extra compile flags"
	@echo "  EXTRA_VSIM_FLAGS=\"...\"         # Extra run flags"

setup:
	@if [ ! -d $(WORK_LIB) ]; then $(VLIB) $(WORK_LIB); fi
	@$(VMAP) $(WORK_LIB) $(WORK_LIB)

compile: setup
	$(VLOG) $(VLOG_FLAGS) $(TB_FILE)

run: test

test:
	$(VSIM) $(VSIM_MODE) -lib $(WORK_LIB) $(TOP) $(UVM_FLAGS) $(EXTRA_VSIM_FLAGS) -do "run -all; quit -f"

sim: compile test

regress: compile
	@set -e; \
	for t in axi_base_test axi_write_test axi_read_test axi_fixed_test axi_incr_test axi_wrap_test; do \
		echo "==> Running $$t (SEED=$(SEED))"; \
		$(VSIM) -c -lib $(WORK_LIB) $(TOP) +UVM_TESTNAME=$$t +ntb_random_seed=$(SEED) $(EXTRA_VSIM_FLAGS) -do "run -all; quit -f" | tee $${t}.log; \
	done

clean:
	rm -f transcript vsim.wlf modelsim.ini *.log

clean-all: clean
	rm -rf $(WORK_LIB)
