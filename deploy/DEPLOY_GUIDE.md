# Deploy Project 7 on Hugging Face Spaces (Docker)

This deploys the full Starlette web app (`server.py` + `web/`) including:
- Live **Camera Scan** (`Scan` button) and **Image / Bulk Upload** (`Upload` button)
- **5-stage preprocessing viewer** (Original, Grayscale, Denoised, Binarized, Segmented) + **Clean PNG** download
- **3-tier OCR**: `DigitCNN` (`models/digit_cnn.pt`), `CharCNN` (`models/char_cnn.pt`), and `microsoft/trocr-small-handwritten`
- **Dataset & Metrics** tab showing evaluation metrics, figures, blank form download, and synthetic scan tester
- **JSON / CSV** exports

---

## Step 1 — Create a Hugging Face Space

1. Sign in at <https://huggingface.co>.
2. Click **New Space** (`https://huggingface.co/new-space`).
3. Configure:
   - **Space name:** e.g. `handwritten-digit-character-recognition`
   - **SDK:** **Docker** → choose **Blank**
   - **Hardware:** **CPU basic (free)** (2 vCPU, 16 GB RAM — plenty for CPU PyTorch + TrOCR small)
   - **Visibility:** **Public** (so anyone can view results and test uploads)
4. Click **Create Space**.

---

## Step 2 — Push Your Code to the Space

### Option A — Git Push (Recommended)

1. Create a **Write** Access Token at <https://huggingface.co/settings/tokens>.
2. Add the Space as a new git remote and push (keep your existing `origin` pointing to GitHub):

```powershell
cd "c:\Users\MD SAQIB\OneDrive\Documents\Project7\Project-7-Handwritten-Digit-Character-Recognition"

# Stage and commit the deployment files
git add Dockerfile .dockerignore server.py README.md deploy/DEPLOY_GUIDE.md
git commit -m "Configure Hugging Face Spaces Docker deployment"

# Add HF Space remote (replace <YOUR_HF_USERNAME> and <SPACE_NAME>)
git remote add hf https://huggingface.co/spaces/<YOUR_HF_USERNAME>/<SPACE_NAME>

# Push main branch (when prompted: username = your HF username, password = your HF Write token)
git push hf main
```

> **Note on model files (`*.pt`):** Both `models/digit_cnn.pt` (`2.25 MB`) and `models/char_cnn.pt` (`2.29 MB`) are under Hugging Face's 10 MiB limit for regular git blobs. If you ever replace them with files larger than 10 MiB, install Git LFS and run `git lfs track "*.pt"` before committing.

### Option B — Upload Files in the Browser (No CLI Needed)

On your new Space page, click **Files → + Add file → Upload files**, and upload:
- `Dockerfile`, `.dockerignore`, `README.md`, `requirements.txt`, `server.py`
- Folders: `src/`, `web/`, `models/`, `data/form_templates/`, `data/sample_forms/`, `reports/`

Commit directly to `main`.

---

## Step 3 — Wait for Build & Open Your Live App

1. Open the **Logs** tab on your Space page.
   - **Build logs** will install dependencies from `requirements.txt` and pre-cache `microsoft/trocr-small-handwritten`.
   - **Container logs** should show: `Uvicorn running on http://0.0.0.0:7860`.
2. Wait until the Space badge turns **Running** (first build usually takes 3–5 minutes).
3. Your app is live at:
   - Space page: `https://huggingface.co/spaces/<YOUR_HF_USERNAME>/<SPACE_NAME>`
   - **Direct full-screen URL (best for Camera Scan):** `https://<YOUR_HF_USERNAME>-<SPACE_NAME>.hf.space`

---

## Important Tips & Troubleshooting

- **Camera `Scan` button on mobile/desktop:** Some browsers block `getUserMedia` inside embedded iframes. Open the direct `https://<YOUR_HF_USERNAME>-<SPACE_NAME>.hf.space` URL (HTTPS) so camera permissions work reliably.
- **Free-tier sleep:** Free CPU Spaces sleep after ~48 hours of inactivity and wake automatically when someone visits (~20–40 seconds cold start).
- **TrOCR download:** The `Dockerfile` pre-caches `microsoft/trocr-small-handwritten` at build time so the first cursive/notes scan is fast. If the build log prints `Skipping TrOCR pre-cache`, it will download lazily on the first cursive scan instead.
- **Space config error ("Missing sdk"):** Confirm `README.md` starts with the YAML block containing `sdk: docker` and `app_port: 7860`.
- **Keep `public/` and `firebase.json` out of the Space:** They are already excluded by `.dockerignore` and not required by Hugging Face Spaces.
