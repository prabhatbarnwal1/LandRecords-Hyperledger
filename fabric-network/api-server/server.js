const express = require('express');
const { Gateway, Wallets } = require('fabric-network');
const path = require('path');
const fs = require('fs');
const cors = require('cors');
const multer = require('multer');
const FormData = require('form-data');
const axios = require('axios');
require('dotenv').config();

const app = express();
app.use(cors());
app.use(express.json());

const PORT = process.env.PORT || 3000;
const CHANNEL_NAME = 'landrecordchannel';
const CHAINCODE_NAME = 'landrecord';

// Pinata configuration
const PINATA_API_KEY = process.env.PINATA_API_KEY;
const PINATA_SECRET_KEY = process.env.PINATA_SECRET_API_KEY;
const PINATA_API_URL = 'https://api.pinata.cloud/pinning/pinFileToIPFS';

// Multer configuration for file uploads
const upload = multer({ dest: 'uploads/' });

// Helper function to get contract
async function getContract(userType = 'citizen') {
    try {
        // Load connection profile
        const ccpPath = path.resolve(__dirname, '..', 'organizations', 'peerOrganizations', 
            `${userType}.landrecord.com`, `connection-${userType}.json`);
        const ccp = JSON.parse(fs.readFileSync(ccpPath, 'utf8'));

        // Create wallet
        const walletPath = path.join(process.cwd(), `wallet-${userType}`);
        const wallet = await Wallets.newFileSystemWallet(walletPath);

        // Check identity exists
        const identity = await wallet.get(userType === 'citizen' ? 'citizenUser' : 'verifierUser');
        if (!identity) {
            throw new Error(`Identity not found in wallet for ${userType}`);
        }

        // Connect to gateway
        const gateway = new Gateway();
        await gateway.connect(ccp, {
            wallet,
            identity: userType === 'citizen' ? 'citizenUser' : 'verifierUser',
            discovery: { enabled: true, asLocalhost: true }
        });

        // Get network and contract
        const network = await gateway.getNetwork(CHANNEL_NAME);
        const contract = network.getContract(CHAINCODE_NAME);

        return { contract, gateway };
    } catch (error) {
        console.error(`Failed to get contract: ${error}`);
        throw error;
    }
}

// Upload file to Pinata IPFS
async function uploadToPinata(filePath, fileName) {
    try {
        const formData = new FormData();
        formData.append('file', fs.createReadStream(filePath));

        const metadata = JSON.stringify({
            name: fileName,
        });
        formData.append('pinataMetadata', metadata);

        const response = await axios.post(PINATA_API_URL, formData, {
            maxBodyLength: 'Infinity',
            headers: {
                'Content-Type': `multipart/form-data; boundary=${formData._boundary}`,
                'pinata_api_key': PINATA_API_KEY,
                'pinata_secret_api_key': PINATA_SECRET_KEY
            }
        });

        return response.data.IpfsHash;
    } catch (error) {
        console.error('Error uploading to Pinata:', error);
        throw error;
    }
}

// API Routes

// Submit a new land document
app.post('/api/documents/submit', upload.single('document'), async (req, res) => {
    try {
        const {
            receiptNumber, fullName, email, phoneNumber, aadharNumber,
            dob, ownerName, surveyNumber, area, address, state, city, pincode
        } = req.body;

        // Upload document to IPFS
        let ipfsHash = '';
        if (req.file) {
            ipfsHash = await uploadToPinata(req.file.path, req.file.originalname);
            // Clean up uploaded file
            fs.unlinkSync(req.file.path);
        }

        // Submit to blockchain
        const { contract, gateway } = await getContract('citizen');
        
        await contract.submitTransaction(
            'SubmitDocument',
            receiptNumber, fullName, email, phoneNumber, aadharNumber,
            dob, ownerName, surveyNumber, area, address, state, city, pincode, ipfsHash
        );

        await gateway.disconnect();

        res.json({
            success: true,
            message: 'Document submitted successfully',
            receiptNumber: receiptNumber,
            ipfsHash: ipfsHash
        });
    } catch (error) {
        console.error('Submit document error:', error);
        res.status(500).json({
            success: false,
            message: error.message
        });
    }
});

// Get document by receipt number
app.get('/api/documents/:receiptNumber', async (req, res) => {
    try {
        const { receiptNumber } = req.params;
        const { contract, gateway } = await getContract('citizen');

        const result = await contract.evaluateTransaction('GetDocument', receiptNumber);
        await gateway.disconnect();

        res.json({
            success: true,
            document: JSON.parse(result.toString())
        });
    } catch (error) {
        console.error('Get document error:', error);
        res.status(500).json({
            success: false,
            message: error.message
        });
    }
});

// Get all pending documents (for verifier)
app.get('/api/documents/pending', async (req, res) => {
    try {
        const { contract, gateway } = await getContract('verifier');

        const result = await contract.evaluateTransaction('GetDocumentsByStatus', 'submitted');
        await gateway.disconnect();

        res.json({
            success: true,
            documents: JSON.parse(result.toString())
        });
    } catch (error) {
        console.error('Get pending documents error:', error);
        res.status(500).json({
            success: false,
            message: error.message
        });
    }
});

// Verify a document
app.post('/api/documents/verify', async (req, res) => {
    try {
        const { receiptNumber, verifierID, remarks } = req.body;
        const { contract, gateway } = await getContract('verifier');

        await contract.submitTransaction('VerifyDocument', receiptNumber, verifierID, remarks);
        await gateway.disconnect();

        res.json({
            success: true,
            message: 'Document verified successfully',
            receiptNumber: receiptNumber
        });
    } catch (error) {
        console.error('Verify document error:', error);
        res.status(500).json({
            success: false,
            message: error.message
        });
    }
});

// Reject a document
app.post('/api/documents/reject', async (req, res) => {
    try {
        const { receiptNumber, verifierID, remarks } = req.body;
        const { contract, gateway } = await getContract('verifier');

        await contract.submitTransaction('RejectDocument', receiptNumber, verifierID, remarks);
        await gateway.disconnect();

        res.json({
            success: true,
            message: 'Document rejected',
            receiptNumber: receiptNumber
        });
    } catch (error) {
        console.error('Reject document error:', error);
        res.status(500).json({
            success: false,
            message: error.message
        });
    }
});

// Get document history
app.get('/api/documents/:receiptNumber/history', async (req, res) => {
    try {
        const { receiptNumber } = req.params;
        const { contract, gateway } = await getContract('citizen');

        const result = await contract.evaluateTransaction('GetDocumentHistory', receiptNumber);
        await gateway.disconnect();

        res.json({
            success: true,
            history: JSON.parse(result.toString())
        });
    } catch (error) {
        console.error('Get document history error:', error);
        res.status(500).json({
            success: false,
            message: error.message
        });
    }
});

// Get all verified documents
app.get('/api/documents/verified', async (req, res) => {
    try {
        const { contract, gateway } = await getContract('verifier');

        const result = await contract.evaluateTransaction('GetDocumentsByStatus', 'verified');
        await gateway.disconnect();

        res.json({
            success: true,
            documents: JSON.parse(result.toString())
        });
    } catch (error) {
        console.error('Get verified documents error:', error);
        res.status(500).json({
            success: false,
            message: error.message
        });
    }
});

// Health check
app.get('/health', (req, res) => {
    res.json({ status: 'OK', message: 'Land Record API is running' });
});

app.listen(PORT, () => {
    console.log(`Land Record API server running on port ${PORT}`);
});
