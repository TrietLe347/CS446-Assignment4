# Use an official lightweight Python image
FROM python:3.11-slim as builder

RUN useradd -m appuser

WORKDIR /app

RUN python -m venv /opt/venv

ENV PATH="/opt/venv/bin:$PATH"

COPY requirements.txt .

RUN pip install --no-cache-dir -r requirements.txt


##STAGE 2

FROM python:3.11-slim

RUN useradd -m appuser

WORKDIR /app

# Install curl for health checks
RUN apt-get update && apt-get install -y curl && rm -rf /var/lib/apt/lists/*

COPY --from=builder /opt/venv   /opt/venv

ENV PATH="/opt/venv/bin:$PATH"

COPY app.py .
COPY iris_model.pkl .
COPY templates/ templates/

EXPOSE 5000

USER appuser

CMD ["/opt/venv/bin/python","app.py"]
