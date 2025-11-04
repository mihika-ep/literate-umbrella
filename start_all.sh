#!/bin/bash

# Flight Delay Predictor - Complete Startup Script
# This script starts all required services for the application

set -e  # Exit on error

echo "🚀 Starting Flight Delay Predictor Application..."
echo ""

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Check if Python is installed
if ! command -v python3 &> /dev/null; then
    echo -e "${RED}❌ Python3 is not installed${NC}"
    exit 1
fi

# Check if Java is installed
if ! command -v java &> /dev/null; then
    echo -e "${RED}❌ Java is not installed${NC}"
    exit 1
fi

# Check if Maven is installed
if ! command -v mvn &> /dev/null; then
    echo -e "${RED}❌ Maven is not installed${NC}"
    exit 1
fi

# Check if Node.js is installed
if ! command -v node &> /dev/null; then
    echo -e "${RED}❌ Node.js is not installed${NC}"
    exit 1
fi

# Get the script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SERVER_DIR="$SCRIPT_DIR/server"
CLIENT_DIR="$SCRIPT_DIR/client"

# 1. Start Python ML Service
echo -e "${YELLOW}📊 Starting Python ML Service (Port 5000)...${NC}"
cd "$SERVER_DIR"

# Check if Python dependencies are installed
if ! python3 -c "import flask" 2>/dev/null; then
    echo -e "${YELLOW}Installing Python dependencies...${NC}"
    pip3 install -q flask pandas scikit-learn joblib
fi

# Kill any existing process on port 5000
lsof -ti:5000 | xargs kill -9 2>/dev/null || true
sleep 1

# Start ML service in background
python3 ml_service.py > /tmp/ml_service.log 2>&1 &
ML_PID=$!
echo -e "${GREEN}✓ ML Service started (PID: $ML_PID)${NC}"
sleep 3

# Check if ML service is running
if ! curl -s http://localhost:5000/airports > /dev/null; then
    echo -e "${RED}❌ ML Service failed to start. Check /tmp/ml_service.log${NC}"
    exit 1
fi

# 2. Start Spring Boot API
echo -e "${YELLOW}☕ Starting Spring Boot API (Port 8080)...${NC}"
cd "$SERVER_DIR"

# Kill any existing process on port 8080
lsof -ti:8080 | xargs kill -9 2>/dev/null || true
sleep 1

# Clean and build if needed
if [ ! -d "target" ] || [ ! -f "target/flight-delay-api-1.0.0.jar" ]; then
    echo -e "${YELLOW}Building Spring Boot application...${NC}"
    mvn clean package -DskipTests -q
fi

# Start Spring Boot in background
java -jar target/flight-delay-api-1.0.0.jar > /tmp/spring_boot.log 2>&1 &
SPRING_PID=$!
echo -e "${GREEN}✓ Spring Boot API started (PID: $SPRING_PID)${NC}"

# Wait for Spring Boot to be ready
echo -e "${YELLOW}Waiting for Spring Boot to be ready...${NC}"
for i in {1..30}; do
    if curl -s http://localhost:8080/api/airports > /dev/null 2>&1; then
        echo -e "${GREEN}✓ Spring Boot API is ready${NC}"
        break
    fi
    if [ $i -eq 30 ]; then
        echo -e "${RED}❌ Spring Boot failed to start. Check /tmp/spring_boot.log${NC}"
        exit 1
    fi
    sleep 2
done

# 3. Start React Frontend
echo -e "${YELLOW}⚛️  Starting React Frontend (Port 3000)...${NC}"
cd "$CLIENT_DIR"

# Install npm dependencies if needed
if [ ! -d "node_modules" ]; then
    echo -e "${YELLOW}Installing npm dependencies...${NC}"
    npm install -q
fi

# Kill any existing process on port 3000
lsof -ti:3000 | xargs kill -9 2>/dev/null || true
sleep 1

# Start Vite dev server in background
npm run dev > /tmp/vite.log 2>&1 &
VITE_PID=$!
echo -e "${GREEN}✓ React Frontend started (PID: $VITE_PID)${NC}"

# Wait for Vite to be ready
echo -e "${YELLOW}Waiting for Vite dev server to be ready...${NC}"
for i in {1..20}; do
    if curl -s http://localhost:3000 > /dev/null 2>&1; then
        echo -e "${GREEN}✓ Frontend is ready${NC}"
        break
    fi
    sleep 1
done

echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}✅ All services are running!${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
echo "📊 Python ML Service:  http://localhost:5000"
echo "☕ Spring Boot API:     http://localhost:8080/api"
echo "⚛️  React Frontend:      http://localhost:3000"
echo ""
echo "🌐 Open your browser to http://localhost:3000"
echo ""
echo "📝 Log files:"
echo "   - ML Service:    /tmp/ml_service.log"
echo "   - Spring Boot:   /tmp/spring_boot.log"
echo "   - Frontend:      /tmp/vite.log"
echo ""
echo "🛑 To stop all services, run: ./stop_services.sh"
echo "   Or press Ctrl+C to stop this script (services will continue in background)"
echo ""

# Save PIDs to file for later cleanup
echo "$ML_PID" > /tmp/flight_delay_ml.pid
echo "$SPRING_PID" > /tmp/flight_delay_spring.pid
echo "$VITE_PID" > /tmp/flight_delay_vite.pid

# Keep script running and show status
echo "Press Ctrl+C to exit (services will continue running)"
echo ""
trap "echo ''; echo 'Script stopped. Services are still running in background.'; exit 0" INT

# Monitor services
while true; do
    sleep 5
    
    # Check if services are still running
    if ! kill -0 $ML_PID 2>/dev/null; then
        echo -e "${RED}⚠️  ML Service stopped unexpectedly${NC}"
    fi
    
    if ! kill -0 $SPRING_PID 2>/dev/null; then
        echo -e "${RED}⚠️  Spring Boot stopped unexpectedly${NC}"
    fi
    
    if ! kill -0 $VITE_PID 2>/dev/null; then
        echo -e "${RED}⚠️  Frontend stopped unexpectedly${NC}"
    fi
done
