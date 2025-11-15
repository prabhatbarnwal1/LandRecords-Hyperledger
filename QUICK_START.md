# Quick Start Guide - Blockchain Land Record System

## Prerequisites Checklist
- [ ] Docker & Docker Compose installed
- [ ] Node.js v14+ installed
- [ ] Go v1.20+ installed  
- [ ] Python 3.8+ installed
- [ ] Pinata account created (for IPFS)

## Step-by-Step Setup (30 minutes)

### 1. Download Fabric Binaries (5 min)
```bash
cd /home/pk473/landrecord/fabric-network
curl -sSL https://bit.ly/2ysbOFE | bash -s -- 2.2.5 1.5.2
export PATH=${PWD}/bin:$PATH
```

### 2. Start Blockchain Network (5 min)
```bash
chmod +x network.sh
mkdir -p channel-artifacts system-genesis-block

./network.sh up           # Start network
./network.sh createChannel # Create channel
./network.sh deployCC      # Deploy chaincode
```

### 3. Setup API Server (10 min)
```bash
cd api-server
npm install

# Edit .env file
cp .env.example .env
nano .env  # Add your Pinata API keys

# Start server
npm start
```

**Get Pinata Keys:** https://pinata.cloud/ → API Keys → Create New Key

### 4. Configure Django (5 min)
```bash
cd /home/pk473/landrecord/myproject

# Install dependencies
pip install requests python-decouple xhtml2pdf

# Add to .env
echo "PINATA_API_KEY=your_key" >> .env
echo "PINATA_SECRET_API_KEY=your_secret" >> .env
```

### 5. Update Django URLs (2 min)
Add to `myproject/urls.py`:
```python
path('blockchain/', include('myapp.urls_blockchain')),
```

### 6. Create Verifier User (3 min)
```bash
python manage.py shell
```
```python
from myapp.models import CustomUser
CustomUser.objects.create_user(
    username='verifier1',
    password='verify123',
    user_type='verifier',
    verifier_id='VER001'
)
```

### 7. Start Django (1 min)
```bash
python manage.py runserver
```

### 8. Test! 🎉
1. Open: http://localhost:8000/blockchain/citizen/dashboard/
2. Submit a test document
3. Login as verifier
4. Approve the document
5. Download receipt

## Quick Commands

**Start everything:**
```bash
# Terminal 1 - Fabric Network
cd /home/pk473/landrecord/fabric-network
./network.sh up

# Terminal 2 - API Server
cd /home/pk473/landrecord/fabric-network/api-server
npm start

# Terminal 3 - Django
cd /home/pk473/landrecord/myproject
python manage.py runserver
```

**Stop everything:**
```bash
# Stop Django: Ctrl+C
# Stop API: Ctrl+C
# Stop Fabric:
cd /home/pk473/landrecord/fabric-network
./network.sh down
```

**Reset network:**
```bash
./network.sh down
./network.sh up
./network.sh createChannel
./network.sh deployCC
```

## Troubleshooting

**"Cannot connect to blockchain"**
→ Make sure API server is running on port 3000

**"IPFS upload failed"**
→ Check Pinata API keys in .env

**"Network won't start"**
```bash
./network.sh down
docker system prune -a
./network.sh up
```

## URLs

- Citizen Dashboard: http://localhost:8000/blockchain/citizen/dashboard/
- Verifier Dashboard: http://localhost:8000/blockchain/verifier/dashboard/
- API Health: http://localhost:3000/health

## Default Credentials

**Verifier:**
- Username: verifier1
- Password: verify123

**Test Citizen:** (create your own via registration)

---

For detailed documentation, see: [BLOCKCHAIN_DEPLOYMENT_GUIDE.md](BLOCKCHAIN_DEPLOYMENT_GUIDE.md)
