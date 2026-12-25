FROM python:3.12-slim
RUN pip install --no-cache-dir "flask>=3.1,<4" && useradd -m web
COPY app.py /app/app.py
COPY files/ /app/files/
WORKDIR /app
USER web
CMD ["python", "/app/app.py"]
