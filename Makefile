.PHONY : all
VCC = verilator
VFLAGS = -Wno-WIDTHEXPAND --top main --binary
SRC = src/ps2.sv

all : verilator

verilator :
	${VCC} ${SRC} ${VFLAGS}
test :
	./obj_dir/Vmain
clean :
	rm -rf obj_dir
