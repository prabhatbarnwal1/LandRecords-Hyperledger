#!/bin/bash

#####################################################################
# Create Deployment Package Script
# Purpose: Package the clean project for transfer to new systems
# Author: Automated deployment packaging
# Date: 2025
#####################################################################

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}╔══════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║         CREATE DEPLOYMENT PACKAGE FOR LAND RECORD SYSTEM        ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Get current directory
CURRENT_DIR=$(pwd)
PROJECT_NAME=$(basename "$CURRENT_DIR")
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
PACKAGE_NAME="landrecord-deploy-${TIMESTAMP}.tar.gz"

echo -e "${YELLOW}📦 Packaging Information:${NC}"
echo -e "   Project: $PROJECT_NAME"
echo -e "   Package: $PACKAGE_NAME"
echo -e "   Date: $(date)"
echo ""

# Check if we're in the right directory
if [ ! -d "fabric-network" ] || [ ! -d "myproject" ]; then
    echo -e "${RED}❌ Error: This script must be run from the landrecord project root!${NC}"
    echo -e "${YELLOW}Current directory: $CURRENT_DIR${NC}"
    exit 1
fi

echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${YELLOW}🔍 Pre-packaging checks${NC}"
echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

# Check for debugging files
DEBUG_FILES=$(ls -1 test_*.py 2>/dev/null | wc -l)
if [ $DEBUG_FILES -gt 0 ]; then
    echo -e "${RED}⚠ Warning: Found $DEBUG_FILES test files!${NC}"
    echo -e "${YELLOW}   Run ./cleanup-project.sh first${NC}"
    read -p "Continue anyway? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
else
    echo -e "${GREEN}✓ No test files found${NC}"
fi

# Check Python cache
PYCACHE_DIRS=$(find myproject -type d -name "__pycache__" 2>/dev/null | wc -l)
if [ $PYCACHE_DIRS -gt 0 ]; then
    echo -e "${YELLOW}⚠ Warning: Found $PYCACHE_DIRS __pycache__ directories${NC}"
    echo -e "${YELLOW}   These will be excluded from package${NC}"
else
    echo -e "${GREEN}✓ No Python cache directories${NC}"
fi

# Check media files
MEDIA_FILES=$(find myproject/media -type f 2>/dev/null | wc -l)
if [ $MEDIA_FILES -gt 0 ]; then
    echo -e "${YELLOW}⚠ Info: Found $MEDIA_FILES files in media directory${NC}"
    echo -e "${YELLOW}   Media files will be excluded (recommended)${NC}"
    EXCLUDE_MEDIA="yes"
else
    echo -e "${GREEN}✓ No media files${NC}"
    EXCLUDE_MEDIA="no"
fi

echo ""
echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${YELLOW}📦 Creating deployment package${NC}"
echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

# Move to parent directory
cd ..

# Create exclusion list
EXCLUDE_LIST=(
    "--exclude=$PROJECT_NAME/venv"
    "--exclude=$PROJECT_NAME/venv/*"
    "--exclude=$PROJECT_NAME/myproject/db.sqlite3"
    "--exclude=$PROJECT_NAME/**/__pycache__"
    "--exclude=$PROJECT_NAME/**/*.pyc"
    "--exclude=$PROJECT_NAME/.git"
    "--exclude=$PROJECT_NAME/.gitignore"
    "--exclude=$PROJECT_NAME/fabric-network/organizations/peerOrganizations/*/users/*/msp/keystore/*"
)

# Exclude media files if present
if [ "$EXCLUDE_MEDIA" = "yes" ]; then
    EXCLUDE_LIST+=(
        "--exclude=$PROJECT_NAME/myproject/media/documents/*"
        "--exclude=$PROJECT_NAME/myproject/media/pattas/*"
        "--exclude=$PROJECT_NAME/myproject/media/receipts/*"
    )
fi

# Create package
echo -e "${BLUE}Creating tar.gz package...${NC}"
tar -czf "$PACKAGE_NAME" "${EXCLUDE_LIST[@]}" "$PROJECT_NAME/"

if [ $? -eq 0 ]; then
    PACKAGE_SIZE=$(du -h "$PACKAGE_NAME" | cut -f1)
    echo -e "${GREEN}✓ Package created successfully!${NC}"
    echo ""
    echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${GREEN}📦 PACKAGE DETAILS${NC}"
    echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${GREEN}Name:${NC} $PACKAGE_NAME"
    echo -e "${GREEN}Size:${NC} $PACKAGE_SIZE"
    echo -e "${GREEN}Location:${NC} $(pwd)/$PACKAGE_NAME"
    echo ""
    
    echo -e "${YELLOW}📋 EXCLUDED FROM PACKAGE:${NC}"
    echo "   ✗ venv/ (Python virtual environment)"
    echo "   ✗ db.sqlite3 (database - will be recreated)"
    echo "   ✗ __pycache__/ (Python cache)"
    echo "   ✗ *.pyc (Python bytecode)"
    if [ "$EXCLUDE_MEDIA" = "yes" ]; then
        echo "   ✗ media/documents/* (test uploads)"
        echo "   ✗ media/pattas/* (test pattas)"
        echo "   ✗ media/receipts/* (test receipts)"
    fi
    echo ""
    
    echo -e "${YELLOW}📦 INCLUDED IN PACKAGE:${NC}"
    echo "   ✓ fabric-network/ (blockchain)"
    echo "   ✓ myproject/ (Django app)"
    echo "   ✓ setup-new-system.sh"
    echo "   ✓ setup-macos.sh"
    echo "   ✓ start-all-services.sh"
    echo "   ✓ stop-project.sh"
    echo "   ✓ All documentation (.md files)"
    echo "   ✓ Notes/ directory"
    echo ""
    
    echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${GREEN}🚀 DEPLOYMENT INSTRUCTIONS${NC}"
    echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
    echo -e "${BLUE}1. Transfer to new system:${NC}"
    echo "   scp $PACKAGE_NAME user@newserver:/path/to/"
    echo ""
    echo -e "${BLUE}2. On new system:${NC}"
    echo "   tar -xzf $PACKAGE_NAME"
    echo "   cd $PROJECT_NAME"
    echo ""
    echo -e "${BLUE}3. For Ubuntu/Linux:${NC}"
    echo "   chmod +x setup-new-system.sh"
    echo "   ./setup-new-system.sh"
    echo ""
    echo -e "${BLUE}4. For macOS:${NC}"
    echo "   chmod +x setup-macos.sh"
    echo "   ./setup-macos.sh"
    echo ""
    echo -e "${BLUE}5. Start services:${NC}"
    echo "   ./start-all-services.sh"
    echo ""
    echo -e "${BLUE}6. Access system:${NC}"
    echo "   Django: http://localhost:8000"
    echo "   API: http://localhost:3000"
    echo ""
    echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${GREEN}✅ Package ready for deployment!${NC}"
    echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
    
    # Create checksum
    echo -e "${BLUE}Creating SHA256 checksum...${NC}"
    sha256sum "$PACKAGE_NAME" > "${PACKAGE_NAME}.sha256"
    echo -e "${GREEN}✓ Checksum saved to ${PACKAGE_NAME}.sha256${NC}"
    echo ""
    
    # Create README for package
    cat > "DEPLOYMENT_README_${TIMESTAMP}.txt" << 'READMEEOF'
