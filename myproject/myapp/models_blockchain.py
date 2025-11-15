"""
Simplified Django models for Blockchain-based Land Record System

This replaces the multi-level approval workflow with a simple:
1. Citizen submits document
2. Single verifier approves/rejects
3. Receipt generated automatically
"""

from django.contrib.auth.models import AbstractUser
from django.db import models
import uuid
from django.contrib.auth import get_user_model
from django.conf import settings

from .constants_blockchain import NATURE_CHOICES, STATUS_CHOICES, USER_TYPE_CHOICES


class CustomUser(AbstractUser):
    """
    Simplified user model - only Individual (Citizen) and Verifier
    No more clerk, superintendent, project officer hierarchy
    """
    user_type = models.CharField(max_length=15, choices=USER_TYPE_CHOICES, default='individual')
    
    # Fields for individual users (citizens)
    middle_name = models.CharField(max_length=150, blank=True)
    dob = models.DateField(null=True, blank=True)
    GENDER_CHOICES = (
        ('male', 'Male'),
        ('female', 'Female'),
        ('other', 'Other'),
    )
    gender = models.CharField(max_length=10, choices=GENDER_CHOICES, blank=True)
    phone = models.CharField(max_length=15, blank=True)
    aadhar = models.CharField(max_length=12, unique=True, null=True, blank=True)
    address = models.TextField(blank=True)
    
    # Fields for verifier users
    verifier_id = models.CharField(max_length=50, blank=True, null=True, unique=True)
    department = models.CharField(max_length=100, blank=True, null=True)

    def __str__(self):
        if self.user_type == 'verifier':
            return f"{self.username} - Verifier ({self.verifier_id})"
        return f"{self.username} - Citizen"
    

def generate_receipt_number():
    """Generate unique receipt number"""
    return uuid.uuid4().hex[:10].upper()


User = get_user_model()


class LandDocument(models.Model):
    """
    Simplified Land Document Model
    Stores minimal data in Django, main data on blockchain
    """
    
    # Document Identification
    receipt_number = models.CharField(max_length=20, unique=True, primary_key=True, default=generate_receipt_number)
    
    # Citizen who submitted
    submitted_by = models.ForeignKey(User, on_delete=models.SET_NULL, null=True, blank=True, related_name="submitted_documents")
    
    # Personal Details (also stored on blockchain)
    full_name = models.CharField(max_length=200)
    email = models.EmailField()
    phone_number = models.CharField(max_length=20)
    aadhar_number = models.CharField(max_length=20)
    dob = models.DateField()

    # Land Details (also stored on blockchain)
    owner_name = models.CharField(max_length=200)
    survey_number = models.CharField(max_length=100)
    area = models.CharField(max_length=50)
    address = models.CharField(max_length=300)
    state = models.CharField(max_length=100)
    city = models.CharField(max_length=100)
    pincode = models.CharField(max_length=10)

    # Document & Blockchain
    document = models.FileField(upload_to='documents/', blank=True, null=True)
    ipfs_hash = models.CharField(max_length=255, blank=True, null=True, help_text="IPFS hash of document")
    blockchain_tx_id = models.CharField(max_length=255, blank=True, null=True, help_text="Blockchain transaction ID")

    # Status - Simple workflow
    status = models.CharField(max_length=20, choices=STATUS_CHOICES, default='submitted')
    
    # Verification Details
    verified_by = models.ForeignKey(User, on_delete=models.SET_NULL, null=True, blank=True, related_name='verified_documents')
    verified_at = models.DateTimeField(null=True, blank=True)
    verifier_remarks = models.TextField(blank=True, null=True)
    
    # Timestamps
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    # Receipt generation
    receipt_pdf = models.FileField(upload_to='receipts/', blank=True, null=True)
    patta_pdf = models.FileField(upload_to='pattas/', blank=True, null=True)

    class Meta:
        ordering = ['-created_at']
        indexes = [
            models.Index(fields=['status']),
            models.Index(fields=['receipt_number']),
            models.Index(fields=['submitted_by']),
            models.Index(fields=['verified_by']),
        ]
    
    def __str__(self):
        return f"{self.receipt_number} - {self.full_name} ({self.status})"

    def is_pending(self):
        return self.status == 'submitted'
    
    def is_verified(self):
        return self.status == 'verified'
    
    def is_rejected(self):
        return self.status == 'rejected'


class BlockchainSyncLog(models.Model):
    """
    Log for tracking blockchain synchronization
    Helps maintain consistency between Django DB and Blockchain
    """
    receipt_number = models.CharField(max_length=20)
    action = models.CharField(max_length=50)  # 'submit', 'verify', 'reject'
    blockchain_response = models.JSONField(blank=True, null=True)
    success = models.BooleanField(default=False)
    error_message = models.TextField(blank=True, null=True)
    timestamp = models.DateTimeField(auto_now_add=True)
    
    class Meta:
        ordering = ['-timestamp']
    
    def __str__(self):
        status = "✓" if self.success else "✗"
        return f"{status} {self.action} - {self.receipt_number} ({self.timestamp})"
