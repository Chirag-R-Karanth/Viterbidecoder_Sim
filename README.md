# Viterbi decoder in MATLAB and Simulink

Hard-decision decoding for a rate-1/2 convolutional code with constraint
length 3 and octal generators `[7 5]`. The encoder starts at state zero and
appends two zero tail bits. The decoder scores received pairs by Hamming
distance, keeps one survivor for each of the four states, and traces back
from state zero. It returns the payload with the tail bits removed.

## MATLAB and Simulink

Run from the repository root in MATLAB:

```matlab
addpath('matlab')
test_viterbi
test_simulink
open_system('viterbi_frame_demo')
```

`test_viterbi` also runs in GNU Octave. It checks a known encoded vector,
all 256 eight-bit payloads, and every single-bit flip in each encoded frame.
The MATLAB functions accept binary row or column vectors. Encoded bits are
interleaved in `[7 5]` order, and decoded bits are returned as a logical column.

`test_simulink` requires MATLAB with Simulink and uses the MATLAB Function
block API. It calls `build_viterbi_model`, which writes
`matlab/viterbi_frame_demo.slx` from the versioned source. The model encodes a
16-bit payload, flips one coded bit with an XOR mask, and logs the decoded
payload. The smoke test checks that the logged bits match the source.
Change the Payload and Error Mask blocks to try other 16-bit frames.

## Verilog and OpenROAD

The matching Verilog core uses 16-bit payloads. Pulse `start` for one clock
while idle, then send 18 pairs using `pair_valid` and `pair_ready`, with the
generator-7 bit on `rx_pair[1]`. Send the payload least-significant bit first,
then the two encoded tail pairs. After 18 traceback cycles, `done` pulses for
one clock with the decoded bits in `payload`. Sample the result with `done`.
`rst` is synchronous and active high.

From the repository root, run the RTL testbench with Icarus Verilog:

```sh
iverilog -g2012 -s tb_viterbi_frame -o /tmp/viterbi_tb rtl/*.v
vvp /tmp/viterbi_tb
```

Use an installed OpenROAD Flow Scripts environment with its Nangate45 platform
to synthesize and route the Verilog. From the repository root, point
`ORFS_ROOT` at that installation:

```sh
make -C "$ORFS_ROOT/flow" DESIGN_CONFIG="$PWD/openroad/config.mk" route
```

The flow uses a 10 ns clock constraint. The Simulink demo and RTL implement the
same trellis and choose the lower-numbered predecessor when metrics tie.
