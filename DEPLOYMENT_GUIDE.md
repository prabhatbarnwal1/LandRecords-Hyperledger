# Land Record System - Deployment Guide for New System

Complete step-by-step guide to deploy the Land Record Blockchain System on a new Ubuntu/Linux system.

---

## 📋 Table of Contents
1. [System Requirements](#system-requirements)
2. [Prerequisites Installation](#prerequisites-installation)
3. [Project Setup](#project-setup)
4. [Database Configuration](#database-configuration)
5. [Blockchain Network Setup](#blockchain-network-setup)
6. [Starting the System](#starting-the-system)
7. [Testing & Verification](#testing--verification)
8. [Troubleshooting](#troubleshooting)

---

## 1. System Requirements

### Minimum Hardware
- **CPU:** 4 cores (2.0 GHz or higher)
- **RAM:** 8 GB minimum (16 GB recommended)
- **Storage:** 20 GB free space
- **OS:** Ubuntu 20.04/22.04 LTS or similar Linux distribution

### Network
- Open ports: 3000 (Express API), 7050-7051 (Fabric), 8000 (Django), 9051 (Fabric peer)
- Internet connection for downloading dependencies

---

## 2. Prerequisites Installation

### Step 2.1: Update System
```bash
sudo apt update && sudo apt upgrade -y
```

### Step 2.2: Install Docker & Docker Compose
```bash
# Install Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh

# Add current user to docker group
sudo usermod -aG docker $USER

# Install Docker Compose
sudo apt install docker-compose -y

# Logout and login again for group changes to take effect
# Or run: newgrp docker

# Verify installation
docker --version
docker-compose --version
```

### Step 2.3: Install Node.js & npm
```bash
# Install Node.js 18.x (LTS)
curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
sudo apt install -y nodejs

# Verify installation
node --version   # Should be v18.x or higher
npm --version    # Should be 9.x or higher
```

### Step 2.4: Install Python 3.12 & pip
```bash
# Install Python 3.12
sudo apt install python3.12 python3.12-venv python3-pip -y

# Verify installation
python3.12 --version
pip3 --version
```

### Step 2.5: Install Git
```bash
sudo apt install git -y
git --version
```

### Step 2.6: Install Additional Dependencies
```bash
# For WeasyPrint (PDF generation)
sudo apt install -y \
    build-essential \
    python3-dev \
    python3-pip \
    python3-setuptools \
    python3-wheel \
    python3-cffi \
    libcairo2 \
    libpango-1.0-0 \
    libpangocairo-1.0-0 \
    libgdk-pixbuf2.0-0 \
    libffi-dev \
    shared-mime-info

# For jq (JSON processing)
sudo apt install jq -y
```

---

## 3. Project Setup

### Step 3.1: Clone or Copy Project
```bash
# Option A: If using Git (recommended)
cd ~
git clone <your-repository-url> landrecord
cd landrecord

# Option B: If copying from another system
# Use scp or rsync to copy the entire project folder
# Example:
# scp -r user@source:/path/to/landrecord ~/landrecord
```

### Step 3.2: Set Up Python Virtual Environment
```bash
cd ~/landrecord

# Create virtual environment
python3.12 -m venv venv

# Activate virtual environment
source venv/bin/activate

# Upgrade pip
pip install --upgrade pip
```

### Step 3.3: Install Python Dependencies
```bash
# Navigate to Django project directory
cd ~/landrecord/myproject

# Install all Python packages
pip install -r requirements.txt

# If requirements.txt is missing, install manually:
pip install django==5.1.7 \
    weasyprint \
    pillow \
    requests
```

### Step 3.4: Install Node.js Dependencies
```bash
# Navigate to Express API directory
cd ~/landrecord/fabric-network/api-server

# Install Node.js packages
npm install

# Verify package.json dependencies are installed
npm list
```

---

## 4. Database Configuration

### Step 4.1: Initialize Django Database
```bash
cd ~/landrecord/myproject

# Activate virtual environment if not already active
source ~/landrecord/venv/bin/activate

# Run migrations
python manage.py makemigrations
python manage.py migrate

# Create superuser (admin account)
python manage.py createsuperuser
# Enter username, email, and password when prompted
```

### Step 4.2: Create Officer Accounts
```bash
# Start Django shell
python manage.py shell

# Run the following Python code in the shell:
```

```python
from myapp.models import CustomUser

# Create officer accounts for all 11 levels
officers = [
    {"username": "clerk001", "email": "clerk@example.com", "designation": "clerk", "office_id": "CLK001"},
    {"username": "super001", "email": "super@example.com", "designation": "superintendent", "office_id": "SUP001"},
    {"username": "po001", "email": "po@example.com", "designation": "project_officer", "office_id": "PO001"},
    {"username": "mro001", "email": "mro@example.com", "designation": "mro", "office_id": "MRO001"},
    {"username": "surv001", "email": "surv@example.com", "designation": "surveyor", "office_id": "SRV001"},
    {"username": "ri001", "email": "ri@example.com", "designation": "revenue_inspector", "office_id": "RI001"},
    {"username": "vro001", "email": "vro@example.com", "designation": "vro", "office_id": "VRO001"},
    {"username": "rdo001", "email": "rdo@example.com", "designation": "revenue_dept_officer", "office_id": "RDO001"},
    {"username": "jc001", "email": "jc@example.com", "designation": "joint_collector", "office_id": "JC001"},
    {"username": "dc001", "email": "dc@example.com", "designation": "district_collector", "office_id": "DC001"},
    {"username": "mow001", "email": "mow@example.com", "designation": "ministry_welfare", "office_id": "MOW001"},
]

for officer_data in officers:
    if not CustomUser.objects.filter(username=officer_data["username"]).exists():
        user = CustomUser.objects.create_user(
            username=officer_data["username"],
            email=officer_data["email"],
            password="password123",  # Change this to a secure password
            user_type="official",
            designation=officer_data["designation"],
            office_id=officer_data["office_id"]
        )
        print(f"✅ Created: {officer_data['username']}")
    else:
        print(f"⏭️  Skipped (exists): {officer_data['username']}")

print("\n✅ All officer accounts created!")
exit()
```

---

## 5. Blockchain Network Setup

### Step 5.1: Download Hyperledger Fabric Binaries
```bash
cd ~/landrecord/fabric-network

# Download Fabric binaries (if not already present)
curl -sSL https://bit.ly/2ysbOFE | bash -s -- 2.2.0 1.4.9

# This downloads fabric binaries to ./bin/ and docker images
```

### Step 5.2: Verify Docker Images
```bash
# Check if Fabric images are downloaded
docker images | grep hyperledger

# You should see:
# hyperledger/fabric-tools
# hyperledger/fabric-peer
# hyperledger/fabric-orderer
# hyperledger/fabric-ccenv
```

### Step 5.3: Set Up Network Permissions
```bash
cd ~/landrecord/fabric-network

# Make scripts executable
chmod +x network.sh
chmod +x ../start-all-services.sh
chmod +x ../stop-project.sh
```

---

## 6. Starting the System

### Step 6.1: Start All Services (Automated)
```bash
cd ~/landrecord

# Run the start script
./start-all-services.sh
```

This script will:
1. Start Hyperledger Fabric network (orderer + 2 peers)
2. Create channel `landrecordchannel`
3. Deploy chaincode v5.0
4. Start Express API on port 3000
5. Start Django server on port 8000

### Step 6.2: Manual Start (Alternative)

If you prefer to start services manually:

```bash
# Terminal 1: Start Fabric Network
cd ~/landrecord/fabric-network
./network.sh up
./network.sh createChannel

# Install and deploy chaincode
cd ~/landrecord/fabric-network
docker exec cli peer lifecycle chaincode package landrecord_5.tar.gz \
  --path /opt/gopath/src/github.com/chaincode/landrecord/ \
  --lang golang \
  --label landrecord_5.0

docker exec cli peer lifecycle chaincode install landrecord_5.tar.gz

# Get package ID
PACKAGE_ID=$(docker exec cli peer lifecycle chaincode queryinstalled | grep landrecord_5.0 | awk '{print $3}' | cut -d',' -f1)

# Approve for both orgs and commit (see BLOCKCHAIN_DEPLOYMENT_GUIDE.md for full commands)

# Terminal 2: Start Express API
cd ~/landrecord/fabric-network/api-server
node server-blockchain.js

# Terminal 3: Start Django
cd ~/landrecord/myproject
source ~/landrecord/venv/bin/activate
python manage.py runserver 0.0.0.0:8000
```

---

## 7. Testing & Verification

### Step 7.1: Verify Services
```bash
# Check Docker containers
docker ps
# You should see: orderer, peer0.citizen, peer0.verifier, cli

# Check Express API
curl http://localhost:3000/health
# Should return: {"status":"OK", "mode":"Production Mode (Hyperledger Fabric)"}

# Check Django
curl -I http://localhost:8000
# Should return: HTTP/1.1 200 OK

# Check chaincode
docker exec cli peer lifecycle chaincode querycommitted \
  --channelID landrecordchannel \
  --name landrecord
# Should show: Version: 5.0, Sequence: 5
```

### Step 7.2: Access Web Interface
```bash
# Open in browser:
http://localhost:8000

# Or if accessing from another machine:
http://<server-ip>:8000
```

### Step 7.3: Test Document Submission
1. Register as a citizen at `http://localhost:8000/register/`
2. Login and submit a land document
3. Check if document appears on blockchain:
```bash
# Query blockchain (replace RECEIPT_NUMBER with actual receipt)
docker exec cli peer chaincode query \
  -C landrecordchannel \
  -n landrecord \
  -c '{"function":"GetDocument","Args":["RECEIPT_NUMBER"]}' \
  2>/dev/null | jq
```

### Step 7.4: Test Approval Flow
1. Login as clerk (`clerk001` / `password123`)
2. Approve the document
3. Verify on blockchain:
```bash
docker exec cli peer chaincode query \
  -C landrecordchannel \
  -n landrecord \
  -c '{"function":"GetDocument","Args":["RECEIPT_NUMBER"]}' \
  2>/dev/null | jq '.approvalSteps'
```

---

## 8. Troubleshooting

### Issue: Docker permission denied
```bash
# Solution: Add user to docker group
sudo usermod -aG docker $USER
newgrp docker
# Or logout and login again
```

### Issue: Port already in use
```bash
# Check what's using the port
sudo lsof -i :8000
sudo lsof -i :3000

# Kill the process or change port in settings
```

### Issue: Chaincode deployment fails
```bash
# Check chaincode logs
docker logs cli

# Restart network and redeploy
cd ~/landrecord/fabric-network
./network.sh down
./network.sh up
# Then redeploy chaincode
```

### Issue: WeasyPrint PDF generation fails
```bash
# Reinstall system dependencies
sudo apt install -y \
    libcairo2 \
    libpango-1.0-0 \
    libpangocairo-1.0-0 \
    libgdk-pixbuf2.0-0

# Reinstall WeasyPrint
pip uninstall weasyprint
pip install weasyprint
```

### Issue: Database migrations fail
```bash
cd ~/landrecord/myproject
source ~/landrecord/venv/bin/activate

# Delete existing database and start fresh
rm db.sqlite3
rm -rf myapp/migrations/00*.py

# Recreate migrations
python manage.py makemigrations myapp
python manage.py migrate
python manage.py createsuperuser
```

### Viewing Logs
```bash
# Django logs
tail -f /tmp/django.log

# Express API logs
tail -f /tmp/blockchain-api.log

# Blockchain logs
docker logs -f cli
docker logs -f peer0.citizen.landrecord.com
docker logs -f orderer.landrecord.com
```

---

## 9. Stopping the System

### Stop All Services
```bash
cd ~/landrecord
./stop-project.sh
```

### Manual Stop
```bash
# Stop Django (Ctrl+C in terminal or)
pkill -f "manage.py runserver"

# Stop Express API
pkill -f "node server-blockchain.js"

# Stop Fabric Network
cd ~/landrecord/fabric-network
./network.sh down
```

---

## 10. Production Deployment Notes

### Security Considerations
1. **Change default passwords** for all officer accounts
2. **Use HTTPS** with SSL certificates (nginx + Let's Encrypt)
3. **Configure firewall** (ufw) to allow only necessary ports
4. **Set DEBUG=False** in Django settings.py
5. **Use PostgreSQL** instead of SQLite for production
6. **Set strong SECRET_KEY** in Django settings

### Performance Optimization
1. Use **Gunicorn** for Django instead of development server
2. Use **PM2** for Node.js process management
3. Set up **Nginx** as reverse proxy
4. Configure **Redis** for caching
5. Enable **Docker resource limits**

### Backup Strategy
```bash
# Backup Django database
python manage.py dumpdata > backup.json

# Backup media files
tar -czf media_backup.tar.gz myproject/media/

# Backup blockchain ledger (export channel data)
# See Hyperledger Fabric backup documentation
```

---

## 11. Quick Reference Commands

```bash
# Start everything
./start-all-services.sh

# Stop everything
./stop-project.sh

# Restart Fabric network only
cd fabric-network && ./network.sh down && ./network.sh up

# Check all services status
docker ps && curl localhost:3000/health && curl -I localhost:8000

# Query blockchain ledger
docker exec cli peer chaincode query \
  -C landrecordchannel -n landrecord \
  -c '{"function":"GetAllDocuments","Args":[]}' 2>/dev/null | jq

# Django migrations
cd myproject && source ../venv/bin/activate && \
  python manage.py makemigrations && python manage.py migrate

# Create superuser
cd myproject && source ../venv/bin/activate && \
  python manage.py createsuperuser
```

---

## 12. System Architecture Overview

```
┌─────────────────────────────────────────────────────────────┐
│                     USER INTERFACE (Browser)                │
│                    http://localhost:8000                    │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│                   DJANGO WEB SERVER                         │
│                      Port 8000                              │
│  ┌──────────────────────────────────────────────────────┐  │
│  │ Views, Forms, Templates, Models, Authentication      │  │
│  └──────────────────────┬───────────────────────────────┘  │
└─────────────────────────┼──────────────────────────────────┘
                          │
                          │ REST API calls
                          ▼
┌─────────────────────────────────────────────────────────────┐
│               EXPRESS.JS API SERVER                         │
│                   Port 3000                                 │
│  ┌──────────────────────────────────────────────────────┐  │
│  │ /api/documents/submit, /verify, /forward, etc       │  │
│  └──────────────────────┬───────────────────────────────┘  │
└─────────────────────────┼──────────────────────────────────┘
                          │
                          │ Chaincode invoke/query
                          ▼
┌─────────────────────────────────────────────────────────────┐
│           HYPERLEDGER FABRIC BLOCKCHAIN                     │
│  ┌─────────────────────────────────────────────────────┐   │
│  │  Orderer (7050)                                      │   │
│  ├─────────────────────────────────────────────────────┤   │
│  │  Peer0.Citizen (7051)  │  Peer0.Verifier (9051)    │   │
│  ├─────────────────────────────────────────────────────┤   │
│  │  Chaincode: landrecord v5.0                          │   │
│  │  Channel: landrecordchannel                          │   │
│  └─────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────┘
```

---

## Support & Documentation

- **Full Blockchain Guide:** `BLOCKCHAIN_DEPLOYMENT_GUIDE.md`
- **Testing Guide:** `FRONTEND_TO_BLOCKCHAIN_TEST_GUIDE.md`
- **Quick Start:** `QUICK_START.md`
- **System Flow:** `SYSTEM_FLOW_DIAGRAMS.md`

---

**Installation complete! Your Land Record Blockchain System is ready.**

For issues or questions, check the troubleshooting section or review the logs.
