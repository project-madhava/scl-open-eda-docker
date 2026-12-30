# Your Design Workspace (`workspace/` ↔ `/workspace`)

This folder on your laptop is **live-shared** with `/workspace` inside the Docker container:

- Any Verilog file, schematic, or testbench you put in this `workspace` folder on Windows/macOS/Linux immediately shows up inside `/workspace` in the container.
- Any layout (`.gds`), waveform (`.vcd`), or report you save inside `/workspace` in KLayout, Xschem, or the container terminal immediately appears right here in your normal File Explorer / Finder.
- **Your files here are permanent** — closing or restarting Docker will **never** delete anything inside `workspace/`.

> **Important Tip:** Always save your work inside `/workspace` (not `/root` or `/tmp` inside the container), because files saved outside `/workspace` are wiped when the container exits.

## Included Starter Examples (Run Inside the Container)

1. **`examples/digital_counter/`** — Minimal 4-bit counter (`cnt4.v`): RTL simulation, Yosys synthesis to SCL standard cells, and post-synthesis gate-level simulation.
   ```bash
   cd /workspace/examples/digital_counter
   make sim                  # Pure RTL sim (works even before adding PDKs!)
   make all NODE=cp8d        # Full RTL -> Yosys -> Gate-Level Sim on 0.8 um (or NODE=c1d)
   ```

2. **`examples/analog_inverter/`** — Minimal 5 V CMOS inverter transient simulation on Ngspice 45.2 using your mounted SCL BSIM3v3.2 models.
   ```bash
   cd /workspace/examples/analog_inverter
   make sim NODE=cp8d        # 0.8 um CP8D (or NODE=c1d for 1.2 um C1D)
   ```
