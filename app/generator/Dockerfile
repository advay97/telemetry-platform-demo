FROM python:3.12-slim

ENV PYTHONUNBUFFERED=1 PYTHONDONTWRITEBYTECODE=1
WORKDIR /app

# Pull in security fixes for the base image's system packages that are
# already published but not yet in the python:3.12-slim image.
RUN apt-get update \
    && apt-get upgrade -y \
    && rm -rf /var/lib/apt/lists/*

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY main.py ./

RUN useradd --uid 10001 --no-create-home app
USER 10001

EXPOSE 9100
CMD ["python", "main.py"]
