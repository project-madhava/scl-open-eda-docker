#!/usr/bin/env python3
"""
scl-def2gds.py - Headless KLayout DEF -> GDSII converter for SCL 0.8um & 1.2um.

Run via KLayout batch mode:
    klayout -zz -r /usr/local/bin/scl-def2gds.py \
        -rd node=cp8d \
        -rd in_def=/path/to/design_rt.def \
        -rd out_gds=/path/to/design.gds
"""
import os
import sys
import pya


def get_var(name, default=""):
    return globals().get(name, default)


def die(msg):
    sys.stderr.write(f"ERROR: {msg}\n")
    sys.exit(1)


pdk_root = os.environ.get("PDK_ROOT", "/opt/scl_pdks/open_pdks")
node = get_var("node", os.environ.get("SCL_NODE", "cp8d")).lower()
in_def = get_var("in_def", "")

if not in_def or not os.path.isfile(in_def):
    die(f"DEF file not found: '{in_def}' (pass -rd in_def=/path/to/design.def)")

if node in ("cp8d", "0.8", "0.8um", "scl_cp8d"):
    pdk = f"{pdk_root}/scl_cp8d"
    tech_lef = f"{pdk}/libs.tech/openlane/digital_cp8d/lef/tech_cp8d.lef"
    cell_lefs = [
        f"{pdk}/libs.ref/digital_cp8d/lef/core_cp8d.lef",
        f"{pdk}/libs.ref/digital_cp8d/lef/corner_cp8d.lef",
        f"{pdk}/libs.ref/digital_cp8d/lef/pads_cp8d.lef",
    ]
    macro_gds = [
        f"{pdk}/libs.ref/digital_cp8d/gds/std_cells_cp8d.gds",
        f"{pdk}/libs.ref/digital_cp8d/gds/pads_cp8d.gds",
        f"{pdk}/libs.ref/digital_cp8d/gds/CORNER.gds",
    ]
    layer_map = f"{pdk}/libs.tech/klayout/tech/scl_cp8d.map"
elif node in ("c1d", "1.2", "1.2um", "scl_c1d", "sclc1d"):
    pdk = f"{pdk_root}/scl_c1d"
    tech_lef = f"{pdk}/libs.ref/digital_c1d/lef/tech_c1d.lef"
    cell_lefs = [
        f"{pdk}/libs.ref/digital_c1d/lef/core_c1d.lef",
        f"{pdk}/libs.ref/digital_c1d/lef/corner_c1d.lef",
        f"{pdk}/libs.ref/digital_c1d/lef/io_c1d.lef",
    ]
    macro_gds = [
        f"{pdk}/libs.ref/digital_c1d/gds/core_c1d.gds",
        f"{pdk}/libs.ref/digital_c1d/gds/io_c1d.gds",
    ]
    layer_map = f"{pdk}/libs.tech/klayout/tech/scl_c1d.map"
else:
    die(f"Unknown node '{node}'. Expected 'cp8d' or 'c1d'.")

out_gds = get_var("out_gds", os.path.splitext(in_def)[0] + ".gds")
top_name = get_var("top_name", "")

for path in [tech_lef] + cell_lefs + macro_gds:
    if not os.path.isfile(path):
        die(f"Required PDK file missing: {path}")

cfg = pya.LEFDEFReaderConfiguration()
cfg.read_lef_with_def = False
cfg.lef_files = [tech_lef] + cell_lefs
cfg.macro_resolution_mode = 2
cfg.macro_layout_files = macro_gds
if os.path.isfile(layer_map):
    cfg.map_file = layer_map

opts = pya.LoadLayoutOptions()
opts.lefdef_config = cfg

layout = pya.Layout()
layout.read(in_def, opts)

if top_name and len(layout.top_cells()) == 1:
    layout.top_cells()[0].name = top_name

os.makedirs(os.path.dirname(os.path.abspath(out_gds)), exist_ok=True)
layout.write(out_gds)
print(f"[scl-def2gds] Wrote {out_gds} (top cells: {[c.name for c in layout.top_cells()]})")
