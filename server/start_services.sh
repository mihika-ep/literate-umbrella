#!/bin/bash

# Start ML Service
echo "Starting Python ML Service on port 5000..."
cd /workspaces/literate-umbrella/server
python3 ml_service.py > /tmp/ml_service.log 2>&1 &
ML_PID=$!
echo "ML Service started with PID: $ML_PID"

# Wait for ML service to start
sleep 3

# Start Spring Boot Service
echo "Starting Spring Boot API on port 8080..."
mvn spring-boot:run > /tmp/spring_boot.log 2>&1 &
SPRING_PID=$!
echo "Spring Boot API started with PID: $SPRING_PID"

echo ""
echo "Services started successfully!"
echo "ML Service: http://localhost:5000"
echo "Spring Boot API: http://localhost:8080"
echo ""
echo "To view logs:"
echo "  ML Service: tail -f /tmp/ml_service.log"
echo "  Spring Boot: tail -f /tmp/spring_boot.log"
