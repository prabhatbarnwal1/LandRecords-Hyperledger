#!/bin/bash

echo "🚀 Starting Complete Land Record System"
echo "========================================"

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Step 1: Check and start blockchain network
echo ""
echo "📦 Step 1: Checking Blockchain Network..."
cd /home/pk473/landrecord/fabric-network

PEER_COUNT=$(docker ps | grep -c "peer0")
if [ "$PEER_COUNT" -lt 2 ]; then
    echo -e "${YELLOW}Starting Hyperledger Fabric network...${NC}"
    ./network.sh up
    sleep 5
    
    # Create channel if needed
    echo -e "${YELLOW}Ensuring channel exists...${NC}"
    ./network.sh createChannel
else
    echo -e "${GREEN}✓ Blockchain network already running${NC}"
fi

# Step 2: Start Express.js API Server
echo ""
echo "🔗 Step 2: Starting Express.js API Server..."
API_PID=$(pgrep -f "node server-blockchain.js")
if [ -z "$API_PID" ]; then
    echo -e "${YELLOW}Starting API server on port 3000...${NC}"
    cd /home/pk473/landrecord/fabric-network/api-server
    nohup node server-blockchain.js > /tmp/blockchain-api.log 2>&1 &
    sleep 3
    
    # Verify API is running
    if curl -s http://localhost:3000/health > /dev/null; then
        echo -e "${GREEN}✓ API server started successfully${NC}"
    else
        echo -e "${RED}✗ API server failed to start${NC}"
    fi
else
    echo -e "${GREEN}✓ API server already running (PID: $API_PID)${NC}"
fi

# Step 3: Start Django Server
echo ""
echo "🌐 Step 3: Starting Django Web Server..."
DJANGO_PID=$(pgrep -f "manage.py runserver")
if [ -z "$DJANGO_PID" ]; then
    echo -e "${YELLOW}Starting Django on port 8000...${NC}"
    cd /home/pk473/landrecord/myproject
    nohup /home/pk473/landrecord/venv/bin/python manage.py runserver 0.0.0.0:8000 > /tmp/django.log 2>&1 &
    sleep 3
    
    # Verify Django is running
    if curl -s http://localhost:8000 > /dev/null; then
        echo -e "${GREEN}✓ Django server started successfully${NC}"
    else
        echo -e "${RED}✗ Django server failed to start${NC}"
    fi
else
    echo -e "${GREEN}✓ Django server already running (PID: $DJANGO_PID)${NC}"
fi

# Step 4: Verify all services
echo ""
echo "🔍 Step 4: Verifying All Services..."
echo "─────────────────────────────────────"

# Check blockchain
PEER_COUNT=$(docker ps | grep -c "peer0")
ORDERER_COUNT=$(docker ps | grep -c "orderer")
CLI_COUNT=$(docker ps | grep -c "cli")

if [ "$PEER_COUNT" -ge 2 ] && [ "$ORDERER_COUNT" -ge 1 ] && [ "$CLI_COUNT" -ge 1 ]; then
    echo -e "${GREEN}✓ Blockchain Network: Running ($PEER_COUNT peers, $ORDERER_COUNT orderer)${NC}"
else
    echo -e "${RED}✗ Blockchain Network: Issues detected${NC}"
fi

# Check API
if curl -s http://localhost:3000/health | grep -q "OK"; then
    API_MODE=$(curl -s http://localhost:3000/health | grep -o '"mode":"[^"]*"' | cut -d'"' -f4)
    echo -e "${GREEN}✓ Express.js API: Running on port 3000 ($API_MODE)${NC}"
else
    echo -e "${RED}✗ Express.js API: Not responding on port 3000${NC}"
fi

# Check Django
if curl -s http://localhost:8000 > /dev/null 2>&1; then
    echo -e "${GREEN}✓ Django Web Server: Running on port 8000${NC}"
else
    echo -e "${RED}✗ Django Web Server: Not responding on port 8000${NC}"
fi

# Step 5: Display access information
echo ""
echo "✅ System Ready!"
echo "================"
echo ""
echo "🌐 Open your browser and navigate to:"
echo -e "   ${GREEN}http://localhost:8000${NC}"
echo ""
echo "📋 Quick Test Steps:"
echo "   1. Register as a citizen"
echo "   2. Login to your account"
echo "   3. Submit a land document"
echo "   4. Track status (should show blockchain TX ID)"
echo "   5. Register as verifier"
echo "   6. Approve the document"
echo "   7. Login as citizen again - see verified status!"
echo ""
echo "📊 Monitor Logs:"
echo "   Django:     tail -f /tmp/django.log"
echo "   API Server: tail -f /tmp/blockchain-api.log"
echo "   Blockchain: docker logs -f cli"
echo ""
echo "📖 Full Testing Guide:"
echo "   cat /home/pk473/landrecord/FRONTEND_TO_BLOCKCHAIN_TEST_GUIDE.md"
echo ""
echo "🛑 To stop all services:"
echo "   ./stop-project.sh"
echo ""
