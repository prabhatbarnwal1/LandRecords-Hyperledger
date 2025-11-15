const express = require('express');
const cors = require('cors');
const multer = require('multer');
const FormData = require('form-data');
const axios = require('axios');
require('dotenv').config();

const app = express();
app.use(cors());
app.use(express.json());

const PORT = process.env.PORT || 3000;

// Pinata configuration
const PINATA_API_KEY = process.env.PINATA_API_KEY;
const PINATA_SECRET_KEY = process.env.PINATA_SECRET_API_KEY;
const PINATA_API_URL = 'https://api.pinata.cloud/pinning/pinFileToIPFS';

// Multer configuration for file uploads
const upload = multer({ dest: 'uploads/' });

// In-memory storage for demo (replace with blockchain in production)
const documents = new Map();

// Upload file to Pinata IPFS
async function uploadToPinata(filePath, fileName) {
    try {
        const fs = require('fs');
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
        console.error('Error uploading to Pinata:', error.message);
        throw error;
    }
}

// API Routes

// Health check
app.get('/health', (req, res) => {
    res.json({ 
        status: 'OK', 
        message: 'Land Record API is running',
        mode: 'Development Mode (In-Memory Storage)',
        timestamp: new Date().toISOString()
    });
});

// Submit a new land document
app.post('/api/documents/submit', upload.single('document'), async (req, res) => {
    try {
        const {
            receiptNumber, fullName, email, phoneNumber, aadharNumber,
            dob, ownerName, surveyNumber, area, address, state, city, pincode
        } = req.body;

        console.log('📄 Received document submission:', receiptNumber);

        // Upload document to IPFS (if provided)
        let ipfsHash = '';
        if (req.file) {
            console.log('📤 Uploading to IPFS...');
            ipfsHash = await uploadToPinata(req.file.path, req.file.originalname);
            console.log('✅ IPFS Hash:', ipfsHash);
            
            // Clean up uploaded file
            const fs = require('fs');
            fs.unlinkSync(req.file.path);
        }

        // Store document (in-memory for now)
        const document = {
            receiptNumber,
            fullName,
            email,
            phoneNumber,
            aadharNumber,
            dob,
            ownerName,
            surveyNumber,
            area,
            address,
            state,
            city,
            pincode,
            ipfsHash,
            status: 'submitted',
            submittedAt: new Date().toISOString(),
            verifiedAt: null,
            verifiedBy: null,
            verifierRemarks: ''
        };

        documents.set(receiptNumber, document);
        console.log('✅ Document stored:', receiptNumber);

        res.json({
            success: true,
            message: 'Document submitted successfully',
            receiptNumber: receiptNumber,
            ipfsHash: ipfsHash
        });
    } catch (error) {
        console.error('❌ Submit document error:', error);
        res.status(500).json({
            success: false,
            message: error.message
        });
    }
});

// Get all pending documents (for verifier) - MUST come BEFORE /:receiptNumber
app.get('/api/documents/pending', async (req, res) => {
    try {
        const pendingDocs = Array.from(documents.values())
            .filter(doc => doc.status === 'submitted');

        res.json({
            success: true,
            documents: pendingDocs
        });
    } catch (error) {
        console.error('❌ Get pending documents error:', error);
        res.status(500).json({
            success: false,
            message: error.message
        });
    }
});

// Get all verified documents
app.get('/api/documents/verified', async (req, res) => {
    try {
        const verifiedDocs = Array.from(documents.values())
            .filter(doc => doc.status === 'verified');

        res.json({
            success: true,
            documents: verifiedDocs
        });
    } catch (error) {
        console.error('❌ Get verified documents error:', error);
        res.status(500).json({
            success: false,
            message: error.message
        });
    }
});

// Get document by receipt number - MUST come AFTER specific routes
app.get('/api/documents/:receiptNumber', async (req, res) => {
    try {
        const { receiptNumber } = req.params;
        const document = documents.get(receiptNumber);

        if (!document) {
            return res.status(404).json({
                success: false,
                message: 'Document not found'
            });
        }

        res.json({
            success: true,
            document: document
        });
    } catch (error) {
        console.error('❌ Get document error:', error);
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
        const document = documents.get(receiptNumber);

        if (!document) {
            return res.status(404).json({
                success: false,
                message: 'Document not found'
            });
        }

        if (document.status !== 'submitted') {
            return res.status(400).json({
                success: false,
                message: `Document is already ${document.status}`
            });
        }

        // Update document
        document.status = 'verified';
        document.verifiedAt = new Date().toISOString();
        document.verifiedBy = verifierID;
        document.verifierRemarks = remarks;

        documents.set(receiptNumber, document);
        console.log('✅ Document verified:', receiptNumber);

        res.json({
            success: true,
            message: 'Document verified successfully',
            receiptNumber: receiptNumber
        });
    } catch (error) {
        console.error('❌ Verify document error:', error);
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
        const document = documents.get(receiptNumber);

        if (!document) {
            return res.status(404).json({
                success: false,
                message: 'Document not found'
            });
        }

        if (document.status !== 'submitted') {
            return res.status(400).json({
                success: false,
                message: `Document is already ${document.status}`
            });
        }

        // Update document
        document.status = 'rejected';
        document.verifiedAt = new Date().toISOString();
        document.verifiedBy = verifierID;
        document.verifierRemarks = remarks;

        documents.set(receiptNumber, document);
        console.log('⚠️ Document rejected:', receiptNumber);

        res.json({
            success: true,
            message: 'Document rejected',
            receiptNumber: receiptNumber
        });
    } catch (error) {
        console.error('❌ Reject document error:', error);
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
        const document = documents.get(receiptNumber);

        if (!document) {
            return res.status(404).json({
                success: false,
                message: 'Document not found'
            });
        }

        // Create simple history
        const history = [
            {
                txId: 'tx_' + receiptNumber + '_submit',
                timestamp: document.submittedAt,
                document: { ...document, status: 'submitted' }
            }
        ];

        if (document.verifiedAt) {
            history.push({
                txId: 'tx_' + receiptNumber + '_' + document.status,
                timestamp: document.verifiedAt,
                document: document
            });
        }

        res.json({
            success: true,
            history: history
        });
    } catch (error) {
        console.error('❌ Get document history error:', error);
        res.status(500).json({
            success: false,
            message: error.message
        });
    }
});

// Start server
app.listen(PORT, () => {
    console.log('╔══════════════════════════════════════════════════════╗');
    console.log('║   Land Record API Server - Development Mode         ║');
    console.log('╚══════════════════════════════════════════════════════╝');
    console.log('');
    console.log('🚀 Server running on port:', PORT);
    console.log('🔗 Health Check: http://localhost:' + PORT + '/health');
    console.log('📝 Mode: In-Memory Storage (for testing without blockchain)');
    console.log('');
    console.log('⚠️  NOTE: This is a development version that stores data in memory.');
    console.log('   For production, connect to Hyperledger Fabric blockchain.');
    console.log('');
    console.log('📊 API Endpoints:');
    console.log('   POST   /api/documents/submit');
    console.log('   GET    /api/documents/:receiptNumber');
    console.log('   GET    /api/documents/pending');
    console.log('   POST   /api/documents/verify');
    console.log('   POST   /api/documents/reject');
    console.log('   GET    /api/documents/:receiptNumber/history');
    console.log('   GET    /api/documents/verified');
    console.log('');
    console.log('✅ API Server ready for requests!');
    console.log('═══════════════════════════════════════════════════════');
});
