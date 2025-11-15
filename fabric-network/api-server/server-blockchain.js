const express = require('express');
const { exec } = require('child_process');
const util = require('util');
const cors = require('cors');

const execPromise = util.promisify(exec);

const app = express();
app.use(cors());
app.use(express.json());

const PORT = process.env.PORT || 3000;

// Helper function to execute chaincode via CLI
async function invokeChaincode(func, args) {
    const argsStr = args.map(a => `"${a}"`).join(',');
    const cmd = `docker exec cli peer chaincode invoke \\
        -o orderer.landrecord.com:7050 \\
        --tls --cafile /opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/ordererOrganizations/landrecord.com/orderers/orderer.landrecord.com/msp/tlscacerts/tlsca.landrecord.com-cert.pem \\
        -C landrecordchannel \\
        -n landrecord \\
        --peerAddresses peer0.citizen.landrecord.com:7051 \\
        --tlsRootCertFiles /opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/citizen.landrecord.com/peers/peer0.citizen.landrecord.com/tls/ca.crt \\
        --peerAddresses peer0.verifier.landrecord.com:9051 \\
        --tlsRootCertFiles /opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/verifier.landrecord.com/peers/peer0.verifier.landrecord.com/tls/ca.crt \\
        -c '{"function":"${func}","Args":[${argsStr}]}'`;
    
    const { stdout, stderr } = await execPromise(cmd);
    return { stdout, stderr };
}

// Helper function to query chaincode via CLI
async function queryChaincode(func, args) {
    const argsStr = args.map(a => `"${a}"`).join(',');
    const cmd = `docker exec cli peer chaincode query \\
        -C landrecordchannel \\
        -n landrecord \\
        -c '{"function":"${func}","Args":[${argsStr}]}'`;
    
    const { stdout } = await execPromise(cmd);
    return stdout.trim();
}

// Health check
app.get('/health', (req, res) => {
    res.json({
        status: 'OK',
        message: 'Land Record API is running',
        mode: 'Production Mode (Hyperledger Fabric)',
        timestamp: new Date().toISOString()
    });
});

// Submit document
app.post('/api/documents/submit', async (req, res) => {
    try {
        const {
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
            ipfsHash = ''
        } = req.body;

        console.log(`📄 Submitting document to blockchain: ${receiptNumber}`);

        await invokeChaincode('SubmitDocument', [
            receiptNumber, fullName, email, phoneNumber, aadharNumber,
            dob, ownerName, surveyNumber, area, address, state, city, pincode, ipfsHash
        ]);

        // Wait for block to commit
        await new Promise(resolve => setTimeout(resolve, 3000));

        console.log(`✅ Document submitted: ${receiptNumber}`);

        res.json({
            success: true,
            message: 'Document submitted to blockchain successfully',
            receiptNumber
        });
    } catch (error) {
        console.error('❌ Submit error:', error);
        res.status(500).json({
            success: false,
            message: error.message
        });
    }
});

// Get pending documents
app.get('/api/documents/pending', async (req, res) => {
    try {
        console.log('📄 Querying pending documents...');
        const result = await queryChaincode('GetAllDocuments', []);
        const allDocs = result ? JSON.parse(result) : [];
        const pendingDocs = allDocs.filter(doc => doc.status === 'submitted');

        res.json({
            success: true,
            documents: pendingDocs
        });
    } catch (error) {
        console.error('❌ Get pending error:', error);
        res.status(500).json({
            success: false,
            message: error.message
        });
    }
});

// Get verified documents
app.get('/api/documents/verified', async (req, res) => {
    try {
        console.log('📄 Querying verified documents...');
        const result = await queryChaincode('GetAllDocuments', []);
        const allDocs = result ? JSON.parse(result) : [];
        const verifiedDocs = allDocs.filter(doc => doc.status === 'verified');

        res.json({
            success: true,
            documents: verifiedDocs
        });
    } catch (error) {
        console.error('❌ Get verified error:', error);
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
        console.log(`📄 Querying document: ${receiptNumber}`);
        
        const result = await queryChaincode('GetDocument', [receiptNumber]);
        const document = JSON.parse(result);

        res.json({
            success: true,
            document
        });
    } catch (error) {
        console.error('❌ Get document error:', error);
        res.status(404).json({
            success: false,
            message: 'Document not found'
        });
    }
});

