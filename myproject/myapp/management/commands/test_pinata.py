"""
Django management command to test Pinata IPFS connection
Usage: python manage.py test_pinata
"""

from django.core.management.base import BaseCommand
from myapp.blockchain_api import test_pinata_connection, upload_file_to_pinata
import tempfile
import os


class Command(BaseCommand):
    help = 'Test Pinata IPFS connection and upload'

    def handle(self, *args, **options):
        self.stdout.write("🧪 Testing Pinata IPFS Integration...")
        
        # Test 1: Authentication
        self.stdout.write("\n1️⃣ Testing Pinata Authentication...")
        auth_result = test_pinata_connection()
        
        if auth_result.get("success"):
            self.stdout.write(self.style.SUCCESS(auth_result["message"]))
        else:
            self.stdout.write(self.style.ERROR(auth_result["error"]))
            return
        
        # Test 2: File Upload
        self.stdout.write("\n2️⃣ Testing File Upload...")
        
        # Create a temporary test file
        test_content = "Hello IPFS! This is a test file from Django Land Records System."
        
        with tempfile.NamedTemporaryFile(mode='w', suffix='.txt', delete=False) as temp_file:
            temp_file.write(test_content)
            temp_file_path = temp_file.name
        
        try:
            # Upload the test file
            ipfs_hash = upload_file_to_pinata(temp_file_path, 'test_file.txt')
            self.stdout.write(self.style.SUCCESS(f"✅ Upload successful!"))
            self.stdout.write(f"📋 IPFS Hash: {ipfs_hash}")
            self.stdout.write(f"🌐 View at: https://gateway.pinata.cloud/ipfs/{ipfs_hash}")
            
        except Exception as e:
            self.stdout.write(self.style.ERROR(f"❌ Upload failed: {str(e)}"))
        
        finally:
            # Clean up temporary file
            if os.path.exists(temp_file_path):
                os.remove(temp_file_path)
        
        self.stdout.write("\n🏁 Test completed!")