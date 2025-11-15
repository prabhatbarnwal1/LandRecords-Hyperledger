#!/bin/bash

# Network configuration script for Hyperledger Fabric Land Record System

export PATH=${PWD}/../bin:$PATH
export FABRIC_CFG_PATH=${PWD}/configtx
export VERBOSE=false

# Print the usage message
function printHelp() {
  echo "Usage: "
  echo "  network.sh <Mode> [Flags]"
  echo "    <Mode>"
  echo "      - 'up' - bring up fabric network with docker-compose"
  echo "      - 'down' - clear the network with docker-compose down"
  echo "      - 'restart' - restart the network"
  echo "      - 'createChannel' - create a channel"
  echo "      - 'deployCC' - deploy the chaincode"
  echo "      - 'enrollUsers' - enroll users for both organizations"
  echo
  echo "    Flags:"
  echo "    -c <channel name> - channel name to use (defaults to 'landrecordchannel')"
  echo "    -ccn <chaincode name> - chaincode name (defaults to 'landrecord')"
  echo "    -ccv <chaincode version> - chaincode version (defaults to '1.0')"
  echo "    -ccp <chaincode path> - chaincode path (defaults to '../chaincode/landrecord')"
  echo
  echo " Examples:"
  echo "   network.sh up"
  echo "   network.sh createChannel"
  echo "   network.sh deployCC"
  echo "   network.sh down"
}

# Obtain CONTAINER_IDS and remove them
function clearContainers() {
  CONTAINER_IDS=$(docker ps -a | awk '($2 ~ /dev-peer.*landrecord.*/) {print $1}')
  if [ -z "$CONTAINER_IDS" -o "$CONTAINER_IDS" == " " ]; then
    echo "---- No containers available for deletion ----"
  else
    docker rm -f $CONTAINER_IDS
  fi
}

# Delete any images that were generated as a part of this setup
function removeUnwantedImages() {
  DOCKER_IMAGE_IDS=$(docker images | awk '($1 ~ /dev-peer.*landrecord.*/) {print $3}')
  if [ -z "$DOCKER_IMAGE_IDS" -o "$DOCKER_IMAGE_IDS" == " " ]; then
    echo "---- No images available for deletion ----"
  else
    docker rmi -f $DOCKER_IMAGE_IDS
  fi
}

# Bring up the network
function networkUp() {
  echo "Bringing up network..."
  
  # Generate crypto material
  echo "Generating crypto material..."
  cryptogen generate --config=./crypto-config.yaml --output="organizations"
  
  # Generate genesis block and channel transaction
  echo "Generating genesis block..."
  configtxgen -profile TwoOrgsOrdererGenesis -channelID system-channel -outputBlock ./system-genesis-block/genesis.block
  
  # Start docker containers
  docker-compose -f docker-compose.yaml up -d
  
  echo "Network is up!"
}

