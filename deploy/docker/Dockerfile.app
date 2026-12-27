# SwarRelay / IIIT-NR Streamlit Web UI & Hybrid RAG Orchestrator (:8501)
FROM python:3.11-slim

ENV PYTHONUNBUFFERED=1

WORKDIR /srv/app

COPY requirements.txt ./requirements.txt
RUN pip install --no-cache-dir --upgrade pip \
    && pip install --no-cache-dir -r requirements.txt rank-bm25

COPY app ./app
COPY data ./data
COPY index ./index
COPY ingestion ./ingestion
COPY assets ./assets

EXPOSE 8501
CMD ["python", "-m", "streamlit", "run", "app/main_streamlit.py", "--server.address", "0.0.0.0", "--server.port", "8501", "--server.headless", "true"]
