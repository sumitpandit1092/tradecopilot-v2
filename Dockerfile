FROM python:3.12-slim

WORKDIR /app

COPY requirements.txt .
# tvdatafeed is not on PyPI and its GitHub repository is no longer public, so
# the copy in vendor/ is used. These two pins are the dependencies it needs
# that requirements.txt does not list.
RUN pip install --no-cache-dir -r requirements.txt \
    websocket-client==1.9.0 requests==2.34.2

COPY . .

# TradingView candle times are read in the machine's local timezone, and the
# session windows in the strategies are UTC.
ENV PYTHONUNBUFFERED=1 TZ=UTC PYTHONPATH=/app/vendor

CMD ["sh", "deploy/railway_start.sh"]
