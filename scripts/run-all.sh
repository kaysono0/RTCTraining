#!/bin/bash
# Start RTCTraining services

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
cd "$PROJECT_DIR"

# Determine Python executable
if [ -f .venv/bin/python ]; then
    PYTHON=".venv/bin/python"
else
    PYTHON="python3"
fi

# Ensure directories exist
mkdir -p certs data

# Generate certificates if needed
if [ ! -f certs/cert.pem ] || [ ! -f certs/key.pem ]; then
    echo "Generating certificates..."
    $PYTHON scripts/generate_cert.py
fi

# Start WebRTC service
echo "Starting WebRTC service..."
$PYTHON -m src.webrtc.chat_server run >> .webrtc.log 2>&1 &
WEBRTC_PID=$!

# Start Dashboard service
echo "Starting Dashboard service..."
RTC_DASHBOARD_ORIGIN_ALLOWLIST="https://localhost:8080,https://127.0.0.1:8080" \
RTC_LOCAL_WEBRTC_ORIGIN="https://localhost:8080" \
$PYTHON -m src.dashboard.server run >> .dashboard.log 2>&1 &
DASHBOARD_PID=$!

# Wait for services to be ready
echo "Waiting for services to be ready..."
for i in $(seq 1 10); do
    if curl -sk https://localhost:8080 > /dev/null 2>&1 && \
       curl -sf http://127.0.0.1:8081 > /dev/null 2>&1; then
        echo ""
        echo "Services started successfully!"
        echo "  WebRTC:   https://localhost:8080"
        echo "  Dashboard: http://127.0.0.1:8081"
        echo "  Logs:    .webrtc.log, .dashboard.log"
        echo ""
        echo "Run 'make stop' to stop all services."
        exit 0
    fi
    sleep 1
done

echo "ERROR: Services failed to start. Check logs."
echo ""
echo "WebRTC log (last 10 lines):"
tail -10 .webrtc.log 2>/dev/null || true
echo ""
echo "Dashboard log (last 10 lines):"
tail -10 .dashboard.log 2>/dev/null || true

# Cleanup on failure
kill $WEBRTC_PID 2>/dev/null || true
kill $DASHBOARD_PID 2>/dev/null || true

exit 1