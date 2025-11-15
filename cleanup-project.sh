#!/bin/bash

#####################################################################
# Project Cleanup Script
# Purpose: Remove debugging/testing files for production deployment
# Author: Automated cleanup for landrecord project
# Date: 2025
#####################################################################

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Counters
FILES_DELETED=0
DIRS_CLEANED=0
TOTAL_SIZE_FREED=0

echo -e "${BLUE}╔══════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║         LANDRECORD PROJECT CLEANUP FOR DEPLOYMENT               ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Function to safely delete file
delete_file() {
    local file=$1
    if [ -f "$file" ]; then
        SIZE=$(stat -f%z "$file" 2>/dev/null || stat -c%s "$file" 2>/dev/null)
        rm "$file"
        echo -e "${RED}✗${NC} Deleted: $file ($(numfmt --to=iec $SIZE 2>/dev/null || echo $SIZE bytes))"
        ((FILES_DELETED++))
        ((TOTAL_SIZE_FREED+=SIZE))
    else
        echo -e "${YELLOW}⚠${NC} Not found: $file"
    fi
}

# Change to project directory
cd /home/pk473/landrecord || exit 1

echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${YELLOW}📋 STEP 1: Removing debugging/testing documentation${NC}"
echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

delete_file "API_SERVER_FIXED.md"
delete_file "BLOCKCHAIN_ARCHITECTURE.md"
delete_file "BLOCKCHAIN_DEPLOYMENT_SUCCESS.md"
delete_file "BLOCKCHAIN_INTEGRATION_COMPLETE.md"
delete_file "BLOCKCHAIN_READY.md"
delete_file "BLOCKCHAIN_STATUS.md"
delete_file "CURRENT_STATUS.md"
delete_file "DJANGO_BLOCKCHAIN_INTEGRATION_SUCCESS.md"
delete_file "DOCUMENT_UPLOAD_TO_BLOCKCHAIN_FLOW.md"
delete_file "FLOW_SUMMARY.md"
delete_file "FRONTEND_TO_BLOCKCHAIN_TEST_GUIDE.md"
delete_file "HOW_TO_VIEW_OTP.md"
delete_file "NEXT_STEPS_BLOCKCHAIN.md"
delete_file "PROJECT_FLOW_COMPLETE.md"
delete_file "RESTART_SYSTEM.md"
delete_file "SYSTEM_FLOW_DIAGRAMS.md"
delete_file "TEST_NOW.txt"
delete_file "QUICK_TEST_INSTRUCTIONS.txt"

echo ""
echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${YELLOW}📋 STEP 2: Removing test scripts${NC}"
echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

delete_file "test_citizen_journey.py"
delete_file "test_django_blockchain_integration.py"
delete_file "test_django_web_interface.py"
delete_file "test_patta_generation.py"
delete_file "test_patta_save_media.py"
delete_file "test_patta_with_db.py"
delete_file "verify_logo.py"
delete_file "test_patta_output.pdf"

echo ""
echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${YELLOW}📋 STEP 3: Removing duplicate/old scripts${NC}"
echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

delete_file "restart-with-csrf-fix.sh"
delete_file "start-project.sh"
delete_file "quick-start.sh"

echo ""
echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${YELLOW}📋 STEP 4: Cleaning Python cache files${NC}"
echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

# Remove __pycache__ directories
PYCACHE_COUNT=$(find myproject -type d -name "__pycache__" | wc -l)
if [ $PYCACHE_COUNT -gt 0 ]; then
    find myproject -type d -name "__pycache__" -exec rm -rf {} + 2>/dev/null
    echo -e "${RED}✗${NC} Removed $PYCACHE_COUNT __pycache__ directories"
    ((DIRS_CLEANED+=PYCACHE_COUNT))
fi

# Remove .pyc files
PYC_COUNT=$(find myproject -type f -name "*.pyc" | wc -l)
if [ $PYC_COUNT -gt 0 ]; then
    find myproject -type f -name "*.pyc" -delete
    echo -e "${RED}✗${NC} Removed $PYC_COUNT .pyc files"
    ((FILES_DELETED+=PYC_COUNT))
fi

echo ""
echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${YELLOW}📋 STEP 5: Cleaning test media files${NC}"
echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

