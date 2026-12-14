
set -e
cd "$(dirname "$0")"

TB=${1:-Test_Pipeline}
STOP=${2:-2000ns}
OUT=sim_out
mkdir -p "$OUT"

# Pipeline.vhd is compiled last because it instantiates the other entities,
# and GHDL needs them analysed first.
SOURCES="$(ls src/*.vhd | grep -v '/Pipeline\.vhd$') src/Pipeline.vhd"

ghdl -a --std=08 --workdir="$OUT" $SOURCES "sim/$TB.vhd"
ghdl --elab-run --std=08 --workdir="$OUT" "$TB" --stop-time="$STOP" --wave="$OUT/$TB.ghw"

echo
echo "Done. Waveform: $OUT/$TB.ghw"
