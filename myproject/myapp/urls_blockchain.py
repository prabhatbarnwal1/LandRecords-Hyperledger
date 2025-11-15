"""
URL Configuration for Blockchain-based Land Record System
"""
from django.urls import path
from . import views_blockchain

urlpatterns = [
    # Citizen URLs
    path('citizen/dashboard/', views_blockchain.citizen_dashboard, name='citizen_dashboard'),
    path('citizen/submit/', views_blockchain.submit_land_document, name='submit_land_document'),
    path('document/<str:receipt_number>/', views_blockchain.view_document_status, name='view_document_status'),
    path('document/<str:receipt_number>/download-receipt/', views_blockchain.download_receipt, name='download_receipt'),
    
    # Verifier URLs
    path('verifier/dashboard/', views_blockchain.verifier_dashboard, name='verifier_dashboard'),
    path('verifier/verify/<str:receipt_number>/', views_blockchain.verify_document_view, name='verify_document'),
    
    # API URLs
    path('api/document/<str:receipt_number>/status/', views_blockchain.api_document_status, name='api_document_status'),
    path('api/blockchain/health/', views_blockchain.api_blockchain_health, name='api_blockchain_health'),
]
