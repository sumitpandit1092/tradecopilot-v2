#!/bin/sh
# Railway start script: runs the scanner and the dashboard in one container.
# They share trade_journal.json and scanner.log, and a Railway volume can only
# be attached to one service.
#
# Both files are opened relative to the working directory, so running from the
# volume keeps them across redeploys without any code change.

DATA_DIR="${DATA_DIR:-/data}"
mkdir -p "$DATA_DIR"
cd "$DATA_DIR" || exit 1

# Restart the scanner if it exits (replaces systemd's Restart=always).
(
    while true; do
        python -u /app/run_scanner.py
        echo "Scanner exited with code $?, restarting in 10s"
        sleep 10
    done
) &

exec streamlit run /app/dashboard.py \
    --server.address 0.0.0.0 \
    --server.port "${PORT:-8501}" \
    --server.headless true
