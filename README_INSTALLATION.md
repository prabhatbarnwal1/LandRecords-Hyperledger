# 🏛️ Land Record Management System - Installation Guide

A blockchain-based land record management system using **Hyperledger Fabric**, **Django**, **Node.js**, and **IPFS**.

---

## 📋 Table of Contents

- [System Overview](#system-overview)
- [System Requirements](#system-requirements)
- [Quick Installation](#quick-installation)
- [Environment Configuration](#environment-configuration)
- [Manual Installation](#manual-installation)
- [Starting the System](#starting-the-system)
- [Verification & Testing](#verification--testing)
- [Troubleshooting](#troubleshooting)

---

## 🎯 System Overview

### Architecture Components

1. **Hyperledger Fabric Blockchain Network**
   - 2 Organizations: CitizenMSP, VerifierMSP
   - 1 Orderer node
   - 2 Peer nodes
   - Chaincode v7.0 (with Patta IPFS hash support)

2. **Django Web Application** (Port 8000)
   - Citizen registration with OTP verification
   - Land request submission
   - Patta generation and management
   - Official workflow dashboard

3. **Node.js API Server** (Port 3000)
   - Blockchain API gateway
   - Document submission to Fabric
   - Chaincode interaction

4. **IPFS/Pinata Integration**
   - Receipt PDF storage
   - Patta certificate storage
   - Immutable document storage

---

## 💻 System Requirements

### Operating System
- **Ubuntu 20.04+** / Debian-based Linux
- 4GB RAM minimum (8GB recommended)
- 20GB free disk space

### Software Prerequisites
- Docker & Docker Compose
- Node.js v16+ & npm
- Python 3.10+
- Go 1.19+
- Hyperledger Fabric 2.2.0 binaries

---

## ⚡ Quick Installation

### Automated Setup (Recommended)

```bash
# Navigate to project directory
cd /home/user/landrecord

# Make setup script executable
chmod +x setup-new-pc.sh

# Run automated setup
./setup-new-pc.sh
```

The automated script will:
- ✅ Install Docker, Node.js, Python, Go
- ✅ Download Hyperledger Fabric binaries
- ✅ Set up Python virtual environment
- ✅ Install Django and dependencies
- ✅ Install Node.js API server dependencies
- ✅ Create blockchain network
- ✅ Deploy chaincode v7.0

**Note:** The script may prompt for sudo password during installation.

---

## 🔐 Environment Configuration

### 📝 Critical: Setup Environment Variables

After installation, configure these **REQUIRED** environment variables:

### 1. Pinata IPFS API Keys

**Location:** `/home/user/landrecord/myproject/.env`

```bash
# Edit the .env file
nano /home/user/landrecord/myproject/.env
```

**Add your Pinata API credentials:**

```env
# Pinata IPFS API Credentials
PINATA_API_KEY=your_pinata_api_key_here
PINATA_SECRET_API_KEY=your_pinata_secret_key_here
```

#### 🔑 How to Get Pinata API Keys:

1. **Sign up for Pinata:**
   - Visit: https://www.pinata.cloud/
   - Create a free account

2. **Generate API Keys:**
   - Go to: https://app.pinata.cloud/keys
   - Click "New Key"
   - Select permissions: `pinFileToIPFS`, `pinJSONToIPFS`
   - Name: "Land Record System"
   - Click "Create Key"

3. **Copy Credentials:**
   - API Key: `157054a28d2a368d5648` (example)
   - API Secret: `702484d96000a8764fa19887ee163a9942b50c27f094ffddee8887f3f001abfe` (example)

4. **Update .env file with your keys**

---

### 2. Gmail App Password (for OTP System)

**Location:** `/home/user/landrecord/myproject/.env`

```env
# Email Configuration for Gmail OTP System
EMAIL_HOST_USER=your_email@gmail.com
EMAIL_HOST_PASSWORD=your_16_char_app_password
```

#### 📧 How to Generate Gmail App Password:

**⚠️ Important:** You CANNOT use your regular Gmail password!

1. **Enable 2-Step Verification:**
   - Visit: https://myaccount.google.com/security
   - Find "2-Step Verification" → Turn On
   - Follow prompts to set up (phone verification)

2. **Generate App Password:**
   - Visit: https://myaccount.google.com/apppasswords
   - Or: Google Account → Security → 2-Step Verification → App passwords
   
3. **Create New App Password:**
   - Select app: **Mail**
   - Select device: **Other (Custom name)**
   - Enter name: "Land Record System"
   - Click **Generate**

4. **Copy the Password:**
   - You'll see a 16-character password like: `abcd efgh ijkl mnop`
   - **Remove spaces:** `abcdefghijklmnop`
   - This is your `EMAIL_HOST_PASSWORD`

5. **Update .env file:**
   ```env
   EMAIL_HOST_USER=prabhatlucky03@gmail.com
   EMAIL_HOST_PASSWORD=abcdefghijklmnop
   ```

**Resources:**
- Gmail App Passwords: https://support.google.com/accounts/answer/185833
- 2-Step Verification: https://support.google.com/accounts/answer/185839

---

### 3. Complete .env File Template

```env
# Pinata IPFS API Credentials
PINATA_API_KEY=your_pinata_api_key
PINATA_SECRET_API_KEY=your_pinata_secret_key

# Django Configuration
DEBUG=True
SECRET_KEY=django-insecure-5_*!6vq1_d^&^0=svy9%fu&bwv*gm8zu5mjq7p6)dsob8u9i)*

# Email Configuration for Gmail OTP System
# NOTE: Use Gmail App Password, not regular password
# Generate at: https://myaccount.google.com/apppasswords
# 1. Enable 2-Step Verification
# 2. Go to App passwords and create one for "Mail"
# 3. Use the 16-character app password below

EMAIL_HOST_USER=your_email@gmail.com
EMAIL_HOST_PASSWORD=your_app_password_here
```

---

## 🔧 Manual Installation

If the automated script fails, follow these manual steps:

### Step 1: Install System Dependencies

```bash
# Update package list
sudo apt update

# Install essential tools
sudo apt install -y git curl wget build-essential python3 python3-pip python3-venv
```

### Step 2: Install Docker

```bash
# Install Docker
sudo apt install -y docker.io docker-compose

# Add user to docker group
sudo usermod -aG docker $USER

# Reload group membership
newgrp docker

# Verify installation
docker --version
docker-compose --version
```

### Step 3: Install Node.js

```bash
# Install Node.js v18
curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
sudo apt install -y nodejs

# Verify installation
node --version
npm --version
```

### Step 4: Install Go

```bash
# Download Go 1.19
wget https://go.dev/dl/go1.19.linux-amd64.tar.gz

# Extract and install
sudo tar -C /usr/local -xzf go1.19.linux-amd64.tar.gz

# Add to PATH
echo 'export PATH=$PATH:/usr/local/go/bin' >> ~/.bashrc
source ~/.bashrc

# Verify installation
go version
```

### Step 5: Install Hyperledger Fabric Binaries

```bash
# Create bin directory
mkdir -p ~/bin

# Download Fabric binaries v2.2.0
curl -sSL https://bit.ly/2ysbOFE | bash -s -- 2.2.0 1.5.0 -d -s

# Move binaries to ~/bin
mv fabric-samples/bin/* ~/bin/

# Add to PATH
echo 'export PATH=$PATH:~/bin' >> ~/.bashrc
source ~/.bashrc

# Verify installation
peer version
```

### Step 6: Setup Python Virtual Environment

```bash
# Navigate to Django project
cd /home/user/landrecord/myproject

# Create virtual environment
python3 -m venv venv

# Activate virtual environment
source venv/bin/activate

# Install Python dependencies
pip install --upgrade pip
pip install -r requirements.txt
```

### Step 7: Setup Node.js API Server

```bash
# Navigate to API server
cd /home/user/landrecord/fabric-network/api-server

# Install Node.js dependencies
npm install
```

### Step 8: Deploy Blockchain Network

```bash
# Add Fabric binaries to PATH
export PATH=$PATH:/home/user/bin

# Navigate to fabric-network
cd /home/user/landrecord/fabric-network

# Clean any existing network
./network.sh down

# Start the network
./network.sh up

# Create channel
./network.sh createChannel

# Deploy chaincode v7.0
docker exec cli peer lifecycle chaincode package landrecord.tar.gz --path /opt/gopath/src/github.com/chaincode/landrecord --lang golang --label landrecord_7.0

# Install on CitizenOrg peer
docker exec -e CORE_PEER_LOCALMSPID="CitizenMSP" -e CORE_PEER_ADDRESS=peer0.citizen.landrecord.com:7051 -e CORE_PEER_TLS_ROOTCERT_FILE=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/citizen.landrecord.com/peers/peer0.citizen.landrecord.com/tls/ca.crt -e CORE_PEER_MSPCONFIGPATH=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/citizen.landrecord.com/users/Admin@citizen.landrecord.com/msp cli peer lifecycle chaincode install landrecord.tar.gz

# Install on VerifierOrg peer
docker exec -e CORE_PEER_LOCALMSPID="VerifierMSP" -e CORE_PEER_ADDRESS=peer0.verifier.landrecord.com:9051 -e CORE_PEER_TLS_ROOTCERT_FILE=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/verifier.landrecord.com/peers/peer0.verifier.landrecord.com/tls/ca.crt -e CORE_PEER_MSPCONFIGPATH=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/verifier.landrecord.com/users/Admin@verifier.landrecord.com/msp cli peer lifecycle chaincode install landrecord.tar.gz

# Approve for CitizenOrg (use package ID from install output)
docker exec -e CORE_PEER_LOCALMSPID="CitizenMSP" -e CORE_PEER_ADDRESS=peer0.citizen.landrecord.com:7051 -e CORE_PEER_TLS_ROOTCERT_FILE=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/citizen.landrecord.com/peers/peer0.citizen.landrecord.com/tls/ca.crt -e CORE_PEER_MSPCONFIGPATH=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/citizen.landrecord.com/users/Admin@citizen.landrecord.com/msp cli peer lifecycle chaincode approveformyorg -o orderer.landrecord.com:7050 --tls --cafile /opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/ordererOrganizations/landrecord.com/orderers/orderer.landrecord.com/msp/tlscacerts/tlsca.landrecord.com-cert.pem --channelID landrecordchannel --name landrecord --version 7.0 --package-id PACKAGE_ID_HERE --sequence 1

# Approve for VerifierOrg
docker exec -e CORE_PEER_LOCALMSPID="VerifierMSP" -e CORE_PEER_ADDRESS=peer0.verifier.landrecord.com:9051 -e CORE_PEER_TLS_ROOTCERT_FILE=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/verifier.landrecord.com/peers/peer0.verifier.landrecord.com/tls/ca.crt -e CORE_PEER_MSPCONFIGPATH=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/verifier.landrecord.com/users/Admin@verifier.landrecord.com/msp cli peer lifecycle chaincode approveformyorg -o orderer.landrecord.com:7050 --tls --cafile /opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/ordererOrganizations/landrecord.com/orderers/orderer.landrecord.com/msp/tlscacerts/tlsca.landrecord.com-cert.pem --channelID landrecordchannel --name landrecord --version 7.0 --package-id PACKAGE_ID_HERE --sequence 1

# Commit chaincode
docker exec cli peer lifecycle chaincode commit -o orderer.landrecord.com:7050 --tls --cafile /opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/ordererOrganizations/landrecord.com/orderers/orderer.landrecord.com/msp/tlscacerts/tlsca.landrecord.com-cert.pem --channelID landrecordchannel --name landrecord --version 7.0 --sequence 1 --peerAddresses peer0.citizen.landrecord.com:7051 --tlsRootCertFiles /opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/citizen.landrecord.com/peers/peer0.citizen.landrecord.com/tls/ca.crt --peerAddresses peer0.verifier.landrecord.com:9051 --tlsRootCertFiles /opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/verifier.landrecord.com/peers/peer0.verifier.landrecord.com/tls/ca.crt
```

---

## 🚀 Starting the System

### Method 1: Using Helper Script

```bash
cd /home/user/landrecord
./start-all-services.sh
```

### Method 2: Manual Start

#### Terminal 1: Start Blockchain API Server

```bash
export PATH=$PATH:/home/user/bin
cd /home/user/landrecord/fabric-network/api-server
node server-blockchain.js
```

Expected output:
```
═══════════════════════════════════════════════════════
🚀 Land Record API Server (Blockchain Mode)
═══════════════════════════════════════════════════════
📡 Server running on port 3000
⛓️  Connected to: Hyperledger Fabric Blockchain
```

#### Terminal 2: Start Django Web Server

```bash
cd /home/user/landrecord/myproject
source venv/bin/activate
python3 manage.py runserver
```

Expected output:
```
Starting development server at http://127.0.0.1:8000/
Quit the server with CONTROL-C.
```

---

## ✅ Verification & Testing

### 1. Check Blockchain Network

```bash
# Check running containers
docker ps

# Expected: 4 containers running
# - peer0.citizen.landrecord.com
# - peer0.verifier.landrecord.com
# - orderer.landrecord.com
# - cli
```

### 2. Verify Chaincode Deployment

```bash
docker exec cli peer lifecycle chaincode querycommitted --channelID landrecordchannel --name landrecord
```

Expected output:
```
Version: 7.0, Sequence: 1, Endorsement Plugin: escc, Validation Plugin: vscc
Approvals: [CitizenMSP: true, VerifierMSP: true]
```

### 3. Test API Server

```bash
curl http://localhost:3000/health
```

Expected: `{"status":"healthy","blockchain":"connected"}`

### 4. Test Django Application

Open browser: **http://127.0.0.1:8000/**

You should see the Land Record Management System homepage.

### 5. Test Citizen Registration

1. Navigate to: http://127.0.0.1:8000/register
2. Fill registration form with valid email
3. Check email for OTP (6-digit code)
4. Enter OTP to complete registration
5. Login and verify dashboard access

### 6. Test IPFS Upload

```bash
# Submit a land request through the web interface
# Check Django logs for IPFS upload confirmation:
✅ Upload successful! IPFS Hash: QmXXXXXXX
```

---

## 🔍 Troubleshooting

### Issue: Docker Permission Denied

```bash
# Add user to docker group
sudo usermod -aG docker $USER

# Logout and login again, or run:
newgrp docker
```

### Issue: Fabric Binaries Not Found

```bash
# Add to PATH
export PATH=$PATH:/home/user/bin

# Make permanent
echo 'export PATH=$PATH:/home/user/bin' >> ~/.bashrc
source ~/.bashrc
```

### Issue: Django Virtual Environment Not Working

```bash
# Recreate virtual environment
cd /home/user/landrecord/myproject
rm -rf venv
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
```

### Issue: OTP Emails Not Sending

**Check .env configuration:**
```bash
cat /home/user/landrecord/myproject/.env | grep EMAIL
```

**Verify Gmail App Password:**
- Should be 16 characters (no spaces)
- NOT your regular Gmail password
- Must have 2-Step Verification enabled

**Test email sending:**
```bash
cd /home/user/landrecord/myproject
source venv/bin/activate
python3 manage.py shell
```
```python
from django.core.mail import send_mail
send_mail('Test', 'Test message', 'from@example.com', ['to@example.com'])
```

### Issue: IPFS Upload Fails

**Check Pinata credentials:**
```bash
cat /home/user/landrecord/myproject/.env | grep PINATA
```

**Test Pinata API:**
```bash
curl -X GET https://api.pinata.cloud/data/testAuthentication \
  -H "pinata_api_key: YOUR_API_KEY" \
  -H "pinata_secret_api_key: YOUR_SECRET_KEY"
```

### Issue: Chaincode Query Fails

```bash
# Check chaincode status
docker exec cli peer lifecycle chaincode queryinstalled

# View chaincode logs
docker logs peer0.citizen.landrecord.com
```

### Issue: Port Already in Use

```bash
# Check what's using port 8000
sudo lsof -i :8000

# Kill process
sudo kill -9 PID

# Or use different port
python3 manage.py runserver 8001
```

---

## 📊 System Architecture Summary

```
┌─────────────────────────────────────────────────────────┐
│                     Web Browser                         │
│              http://127.0.0.1:8000                      │
└────────────────────┬────────────────────────────────────┘
                     │
                     ▼
┌─────────────────────────────────────────────────────────┐
│              Django Web Application                     │
│              (Port 8000)                                │
│  - Citizen Registration (OTP via Gmail)                │
│  - Land Request Submission                              │
│  - Official Dashboard                                   │
│  - Patta Generation                                     │
└────────────┬──────────────────────┬─────────────────────┘
             │                      │
             ▼                      ▼
┌────────────────────┐    ┌────────────────────────────┐
│  Node.js API       │    │    Pinata IPFS             │
│  (Port 3000)       │    │    (Cloud Storage)         │
│  - Blockchain API  │    │  - Receipt PDFs            │
│  - Chaincode calls │    │  - Patta Certificates      │
└────────┬───────────┘    └────────────────────────────┘
         │
         ▼
┌─────────────────────────────────────────────────────────┐
│         Hyperledger Fabric Blockchain Network           │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  │
│  │   Orderer    │  │ CitizenOrg   │  │ VerifierOrg  │  │
│  │   Node       │  │   Peer       │  │    Peer      │  │
│  └──────────────┘  └──────────────┘  └──────────────┘  │
│                                                          │
│  Chaincode v7.0: Land Record Smart Contract            │
│  - Document submission                                  │
│  - Approval workflow                                    │
│  - Patta IPFS hash storage                             │
└─────────────────────────────────────────────────────────┘
```

---

## 👥 Default Users & Credentials

### Officials:

| Username | Password | Role |
|----------|----------|------|
| pk0 | password | Clerk |
| pk2 | password | Superintendent |
| pk3 | password | VRO (Village Revenue Officer) |
| pk4 | password | Project Officer |
| pk5 | password | MRO (Mandal Revenue Officer) |
| pk6 | password | Surveyor |
| pk7 | password | Revenue Inspector |
| pk8 | password | Joint Collector |
| pk9 | password | District Collector |
| pk10 | password | Ministry Welfare |
| pk11 | password | Revenue Dept Officer |

### Admin:
- Username: `admin`
- Password: `admin123` (change in production)
- Access: http://127.0.0.1:8000/admin

---

## 🆘 Support & Resources

- **Hyperledger Fabric Docs:** https://hyperledger-fabric.readthedocs.io/
- **Django Documentation:** https://docs.djangoproject.com/
- **Pinata Docs:** https://docs.pinata.cloud/
- **Gmail App Passwords:** https://support.google.com/accounts/answer/185833

---


## ✅ Installation Checklist

- [ ] Docker installed and running
- [ ] Node.js and npm installed
- [ ] Python 3.10+ and venv created
- [ ] Go 1.19+ installed
- [ ] Hyperledger Fabric binaries downloaded
- [ ] Pinata API keys added to .env
- [ ] Gmail App Password generated and added to .env
- [ ] Blockchain network started
- [ ] Chaincode v7.0 deployed
- [ ] Django migrations applied
- [ ] API server running on port 3000
- [ ] Django server running on port 8000
- [ ] Test registration completed successfully
- [ ] IPFS upload working
- [ ] Blockchain query successful

**Installation Complete! 🎉**

---

**Last Updated:** December 18, 2025  
**Version:** 1.0.0  
**System Status:** Production Ready
