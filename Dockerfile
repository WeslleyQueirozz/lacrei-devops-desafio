FROM python:3.13-slim
ENV PYTHONUNBUFFERED=1



WORKDIR /usr/src/app

COPY requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

RUN useradd --create-home appuser
RUN useradd --create-home appuser && chown -R appuser:appuser /usr/src/app
USER appuser

EXPOSE 8000
HEALTHCHECK --interval=30s --timeout=5s --retries=3 \
CMD python -c "import urllib.request; urllib.request.urlopen('http://localhost:8000/health')"

CMD ["python", "manage.py", "runserver", "0.0.0.0:8000"]