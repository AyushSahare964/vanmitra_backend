FROM python:3.11-slim

WORKDIR /app

# System: Tesseract OCR + Marathi + Hindi language packs
RUN apt-get update && apt-get install -y --no-install-recommends \
    tesseract-ocr \
    tesseract-ocr-mar \
    tesseract-ocr-hin \
    libgl1 \
    && rm -rf /var/lib/apt/lists/*

# Python dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# App
COPY app/ ./app/

# Firebase project URL — override at deploy time:
#   railway variables set FIREBASE_URL=https://vanmitra-ai-default-rtdb.firebaseio.com
# The RAG (sentence-transformers) model is lazy-loaded on first /api/v1/generate-draft
# or /api/v1/generate-appeal request, so the container starts immediately.
ENV FIREBASE_URL=https://vanmitra-ai-default-rtdb.firebaseio.com

EXPOSE 8000

CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
