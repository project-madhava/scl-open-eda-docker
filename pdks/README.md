# Drop Your SCL PDK Zip Archive(s) Here

This folder is mounted **read-only** into the container at `/pdks_zip`.

## Instructions

1. Register / log in at the official eChipHub–SCL MPW portal: **https://verify.echiphub.in/**
2. Download one or both official SCL PDK zip archives:
   - **0.8 µm (`CP8D`):** `SCL_0.8 µm PDK.zip` (or similar filename from the portal)
   - **1.2 µm (`C1D`):** `SCL 1.2 µm PDK.zip` (or similar filename from the portal)
3. **Copy or move the downloaded `.zip` file(s) directly into this `pdks/` folder.**
   - Do **not** unzip them manually — leave them as `.zip` archives.
   - You can drop **either one** PDK (just `0.8 µm` or just `1.2 µm`) or **both** side-by-side.
   - If you add the second PDK later (or replace an archive with a newer release), the container detects the change automatically on its next startup and updates the extracted PDK volume.

## NDA & Git Safety

- `.gitignore` ignores everything in `pdks/` except this `README.md`.
- `.dockerignore` excludes `pdks/` completely from `docker build` so proprietary PDKs are **never** baked into Docker images.
- **Never** upload or commit SCL PDK archives or extracted PDK files to public repositories.
