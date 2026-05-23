#!/bin/bash
# Stop RTCTraining services

echo "Stopping RTCTraining services..."

# Try to kill by PID files first
if [ -f .webrtc.pid ]; then
    kill $(cat .webrtc.pid) 2>/dev/null || true
    rm -f .webrtc.pid
    echo "  WebRTC service stopped"
fi

if [ -f .dashboard.pid ]; then
    kill $(cat .dashboard.pid) 2>/dev/null || true
    rm -f .dashboard.pid
    echo "  Dashboard service stopped"
fi

# Also kill any remaining processes by command pattern
pkill -f "src.webrtc.chat_server" 2>/dev/null || true
pkill -f "src.dashboard.server" 2>/dev/null || true

# Wait a bit for graceful shutdown
sleep 1

echo "Done."