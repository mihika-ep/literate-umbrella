#!/bin/bash

# Check status of all Flight Delay Predictor services

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo "🔍 Flight Delay Predictor - Service Status Check"
echo ""

# Function to check if a port is in use
check_port() {
    local port=$1
    local service=$2
    local url=$3
    
    if lsof -Pi :$port -sTCP:LISTEN -t >/dev/null 2>&1; then
        # Port is in use, try to access it
        if curl -s "$url" > /dev/null 2>&1; then
            echo -e "${GREEN}✓${NC} $service (Port $port) - ${GREEN}Running${NC}"
            return 0
        else
            echo -e "${YELLOW}⚠${NC} $service (Port $port) - ${YELLOW}Port open but not responding${NC}"
            return 1
        fi
    else
        echo -e "${RED}✗${NC} $service (Port $port) - ${RED}Not running${NC}"
        return 1
    fi
}

# Check each service
ml_status=1
api_status=1
frontend_status=1

check_port 5000 "Python ML Service" "http://localhost:5000/airports" && ml_status=0
check_port 8080 "Spring Boot API" "http://localhost:8080/api/airports" && api_status=0
check_port 3000 "React Frontend" "http://localhost:3000" && frontend_status=0

echo ""

# Overall status
if [ $ml_status -eq 0 ] && [ $api_status -eq 0 ] && [ $frontend_status -eq 0 ]; then
    echo -e "${GREEN}========================================${NC}"
    echo -e "${GREEN}✅ All services are running!${NC}"
    echo -e "${GREEN}========================================${NC}"
    echo ""
    echo -e "${BLUE}🌐 Open your browser to:${NC}"
    echo -e "   ${BLUE}http://localhost:3000${NC}"
    echo ""
    echo "📝 API Endpoints:"
    echo "   - Spring Boot: http://localhost:8080/api/airports"
    echo "   - ML Service:  http://localhost:5000/airports"
    exit 0
else
    echo -e "${RED}========================================${NC}"
    echo -e "${RED}⚠️  Some services are not running${NC}"
    echo -e "${RED}========================================${NC}"
    echo ""
    echo "To start all services, run:"
    echo -e "   ${BLUE}./start_all.sh${NC}"
    echo ""
    echo "To start services individually:"
    
    if [ $ml_status -ne 0 ]; then
        echo -e "   ${YELLOW}cd server && python3 ml_service.py &${NC}"
    fi
    
    if [ $api_status -ne 0 ]; then
        echo -e "   ${YELLOW}cd server && java -jar target/flight-delay-api-1.0.0.jar &${NC}"
    fi
    
    if [ $frontend_status -ne 0 ]; then
        echo -e "   ${YELLOW}cd client && npm run dev${NC}"
    fi
    
    exit 1
fi
