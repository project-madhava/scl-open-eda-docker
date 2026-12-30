# Drop Your Downloaded SCL PDK `.zip` File(s) Here

This `pdks` folder on your computer is automatically shared (read-only) with the Docker container at `/pdks_zip`.

## Exact Steps (Windows, macOS, or Linux)

1. Log into the official eChipHub–SCL portal: **https://verify.echiphub.in/**
2. Download one or both official SCL PDK archives:
   - **0.8 µm (`CP8D`):** `SCL_0.8 µm PDK.zip`
   - **1.2 µm (`C1D`):** `SCL 1.2 µm PDK.zip`
3. **Copy or drag-and-drop the `.zip` file(s) directly into this `pdks` folder** (next to this `README.md`).
   - **Do NOT unzip them yourself!** Leave them as `.zip` files — the container unpacks and configures everything automatically on startup.
   - You can drop **just one** PDK (either 0.8 µm or 1.2 µm) or **both**.
   - Even if your browser renamed the file (for example, `SCL_0.8 µm PDK (1).zip`), the setup script inspects the archive contents and still detects it automatically.
   - If you add the second PDK later (or replace a zip with a newer release), the container automatically detects the change on its next start and updates its internal PDK cache.

## NDA & Privacy Safety

- **Never** upload, email, or commit SCL PDK `.zip` files or extracted PDK folders to GitHub or any public site.
- This repository's `.gitignore` and `.dockerignore` automatically block everything in `pdks/` except this `README.md`.
