SRCS= ../src/pkg/vga_pkg.sv $(wildcard ../src/*.sv)
TOP_MODULE=vga_tb

HY220_SIMULATOR?=verilator
HY220_TOOLS_DIR?=..
include $(HY220_TOOLS_DIR)/common/Makefile.include

check:
	@./compare_ref.sh