# Bring down the network
function networkDown() {
  echo "Bringing down network..."
  docker-compose -f docker-compose.yaml down --volumes --remove-orphans
  
  # Cleanup
  clearContainers
  removeUnwantedImages
  
  # Remove crypto material and channel artifacts
  rm -rf organizations/peerOrganizations
  rm -rf organizations/ordererOrganizations
  rm -rf system-genesis-block/*
  rm -rf channel-artifacts/*
  
  echo "Network is down!"
}

# Create channel
function createChannel() {
  echo "Creating channel ${CHANNEL_NAME}..."
  
  # Generate channel configuration transaction
  configtxgen -profile TwoOrgsChannel -outputCreateChannelTx ./channel-artifacts/${CHANNEL_NAME}.tx -channelID $CHANNEL_NAME
  
  # Create channel
  docker exec cli peer channel create -o orderer.landrecord.com:7050 -c $CHANNEL_NAME -f ./channel-artifacts/${CHANNEL_NAME}.tx --tls --cafile /opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/ordererOrganizations/landrecord.com/orderers/orderer.landrecord.com/msp/tlscacerts/tlsca.landrecord.com-cert.pem
  
  # Join peers to channel
  echo "Joining CitizenOrg peer to channel..."
  docker exec -e CORE_PEER_LOCALMSPID="CitizenMSP" -e CORE_PEER_ADDRESS=peer0.citizen.landrecord.com:7051 -e CORE_PEER_TLS_ROOTCERT_FILE=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/citizen.landrecord.com/peers/peer0.citizen.landrecord.com/tls/ca.crt -e CORE_PEER_MSPCONFIGPATH=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/citizen.landrecord.com/users/Admin@citizen.landrecord.com/msp cli peer channel join -b ${CHANNEL_NAME}.block
  
  echo "Joining VerifierOrg peer to channel..."
  docker exec -e CORE_PEER_LOCALMSPID="VerifierMSP" -e CORE_PEER_ADDRESS=peer0.verifier.landrecord.com:9051 -e CORE_PEER_TLS_ROOTCERT_FILE=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/verifier.landrecord.com/peers/peer0.verifier.landrecord.com/tls/ca.crt -e CORE_PEER_MSPCONFIGPATH=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/verifier.landrecord.com/users/Admin@verifier.landrecord.com/msp cli peer channel join -b ${CHANNEL_NAME}.block
  
  echo "Channel created and peers joined!"
}

# Deploy chaincode
function deployChaincode() {
  echo "Deploying chaincode ${CC_NAME}..."
  
  # Package chaincode
  echo "Packaging chaincode..."
  docker exec cli peer lifecycle chaincode package ${CC_NAME}.tar.gz --path ${CC_SRC_PATH} --lang golang --label ${CC_NAME}_${CC_VERSION}
  
  # Install on CitizenOrg peer
  echo "Installing chaincode on CitizenOrg peer..."
  docker exec -e CORE_PEER_LOCALMSPID="CitizenMSP" -e CORE_PEER_ADDRESS=peer0.citizen.landrecord.com:7051 -e CORE_PEER_TLS_ROOTCERT_FILE=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/citizen.landrecord.com/peers/peer0.citizen.landrecord.com/tls/ca.crt -e CORE_PEER_MSPCONFIGPATH=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/citizen.landrecord.com/users/Admin@citizen.landrecord.com/msp cli peer lifecycle chaincode install ${CC_NAME}.tar.gz
  
  # Install on VerifierOrg peer
  echo "Installing chaincode on VerifierOrg peer..."
  docker exec -e CORE_PEER_LOCALMSPID="VerifierMSP" -e CORE_PEER_ADDRESS=peer0.verifier.landrecord.com:9051 -e CORE_PEER_TLS_ROOTCERT_FILE=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/verifier.landrecord.com/peers/peer0.verifier.landrecord.com/tls/ca.crt -e CORE_PEER_MSPCONFIGPATH=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/verifier.landrecord.com/users/Admin@verifier.landrecord.com/msp cli peer lifecycle chaincode install ${CC_NAME}.tar.gz
  
  # Query installed chaincode to get package ID
  echo "Querying installed chaincode..."
  CC_PACKAGE_ID=$(docker exec -e CORE_PEER_LOCALMSPID="CitizenMSP" -e CORE_PEER_ADDRESS=peer0.citizen.landrecord.com:7051 -e CORE_PEER_TLS_ROOTCERT_FILE=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/citizen.landrecord.com/peers/peer0.citizen.landrecord.com/tls/ca.crt -e CORE_PEER_MSPCONFIGPATH=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/citizen.landrecord.com/users/Admin@citizen.landrecord.com/msp cli peer lifecycle chaincode queryinstalled | grep ${CC_NAME}_${CC_VERSION} | sed 's/^Package ID: //' | sed 's/, Label:.*//')
  
  echo "Package ID: ${CC_PACKAGE_ID}"
  
  # Approve chaincode for CitizenOrg
  echo "Approving chaincode for CitizenOrg..."
  docker exec -e CORE_PEER_LOCALMSPID="CitizenMSP" -e CORE_PEER_ADDRESS=peer0.citizen.landrecord.com:7051 -e CORE_PEER_TLS_ROOTCERT_FILE=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/citizen.landrecord.com/peers/peer0.citizen.landrecord.com/tls/ca.crt -e CORE_PEER_MSPCONFIGPATH=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/citizen.landrecord.com/users/Admin@citizen.landrecord.com/msp cli peer lifecycle chaincode approveformyorg -o orderer.landrecord.com:7050 --tls --cafile /opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/ordererOrganizations/landrecord.com/orderers/orderer.landrecord.com/msp/tlscacerts/tlsca.landrecord.com-cert.pem --channelID $CHANNEL_NAME --name ${CC_NAME} --version ${CC_VERSION} --package-id ${CC_PACKAGE_ID} --sequence 1
  
  # Approve chaincode for VerifierOrg
  echo "Approving chaincode for VerifierOrg..."
  docker exec -e CORE_PEER_LOCALMSPID="VerifierMSP" -e CORE_PEER_ADDRESS=peer0.verifier.landrecord.com:9051 -e CORE_PEER_TLS_ROOTCERT_FILE=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/verifier.landrecord.com/peers/peer0.verifier.landrecord.com/tls/ca.crt -e CORE_PEER_MSPCONFIGPATH=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/verifier.landrecord.com/users/Admin@verifier.landrecord.com/msp cli peer lifecycle chaincode approveformyorg -o orderer.landrecord.com:7050 --tls --cafile /opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/ordererOrganizations/landrecord.com/orderers/orderer.landrecord.com/msp/tlscacerts/tlsca.landrecord.com-cert.pem --channelID $CHANNEL_NAME --name ${CC_NAME} --version ${CC_VERSION} --package-id ${CC_PACKAGE_ID} --sequence 1
  
  # Commit chaincode
  echo "Committing chaincode..."
  docker exec cli peer lifecycle chaincode commit -o orderer.landrecord.com:7050 --tls --cafile /opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/ordererOrganizations/landrecord.com/orderers/orderer.landrecord.com/msp/tlscacerts/tlsca.landrecord.com-cert.pem --channelID $CHANNEL_NAME --name ${CC_NAME} --version ${CC_VERSION} --sequence 1 --peerAddresses peer0.citizen.landrecord.com:7051 --tlsRootCertFiles /opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/citizen.landrecord.com/peers/peer0.citizen.landrecord.com/tls/ca.crt --peerAddresses peer0.verifier.landrecord.com:9051 --tlsRootCertFiles /opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/verifier.landrecord.com/peers/peer0.verifier.landrecord.com/tls/ca.crt
  
  echo "Chaincode deployed successfully!"
}

# Default values
CHANNEL_NAME="landrecordchannel"
CC_NAME="landrecord"
CC_VERSION="1.0"
CC_SRC_PATH="../chaincode/landrecord"

# Parse commandline args
if [[ $# -lt 1 ]] ; then
  printHelp
  exit 0
else
  MODE=$1
  shift
fi

# Parse flags
while [[ $# -ge 1 ]] ; do
  key="$1"
  case $key in
  -c )
    CHANNEL_NAME="$2"
    shift
    ;;
  -ccn )
    CC_NAME="$2"
    shift
    ;;
  -ccv )
    CC_VERSION="$2"
    shift
    ;;
  -ccp )
    CC_SRC_PATH="$2"
    shift
    ;;
  * )
    echo "Unknown flag: $key"
    printHelp
    exit 1
    ;;
  esac
  shift
done

# Determine mode of operation
if [ "${MODE}" == "up" ]; then
  networkUp
elif [ "${MODE}" == "down" ]; then
  networkDown
elif [ "${MODE}" == "restart" ]; then
  networkDown
  networkUp
elif [ "${MODE}" == "createChannel" ]; then
  createChannel
elif [ "${MODE}" == "deployCC" ]; then
  deployChaincode
else
  printHelp
  exit 1
fi
