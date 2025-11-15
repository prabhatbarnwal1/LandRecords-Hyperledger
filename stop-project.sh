#!/bin/bash

# 🛑 Land Record System - Stop Script
# This script stops both API server and Django server

echo "=================================="
echo "🛑 Stopping Land Record System"
echo "=================================="
echo ""

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Read PIDs from file
API_PID=""
DJANGO_PID=""

if [ -f /tmp/landrecord-api.pid ]; then
    API_PID=$(cat /tmp/landrecord-api.pid)
fi

if [ -f /tmp/landrecord-django.pid ]; then
    DJANGO_PID=$(cat /tmp/landrecord-django.pid)
fi

# Stop API Server
if [ -n "$API_PID" ]; then
    if kill -0 $API_PID 2>/dev/null; then
        echo -e "${YELLOW}Stopping API Server (PID: $API_PID)...${NC}"
        kill $API_PID
        echo -e "${GREEN}✅ API Server stopped${NC}"
    else
        echo -e "${YELLOW}API Server (PID: $API_PID) not running${NC}"
    fi
    rm -f /tmp/landrecord-api.pid
fi

# Stop Django Server
if [ -n "$DJANGO_PID" ]; then
    if kill -0 $DJANGO_PID 2>/dev/null; then
        echo -e "${YELLOW}Stopping Django Server (PID: $DJANGO_PID)...${NC}"
        kill $DJANGO_PID
        echo -e "${GREEN}✅ Django Server stopped${NC}"
    else
        echo -e "${YELLOW}Django Server (PID: $DJANGO_PID) not running${NC}"
    fi
    rm -f /tmp/landrecord-django.pid
fi

# Fallback: Kill by port
echo ""
echo "🔍 Checking for any remaining processes..."

# Kill any process on port 3000
API_PORT_PID=$(lsof -ti:3000 2>/dev/null)
if [ -n "$API_PORT_PID" ]; then
    echo -e "${YELLOW}Found process on port 3000 (PID: $API_PORT_PID). Killing...${NC}"
    kill -9 $API_PORT_PID
    echo -e "${GREEN}✅ Port 3000 freed${NC}"
fi

# Kill any process on port 8000
DJANGO_PORT_PID=$(lsof -ti:8000 2>/dev/null)
if [ -n "$DJANGO_PORT_PID" ]; then
    echo -e "${YELLOW}Found process on port 8000 (PID: $DJANGO_PORT_PID). Killing...${NC}"
    kill -9 $DJANGO_PORT_PID
    echo -e "${GREEN}✅ Port 8000 freed${NC}"
fi

# Clean up log files
echo ""
echo "🧹 Cleaning up..."
rm -f /tmp/api-server.log
rm -f /tmp/django-server.log

echo ""
echo "=================================="
echo "✅ All servers stopped"
echo "=================================="
