FROM python:3.12-slim

# System dependencies required by OpenCV and TrueType font rendering on Linux
RUN apt-get update && apt-get install -y --no-install-recommends \
    libgl1 \
    libglib2.0-0 \
    libsm6 \
    libxext6 \
    libgomp1 \
    fonts-dejavu-core \
    && rm -rf /var/lib/apt/lists/*

# Hugging Face Spaces runs containers as non-root UID 1000
RUN useradd -m -u 1000 user

ENV HOME=/home/user \
    PATH=/home/user/.local/bin:$PATH \
    HF_HOME=/home/user/.cache/huggingface \
    PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    TOKENIZERS_PARALLELISM=false \
    PORT=7860

WORKDIR /app

# Install Python dependencies first for better Docker layer caching
COPY --chown=user:user requirements.txt /app/requirements.txt
RUN pip install --no-cache-dir --upgrade pip \
    && pip install --no-cache-dir -r /app/requirements.txt \
    && mkdir -p /app/data/raw /home/user/.cache/huggingface \
    && chown -R user:user /app /home/user/.cache

USER user

# Pre-cache TrOCR weights before copying app code so UI/code edits reuse this layer.
# Non-fatal so the build still succeeds if Hugging Face Hub is temporarily unreachable.
RUN python -c "from transformers import TrOCRProcessor, VisionEncoderDecoderModel; m='microsoft/trocr-small-handwritten'; TrOCRProcessor.from_pretrained(m); VisionEncoderDecoderModel.from_pretrained(m)" || echo "Skipping TrOCR pre-cache; weights will download lazily on first cursive scan."

# Copy only runtime application files, models, templates, samples, and reports
COPY --chown=user:user server.py /app/server.py
COPY --chown=user:user src /app/src
COPY --chown=user:user web /app/web
COPY --chown=user:user models /app/models
COPY --chown=user:user data/form_templates /app/data/form_templates
COPY --chown=user:user data/sample_forms /app/data/sample_forms
COPY --chown=user:user reports /app/reports

EXPOSE 7860

CMD ["sh", "-c", "uvicorn server:web_app --host 0.0.0.0 --port ${PORT:-7860}"]