# Clean test documents (keep directory structure)
if [ -d "myproject/media/documents" ]; then
    DOC_COUNT=$(find myproject/media/documents -type f | wc -l)
    if [ $DOC_COUNT -gt 0 ]; then
        echo -e "${YELLOW}⚠${NC} Found $DOC_COUNT files in media/documents"
        echo -e "${YELLOW}⚠${NC} Keeping directory structure, files may be needed for production"
    fi
fi

# Clean test pattas (keep directory structure)
if [ -d "myproject/media/pattas" ]; then
    PATTA_COUNT=$(find myproject/media/pattas -type f | wc -l)
    if [ $PATTA_COUNT -gt 0 ]; then
        echo -e "${YELLOW}⚠${NC} Found $PATTA_COUNT files in media/pattas"
        echo -e "${YELLOW}⚠${NC} Keeping directory structure, files may be needed for production"
    fi
fi

# Clean test receipts (keep directory structure)
if [ -d "myproject/media/receipts" ]; then
    RECEIPT_COUNT=$(find myproject/media/receipts -type f | wc -l)
    if [ $RECEIPT_COUNT -gt 0 ]; then
        echo -e "${YELLOW}⚠${NC} Found $RECEIPT_COUNT files in media/receipts"
        echo -e "${YELLOW}⚠${NC} Keeping directory structure, files may be needed for production"
    fi
fi

echo ""
echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${YELLOW}📋 STEP 6: Cleaning fabric network artifacts${NC}"
echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

# Remove old chaincode packages (keep only latest version 6)
if [ -d "fabric-network" ]; then
    cd fabric-network
    for version in 1 2 3 4 5; do
        if [ -f "landrecord_${version}.tar.gz" ]; then
            delete_file "landrecord_${version}.tar.gz"
        fi
    done
    cd ..
fi

# Clean API server uploads (test files)
if [ -d "fabric-network/api-server/uploads" ]; then
    UPLOAD_COUNT=$(find fabric-network/api-server/uploads -type f | wc -l)
    if [ $UPLOAD_COUNT -gt 0 ]; then
        echo -e "${YELLOW}⚠${NC} Found $UPLOAD_COUNT files in api-server/uploads"
        echo -e "${YELLOW}⚠${NC} Review manually if these are test files"
    fi
fi

echo ""
echo -e "${GREEN}╔══════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║                    CLEANUP SUMMARY                               ║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════════════════════════════╝${NC}"
echo -e "${GREEN}✓ Files deleted: $FILES_DELETED${NC}"
echo -e "${GREEN}✓ Directories cleaned: $DIRS_CLEANED${NC}"
if [ $TOTAL_SIZE_FREED -gt 0 ]; then
    echo -e "${GREEN}✓ Space freed: $(numfmt --to=iec $TOTAL_SIZE_FREED 2>/dev/null || echo $TOTAL_SIZE_FREED bytes)${NC}"
fi
echo ""
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BLUE}📦 REMAINING ESSENTIAL FILES:${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}✓ Documentation:${NC}"
echo "  - README.md"
echo "  - README_BLOCKCHAIN.md"
echo "  - DEPLOYMENT_GUIDE.md"
echo "  - BLOCKCHAIN_DEPLOYMENT_GUIDE.md"
echo "  - QUICKSTART.md"
echo "  - QUICK_START.md"
echo "  - START_PROJECT.md"
echo ""
echo -e "${GREEN}✓ Setup Scripts:${NC}"
echo "  - setup-new-system.sh (Ubuntu setup)"
echo "  - setup-macos.sh (macOS setup)"
echo "  - start-all-services.sh (start all services)"
echo "  - stop-project.sh (stop all services)"
echo ""
echo -e "${GREEN}✓ Project Directories:${NC}"
echo "  - fabric-network/ (Hyperledger Fabric blockchain)"
echo "  - myproject/ (Django application)"
echo "  - venv/ (Python virtual environment)"
echo "  - Notes/ (project notes)"
echo ""
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}✅ Project is now clean and ready for deployment!${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
echo -e "${YELLOW}💡 Next Steps:${NC}"
echo "  1. Review the cleanup summary above"
echo "  2. Test the project: ./start-all-services.sh"
echo "  3. Create deployment package: tar -czf landrecord-deploy.tar.gz --exclude='venv' ."
echo "  4. Transfer to new system and run setup script"
echo ""
