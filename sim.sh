
set -e
cd "$(dirname "$0")"

TB=${1:-Test_Pipeline}
STOP=${2:-2000ns}
SRC=TP/TP.srcs
OUT=sim_out
mkdir -p "$OUT"

# Design sources, skipping two files that are not part of the Vivado project:
# Register_bank.vhd (old copy of the same entity as Register_bank1.vhd) and
# Memory_bank.vhd (empty stub). Pipeline.vhd is compiled last because it
# instantiates the other entities, and GHDL needs them analysed first.
SOURCES=$(ls $SRC/sources_1/new/*.vhd | grep -v -E '/(Memory_bank|Pipeline)\.vhd$')
SOURCES="$SOURCES $SRC/sources_1/new/Pipeline.vhd"

ghdl -a --std=08 --workdir="$OUT" $SOURCES "$SRC/sim_1/new/$TB.vhd"
ghdl --elab-run --std=08 --workdir="$OUT" "$TB" --stop-time="$STOP" --wave="$OUT/$TB.ghw"

echo
echo "Done. Waveform: $OUT/$TB.ghw"
