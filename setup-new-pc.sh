#!/bin/bash

################################################################################
# Land Record System - New PC Setup Script
################################################################################
# This script automates the complete setup of the Land Record Management System
# on a fresh Ubuntu/Debian-based system.
#
# Features:
# - Installs all dependencies (Docker, Node.js, Python, Go, etc.)
# - Sets up Hyperledger Fabric network
# - Configures Django application
# - Deploys chaincode v7.0
# - Configures IPFS-Pinata integration
# - Creates necessary directories and permissions
#
# Usage:
#   chmod +x setup-new-pc.sh
#   ./setup-new-pc.sh
#
# Author: Land Record System Team
# Date: December 18, 2025
################################################################################

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Configuration
PROJECT_NAME="landrecord"
PROJECT_DIR="$HOME/$PROJECT_NAME"
PYTHON_VERSION="3.10"
NODE_VERSION="16"
GO_VERSION="1.19"
FABRIC_VERSION="2.2.0"

################################################################################
# Helper Functions
################################################################################

print_header() {
    echo -e "\n${PURPLE}═══════════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}$1${NC}"
    echo -e "${PURPLE}═══════════════════════════════════════════════════════════════════${NC}\n"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

check_command() {
    if command -v "$1" &> /dev/null; then
        print_success "$1 is already installed ($(command -v $1))"
        return 0
    else
        print_warning "$1 is not installed"
        return 1
    fi
}

################################################################################
# System Requirements Check
################################################################################

check_system_requirements() {
    print_header "📋 Checking System Requirements"
    
    # Check OS
    if [[ ! -f /etc/os-release ]]; then
        print_error "Cannot detect OS. This script requires Ubuntu/Debian-based system."
        exit 1
    fi
    
    source /etc/os-release
    print_info "Operating System: $NAME $VERSION"
    
    # Check if running as root
    if [[ $EUID -eq 0 ]]; then
        print_error "This script should NOT be run as root. Please run as regular user with sudo privileges."
        exit 1
    fi
    
    # Check sudo access
    if ! sudo -n true 2>/dev/null; then
        print_info "This script requires sudo privileges. You may be prompted for your password."
        sudo -v
    fi
    
    # Check system resources
    total_memory=$(free -g | awk '/^Mem:/{print $2}')
    if [[ $total_memory -lt 4 ]]; then
        print_warning "System has less than 4GB RAM. Minimum 8GB recommended."
    else
        print_success "System has ${total_memory}GB RAM"
    fi
    
    # Check disk space
    available_space=$(df -BG . | awk 'NR==2 {print $4}' | sed 's/G//')
    if [[ $available_space -lt 20 ]]; then
        print_warning "Available disk space is less than 20GB. System requires at least 20GB free space."
    else
        print_success "Available disk space: ${available_space}GB"
    fi
    
    print_success "System requirements check completed"
}

################################################################################
# Install System Dependencies
################################################################################

install_system_dependencies() {
    print_header "📦 Installing System Dependencies"
    
    print_info "Updating package list..."
    sudo apt-get update -qq
    
    print_info "Installing essential packages..."
    sudo apt-get install -y \
        curl \
        wget \
        git \
        build-essential \
        software-properties-common \
        apt-transport-https \
        ca-certificates \
        gnupg \
        lsb-release \
        jq \
        unzip \
        python3-pip \
        python3-venv \
        python3-dev \
        libpq-dev \
        libcairo2-dev \
        libpango1.0-dev \
        libjpeg-dev \
        libgif-dev \
        librsvg2-dev \
        pkg-config \
        vim \
        net-tools \
        > /dev/null 2>&1
    
    print_success "System dependencies installed"
}

################################################################################
# Install Docker
################################################################################

install_docker() {
    print_header "🐳 Installing Docker"
    
    if check_command docker; then
        DOCKER_VERSION=$(docker --version)
        print_info "Current version: $DOCKER_VERSION"
        return 0
    fi
    
    print_info "Installing Docker..."
    
    # Remove old versions
    sudo apt-get remove -y docker docker-engine docker.io containerd runc 2>/dev/null || true
    
    # Add Docker's official GPG key
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg
    
    # Set up the stable repository
    echo \
        "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu \
        $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
    
    # Install Docker Engine
    sudo apt-get update -qq
    sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-compose
    
    # Add user to docker group
    sudo usermod -aG docker $USER
    
    # Start and enable Docker
    sudo systemctl start docker
    sudo systemctl enable docker
    
    print_success "Docker installed successfully"
    print_warning "You may need to log out and back in for docker group membership to take effect"
}

################################################################################
# Install Docker Compose
################################################################################

install_docker_compose() {
    print_header "🐙 Installing Docker Compose"
    
    if check_command docker-compose; then
        return 0
    fi
    
    print_info "Installing Docker Compose..."
    
    # Install docker-compose
    sudo curl -L "https://github.com/docker/compose/releases/download/v2.23.0/docker-compose-$(uname -s)-$(uname -m)" \
        -o /usr/local/bin/docker-compose
    
    sudo chmod +x /usr/local/bin/docker-compose
    
    print_success "Docker Compose installed"
}

################################################################################
# Install Node.js
################################################################################

install_nodejs() {
    print_header "📗 Installing Node.js"
    
    if check_command node; then
        NODE_CURRENT=$(node --version)
        print_info "Current version: $NODE_CURRENT"
        return 0
    fi
    
    print_info "Installing Node.js v${NODE_VERSION}..."
    
    # Install NodeSource repository
    curl -fsSL https://deb.nodesource.com/setup_${NODE_VERSION}.x | sudo -E bash -
    
    # Install Node.js
    sudo apt-get install -y nodejs
    
    print_success "Node.js installed: $(node --version)"
    print_success "npm installed: $(npm --version)"
}

################################################################################
# Install Go
################################################################################

install_go() {
    print_header "🐹 Installing Go"
    
    if check_command go; then
        GO_CURRENT=$(go version | awk '{print $3}')
        print_info "Current version: $GO_CURRENT"
        return 0
    fi
    
    print_info "Installing Go ${GO_VERSION}..."
    
    # Download Go
    cd /tmp
    wget -q https://golang.org/dl/go${GO_VERSION}.linux-amd64.tar.gz
    
    # Remove old installation
    sudo rm -rf /usr/local/go
    
    # Extract
    sudo tar -C /usr/local -xzf go${GO_VERSION}.linux-amd64.tar.gz
    
    # Add to PATH
    if ! grep -q '/usr/local/go/bin' ~/.bashrc; then
        echo 'export PATH=$PATH:/usr/local/go/bin' >> ~/.bashrc
        echo 'export GOPATH=$HOME/go' >> ~/.bashrc
        echo 'export PATH=$PATH:$GOPATH/bin' >> ~/.bashrc
    fi
    
    export PATH=$PATH:/usr/local/go/bin
    export GOPATH=$HOME/go
    export PATH=$PATH:$GOPATH/bin
    
    print_success "Go installed: $(go version)"
}

################################################################################
# Install Hyperledger Fabric Binaries
################################################################################

install_fabric_binaries() {
    print_header "⛓️  Installing Hyperledger Fabric Binaries"
    
    FABRIC_BIN_DIR="$HOME/fabric-samples/bin"
    
    if [[ -f "$FABRIC_BIN_DIR/peer" ]]; then
        print_success "Fabric binaries already installed"
        return 0
    fi
    
    print_info "Downloading Fabric binaries v${FABRIC_VERSION}..."
    
    cd $HOME
    curl -sSL https://bit.ly/2ysbOFE | bash -s -- ${FABRIC_VERSION} 1.5.0 -d -s
    
    # Add to PATH
    if ! grep -q 'fabric-samples/bin' ~/.bashrc; then
        echo 'export PATH=$HOME/fabric-samples/bin:$PATH' >> ~/.bashrc
    fi
    
    export PATH=$HOME/fabric-samples/bin:$PATH
    
    print_success "Fabric binaries installed"
}

################################################################################
# Clone Repository
################################################################################

clone_repository() {
    print_header "📥 Cloning Repository"
    
    if [[ -d "$PROJECT_DIR" ]]; then
        print_warning "Project directory already exists: $PROJECT_DIR"
        read -p "Do you want to remove it and clone fresh? (y/n): " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            print_info "Removing existing directory..."
            rm -rf "$PROJECT_DIR"
        else
            print_info "Using existing directory"
            cd "$PROJECT_DIR"
            return 0
        fi
    fi
    
    print_info "Cloning repository..."
    cd $HOME
    
    # Option 1: Clone from GitHub (if public)
    # git clone https://github.com/prabhatbarnwal1/LandRecords-Hyperledger.git $PROJECT_NAME
    
    # Option 2: User provides repository URL
    read -p "Enter repository URL (or press Enter to skip): " REPO_URL
    if [[ -n "$REPO_URL" ]]; then
        git clone "$REPO_URL" "$PROJECT_NAME"
        print_success "Repository cloned successfully"
    else
        print_warning "Repository cloning skipped. Please manually copy project files to: $PROJECT_DIR"
        mkdir -p "$PROJECT_DIR"
        print_info "Copy your project files and run this script again"
        exit 0
    fi
    
    cd "$PROJECT_DIR"
}

################################################################################
# Setup Python Virtual Environment
################################################################################

setup_python_venv() {
    print_header "🐍 Setting Up Python Virtual Environment"
    
    cd "$PROJECT_DIR"
    
    if [[ -d "venv" ]]; then
        print_warning "Virtual environment already exists"
        read -p "Do you want to recreate it? (y/n): " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            rm -rf venv
        else
            return 0
        fi
    fi
    
    print_info "Creating virtual environment..."
    python3 -m venv venv
    
    print_info "Activating virtual environment..."
    source venv/bin/activate
    
    print_info "Upgrading pip..."
    pip install --upgrade pip -q
    
    if [[ -f "myproject/requirements.txt" ]]; then
        print_info "Installing Python dependencies..."
        pip install -r myproject/requirements.txt -q
        print_success "Python dependencies installed"
    else
        print_warning "requirements.txt not found. Skipping dependency installation."
    fi
    
    print_success "Python virtual environment setup completed"
}

################################################################################
# Configure Environment Variables
################################################################################

configure_environment() {
    print_header "⚙️  Configuring Environment Variables"
    
    cd "$PROJECT_DIR/myproject"
    
    if [[ -f ".env" ]]; then
        print_warning ".env file already exists"
        return 0
    fi
    
    print_info "Creating .env file..."
    
    cat > .env << 'EOF'
# Django Settings
SECRET_KEY=your-secret-key-here-change-this-in-production
DEBUG=True
ALLOWED_HOSTS=localhost,127.0.0.1

# Database Settings (SQLite by default)
DATABASE_ENGINE=django.db.backends.sqlite3
DATABASE_NAME=db.sqlite3

# Blockchain API
FABRIC_API_URL=http://localhost:3000/api/documents

# IPFS-Pinata Configuration
PINATA_API_KEY=your_pinata_api_key_here
PINATA_SECRET_API_KEY=your_pinata_secret_key_here

# Email Configuration (Optional)
EMAIL_BACKEND=django.core.mail.backends.console.EmailBackend

# Media and Static Files
MEDIA_ROOT=media/
STATIC_ROOT=staticfiles/
EOF
    
    print_success ".env file created"
    print_warning "⚠️  IMPORTANT: Update the following in .env file:"
    print_info "   1. SECRET_KEY - Generate a new secret key"
    print_info "   2. PINATA_API_KEY - Get from https://pinata.cloud"
    print_info "   3. PINATA_SECRET_API_KEY - Get from https://pinata.cloud"
    print_info ""
    print_info "To generate SECRET_KEY, run:"
    print_info "   python3 -c 'from django.core.management.utils import get_random_secret_key; print(get_random_secret_key())'"
}

################################################################################
# Setup Django Database
################################################################################

setup_django_database() {
    print_header "🗄️  Setting Up Django Database"
    
    cd "$PROJECT_DIR/myproject"
    
    # Activate virtual environment
    source "$PROJECT_DIR/venv/bin/activate"
    
    print_info "Running database migrations..."
    python3 manage.py migrate
    
    print_info "Creating Django superuser..."
    print_warning "You will be prompted to create an admin account"
    
    # Check if superuser already exists
    if python3 manage.py shell -c "from django.contrib.auth import get_user_model; User = get_user_model(); print(User.objects.filter(is_superuser=True).exists())" | grep -q "True"; then
        print_success "Superuser already exists"
    else
        python3 manage.py createsuperuser --noinput --username admin --email admin@landrecord.com 2>/dev/null || \
        python3 manage.py createsuperuser
    fi
    
    print_info "Collecting static files..."
    python3 manage.py collectstatic --noinput
    
    print_success "Django database setup completed"
}

################################################################################
# Setup Blockchain Network
################################################################################

setup_blockchain_network() {
    print_header "⛓️  Setting Up Blockchain Network"
    
    cd "$PROJECT_DIR/fabric-network"
    
    print_info "Generating crypto materials..."
    ./network.sh down
    ./network.sh up
    
    print_success "Blockchain network started"
}

################################################################################
# Deploy Chaincode
################################################################################

deploy_chaincode() {
    print_header "📜 Deploying Chaincode v7.0"
    
    cd "$PROJECT_DIR/fabric-network/chaincode/landrecord"
    
    print_info "Vendoring Go dependencies..."
    go mod vendor
    
    cd "$PROJECT_DIR/fabric-network"
    
    print_info "Packaging chaincode..."
    docker exec cli peer lifecycle chaincode package landrecord_v7.tar.gz \
        --path /opt/gopath/src/github.com/chaincode/landrecord \
        --lang golang \
        --label landrecord_7.0
    
    print_info "Installing on peer0.citizen..."
    docker exec cli peer lifecycle chaincode install landrecord_v7.tar.gz
    
    print_info "Installing on peer0.verifier..."
    docker exec -e CORE_PEER_ADDRESS=peer0.verifier.landrecord.com:9051 \
        -e CORE_PEER_LOCALMSPID=VerifierMSP \
        -e CORE_PEER_TLS_ROOTCERT_FILE=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/verifier.landrecord.com/peers/peer0.verifier.landrecord.com/tls/ca.crt \
        -e CORE_PEER_MSPCONFIGPATH=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/verifier.landrecord.com/users/Admin@verifier.landrecord.com/msp \
        cli peer lifecycle chaincode install landrecord_v7.tar.gz
    
    # Get package ID
    PACKAGE_ID=$(docker exec cli peer lifecycle chaincode queryinstalled | grep landrecord_7.0 | awk '{print $3}' | sed 's/,$//')
    
    print_info "Approving chaincode for CitizenMSP..."
    docker exec cli peer lifecycle chaincode approveformyorg \
        --channelID landrecordchannel \
        --name landrecord \
        --version 7.0 \
        --package-id $PACKAGE_ID \
        --sequence 7 \
        --tls \
        --cafile /opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/ordererOrganizations/landrecord.com/orderers/orderer.landrecord.com/msp/tlscacerts/tlsca.landrecord.com-cert.pem
    
    print_info "Approving chaincode for VerifierMSP..."
    docker exec -e CORE_PEER_ADDRESS=peer0.verifier.landrecord.com:9051 \
        -e CORE_PEER_LOCALMSPID=VerifierMSP \
        -e CORE_PEER_TLS_ROOTCERT_FILE=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/verifier.landrecord.com/peers/peer0.verifier.landrecord.com/tls/ca.crt \
        -e CORE_PEER_MSPCONFIGPATH=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/verifier.landrecord.com/users/Admin@verifier.landrecord.com/msp \
        cli peer lifecycle chaincode approveformyorg \
        --channelID landrecordchannel \
        --name landrecord \
        --version 7.0 \
        --package-id $PACKAGE_ID \
        --sequence 7 \
        --tls \
        --cafile /opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/ordererOrganizations/landrecord.com/orderers/orderer.landrecord.com/msp/tlscacerts/tlsca.landrecord.com-cert.pem
    
    print_info "Committing chaincode to channel..."
    docker exec cli peer lifecycle chaincode commit \
        --channelID landrecordchannel \
        --name landrecord \
        --version 7.0 \
        --sequence 7 \
        --tls \
        --cafile /opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/ordererOrganizations/landrecord.com/orderers/orderer.landrecord.com/msp/tlscacerts/tlsca.landrecord.com-cert.pem \
        --peerAddresses peer0.citizen.landrecord.com:7051 \
        --tlsRootCertFiles /opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/citizen.landrecord.com/peers/peer0.citizen.landrecord.com/tls/ca.crt \
        --peerAddresses peer0.verifier.landrecord.com:9051 \
        --tlsRootCertFiles /opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/verifier.landrecord.com/peers/peer0.verifier.landrecord.com/tls/ca.crt
    
    print_success "Chaincode v7.0 deployed successfully"
}

################################################################################
# Install Node.js Dependencies
################################################################################

install_node_dependencies() {
    print_header "📦 Installing Node.js Dependencies"
    
    cd "$PROJECT_DIR/fabric-network/api-server"
    
    if [[ -f "package.json" ]]; then
        print_info "Installing npm packages..."
        npm install
        print_success "Node.js dependencies installed"
    else
        print_warning "package.json not found"
    fi
}

################################################################################
# Create Systemd Services (Optional)
################################################################################

create_systemd_services() {
    print_header "🔧 Creating Systemd Services (Optional)"
    
    read -p "Do you want to create systemd services for auto-start? (y/n): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        print_info "Skipping systemd service creation"
        return 0
    fi
    
    # API Server Service
    sudo tee /etc/systemd/system/landrecord-api.service > /dev/null << EOF
[Unit]
Description=Land Record API Server
After=docker.service
Requires=docker.service

[Service]
Type=simple
User=$USER
WorkingDirectory=$PROJECT_DIR/fabric-network/api-server
ExecStart=/usr/bin/node server-blockchain.js
Restart=always

[Install]
WantedBy=multi-user.target
EOF
    
    # Django Service
    sudo tee /etc/systemd/system/landrecord-django.service > /dev/null << EOF
[Unit]
Description=Land Record Django Server
After=network.target

[Service]
Type=simple
User=$USER
WorkingDirectory=$PROJECT_DIR/myproject
ExecStart=$PROJECT_DIR/venv/bin/python manage.py runserver 0.0.0.0:8000
Restart=always

[Install]
WantedBy=multi-user.target
EOF
    
    sudo systemctl daemon-reload
    
    print_success "Systemd services created"
    print_info "To enable services:"
    print_info "   sudo systemctl enable landrecord-api"
    print_info "   sudo systemctl enable landrecord-django"
    print_info "   sudo systemctl start landrecord-api"
    print_info "   sudo systemctl start landrecord-django"
}

################################################################################
# Create Helper Scripts
################################################################################

create_helper_scripts() {
    print_header "📝 Creating Helper Scripts"
    
    cd "$PROJECT_DIR"
    
    # Make all scripts executable
    chmod +x *.sh 2>/dev/null || true
    
    print_success "Helper scripts configured"
}

################################################################################
# Final Verification
################################################################################

final_verification() {
    print_header "✅ Final Verification"
    
    print_info "Checking Docker containers..."
    docker ps --format "table {{.Names}}\t{{.Status}}" | grep -E "peer|orderer|cli"
    
    print_info "Checking chaincode deployment..."
    docker exec cli peer lifecycle chaincode querycommitted \
        --channelID landrecordchannel \
        --name landrecord 2>/dev/null || print_warning "Chaincode verification failed"
    
    print_info "Checking API server..."
    if curl -s http://localhost:3000/health > /dev/null 2>&1; then
        print_success "API server is running"
    else
        print_warning "API server not running. Start with: cd fabric-network/api-server && node server-blockchain.js"
    fi
    
    print_info "Checking Django..."
    if curl -s http://localhost:8000 > /dev/null 2>&1; then
        print_success "Django is running"
    else
        print_warning "Django not running. Start with: cd myproject && python manage.py runserver"
    fi
}

################################################################################
# Main Installation Flow
################################################################################

main() {
    clear
    
    cat << 'EOF'
╔═══════════════════════════════════════════════════════════════════╗
║                                                                   ║
║        🏛️  LAND RECORD MANAGEMENT SYSTEM - SETUP SCRIPT          ║
║                                                                   ║
║           Automated Installation for New PC/Server               ║
║                                                                   ║
╚═══════════════════════════════════════════════════════════════════╝

This script will install and configure:
  • Docker & Docker Compose
  • Node.js & npm
  • Go programming language
  • Hyperledger Fabric binaries
  • Python virtual environment
  • Django application
  • Blockchain network
  • Chaincode v7.0
  • All dependencies

⏱️  Estimated time: 15-30 minutes

EOF
    
    read -p "Press Enter to continue or Ctrl+C to cancel..."
    
    # Installation steps
    check_system_requirements
    install_system_dependencies
    install_docker
    install_docker_compose
    install_nodejs
    install_go
    install_fabric_binaries
    clone_repository
    setup_python_venv
    configure_environment
    install_node_dependencies
    setup_django_database
    setup_blockchain_network
    deploy_chaincode
    create_helper_scripts
    create_systemd_services
    final_verification
    
    # Print completion message
    print_header "🎉 INSTALLATION COMPLETED"
    
    cat << EOF

${GREEN}✅ Land Record System has been successfully installed!${NC}

📋 NEXT STEPS:

1. Configure IPFS-Pinata:
   ${CYAN}Edit: $PROJECT_DIR/myproject/.env${NC}
   - Add your PINATA_API_KEY
   - Add your PINATA_SECRET_API_KEY
   - Get keys from: https://pinata.cloud

2. Start the system:
   ${CYAN}cd $PROJECT_DIR${NC}
   ${CYAN}bash start-all-services.sh${NC}

3. Access the application:
   ${CYAN}http://localhost:8000${NC}

4. Admin panel:
   ${CYAN}http://localhost:8000/admin${NC}
   Username: admin
   Password: (set during installation)

5. API documentation:
   ${CYAN}See: $PROJECT_DIR/README.md${NC}

📚 IMPORTANT DOCUMENTS:
   • INTEGRATION_TEST_RESULTS.md - Test results
   • PATTA_IPFS_INTEGRATION_GUIDE.md - IPFS setup
   • AUTHORITY_IDS_REFERENCE.md - User roles
   • QUICK_START.md - Getting started

🔧 USEFUL COMMANDS:
   Start:  bash start-all-services.sh
   Stop:   bash stop-project.sh
   Logs:   tail -f /tmp/django.log
   Query:  python3 query_blockchain_worldstate.py

${YELLOW}⚠️  NOTE:${NC}
   - Log out and back in for Docker group to take effect
   - Update .env file with your API keys
   - Review security settings before production deployment

${GREEN}Happy coding! 🚀${NC}

EOF
}

# Run main installation
main "$@"
