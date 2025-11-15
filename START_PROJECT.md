# 🚀 Land Record System - Complete Startup Guide

## Prerequisites Check
Before starting, ensure you have:
- ✅ Python 3.8+
- ✅ Node.js 14+
- ✅ npm
- ✅ Virtual environment (venv exists in myproject/)

---

## 🎯 Quick Start (3 Steps)

### Step 1: Start the API Server (Backend)
```bash
cd /home/pk473/landrecord/fabric-network/api-server
node server-dev.js
```
**Expected Output:** `✅ Land Record API running on port 3000 (Development Mode)`

---

### Step 2: Start Django Server (Frontend) - NEW TERMINAL
```bash
cd /home/pk473/landrecord/myproject
source venv/bin/activate
python manage.py runserver 0.0.0.0:8000
```
**Expected Output:** `Starting development server at http://0.0.0.0:8000/`

---

### Step 3: Access the Application
Open your browser and go to:
- **Main Application:** http://localhost:8000/
- **API Health Check:** http://localhost:3000/health

---

## 📋 Detailed Startup Instructions

### Terminal 1 - API Server
```bash
# Navigate to API server directory
cd /home/pk473/landrecord/fabric-network/api-server

# Check if dependencies are installed
ls node_modules/

# If node_modules doesn't exist, install dependencies:
npm install

# Start the development API server (no blockchain required)
node server-dev.js
```

**Keep this terminal running!**

---

### Terminal 2 - Django Server
```bash
# Navigate to Django project
cd /home/pk473/landrecord/myproject

# Activate virtual environment
source venv/bin/activate

# Check if Django is installed (should show version)
python -c "import django; print(django.get_version())"

# If Django is not installed:
pip install django requests python-decouple xhtml2pdf reportlab pillow

# Start Django development server
python manage.py runserver 0.0.0.0:8000
```

**Keep this terminal running!**

---

## 🔍 Troubleshooting

### Problem: API Server - "Cannot find module"
**Solution:**
```bash
cd /home/pk473/landrecord/fabric-network/api-server
npm install
```

### Problem: Django - "ModuleNotFoundError: No module named 'django'"
**Solution:**
```bash
cd /home/pk473/landrecord/myproject
source venv/bin/activate
pip install django requests python-decouple xhtml2pdf reportlab pillow
```

### Problem: Django - "python: command not found"
**Solution:** Use `python3` instead:
```bash
python3 manage.py runserver 0.0.0.0:8000
```

### Problem: Port already in use
**Solution:**
```bash
# For API Server (port 3000)
lsof -ti:3000 | xargs kill -9

# For Django (port 8000)
lsof -ti:8000 | xargs kill -9
```

---

## 🌐 Available URLs

After both servers are running:

### Django Application
- **Homepage:** http://localhost:8000/
- **Admin Panel:** http://localhost:8000/admin/
- **Old Receipt System:** http://localhost:8000/eLand/

### Blockchain System (New Simplified)
- **Citizen Dashboard:** http://localhost:8000/blockchain/citizen/dashboard/
- **Submit Document:** http://localhost:8000/blockchain/submit/
- **Verifier Dashboard:** http://localhost:8000/blockchain/verifier/dashboard/
- **Document Status:** http://localhost:8000/blockchain/status/

### API Endpoints
- **Health Check:** http://localhost:3000/health
- **Submit Document:** POST http://localhost:3000/api/documents/submit
- **Get Document:** GET http://localhost:3000/api/documents/{receiptNumber}
- **Verify Document:** POST http://localhost:3000/api/documents/verify
- **Pending Documents:** GET http://localhost:3000/api/documents/pending

---

## 📊 System Architecture

```
┌─────────────────┐         ┌──────────────────┐
│  Web Browser    │────────▶│  Django Server   │
│  (localhost:    │         │  (Port 8000)     │
│   8000)         │◀────────│                  │
└─────────────────┘         └──────────────────┘
                                     │
                                     │ HTTP Requests
                                     ▼
                            ┌──────────────────┐
                            │  API Server      │
                            │  (Port 3000)     │
                            │  - Development   │
                            │  - In-Memory     │
                            └──────────────────┘
                                     │
                                     │ (Optional)
                                     ▼
                            ┌──────────────────┐
                            │  IPFS/Pinata     │
                            │  File Storage    │
                            └──────────────────┘
```

---

## 🔄 Workflow

### Current Setup (Development Mode)
1. **Citizen** submits document via web interface
2. **Django** sends data to API server
3. **API Server** stores in memory (temporary)
4. **Verifier** reviews and approves/rejects
5. **System** generates receipt

### Production Setup (With Blockchain)
1. **Citizen** submits document
2. **API Server** uploads to IPFS and creates blockchain transaction
3. **Hyperledger Fabric** stores immutable record
4. **Verifier** approves on blockchain
5. **Smart Contract** enforces business rules
6. **Receipt** generated with blockchain transaction ID

---

## 💾 File Storage Options

### Current: Local Storage
- Files stored in: `/home/pk473/landrecord/myproject/media/`
- Receipts: `media/receipts/`
- Documents: `media/documents/`
- Pattas: `media/pattas/`

### Option 1: Add IPFS (Pinata)
Edit `/home/pk473/landrecord/fabric-network/api-server/.env`:
```env
PINATA_API_KEY=your_api_key_here
PINATA_SECRET_API_KEY=your_secret_key_here
```

### Option 2: Add CouchDB (Later)
- Install CouchDB locally
- Configure Hyperledger Fabric to use CouchDB
- Store document attachments in CouchDB

---

## 🎯 Next Steps

1. **Test the System:**
   - Create a user account
   - Submit a test document
   - Verify as a verifier
   - Download receipt

2. **Deploy Blockchain (Optional):**
   ```bash
   cd /home/pk473/landrecord/fabric-network
   ./network.sh up
   ```

3. **Add CouchDB (Optional):**
   - For better file management
   - Local storage instead of IPFS
   - Better query capabilities

---

## 📝 Notes

- **Development Mode:** Currently running without blockchain (in-memory storage)
- **Production Mode:** Requires Hyperledger Fabric network running
- **File Storage:** Currently using local filesystem in `/media/`
- **Database:** SQLite (db.sqlite3) for Django models

---

## 🛑 Stopping the Servers

### Stop API Server
Press `Ctrl + C` in Terminal 1

### Stop Django Server
Press `Ctrl + C` in Terminal 2

### Kill Processes (If needed)
```bash
lsof -ti:3000 | xargs kill -9  # Kill API server
lsof -ti:8000 | xargs kill -9  # Kill Django server
```

---

## ✅ Success Indicators

You'll know everything is working when:
1. ✅ API health check returns: `{"status":"OK"}`
2. ✅ Django shows: `Starting development server at http://0.0.0.0:8000/`
3. ✅ Browser loads the homepage without errors
4. ✅ No error messages in either terminal

---

**Created:** October 21, 2025
**System:** Land Record Management with Blockchain Integration
