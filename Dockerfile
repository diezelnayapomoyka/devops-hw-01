FROM python:3.12-slim

WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .

ARG VERSION=dev
RUN echo "$VERSION" > /app/VERSION

ENV APP_PORT=5011
ENV PYTHONDONTWRITEBYTECODE=1
EXPOSE 5011

ENV MARKER=datalab

CMD ["python", "app.py"]
