# Use a lightweight Python base image
FROM python:3.12-slim

# Ensure Python output is unbuffered (logs show immediately)
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

# Set working directory inside container
WORKDIR /app

# Install system dependencies (optional but good practice)
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

# Install Python dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy the FastAPI application code
COPY . .

# Expose the FastAPI port
EXPOSE 8000

# Default environment values (can be overridden at runtime)
ENV DB_USER=wikiuser \
    DB_PASSWORD=wikisecret \
    DB_HOST=host.docker.internal \
    DB_PORT=55432 \
    DB_NAME=wikidb

# Start the FastAPI app with Uvicorn
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
