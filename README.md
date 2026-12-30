# SCL Open-Source EDA Docker Toolchain (`0.8 µm CP8D` & `1.2 µm C1D`)

A lightweight, ready-to-run **open-source chip-design (EDA) environment** for students and researchers participating in the **eChipHub–SCL MPW Shuttle Programme** (SCL Mohali `0.8 µm CP8D` and `1.2 µm C1D` 5 V CMOS processes).

Instead of downloading and running a heavyweight **25+ GB VirtualBox VM image**, this Docker setup gives you the exact same complete **analog + digital ASIC toolchain** (~1.4 GB container) on **Windows 10/11**, **macOS**, and **Linux** — including a graphical desktop right inside Chrome/Edge for **KLayout**, **Xschem**, **GTKWave**, and **OpenROAD GUI**.

> **Important NDA Notice:** This repository contains **zero** proprietary SCL PDK files, transistor models, standard cells, or design-rule decks. You download your own authorized PDK `.zip` file(s) from [verify.echiphub.in](https://verify.echiphub.in/) and drop them into the local `pdks\` folder. The container unpacks and configures them automatically on your machine.

---

## New to Docker? Read This 1-Minute Explanation First!

You do **not** need to know Linux or Docker internals to use this setup. Think of it like this:

- **What is Docker?** A lightweight, pre-installed Linux EDA lab computer running safely inside a box on your laptop. All 10 EDA tools are already installed and wired together inside it.
- **Where do my files live? Do I lose my work when I close Docker?**
  **No!** Two normal folders on your laptop are **live-linked** (shared in real time) with folders inside the container:

```text
  YOUR WINDOWS LAPTOP (File Explorer)               INSIDE THE DOCKER CONTAINER (Linux)
  ===================================               ===================================

  C:\scl-eda\pdks\                                  /pdks_zip  (read-only)
   ├── SCL_0.8 µm PDK.zip   ───── auto-unpacked ──▶  [Hidden fast cache: /opt/scl_pdks]
   └── SCL 1.2 µm PDK.zip        on first start      (You never edit this; stays cached!)

  C:\scl-eda\workspace\                             /workspace  (read & write)
   ├── examples\            ◀════ LIVE SYNCED ════▶  /workspace/examples/
   └── my_chip\             ◀════ LIVE SYNCED ════▶  /workspace/my_chip/
```

**Three Golden Rules to Remember:**
1. **Drop your downloaded SCL PDK `.zip` file(s) into `pdks\` on your PC** — do **not** unzip them yourself.
2. **Always put and save your own Verilog, schematics, layouts, and testbenches inside `workspace\` (shown as `/workspace` inside the container).** Any file you save in `/workspace` immediately appears in Windows File Explorer under `C:\scl-eda\workspace\` and **stays safe forever**, even after closing Docker.
3. **Never save important files outside `/workspace`** (e.g., `/tmp` or `/root` inside the container), because folders outside `/workspace` reset to a clean state when the container closes.

---

## Included Open-Source EDA Tools

| Flow | Tool | Version | What It Does |
|---|---|---|---|
| **Digital Simulation** | Icarus Verilog (`iverilog` / `vvp`) | 11.0 | Simulates Verilog RTL and post-layout netlists |
| **Waveform Viewer** | GTKWave | 3.3.x | Plots signal waveforms (`.vcd` files) |
| **RTL Synthesis** | Yosys | 0.9+ | Converts Verilog RTL into SCL standard-cell gates |
| **Place & Route / Timing** | OpenROAD + OpenLane | OpenROAD `2.0` / OpenLane `2023.09.07` | Floorplan, power grid, placement, clock tree, routing, OpenRCX, OpenSTA |
| **Layout, DRC & LVS** | KLayout | `0.30.7` | Full-chip GDSII viewing/editing, DEF→GDS, pad frames, DRC & LVS |
| **Analog Schematic** | Xschem | `3.4.8+` | Draws analog/mixed-signal schematics and exports SPICE netlists |
| **Circuit Simulation** | Ngspice | `45.2` | Simulates analog circuits using SCL BSIM3v3.2 (Level 49) models |
| **Analog Extraction** | Magic | `8.3.720` | Extracts layout parasitics (R + C + CC) for post-layout analog sim |
| **Netlist Compare** | Netgen | `1.5.337` | Bonus LVS comparison tool |
| **Browser Desktop** | TigerVNC + noVNC | — | Lets you open KLayout, Xschem, GTKWave in Chrome/Edge at `http://localhost:6080/vnc.html` |

---

## Step-by-Step Setup Guide for Windows 10 / 11

### Step 1: Install Docker Desktop on Windows (One-Time)
1. Download and install **Docker Desktop for Windows** from [docker.com/products/docker-desktop](https://www.docker.com/products/docker-desktop/).
2. During installation, keep **"Use WSL 2 instead of Hyper-V"** checked, and restart your PC if prompted.
3. Open **Docker Desktop** from the Windows Start Menu and wait until the bottom-left indicator turns green and says **"Engine running"**.
   - *Tip:* Make sure you have at least **6 GB RAM** (8 GB recommended for larger chips) and **5 GB free disk space**. If WSL 2 asks for a kernel update, open **PowerShell** and run `wsl --update`.

### Step 2: Download This Repository to a Simple Folder (e.g. `C:\scl-eda`)
> **Avoid OneDrive folders** (like `C:\Users\...\OneDrive\Desktop`) and avoid folder names with spaces — use a short local path like **`C:\scl-eda`**.

- **Option A — No Git needed (easiest):**
  1. On this GitHub page, click the green **`<> Code`** button → **Download ZIP**.
  2. Extract the ZIP into `C:\scl-eda\` so that `Dockerfile`, `start-gui.bat`, `pdks\`, and `workspace\` are directly inside `C:\scl-eda\`.
- **Option B — Using Git (PowerShell):**
  ```powershell
  cd C:\
  git clone https://github.com/Project-Madhava/scl-open-eda-docker.git scl-eda
  cd C:\scl-eda
  ```

### Step 3: Download & Drop Your SCL PDK `.zip` File(s) into `pdks\`
1. Log into the official eChipHub–SCL portal: **https://verify.echiphub.in/**
2. Download whichever PDK archive(s) you need:
   - **0.8 µm (`CP8D`):** `SCL_0.8 µm PDK.zip`
   - **1.2 µm (`C1D`):** `SCL 1.2 µm PDK.zip`
3. Open **`C:\scl-eda\pdks\`** in Windows File Explorer and **drag-and-drop the `.zip` file(s) directly inside it**:

```text
C:\scl-eda\
├── pdks\
│   ├── README.md
│   ├── SCL_0.8 µm PDK.zip     <-- drop here (leave zipped!)
│   └── SCL 1.2 µm PDK.zip     <-- drop here (leave zipped!)
├── workspace\                 <-- put all your chip projects here
├── start-gui.bat              <-- double-click to launch GUI + terminal
├── start-cli.bat              <-- double-click for CLI terminal only
├── verify-setup.bat           <-- double-click to test everything
├── docker-compose.yml
└── Dockerfile
```

- **Do NOT unzip the PDK files yourself!** Leave them as `.zip` archives.
- You can drop **only one** PDK (just `0.8 µm` or just `1.2 µm`) or **both**. If you add the second PDK later, the container detects it automatically on the next startup.
- Even if Windows added `(1)` to the filename when downloading, the container inspects the zip contents and still recognizes it.

### Step 4: Build the Container Image (One-Time)
Open **PowerShell** (or **Windows Terminal**), navigate to your folder, and run:
```powershell
cd C:\scl-eda
docker compose build
```
- This downloads and compiles the open-source EDA tools once (**~10–15 minutes** on a typical x86_64 Windows laptop).
- **Zero** PDK files are copied into the Docker image (`.dockerignore` blocks `pdks\`).
- *(If a pre-built image is published to GitHub Container Registry, you can skip `docker compose build` — see [Using a Pre-Built Image](#using-a-pre-built-image-optional) below.)*

### Step 5: Launch the Toolchain & Open the Graphical Desktop!
Make sure **Docker Desktop** is open, then either:
- **Double-click `start-gui.bat`** in File Explorer (`C:\scl-eda\start-gui.bat`), **OR**
- Run in PowerShell:
  ```powershell
  cd C:\scl-eda
  docker compose run --rm --service-ports scl-eda
  ```

**What you will see on the very first run (~30–60 seconds):**
```text
[scl-eda] Detected 2 PDK archive(s) in /pdks_zip — running automatic PDK setup...
[scl-pdk-setup] Installing SCL 0.8 um (CP8D) from: SCL_0.8 µm PDK.zip
[scl-pdk-setup] Installing SCL 1.2 um (C1D) from: SCL 1.2 µm PDK.zip
[scl-pdk-setup] Done! Use 'source scl-env cp8d' (0.8um) or 'source scl-env c1d' (1.2um).
========================================================================
 Browser GUI (noVNC) ready at: http://localhost:6080/vnc.html
 Right-click desktop -> launch KLayout, Xschem, GTKWave, OpenROAD GUI
========================================================================
root@...:/workspace#
```
*(Every time you start it after the first run, the PDKs are already cached and startup takes **less than 1 second**!)*

**Open the Graphical Desktop:**
1. Open Chrome or Edge on Windows and go to: **`http://localhost:6080/vnc.html`**
2. Click the blue **Connect** button (no password needed).
3. **Right-click anywhere on the dark desktop** to open **KLayout**, **Xschem (0.8 µm or 1.2 µm)**, **GTKWave**, **OpenROAD GUI**, or a **Terminal**.

When you are finished working, simply type **`exit`** in the terminal window. Your design files in `C:\scl-eda\workspace\` remain safely saved on your Windows PC.

---

## Your First 10 Minutes: Try the Included Starter Examples

Once you see the `root@...:/workspace#` prompt inside the container (or open a Terminal from the browser GUI), try these three built-in tests:

### 1. Run the Starter Digital Counter Example (Verilog → Yosys → Gate-Level Sim)
```bash
cd /workspace/examples/digital_counter
make all NODE=cp8d     # For SCL 0.8 um (use NODE=c1d for 1.2 um)
```
You should see `[PASS] tb_cnt4 passed` for both RTL simulation and post-synthesis gate-level simulation using real SCL standard cells!
- Look back in Windows File Explorer at **`C:\scl-eda\workspace\examples\digital_counter\build\`** — you will immediately see the synthesized Verilog netlist (`cnt4_cp8d_syn.v`) and waveform (`cnt4.vcd`) right on your Windows PC!
- Want to view the waveform? In the browser GUI (`http://localhost:6080/vnc.html`), right-click → **GTKWave** (or type `gtkwave build/cnt4.vcd &` in the GUI terminal).

### 2. Run the Starter Analog CMOS Inverter Example (Ngspice 45.2 + SCL BSIM49)
```bash
cd /workspace/examples/analog_inverter
make sim NODE=cp8d     # For SCL 0.8 um (use NODE=c1d for 1.2 um)
```
You should see `vout_high` (~5.0 V), `vout_low` (~0 V), and `[PASS] Analog CMOS inverter Ngspice simulation succeeded!`.

### 3. Run the Full End-to-End Self-Test
Double-click **`verify-setup.bat`** on Windows, or run `verify-toolchain` inside the container. It automatically verifies every EDA tool, the browser GUI, analog Ngspice + Magic PEX + KLayout DRC/LVS, and a complete digital RTL-to-GDS-to-DRC/LVS flow for each PDK you installed.

---

## Everyday Command Cheat Sheet (Inside the Container)

| What You Want to Do | Command Inside Container |
|---|---|
| Switch to **SCL 0.8 µm (`CP8D`)** | `source scl-env cp8d` |
| Switch to **SCL 1.2 µm (`C1D`)** | `source scl-env c1d` |
| Open KLayout GUI (with SCL layers & DRC/LVS) | `klayout -e &` *(in browser GUI)* |
| Open Xschem GUI (for active node) | `xschem &` *(in browser GUI)* |
| Run OpenLane 1.0 (`2023.09.07`) | `scl-openlane --node cp8d -design /workspace/my_proj -tag RUN -interactive` |
| Convert routed DEF → GDSII | `klayout -zz -r /usr/local/bin/scl-def2gds.py -rd node=cp8d -rd in_def=a.def -rd out_gds=a.gds` |
| Run headless batch **DRC** + summary | `scl-drc my_chip.gds my_top report_drc.txt --node cp8d` |
| Run headless batch **LVS** | `scl-lvs my_chip.gds my_chip.cdl my_top my_chip.lvsdb --node cp8d` |
| Run headless Magic **PEX** (R+C+CC) | `scl-pex my_layout.gds my_cell out_dir --node cp8d` |
| Re-run PDK extraction manually | `scl-pdk-setup` |
| Exit container safely | `exit` |

---

## Setup on macOS and Linux

<details>
<summary><strong>Click to expand macOS (Apple Silicon & Intel) and Linux instructions</strong></summary>

1. **Install Docker:**
   - **macOS:** Install [Docker Desktop for Mac](https://www.docker.com/products/docker-desktop/). On **Apple Silicon (M1/M2/M3/M4)**, open *Settings → General* and check **"Use Rosetta for x86_64/amd64 emulation on Apple Silicon"** for much faster runs. Allocate **>= 6–8 GB RAM** under *Settings → Resources*.
   - **Linux:** Install Docker Engine + the `docker compose` plugin (`sudo apt install docker.io docker-compose-v2`) and add your user to the `docker` group (`sudo usermod -aG docker $USER`, then log out and back in).
2. **Clone & drop your PDK `.zip` file(s) into `./pdks/`:**
   ```bash
   git clone https://github.com/Project-Madhava/scl-open-eda-docker.git
   cd scl-open-eda-docker
   # Copy SCL_0.8 µm PDK.zip and/or SCL 1.2 µm PDK.zip into ./pdks/
   make check-pdks
   ```
3. **Build & launch:**
   ```bash
   make build    # Build once (zero PDK files included)
   make gui      # Launch shell + browser GUI at http://localhost:6080/vnc.html
   make shell    # Launch headless CLI shell only (GUI=0)
   make verify   # Run full end-to-end verification suite
   ```
4. **Custom paths (optional):**
   ```bash
   PDKS_DIR=/path/to/my_pdks WORKSPACE_DIR=/path/to/my_designs make gui
   ```

</details>

---

## Using a Pre-Built Image (Optional)

Once a pre-built `linux/amd64` image is published to GitHub Container Registry (using [`.github/workflows/docker-publish.yml`](.github/workflows/docker-publish.yml)), students do **not** need to run `docker compose build` at all — they can pull and run in under 2 minutes:

```powershell
# Windows PowerShell
$env:SCL_EDA_IMAGE = "ghcr.io/project-madhava/scl-open-eda-docker:latest"
docker compose run --rm --service-ports scl-eda
```
```bash
# macOS / Linux
SCL_EDA_IMAGE=ghcr.io/project-madhava/scl-open-eda-docker:latest make gui
```

---

## Common Issues & Fixes (Especially on Windows)

| Problem | Cause & Easy Fix |
|---|---|
| **`Docker Desktop is not running` / `cannot connect to the docker daemon`** | Open **Docker Desktop** from the Start Menu and wait until the bottom-left says **"Engine running"**. |
| **WSL 2 error / virtualization disabled on Windows** | Open PowerShell as Administrator, run `wsl --install` and reboot. If it still mentions virtualization, restart your PC into BIOS/UEFI and enable **Intel VT-x** or **AMD-V / SVM**. |
| **Slow file access or weird errors inside OneDrive** | Never place `scl-eda` inside OneDrive (`OneDrive\Desktop` or `OneDrive\Documents`). Move it to `C:\scl-eda\`. |
| **I only downloaded the `0.8 µm` (or only `1.2 µm`) PDK** | Works automatically! Drop whichever `.zip` you have into `pdks\`. If you drop the other `.zip` later, the container automatically detects it and installs it on your next start. |
| **Container says "No SCL PDK archives detected yet"** | Check that the `.zip` file is directly inside `C:\scl-eda\pdks\` (not inside a nested subfolder and not unzipped). |
| **OpenROAD exits with code `137` (Out of Memory)** | Large Place-and-Route jobs need ~6–8 GB RAM. On Windows WSL 2, create/edit `C:\Users\<YourName>\.wslconfig` with:<br>`[wsl2]`<br>`memory=8GB`<br>then run `wsl --shutdown` in PowerShell and restart Docker Desktop. |
| **Port `6080` is already in use** | Run with a different port: in PowerShell `$env:NOVNC_PORT="6081"; docker compose run --rm --service-ports scl-eda`, then open `http://localhost:6081/vnc.html`. |
| **Need to force a fresh PDK re-extraction** | In PowerShell: `$env:FORCE_PDK_SETUP="1"; docker compose run --rm scl-eda bash -c "source scl-env"` (or `make reinit-pdk` on macOS/Linux). |
| **Want to remove the cached PDK volume completely** | Run `docker compose down -v` (does **not** touch your files in `pdks\` or `workspace\`). |

---

## NDA, Licensing & Privacy

- All Dockerfiles, helper scripts, and starter examples in this repository are licensed under the **Apache License 2.0** ([`LICENSE`](LICENSE)).
- Upstream open-source EDA tools (Icarus Verilog, GTKWave, Yosys, OpenROAD, OpenLane, KLayout, Xschem, Ngspice, Magic, Netgen) remain subject to their respective open-source licenses.
- **No SCL PDK files are included or redistributed here.** Both `.gitignore` and `.dockerignore` block `pdks/` and all `.zip`/`.gds`/`.cdl`/`.lef`/`.lib` files so proprietary foundry files are never accidentally committed or baked into Docker images. Each user must obtain PDKs directly from [verify.echiphub.in](https://verify.echiphub.in/) under SCL's terms.