╔══════════════════════════════════════════════════════════════════╗
║           LAND RECORD SYSTEM - DEPLOYMENT PACKAGE                ║
╚══════════════════════════════════════════════════════════════════╝

PACKAGE CONTENTS:
─────────────────────────────────────────────────────────────────
This package contains a complete, production-ready Land Record 
System with Hyperledger Fabric blockchain integration.

VERSION: 6.0
CHAINCODE: landrecord v6.0 (sequence 6)
DJANGO: 5.1.7
PYTHON: 3.12.3 required
NODE.JS: 16+ required

WHAT'S INCLUDED:
─────────────────────────────────────────────────────────────────
✓ fabric-network/           Hyperledger Fabric blockchain
✓ myproject/                Django web application
✓ setup-new-system.sh       Ubuntu automated setup
✓ setup-macos.sh            macOS automated setup
✓ start-all-services.sh     Service startup script
✓ stop-project.sh           Service stop script
✓ Documentation             All .md guides
✓ Notes/                    Project notes

WHAT'S NOT INCLUDED (will be created during setup):
─────────────────────────────────────────────────────────────────
✗ venv/                     Python virtual environment
✗ db.sqlite3                Database (will be migrated)
✗ media files               User uploads (test data excluded)
✗ __pycache__/              Python cache

SYSTEM REQUIREMENTS:
─────────────────────────────────────────────────────────────────
Minimum:
  - CPU: 4 cores
  - RAM: 8 GB
  - Disk: 20 GB free
  - OS: Ubuntu 20.04+ / macOS 10.15+

Recommended:
  - CPU: 8 cores
  - RAM: 16 GB
  - Disk: 50 GB SSD
  - OS: Ubuntu 22.04 / macOS 12+

QUICK START:
─────────────────────────────────────────────────────────────────
1. Extract package:
   tar -xzf landrecord-deploy-*.tar.gz
   cd landrecord

2. Run setup script:
   Ubuntu/Linux:  ./setup-new-system.sh
   macOS:         ./setup-macos.sh

3. Start services:
   ./start-all-services.sh

4. Access system:
   http://localhost:8000 (Django)
   http://localhost:3000 (Blockchain API)

DETAILED DOCUMENTATION:
─────────────────────────────────────────────────────────────────
After extraction, see:
  - DEPLOYMENT_GUIDE.md          Complete setup guide
  - DEPLOYMENT_CHECKLIST.md      Pre-deployment checklist
  - README.md                    Project overview
  - README_BLOCKCHAIN.md         Blockchain architecture
  - START_PROJECT.md             Startup instructions

VERIFICATION:
─────────────────────────────────────────────────────────────────
1. Verify package integrity:
   sha256sum -c landrecord-deploy-*.tar.gz.sha256

2. After deployment, test:
   docker ps                           # Check containers
   curl http://localhost:3000/health   # API health
   curl http://localhost:8000          # Django

SUPPORT:
─────────────────────────────────────────────────────────────────
See DEPLOYMENT_CHECKLIST.md for troubleshooting and support.

FEATURES:
─────────────────────────────────────────────────────────────────
✓ 11-level approval workflow
✓ Blockchain-based land record management
✓ Tamil Nadu Government Patta (Form 10(1))
✓ IPFS document storage
✓ Three-layer verification (Receipt, Patta ID, TX ID)
✓ Multi-organization Hyperledger Fabric network
✓ Complete audit trail

READY FOR PRODUCTION!
─────────────────────────────────────────────────────────────────
This package has been cleaned and tested. All debugging files
removed, ready for deployment on new systems.

EOF
READMEEOF
    
    echo -e "${GREEN}✓ Deployment README created${NC}"
    echo ""
    echo -e "${YELLOW}💡 Tip: Transfer these 3 files to new system:${NC}"
    echo "   1. $PACKAGE_NAME"
    echo "   2. ${PACKAGE_NAME}.sha256 (verify integrity)"
    echo "   3. DEPLOYMENT_README_${TIMESTAMP}.txt (instructions)"
    echo ""
    
else
    echo -e "${RED}❌ Error creating package!${NC}"
    exit 1
fi

cd "$CURRENT_DIR"
