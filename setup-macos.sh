#!/bin/bash

# Land Record System - macOS Setup Script
# This script automates the deployment on macOS

set -e  # Exit on any error

echo "╔════════════════════════════════════════════════════════════════╗"
echo "║     Land Record Blockchain System - macOS Setup               ║"
echo "╔════════════════════════════════════════════════════════════════╗"
echo ""

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Function to print status messages
print_status() {
    echo -e "${GREEN}✓${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

# Check if running as root
if [ "$EUID" -eq 0 ]; then
    print_error "Please do not run this script as root/sudo"
    exit 1
fi

# Step 1: Check System Requirements
echo "Step 1: Checking System Requirements..."
echo "─────────────────────────────────────────"

# Check macOS version
if [[ "$OSTYPE" != "darwin"* ]]; then
    print_error "This script is for macOS only"
    exit 1
fi

MACOS_VERSION=$(sw_vers -productVersion)
print_status "macOS version: $MACOS_VERSION"

# Check available disk space
AVAILABLE_SPACE=$(df -g . | tail -1 | awk '{print $4}')
if [ "$AVAILABLE_SPACE" -lt 20 ]; then
    print_error "Insufficient disk space. Need at least 20GB, have ${AVAILABLE_SPACE}GB"
    exit 1
fi
print_status "Disk space: ${AVAILABLE_SPACE}GB available"

# Check RAM
TOTAL_RAM=$(sysctl -n hw.memsize | awk '{print int($1/1073741824)}')
if [ "$TOTAL_RAM" -lt 7 ]; then
    print_warning "RAM is less than 8GB. System may be slow. Current: ${TOTAL_RAM}GB"
else
    print_status "RAM: ${TOTAL_RAM}GB"
fi

echo ""

# Step 2: Install Homebrew if not present
echo "Step 2: Installing Homebrew..."
echo "─────────────────────────────────────────"

if ! command -v brew &> /dev/null; then
    print_status "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    print_status "Homebrew installed"
else
    print_status "Homebrew already installed: $(brew --version | head -1)"
fi

echo ""

# Step 3: Install Prerequisites
echo "Step 3: Installing Prerequisites..."
echo "─────────────────────────────────────────"

# Install Docker Desktop
if ! command -v docker &> /dev/null; then
    print_warning "Docker Desktop not found"
    echo ""
    echo "Please install Docker Desktop for Mac manually from:"
    echo "https://www.docker.com/products/docker-desktop"
    echo ""
    echo "After installation, run this script again."
    exit 1
else
    print_status "Docker already installed: $(docker --version)"
fi

# Check if Docker is running
if ! docker info &> /dev/null; then
    print_error "Docker is not running. Please start Docker Desktop and run this script again."
    exit 1
fi
print_status "Docker is running"

# Install Node.js
if ! command -v node &> /dev/null; then
    print_status "Installing Node.js..."
    brew install node@18
    brew link node@18
    print_status "Node.js installed: $(node --version)"
else
    print_status "Node.js already installed: $(node --version)"
fi

# Install Python 3.12
if ! command -v python3.12 &> /dev/null; then
    print_status "Installing Python 3.12..."
    brew install python@3.12
    print_status "Python installed: $(python3.12 --version)"
else
    print_status "Python 3.12 already installed: $(python3.12 --version)"
fi

# Install Git
if ! command -v git &> /dev/null; then
    print_status "Installing Git..."
    brew install git
    print_status "Git installed"
else
    print_status "Git already installed: $(git --version)"
fi

# Install WeasyPrint dependencies
print_status "Installing PDF generation dependencies..."
brew install cairo pango gdk-pixbuf libffi jq > /dev/null 2>&1

print_status "All prerequisites installed"
echo ""

# Step 4: Setup Project Directory
echo "Step 4: Setting Up Project..."
echo "─────────────────────────────────────────"

PROJECT_DIR=$(pwd)
print_status "Project directory: $PROJECT_DIR"

# Create Python virtual environment
if [ ! -d "venv" ]; then
    print_status "Creating Python virtual environment..."
    python3.12 -m venv venv
    print_status "Virtual environment created"
else
    print_status "Virtual environment already exists"
fi

# Activate virtual environment and install Python dependencies
print_status "Installing Python dependencies..."
source venv/bin/activate
pip install --upgrade pip -q
cd myproject
pip install -r requirements.txt -q
print_status "Python dependencies installed"

# Install Node.js dependencies
print_status "Installing Node.js dependencies..."
cd $PROJECT_DIR/fabric-network/api-server
npm install --silent
print_status "Node.js dependencies installed"

echo ""

# Step 5: Setup Database
echo "Step 5: Setting Up Database..."
echo "─────────────────────────────────────────"

cd $PROJECT_DIR/myproject
source $PROJECT_DIR/venv/bin/activate

print_status "Running Django migrations..."
python manage.py makemigrations --noinput > /dev/null 2>&1
python manage.py migrate --noinput > /dev/null 2>&1
print_status "Database initialized"

echo ""
echo -e "${YELLOW}⚠ Important:${NC} You need to create a superuser account"
echo "   Run: python manage.py createsuperuser"
echo ""

# Step 6: Setup Blockchain Network
echo "Step 6: Preparing Blockchain Network..."
echo "─────────────────────────────────────────"

cd $PROJECT_DIR/fabric-network

# Make scripts executable
chmod +x network.sh
chmod +x $PROJECT_DIR/start-all-services.sh
chmod +x $PROJECT_DIR/stop-project.sh

print_status "Network scripts are executable"

# Download Fabric binaries if not present
if [ ! -d "bin" ]; then
    print_status "Downloading Hyperledger Fabric binaries..."
    curl -sSL https://bit.ly/2ysbOFE | bash -s -- 2.2.0 1.4.9 > /dev/null 2>&1
    print_status "Fabric binaries downloaded"
else
    print_status "Fabric binaries already present"
fi

echo ""

# Final Summary
echo "╔════════════════════════════════════════════════════════════════╗"
echo "║                    Setup Complete!                             ║"
echo "╚════════════════════════════════════════════════════════════════╝"
echo ""
echo "Next Steps:"
echo ""
echo "1. Create Django superuser:"
echo "   cd $PROJECT_DIR/myproject"
echo "   source $PROJECT_DIR/venv/bin/activate"
echo "   python manage.py createsuperuser"
echo ""
echo "2. Create officer accounts (optional):"
echo "   python manage.py shell < create_officers.py"
echo ""
echo "3. Start the system:"
echo "   cd $PROJECT_DIR"
echo "   ./start-all-services.sh"
echo ""
echo "4. Access the application:"
echo "   http://localhost:8000"
echo ""
echo "═══════════════════════════════════════════════════════════════"
echo ""
echo "For detailed documentation, see:"
echo "  - DEPLOYMENT_GUIDE.md (complete setup guide)"
echo "  - QUICK_START.md (quick reference)"
echo "  - BLOCKCHAIN_DEPLOYMENT_GUIDE.md (blockchain details)"
echo ""
