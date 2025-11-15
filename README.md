# 🏛️ Land Record Management System with Blockchain

<div align="center">

[![Django](https://img.shields.io/badge/Django-5.1.7-green.svg)](https://www.djangoproject.com/)
[![Hyperledger Fabric](https://img.shields.io/badge/Hyperledger%20Fabric-2.2-blue.svg)](https://www.hyperledger.org/use/fabric)
[![Python](https://img.shields.io/badge/Python-3.12.3-yellow.svg)](https://www.python.org/)
[![Node.js](https://img.shields.io/badge/Node.js-16+-brightgreen.svg)](https://nodejs.org/)
[![License](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

**A blockchain-powered land record management system with 11-level approval workflow, IPFS storage, and Tamil Nadu Government Patta generation**

[Features](#-features) • [Quick Start](#-quick-start) • [Architecture](#-architecture) • [Documentation](#-documentation) • [Deployment](#-deployment)

</div>

---

## 📋 Overview

A comprehensive land record management system that combines the power of **Hyperledger Fabric blockchain** with **Django** web framework to provide secure, transparent, and immutable land document management. The system features a robust 11-level approval workflow, IPFS-based document storage, and generates official Tamil Nadu Government Patta certificates.

### 🎯 Key Highlights

- **Blockchain Integration**: Hyperledger Fabric 2.2 with 2 organizations and smart contract v6.0
- **11-Level Approval Workflow**: Complete government hierarchy from clerk to ministry
- **Official Patta Generation**: Tamil Nadu Government Form 10(1) format with government logo
- **Three-Layer Verification**: Receipt Number, Patta ID, and Blockchain Transaction ID
- **IPFS Storage**: Decentralized document storage via Pinata
- **Complete Audit Trail**: Every approval recorded on blockchain with timestamps

---

## 🚀 Features

### 🔐 Security & Authentication
- OTP-based email verification for citizen registration
- Role-based access control (11 government officer roles)
- Password recovery with email OTP
- CSRF protection and secure session management

### 🏗️ Blockchain Features
- **Smart Contract**: Go-based chaincode v6.0 with multi-level approval logic
- **Immutable Records**: All land documents stored on blockchain
- **Verification Fields**: `verifiedAt`, `verifiedBy`, `verifierRemarks` updated at each approval
- **Transaction History**: Complete audit trail of all approvals and modifications
- **8 REST API Endpoints**: Submit, Forward, Update, Query, History, Pending, Verified, Health

### 📄 Document Management
- Upload land documents with automatic IPFS storage
- Generate digital receipts with QR codes
- Generate official Patta certificates (TN Govt Form 10(1))
- Embed blockchain transaction ID in Patta PDF
- WeasyPrint-based PDF generation

### 🔄 11-Level Approval Workflow
1. **Clerk** - Initial document verification
2. **Superintendent** - Administrative review
3. **Project Officer** - Project assessment
4. **MRO** (Mandal Revenue Officer) - Local verification
5. **Surveyor** - Land survey verification
6. **Revenue Inspector** - Revenue verification
7. **VRO** (Village Revenue Officer) - Village level approval
8. **Revenue Department Officer** - Department review
9. **Joint Collector** - District level review
10. **District Collector** - District final approval
11. **Ministry of Welfare** - State level final approval

### 🌐 IPFS Integration
- Document upload to IPFS via Pinata API
- IPFS hash stored in database and blockchain
- Decentralized document retrieval
- Gateway access for document verification

---

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                      User Interface (Django)                    │
│                    http://localhost:8000                        │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│                    Django Application Layer                     │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐         │
│  │   Views      │  │   Models     │  │   Forms      │         │
│  └──────────────┘  └──────────────┘  └──────────────┘         │
│  ┌────────────────────────────────────────────────────┐        │
│  │         Blockchain API Client (blockchain_api.py)   │        │
│  └────────────────────────────────────────────────────┘        │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│              Express.js Blockchain API Server                   │
│                    http://localhost:3000                        │
│  ┌────────────────────────────────────────────────────┐        │
│  │  8 REST Endpoints for Blockchain Operations        │        │
│  └────────────────────────────────────────────────────┘        │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│              Hyperledger Fabric Network                         │
│  ┌──────────────────┐  ┌──────────────────┐                    │
│  │  Orderer         │  │  Channel:        │                    │
│  │  (Port 7050)     │  │  landrecordchannel│                   │
│  └──────────────────┘  └──────────────────┘                    │
│  ┌──────────────────┐  ┌──────────────────┐                    │
│  │  peer0.citizen   │  │  peer0.verifier  │                    │
│  │  (Port 7051)     │  │  (Port 9051)     │                    │
│  └──────────────────┘  └──────────────────┘                    │
│  ┌─────────────────────────────────────────────────┐           │
│  │  Chaincode: landrecord v6.0 (Go)                │           │
│  │  - CreateDocument, ForwardDocument,              │           │
│  │  - UpdatePattaID, GetDocument, GetHistory       │           │
│  └─────────────────────────────────────────────────┘           │
└─────────────────────────────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│                    IPFS Storage (Pinata)                        │
│              Decentralized Document Storage                     │
└─────────────────────────────────────────────────────────────────┘
```

### Technology Stack

| Component | Technology | Version |
|-----------|-----------|---------|
| **Backend** | Django | 5.1.7 |
| **Blockchain** | Hyperledger Fabric | 2.2 |
| **Smart Contract** | Go | 1.19+ |
| **API Server** | Express.js | Latest |
| **Database** | SQLite | 3.x |
| **PDF Generation** | WeasyPrint | Latest |
| **Storage** | IPFS (Pinata) | - |
| **Container** | Docker | 20.10+ |
| **Runtime** | Python | 3.12.3 |
| **Runtime** | Node.js | 16+ |

---

### Quick Start

### Prerequisites

- Docker 20.10+ and Docker Compose
- Python 3.12+
- Node.js 16+
- Go 1.19+
- Git

### 🐧 Ubuntu/Linux Setup

```bash
# Clone repository
git clone https://github.com/prabhatbarnwal1/LandRecords-Hyperledger.git
cd LandRecords-Hyperledger

# Run automated setup (installs all dependencies)
chmod +x setup-new-system.sh
./setup-new-system.sh

# Start all services (Blockchain + API + Django)
./start-all-services.sh
```

### 🍎 macOS Setup

```bash
# Clone repository
git clone https://github.com/prabhatbarnwal1/LandRecords-Hyperledger.git
cd LandRecords-Hyperledger

# Run automated setup
chmod +x setup-macos.sh
./setup-macos.sh

# Start all services
./start-all-services.sh
```

### 🌐 Access the Application

- **Django Web App**: http://localhost:8000
- **Blockchain API**: http://localhost:3000
- **Admin Panel**: http://localhost:8000/admin (admin/admin123)

### 🛑 Stop Services

```bash
./stop-project.sh
```

---

## 📖 Documentation

### Complete Guides

- **[DEPLOYMENT_GUIDE.md](DEPLOYMENT_GUIDE.md)** - Complete 18-step Ubuntu deployment guide
- **[BLOCKCHAIN_DEPLOYMENT_GUIDE.md](BLOCKCHAIN_DEPLOYMENT_GUIDE.md)** - Hyperledger Fabric network setup
- **[DEPLOYMENT_CHECKLIST.md](DEPLOYMENT_CHECKLIST.md)** - Pre-deployment verification checklist
- **[README_BLOCKCHAIN.md](README_BLOCKCHAIN.md)** - Blockchain architecture details
- **[START_PROJECT.md](START_PROJECT.md)** - How to start and manage services
- **[QUICKSTART.md](QUICKSTART.md)** - Quick start guide

### API Endpoints

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/api/documents/submit` | POST | Submit new document to blockchain |
| `/api/documents/forward` | POST | Forward document (approve/reject) |
| `/api/documents/update-patta` | POST | Update Patta ID after issuance |
| `/api/documents/:receiptNumber` | GET | Get document details |
| `/api/documents/:receiptNumber/history` | GET | Get document approval history |
| `/api/documents/pending` | GET | Get pending documents |
| `/api/documents/verified` | GET | Get verified documents |
| `/health` | GET | API health check |

---

## 🔧 Manual Setup (Alternative)

<details>
<summary>Click to expand manual setup instructions</summary>

### 1. Clone Repository

```bash
git clone https://github.com/prabhatbarnwal1/LandRecords-Hyperledger.git
cd LandRecords-Hyperledger
```

### 2. Setup Blockchain Network

```bash
cd fabric-network

# Generate crypto material
./network.sh up createChannel

# Deploy chaincode
./network.sh deployCC -ccn landrecord -ccp ./chaincode/landrecord -ccl go -ccv 6.0 -ccs 6
```

### 3. Start Blockchain API Server

```bash
cd fabric-network/api-server
npm install
node server-blockchain.js
```

### 4. Setup Django Application

```bash
cd myproject

# Create virtual environment
python3 -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt

# Run migrations
python manage.py migrate

# Create superuser
python manage.py createsuperuser

# Run server
python manage.py runserver
```

### 5. Configure Environment Variables (Optional)

Create `.env` file in project root:

```env
EMAIL_HOST_USER=youremail@example.com
EMAIL_HOST_PASSWORD=your_app_password
PINATA_API_KEY=your_pinata_api_key
PINATA_SECRET_API_KEY=your_pinata_secret_key
```

</details>

---

## 📦 Deployment

### Create Deployment Package

```bash
# Create production-ready package
./create-deployment-package.sh

# This creates:
# - landrecord-deploy-TIMESTAMP.tar.gz (compressed package)
# - landrecord-deploy-TIMESTAMP.tar.gz.sha256 (checksum)
# - DEPLOYMENT_README_TIMESTAMP.txt (deployment instructions)
```

### Transfer to Production Server

```bash
# Transfer package
scp landrecord-deploy-*.tar.gz user@server:/path/to/

# On production server
tar -xzf landrecord-deploy-*.tar.gz
cd LandRecords-Hyperledger
./setup-new-system.sh
./start-all-services.sh
```

---

## 🧪 Testing

### Test Complete Workflow

1. **Citizen Registration**: http://localhost:8000/register/
2. **Upload Document**: Login and upload land document
3. **Officer Approvals**: Login as each officer role and approve:
   - clerk → superintendent → project_officer → mro → surveyor
   - revenue_inspector → vro → revenue_dept_officer
   - joint_collector → district_collector → ministry_welfare
4. **Generate Patta**: After all approvals, Patta is auto-generated
5. **View Patta**: Download Patta PDF with blockchain TX ID

### Test Blockchain API

```bash
# Health check
curl http://localhost:3000/health

# Get pending documents
curl http://localhost:3000/api/documents/pending

# Get document by receipt number
curl http://localhost:3000/api/documents/YOUR_RECEIPT_NUMBER
```

### Test Documents (From Testing)

- `6716AFD925` - 10 approvals (revenue_inspector skipped)
- `FLOW1763186990` - Complete 11/11 approvals
- `DEF945D915` - Full end-to-end test with TX ID

---

## 📂 Project Structure

```
landrecord/
├── fabric-network/              # Hyperledger Fabric blockchain
│   ├── api-server/              # Express.js blockchain API
│   │   ├── server-blockchain.js # Main API server
│   │   └── package.json
│   ├── chaincode/               # Smart contracts
│   │   └── landrecord/          # Land record chaincode v6.0
│   │       ├── landrecord.go    # Main contract logic
│   │       └── go.mod
│   ├── organizations/           # Crypto material & certificates
│   ├── configtx/                # Network configuration
│   ├── docker-compose.yaml      # Docker services
│   └── network.sh               # Network management script
│
├── myproject/                   # Django web application
│   ├── myapp/                   # Main Django app
│   │   ├── models.py            # Database models
│   │   ├── views.py             # View functions
│   │   ├── blockchain_api.py    # Blockchain integration
│   │   ├── forms.py             # Form definitions
│   │   ├── urls.py              # URL routing
│   │   ├── static/              # CSS, JS, images
│   │   │   └── img/
│   │   │       └── tn_govt_logo.png  # TN Govt logo
│   │   ├── templates/           # HTML templates
│   │   │   ├── patta_pdf.html   # Patta certificate template
│   │   │   ├── base.html
│   │   │   └── ...
│   │   └── management/          # Django management commands
│   ├── myproject/               # Django settings
│   │   ├── settings.py
│   │   └── urls.py
│   ├── media/                   # User uploads
│   │   ├── documents/           # Uploaded land documents
│   │   ├── pattas/              # Generated Patta PDFs
│   │   └── receipts/            # Generated receipts
│   ├── manage.py
│   └── requirements.txt
│
├── venv/                        # Python virtual environment
├── Notes/                       # Project documentation
│
├── setup-new-system.sh          # Ubuntu automated setup
├── setup-macos.sh               # macOS automated setup
├── start-all-services.sh        # Start all services
├── stop-project.sh              # Stop all services
├── cleanup-project.sh           # Cleanup debugging files
├── create-deployment-package.sh # Create deployment package
│
└── Documentation/
    ├── README.md                # This file
    ├── README_BLOCKCHAIN.md     # Blockchain details
    ├── DEPLOYMENT_GUIDE.md      # Ubuntu deployment
    ├── DEPLOYMENT_CHECKLIST.md  # Pre-deployment checks
    ├── BLOCKCHAIN_DEPLOYMENT_GUIDE.md
    ├── QUICKSTART.md
    └── START_PROJECT.md
```

---

## 🎨 Screenshots

### Patta Certificate (Tamil Nadu Government Form 10(1))
- Official TN Government logo (100x100px)
- Complete land details in tabular format
- Three-layer verification:
  - Receipt Number
  - Patta ID (PAT-XXXXX)
  - Blockchain Transaction ID (64-char hex)

### Approval Dashboard
- 11-level hierarchical workflow
- Real-time approval status
- Document history and audit trail

---

## 🔒 Security Features

- ✅ OTP-based authentication
- ✅ Role-based access control
- ✅ CSRF protection
- ✅ Secure session management
- ✅ Blockchain immutability
- ✅ Decentralized storage (IPFS)
- ✅ Cryptographic certificates (Fabric CA)
- ✅ Transaction signing and verification

---

## 🐛 Troubleshooting

### Services Won't Start

```bash
# Stop all services
./stop-project.sh

# Clean Docker
docker system prune -af
docker volume prune -f

# Restart
./start-all-services.sh
```

### Blockchain Network Issues

```bash
cd fabric-network
./network.sh down
./network.sh up createChannel
./network.sh deployCC -ccn landrecord -ccp ./chaincode/landrecord -ccl go
```

### Port Conflicts

```bash
# Check ports
sudo netstat -tulpn | grep -E ':(3000|7050|7051|8000|9051)'

# Kill process
sudo kill -9 <PID>
```

See [DEPLOYMENT_CHECKLIST.md](DEPLOYMENT_CHECKLIST.md) for more troubleshooting.

---

## 🤝 Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 👨‍💻 Author

**Prabhat Kumar Barnwal**

- GitHub: [@prabhatbarnwal1](https://github.com/prabhatbarnwal1)
- Repository: [LandRecords-Hyperledger](https://github.com/prabhatbarnwal1/LandRecords-Hyperledger)
- Django + Blockchain + IPFS + Hyperledger Fabric Integration

---

## 🙏 Acknowledgments

- Tamil Nadu Government for Patta format specifications
- Hyperledger Fabric community
- Django community
- IPFS and Pinata for decentralized storage
- All contributors and testers

---

## 📊 Project Stats

- **Chaincode Version**: 6.0 (Sequence 6)
- **Django Version**: 5.1.7
- **Python Version**: 3.12.3
- **Approval Levels**: 11
- **API Endpoints**: 8
- **Lines of Code**: ~15,000+
- **Test Coverage**: Fully tested end-to-end workflow

---

## 🚀 Roadmap

- [ ] Mobile application (React Native)
- [ ] Advanced analytics dashboard
- [ ] Multi-language support (Tamil, English)
- [ ] Email notifications for approvals
- [ ] SMS integration for OTP
- [ ] Advanced search and filtering
- [ ] Bulk document upload
- [ ] API rate limiting
- [ ] Advanced reporting features

---

## 📞 Support

For support, email your-email@example.com or open an issue on GitHub.

---

<div align="center">

**⭐ Star this repository if you find it helpful!**

Made with ❤️ using Django, Hyperledger Fabric, and IPFS

</div>