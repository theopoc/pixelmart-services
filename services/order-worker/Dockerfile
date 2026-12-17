FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt
COPY main.py ./
# Send logs straight to stdout (CloudWatch via awslogs) without buffering.
ENV PYTHONUNBUFFERED=1
USER nobody
CMD ["python", "main.py"]

