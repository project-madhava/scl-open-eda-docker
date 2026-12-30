# SCL Open-Source EDA Docker Toolchain (`0.8 µm CP8D` & `1.2 µm C1D`)

A lightweight, reproducible, **100% NDA-safe** Docker environment containing the complete open-source **analog + digital ASIC design toolchain** for the **eChipHub–SCL MPW Shuttle Programme** (SCL Mohali `0.8 µm CP8D` and `1.2 µm C1D` 5 V 2-metal CMOS technologies) — replacing the heavyweight multi-GB VirtualBox OVA VM image.

Works on **Linux**, **macOS (Apple Silicon via Rosetta 2 & Intel)**, and **Windows (Docker Desktop + WSL2)**, with both a **headless CLI** and a **browser-accessible GUI** (`http://localhost:6080/vnc.html`) for KLayout, Xschem, GTKWave, and OpenROAD GUI.

> **NDA & Redistribution Policy:** This repository and Docker image contain **strictly zero** proprietary SCL PDK files, models, standard cells, or design-rule decks. Every user downloads their own authorized PDK archive(s) from [verify.echiphub.in](https://verify.echiphub.in/) and drops them into the local `./pdks/` folder. Both `.gitignore` and `.dockerignore` strictly exclude `./pdks/` so proprietary PDKs are never committed to Git or baked into Docker images.

---

## Included Open-Source EDA Tools

| Category | Tool | Version | Purpose |
|---|---|---|---|
| **Digital Simulation** | Icarus Verilog (`iverilog` / `vvp`) | 11.0 | Pre-layout RTL & post-layout SDF gate-level simulation |
| **Waveforms** | GTKWave | 3.3.x | VCD waveform viewer |
| **RTL Synthesis** | Yosys | 0.9+ | Verilog synthesis & standard-cell mapping |
| **PnR / Timing / RCX** | OpenROAD + OpenLane | OpenROAD `2.0` / OpenLane `2023.09.07` | Floorplan, PDN, Placement, CTS, Routing, OpenRCX, OpenSTA (native — no Docker-in-Docker) |
| **Layout & Signoff** | KLayout | `0.30.7` | Layout editing, batch DEF→GDSII, Pad-Frame integration, DRC & LVS |
| **Analog Schematic** | Xschem | `3.4.8+` | Schematic capture & SPICE netlisting |
| **Circuit Simulator** | Ngspice | `45.2` | BSIM3v3.2 (HSPICE Level 49) analog simulation |
| **Analog PEX** | Magic | `8.3.720` | Post-layout R+C+CC parasitic extraction (`extresist`) |
| **Bonus LVS** | Netgen | `1.5.337` | Netlist comparison |
| **Browser Desktop** | TigerVNC + noVNC + Fluxbox | — | Zero-X11 GUI access from any web browser (`http://localhost:6080/vnc.html`) |

---

## Quick Start (3 Steps)

### Prerequisites
- **Docker Desktop** (macOS / Windows WSL2) or **Docker Engine + Compose plugin** (Linux)
  - Recommended Docker resources: **>= 6 GB RAM** (8 GB for large digital PnR runs) and **>= 5 GB free virtual disk space**
  - **Apple Silicon Macs (M1/M2/M3/M4):** In Docker Desktop → *Settings → General*, enable **"Use Rosetta for x86_64/amd64 emulation on Apple Silicon"** for fast native-like speed.

### Step 1 — Clone the Repository
```bash
git clone https://github.com/mnwsth/scl-open-eda-docker.git
cd scl-open-eda-docker
```

### Step 2 — Drop Your Downloaded SCL PDK Zip File(s) into `./pdks/`
1. Log into the official portal: **https://verify.echiphub.in/**
2. Download one or both official SCL PDK zip archives:
   - `SCL_0.8 µm PDK.zip` (0.8 µm `CP8D`)
   - `SCL 1.2 µm PDK.zip` (1.2 µm `C1D`)
3. Copy the `.zip` archive(s) **as-is (do not unzip)** into the **`./pdks/`** directory inside this repository:
   ```text
   scl-open-eda-docker/
   ├── pdks/
   │   ├── README.md
   │   ├── SCL_0.8 µm PDK.zip    <-- drop here (optional if using only 1.2 um)
   │   └── SCL 1.2 µm PDK.zip    <-- drop here (optional if using only 0.8 um)
   └── workspace/                <-- put your RTL / schematics / projects here
   ```
   Verify they are visible with:
   ```bash
   make check-pdks
   ```
   *(Already have your PDKs in another folder? You don't even have to copy them — pass `PDKS_DIR=/path/to/your/pdks` to `make` or `docker compose`!)*

### Step 3 — Build (or Pull) & Launch
```bash
# Build locally (~10-15 min once; zero PDKs are copied into the image)
make build

# Launch interactive shell + Browser GUI (http://localhost:6080/vnc.html)
make gui

# Or launch a lightweight headless CLI shell (no VNC)
make shell
```

#### What Happens Automatically on First Start?
The container's `entrypoint.sh` inspects `/pdks_zip` (mounted read-only from `./pdks/`), unpacks whichever SCL PDK zip(s) you provided into the persistent Docker volume `scl-pdk-data` (`/opt/scl_pdks`), and automatically configures:
- Both `scl_cp8d` (0.8 µm) and `scl_c1d` (1.2 µm) KLayout technologies side-by-side in `~/.klayout/tech/`
- Standard pad-frame & cell GDS libraries (`io_pad_cp8d.gds`, `std_cells_cp8d.gds`, `io_pad_c1d.gds`, `core_c1d.gds`) in `~/.klayout/libraries/`
- Unified `PDK_ROOT=/opt/scl_pdks/open_pdks` (analog + digital merged, with `ngspice`/`ngpsice` symlink and normalized LF `xschemrc`)
- Ngspice HSPICE BSIM3v3.2 (Level 49) compatibility (`/root/.spiceinit`)
- OpenLane `2023.09.07` ready natively at `/opt/OpenLane` (no Docker-in-Docker needed)

Subsequent startups take **< 1 second**. If you later add the second PDK zip or drop in a newer PDK release, the container detects the change automatically via a SHA-256 fingerprint and refreshes `/opt/scl_pdks` on next start.

---

## Using the Browser GUI (KLayout, Xschem, GTKWave, OpenROAD)

When started with `make gui` (or `GUI=1`), open any web browser to:
```
http://localhost:6080/vnc.html
```
Click **Connect** (no password required; VNC listens only inside the container and is proxied via noVNC). **Right-click anywhere on the desktop** to launch:
- **KLayout** (with SCL `CP8D` & `C1D` layer maps, DRC, and LVS pre-loaded)
- **Xschem — 0.8 µm CP8D** or **Xschem — 1.2 µm C1D**
- **GTKWave**
- **OpenROAD GUI**
- **Terminal**

---

## Verify Your Setup & Try the Starter Examples

### 1. Run the Full Automated Verification Suite
Inside the host terminal (or inside the container with `verify-toolchain`):
```bash
make verify
```
This automatically tests every installed tool, the browser GUI, and—for each PDK you dropped into `./pdks/`—runs **Ngspice BSIM49 analog simulation**, **Magic R+C+CC PEX**, **KLayout DRC & LVS**, and a **full digital RTL → Yosys → OpenROAD PnR/CTS/Route/RCX/STA → DEF2GDS → KLayout DRC/LVS** flow.

### 2. Try the Starter Examples (Inside Container)
```bash
# Starter Digital Example (4-bit counter: RTL sim -> Yosys synth -> Gate-level sim)
cd /workspace/examples/digital_counter
make all NODE=cp8d        # or NODE=c1d for 1.2 um

# Starter Analog Example (5V CMOS inverter transient sim in Ngspice 45.2)
cd /workspace/examples/analog_inverter
make sim NODE=cp8d        # or NODE=c1d for 1.2 um
```

---

## Built-in Helper Commands (Inside Container)

| Command | Description |
|---|---|
| `source scl-env cp8d` | Switch active environment (`PDK_ROOT`, `PDK`, `xschemrc`) to **SCL 0.8 µm (`CP8D`)** |
| `source scl-env c1d` | Switch active environment to **SCL 1.2 µm (`C1D`)** |
| `scl-pdk-setup` | Re-run PDK extraction and environment linking manually |
| `scl-openlane --node cp8d -design <dir> -tag RUN -interactive` | Run OpenLane 1.0 (`2023.09.07`) natively |
| `klayout -zz -r /usr/local/bin/scl-def2gds.py -rd node=cp8d -rd in_def=a.def -rd out_gds=a.gds` | Batch DEF → GDSII merge with physical standard-cell/pad GDS |
| `scl-drc <layout.gds> [top_cell] [report.txt] [--node cp8d\|c1d]` | Headless batch KLayout DRC with printed violation count summary |
| `scl-lvs <layout.gds> <schematic.cdl> [top_cell] [out.lvsdb] [--node cp8d\|c1d]` | Headless batch KLayout LVS |
| `scl-pex <layout.gds> <top_cell> [out_dir] [--node cp8d\|c1d]` | Headless batch Magic R+C+CC parasitic extraction |
| `verify-toolchain` | End-to-end smoke test suite across all installed tools & PDKs |

---

## Using a Pre-Built Image (Skip the 15-Minute Compile)

If a pre-built image is published to GitHub Container Registry (GHCR) via the included [`.github/workflows/docker-publish.yml`](.github/workflows/docker-publish.yml) workflow, students can skip `make build` entirely:

```bash
SCL_EDA_IMAGE=ghcr.io/mnwsth/scl-open-eda-docker:latest make gui
```

---

## Customizing Paths & Common Troubleshooting

- **Keep PDKs or projects outside this repo:**
  ```bash
  PDKS_DIR=/path/to/my_pdks WORKSPACE_DIR=/path/to/my_chip make gui
  ```
- **Force a clean PDK re-extraction** (e.g., after replacing a corrupted zip):
  ```bash
  make reinit-pdk
  ```
- **Port 6080 already in use:**
  ```bash
  NOVNC_PORT=6081 make gui
  ```
- **Out-of-Memory (`exit 137`) during OpenROAD routing on macOS/Windows:** Increase Docker Desktop's memory limit to **8 GB** (*Settings → Resources → Memory*) and avoid running multiple heavy PnR containers simultaneously.
- **No PDKs yet?** You can still run `make shell` or `make gui` immediately to write Verilog, simulate with `iverilog`/`gtkwave`, and explore the tools; drop the PDK zip(s) into `./pdks/` whenever your portal access is approved.

---

## License

All scripts, Dockerfiles, and starter examples in this repository are released under the **Apache License 2.0** (see [`LICENSE`](LICENSE)). Individual upstream EDA tools retain their respective open-source licenses. SCL PDKs are **not** included and remain governed by the official eChipHub–SCL license/NDA.
