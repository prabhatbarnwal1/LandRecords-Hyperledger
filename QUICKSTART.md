# 🚀 QUICK START - Land Record System

## ⚡ Fastest Way to Run (One Command)

```bash
cd /home/pk473/landrecord
./start-project.sh
```

This will:
- ✅ Check all prerequisites
- ✅ Start API server on port 3000
- ✅ Start Django server on port 8000
- ✅ Show you access URLs

---

## 🛑 Stop the System

```bash
cd /home/pk473/landrecord
./stop-project.sh
```

---

## 🌐 Access After Starting

| Service | URL |
|---------|-----|
| **Main Application** | http://localhost:8000/ |
| **Citizen Dashboard** | http://localhost:8000/blockchain/citizen/dashboard/ |
| **Verifier Dashboard** | http://localhost:8000/blockchain/verifier/dashboard/ |
| **API Health Check** | http://localhost:3000/health |
| **Admin Panel** | http://localhost:8000/admin/ |

---

## 📖 Manual Start (Step by Step)

If the script doesn't work, start manually:

### Terminal 1 - API Server
```bash
cd /home/pk473/landrecord/fabric-network/api-server
node server-dev.js
```

### Terminal 2 - Django Server
```bash
cd /home/pk473/landrecord/myproject
source venv/bin/activate
python manage.py runserver 0.0.0.0:8000
```

---

## 🔧 First Time Setup

If this is your first time running:

### 1. Install API Dependencies
```bash
cd /home/pk473/landrecord/fabric-network/api-server
npm install
```

### 2. Install Python Dependencies
```bash
cd /home/pk473/landrecord/myproject
source venv/bin/activate
pip install django requests python-decouple xhtml2pdf reportlab pillow
```

### 3. Create Django Admin User (Optional)
```bash
cd /home/pk473/landrecord/myproject
source venv/bin/activate
python manage.py createsuperuser
```

---

## 📊 View Logs

### While script is running:
Logs are automatically displayed

### After starting in background:
```bash
# API Server logs
tail -f /tmp/api-server.log

# Django Server logs
tail -f /tmp/django-server.log

# Both together
tail -f /tmp/api-server.log /tmp/django-server.log
```

---

## ❓ Troubleshooting

### Port already in use?
```bash
./stop-project.sh
./start-project.sh
```

### Can't execute script?
```bash
chmod +x start-project.sh stop-project.sh
```

### Node modules missing?
```bash
cd fabric-network/api-server
npm install
```

### Django not found?
```bash
cd myproject
source venv/bin/activate
pip install -r requirements.txt
```

---

## 📁 File Structure

```
/home/pk473/landrecord/
├── start-project.sh          ← Run this to start
├── stop-project.sh           ← Run this to stop
├── START_PROJECT.md          ← Detailed documentation
├── fabric-network/
│   └── api-server/
│       ├── server-dev.js     ← API backend
│       └── package.json
└── myproject/
    ├── manage.py             ← Django main
    ├── venv/                 ← Virtual environment
    └── myapp/                ← Application code
```

---

## 🎯 What You Can Do

1. **Submit Land Documents** (as Citizen)
2. **Verify Documents** (as Verifier)  
3. **Generate Receipts** (automatic)
4. **Track Document Status**
5. **View History**

---

## 🔄 Current Mode

**Development Mode** - Files stored locally, no blockchain required

To enable full blockchain:
1. Read `BLOCKCHAIN_DEPLOYMENT_GUIDE.md`
2. Run `cd fabric-network && ./network.sh up`
3. Switch from `server-dev.js` to `server.js`

---

**Created:** October 21, 2025  
**Version:** Development (Local Storage)
