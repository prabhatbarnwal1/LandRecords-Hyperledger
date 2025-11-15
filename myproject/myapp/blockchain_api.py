import requests
import os
from decouple import config

# Updated Fabric API base URL for new simplified workflow
FABRIC_API_URL = "http://localhost:3000/api/documents"

# Pinata API keys from environment variables
PINATA_API_KEY = config('PINATA_API_KEY', default=None)
PINATA_SECRET_KEY = config('PINATA_SECRET_API_KEY', default=None)


# ========== NEW SIMPLIFIED BLOCKCHAIN API FUNCTIONS ==========

def submit_document_to_blockchain(receipt_number, document_data, file_path=None):
    """
    Submit a land document to the blockchain
    Uploads document to IPFS first, then submits to Fabric
    """
    try:
        # Upload document to IPFS if file provided
        ipfs_hash = ''
        if file_path and os.path.exists(file_path):
            try:
                print(f"📤 Uploading to IPFS: {file_path}")
                ipfs_hash = upload_file_to_pinata(file_path, f"{receipt_number}.pdf")
                print(f"✅ IPFS upload successful: {ipfs_hash}")
            except Exception as ipfs_error:
                print(f"⚠️ IPFS upload failed: {ipfs_error}")
                # Continue without IPFS hash
                ipfs_hash = ''
        
        # Prepare payload for blockchain
        payload = {
            "receiptNumber": receipt_number,
            "fullName": document_data.get('full_name', ''),
            "email": document_data.get('email', ''),
            "phoneNumber": document_data.get('phone_number', ''),
            "aadharNumber": document_data.get('aadhar_number', ''),
            "dob": document_data.get('dob', ''),
            "ownerName": document_data.get('owner_name', ''),
            "surveyNumber": document_data.get('survey_number', ''),
            "area": document_data.get('area', ''),
            "address": document_data.get('address', ''),
            "state": document_data.get('state', ''),
            "city": document_data.get('city', ''),
            "pincode": document_data.get('pincode', ''),
            "ipfsHash": ipfs_hash
        }
        
        print(f"📤 Submitting to blockchain API: {FABRIC_API_URL}/submit")
        # Submit to blockchain via API
        response = requests.post(f"{FABRIC_API_URL}/submit", json=payload, timeout=30)
        print(f"📥 Blockchain API response status: {response.status_code}")
        response.raise_for_status()
        
        result = response.json()
        print(f"📥 Blockchain API result: {result}")
        result['ipfsHash'] = ipfs_hash
        return result
        
    except requests.Timeout as e:
        error_msg = f"Blockchain API timeout: {str(e)}"
        print(f"❌ {error_msg}")
        return {"error": error_msg, "success": False}
    except requests.RequestException as e:
        error_msg = f"Blockchain API request error: {str(e)}"
        print(f"❌ {error_msg}")
        return {"error": error_msg, "success": False}
    except Exception as e:
        error_msg = f"Unexpected error: {str(e)}"
        print(f"❌ {error_msg}")
        return {"error": error_msg, "success": False}


def get_document_from_blockchain(receipt_number):
    """
    Retrieve a document from blockchain by receipt number
    """
    try:
        response = requests.get(f"{FABRIC_API_URL}/{receipt_number}")
        response.raise_for_status()
        return response.json()
    except requests.RequestException as e:
        return {"error": str(e), "success": False}


def verify_document_on_blockchain(receipt_number, verifier_id, remarks):
    """
    Verify/Approve a document on blockchain
    """
    try:
        payload = {
            "receiptNumber": receipt_number,
            "verifierId": verifier_id,  # Changed from verifierID to verifierId to match Express API
            "remarks": remarks
        }
        response = requests.post(f"{FABRIC_API_URL}/verify", json=payload)
        response.raise_for_status()
        return response.json()
    except requests.RequestException as e:
        return {"error": str(e), "success": False}


def forward_document_on_blockchain(receipt_number, officer_id, officer_role, action, remarks="", forwarded_to=""):
    """
    Record officer's approval/forward action on blockchain
    """
    try:
        payload = {
            "receiptNumber": receipt_number,
            "officerId": officer_id,
            "officerRole": officer_role,
            "action": action,
            "remarks": remarks,
            "forwardedTo": forwarded_to
        }
        print(f"📤 Recording {action} by {officer_role} ({officer_id}) on blockchain: {receipt_number}")
        response = requests.post(f"{FABRIC_API_URL}/forward", json=payload, timeout=30)
        print(f"📥 Blockchain API response status: {response.status_code}")
        response.raise_for_status()
        
        result = response.json()
        print(f"📥 Forward result: {result}")
        return result
        
    except requests.Timeout as e:
        error_msg = f"Blockchain API timeout: {str(e)}"
        print(f"❌ {error_msg}")
        return {"error": error_msg, "success": False}
    except requests.RequestException as e:
        error_msg = f"Blockchain API request error: {str(e)}"
        print(f"❌ {error_msg}")
        return {"error": error_msg, "success": False}
    except Exception as e:
        error_msg = f"Unexpected error: {str(e)}"
        print(f"❌ {error_msg}")
        return {"error": error_msg, "success": False}


