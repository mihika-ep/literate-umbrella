#!/bin/bash

# Stop all Flight Delay Predictor services

echo "🛑 Stopping Flight Delay Predictor services..."

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0m'

# Function to kill process by PID file
kill_by_pidfile() {
    local pidfile=$1
    local name=$2
    
    if [ -f "$pidfile" ]; then
        local pid=$(cat "$pidfile")
        if kill -0 "$pid" 2>/dev/null; then
            kill "$pid"
            echo -e "${GREEN}✓ Stopped $name (PID: $pid)${NC}"
        else
            echo -e "${RED}! $name process not running${NC}"
        fi
        rm "$pidfile"
    fi
}

# Stop services by PID files
kill_by_pidfile "/tmp/flight_delay_vite.pid" "React Frontend"
kill_by_pidfile "/tmp/flight_delay_spring.pid" "Spring Boot API"
kill_by_pidfile "/tmp/flight_delay_ml.pid" "Python ML Service"

# Fallback: kill by port
echo ""
echo "Checking for remaining processes on ports..."

if lsof -ti:3000 > /dev/null 2>&1; then
    lsof -ti:3000 | xargs kill -9 2>/dev/null
    echo -e "${GREEN}✓ Stopped process on port 3000${NC}"
fi

if lsof -ti:8080 > /dev/null 2>&1; then
    lsof -ti:8080 | xargs kill -9 2>/dev/null
    echo -e "${GREEN}✓ Stopped process on port 8080${NC}"
fi

if lsof -ti:5000 > /dev/null 2>&1; then
    lsof -ti:5000 | xargs kill -9 2>/dev/null
    echo -e "${GREEN}✓ Stopped process on port 5000${NC}"
fi

echo ""
echo -e "${GREEN}✅ All services stopped${NC}"
