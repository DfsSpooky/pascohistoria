FROM python:3.12-slim

# Set environment variables
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    libpq-dev \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Install python requirements
COPY requirements.txt /app/
RUN pip install --no-cache-dir -r requirements.txt

# Copy the project files
COPY . /app/

# Create directories for media uploads and collected static files
RUN mkdir -p /app/media /app/staticfiles

# Expose port 8000
EXPOSE 8000

# Set production gunicorn command
CMD ["gunicorn", "pasco_backend.wsgi:application", "--bind", "0.0.0.0:8000"]
