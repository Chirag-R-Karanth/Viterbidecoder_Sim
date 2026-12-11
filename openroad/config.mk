design_dir := $(dir $(abspath $(lastword $(MAKEFILE_LIST))))
export DESIGN_NICKNAME = viterbi_frame
export DESIGN_NAME = viterbi_frame
export PLATFORM = nangate45
export VERILOG_FILES = $(design_dir)/../rtl/viterbi_frame.v
export SDC_FILE = $(design_dir)/constraint.sdc
export CORE_UTILIZATION = 35