def update_patta_on_blockchain(receipt_number, patta_id):
    """
    Update Patta certificate ID on blockchain after Patta generation
    """
    try:
        payload = {
            "receiptNumber": receipt_number,
            "pattaId": patta_id
        }
        print(f"📤 Updating Patta ID on blockchain: {patta_id} for receipt {receipt_number}")
        response = requests.post(f"{FABRIC_API_URL}/update-patta", json=payload, timeout=30)
        print(f"📥 Blockchain API response status: {response.status_code}")
        response.raise_for_status()
        
        result = response.json()
        print(f"📥 Patta update result: {result}")
        return result
        
    except requests.Timeout as e:
        error_msg = f"Blockchain API timeout: {str(e)}"
        print(f"❌ {error_msg}")
        return {"error": error_msg, "success": False}
    except requests.RequestException as e:
        error_msg = f"Blockchain API request error: {str(e)}"
        print(f"❌ {error_msg}")
        return {"error": error_msg, "success": False}
    except Exception as e:
        error_msg = f"Unexpected error: {str(e)}"
        print(f"❌ {error_msg}")
        return {"error": error_msg, "success": False}


def reject_document_on_blockchain(receipt_number, verifier_id, remarks):
    """
    Reject a document on blockchain
    """
    try:
        payload = {
            "receiptNumber": receipt_number,
            "verifierID": verifier_id,
            "remarks": remarks
        }
        response = requests.post(f"{FABRIC_API_URL}/reject", json=payload)
        response.raise_for_status()
        return response.json()
    except requests.RequestException as e:
        return {"error": str(e), "success": False}


def get_pending_documents():
    """
    Get all documents pending verification
    """
    try:
        response = requests.get(f"{FABRIC_API_URL}/pending")
        response.raise_for_status()
        return response.json()
    except requests.RequestException as e:
        return {"error": str(e), "success": False}


def get_verified_documents():
    """
    Get all verified documents
    """
    try:
        response = requests.get(f"{FABRIC_API_URL}/verified")
        response.raise_for_status()
        return response.json()
    except requests.RequestException as e:
        return {"error": str(e), "success": False}


def get_document_history(receipt_number):
    """
    Get complete history of a document from blockchain
    """
    try:
        response = requests.get(f"{FABRIC_API_URL}/{receipt_number}/history")
        response.raise_for_status()
        return response.json()
    except requests.RequestException as e:
        return {"error": str(e), "success": False}


# ========== LEGACY FUNCTIONS (Keep for backward compatibility) ==========

def get_all_land_requests():
    try:
        response = requests.get(FABRIC_API_URL)
        response.raise_for_status()
        return response.json()
    except requests.RequestException as e:
        return {"error": str(e)}

def create_land_request(receipt_number, data):
    payload = {
        "receiptNumber": receipt_number,
        "data": data
    }
    try:
        response = requests.post(f"{FABRIC_API_URL}/create", json=payload)
        response.raise_for_status()
        return response.json()
    except requests.RequestException as e:
        return {"error": str(e)}

def update_land_status(receipt_number, new_status, assigned_to, remarks, from_user, timestamp):
    payload = {
        "receiptNumber": receipt_number,
        "newStatus": new_status,
        "assignedTo": assigned_to,
        "remarks": remarks,
        "fromUser": from_user,
        "timestamp": timestamp
    }
    try:
        response = requests.post(f"{FABRIC_API_URL}/update", json=payload)
        response.raise_for_status()
        return response.json()
    except requests.RequestException as e:
        return {"error": str(e)}

# --- New function to upload file to Pinata IPFS ---
def upload_file_to_pinata(file_path, file_name='file.pdf'):
    # Check if API keys are configured
    if not PINATA_API_KEY or not PINATA_SECRET_KEY:
        raise Exception("❌ Pinata API keys not configured in .env file")
    
    # Check if file exists
    if not os.path.exists(file_path):
        raise Exception(f"❌ File not found: {file_path}")
    
    url = "https://api.pinata.cloud/pinning/pinFileToIPFS"
    headers = {
        "pinata_api_key": PINATA_API_KEY,
        "pinata_secret_api_key": PINATA_SECRET_KEY
    }

    try:
        with open(file_path, 'rb') as f:
            files = {'file': (file_name, f)}
            print(f"📤 Uploading {file_name} to Pinata IPFS...")
            response = requests.post(url, files=files, headers=headers)
            print(f"📊 Pinata Response Status: {response.status_code}")

        if response.status_code == 200:
            ipfs_hash = response.json()['IpfsHash']
            print(f"✅ Upload successful! IPFS Hash: {ipfs_hash}")
            return ipfs_hash
        else:
            error_msg = f"❌ Pinata upload failed: Status {response.status_code}, Response: {response.text}"
            print(error_msg)
            raise Exception(error_msg)
            
    except Exception as e:
        error_msg = f"❌ Upload error: {str(e)}"
        print(error_msg)
        raise Exception(error_msg)


def test_pinata_connection():
    """Test Pinata API connection"""
    if not PINATA_API_KEY or not PINATA_SECRET_KEY:
        return {"error": "Pinata API keys not configured"}
    
    url = "https://api.pinata.cloud/data/testAuthentication"
    headers = {
        "pinata_api_key": PINATA_API_KEY,
        "pinata_secret_api_key": PINATA_SECRET_KEY
    }
    
    try:
        response = requests.get(url, headers=headers)
        if response.status_code == 200:
            return {"success": True, "message": "✅ Pinata connection successful"}
        else:
            return {"error": f"❌ Pinata authentication failed: {response.text}"}
    except Exception as e:
        return {"error": str(e)}
