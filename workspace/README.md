# Workspace Directory

Everything inside this folder is mounted into the container at `/workspace`. Put your own Verilog RTL, Xschem schematics, testbenches, and design folders here.

## Included Starter Examples

Run these **inside the container** (e.g., after `make shell` or `make gui`) once you have dropped at least one SCL PDK zip archive into `./pdks/`:

1. **`examples/digital_counter/`** — Minimal 4-bit synchronous counter (`cnt4.v`) with Icarus Verilog RTL simulation, Yosys synthesis to SCL `CP8D` (0.8 µm) or `C1D` (1.2 µm), and waveform dump.
   ```bash
   cd /workspace/examples/digital_counter
   make sim              # Pure open-source RTL sim (works even without PDKs!)
   make synth NODE=cp8d  # Synthesize to SCL 0.8 um (or NODE=c1d for 1.2 um)
   ```

2. **`examples/analog_inverter/`** — Minimal 5 V CMOS inverter transient & DC sweep template running on **Ngspice 45.2** with the user-mounted SCL BSIM3v3.2 (Level 49) models.
   ```bash
   cd /workspace/examples/analog_inverter
   make sim NODE=cp8d    # Run transient + DC transfer curve on 0.8 um (or NODE=c1d)
   ```