// Verify document
app.post('/api/documents/verify', async (req, res) => {
    try {
        const { receiptNumber, verifierId, remarks } = req.body;
        
        console.log(`✅ Verifying document: ${receiptNumber}`);

        await invokeChaincode('VerifyDocument', [receiptNumber, verifierId, remarks]);

        // Wait for block to commit
        await new Promise(resolve => setTimeout(resolve, 3000));

        console.log(`✅ Document verified: ${receiptNumber}`);

        res.json({
            success: true,
            message: 'Document verified on blockchain',
            receiptNumber
        });
    } catch (error) {
        console.error('❌ Verify error:', error);
        res.status(500).json({
            success: false,
            message: error.message
        });
    }
});

// Reject document
app.post('/api/documents/reject', async (req, res) => {
    try {
        const { receiptNumber, verifierId, remarks } = req.body;
        
        console.log(`❌ Rejecting document: ${receiptNumber}`);

        await invokeChaincode('RejectDocument', [receiptNumber, verifierId, remarks]);

        // Wait for block to commit
        await new Promise(resolve => setTimeout(resolve, 3000));

        console.log(`❌ Document rejected: ${receiptNumber}`);

        res.json({
            success: true,
            message: 'Document rejected on blockchain',
            receiptNumber
        });
    } catch (error) {
        console.error('❌ Reject error:', error);
        res.status(500).json({
            success: false,
            message: error.message
        });
    }
});

// Forward document (officer approval)
app.post('/api/documents/forward', async (req, res) => {
    try {
        const { receiptNumber, officerId, officerRole, action, remarks, forwardedTo } = req.body;
        
        if (!receiptNumber || !officerId || !officerRole || !action) {
            return res.status(400).json({
                success: false,
                message: 'Missing required fields: receiptNumber, officerId, officerRole, action'
            });
        }

        console.log(`👤 Recording ${action} by ${officerRole} (${officerId}) for: ${receiptNumber}`);

        await invokeChaincode('ForwardDocument', [
            receiptNumber, 
            officerId, 
            officerRole, 
            action, 
            remarks || '', 
            forwardedTo || ''
        ]);

        // Wait for block to commit
        await new Promise(resolve => setTimeout(resolve, 3000));

        console.log(`✅ ${action} recorded on blockchain: ${receiptNumber}`);

        res.json({
            success: true,
            message: `Document ${action} recorded on blockchain`,
            receiptNumber,
            officerRole,
            action
        });
    } catch (error) {
        console.error('❌ Forward document error:', error);
        res.status(500).json({
            success: false,
            message: error.message
        });
    }
});

// Update Patta ID
app.post('/api/documents/update-patta', async (req, res) => {
    try {
        const { receiptNumber, pattaId } = req.body;
        
        if (!receiptNumber || !pattaId) {
            return res.status(400).json({
                success: false,
                message: 'Missing required fields: receiptNumber and pattaId'
            });
        }

        console.log(`📄 Updating Patta ID for document: ${receiptNumber} -> ${pattaId}`);

        await invokeChaincode('UpdatePattaID', [receiptNumber, pattaId]);

        // Wait for block to commit
        await new Promise(resolve => setTimeout(resolve, 3000));

        console.log(`✅ Patta ID updated: ${receiptNumber}`);

        res.json({
            success: true,
            message: 'Patta ID recorded on blockchain',
            receiptNumber,
            pattaId
        });
    } catch (error) {
        console.error('❌ Update Patta error:', error);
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
        console.log(`📜 Querying history for: ${receiptNumber}`);
        
        const result = await queryChaincode('GetDocumentHistory', [receiptNumber]);
        const history = JSON.parse(result);

        res.json({
            success: true,
            history
        });
    } catch (error) {
        console.error('❌ Get history error:', error);
        res.status(500).json({
            success: false,
            message: error.message
        });
    }
});

// Start server
app.listen(PORT, () => {
    console.log('\n═══════════════════════════════════════════════════════');
    console.log('🚀 Land Record API Server (Blockchain Mode)');
    console.log('═══════════════════════════════════════════════════════');
    console.log(`📡 Server running on port ${PORT}`);
    console.log('⛓️  Connected to: Hyperledger Fabric Blockchain');
    console.log('📊 Channel: landrecordchannel');
    console.log('📝 Chaincode: landrecord');
    console.log('\n📊 API Endpoints:');
    console.log('   POST   /api/documents/submit');
    console.log('   GET    /api/documents/pending');
    console.log('   GET    /api/documents/verified');
    console.log('   GET    /api/documents/:receiptNumber');
    console.log('   POST   /api/documents/verify');
    console.log('   POST   /api/documents/reject');
    console.log('   POST   /api/documents/forward');
    console.log('   POST   /api/documents/update-patta');
    console.log('   GET    /api/documents/:receiptNumber/history');
    console.log('   GET    /health');
    console.log('\n✅ API Server ready for blockchain requests!');
    console.log('═══════════════════════════════════════════════════════\n');
});
