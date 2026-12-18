#!/bin/bash
# GHDL -> Yosys -> nextpnr-xilinx. Needs ghdl, yosys and openXC7.
# Run from anywhere; paths are resolved relative to the repository root.
set -e -o pipefail
cd "$(dirname "$0")/.."
PNR=${OPENXC7:-../openxc7}/bin/nextpnr-xilinx
[ -x "$PNR" ] || { echo "nextpnr-xilinx not found at $PNR (set OPENXC7=/path/to/openxc7)"; exit 1; }
S=src
B=synth/build
mkdir -p "$B"
ghdl -a --std=08 --workdir="$B" $S/ALU.vhd $S/Data_memory.vhd \
  $S/Instruction_memory.vhd $S/Register_bank.vhd $S/Pipeline.vhd
ghdl --synth --std=08 --workdir="$B" --out=verilog Pipeline > "$B/net.v"
yosys -q -p "read_verilog $B/net.v synth/top.v; synth_xilinx -family xc7 -flatten -top top; rename -wire -suffix _reg t:FD*; rename -wire -suffix _lut t:LUT*; write_json $B/top.json"
"$PNR" --device xc7a35tcpg236-1 -o xdc=synth/top.xdc -o fasm="$B/top.fasm" \
  --json "$B/top.json" --report "$B/report.json" > "$B/pnr.log" 2>&1 || { tail -20 "$B/pnr.log"; exit 1; }
grep -i "max frequency" "$B/pnr.log" | tail -1
