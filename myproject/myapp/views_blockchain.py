"""
Simplified Django views for Blockchain-based Land Record System

New workflow:
1. Citizen submits document -> Goes to blockchain
2. Verifier sees pending documents from blockchain
3. Verifier approves/rejects -> Updated on blockchain
4. Receipt auto-generated for approved documents
"""

from django.contrib import messages
from django.contrib.auth import authenticate, login, logout
from django.contrib.auth.decorators import login_required
from django.shortcuts import render, redirect, get_object_or_404
from django.http import JsonResponse, HttpResponse
from django.views.decorators.http import require_http_methods
from datetime import datetime
from io import BytesIO
from xhtml2pdf import pisa
from django.template.loader import render_to_string
from django.core.files.base import ContentFile

from .models_blockchain import LandDocument, CustomUser, BlockchainSyncLog
from .blockchain_api import (
    submit_document_to_blockchain,
    get_document_from_blockchain,
    verify_document_on_blockchain,
    reject_document_on_blockchain,
    get_pending_documents,
    get_verified_documents,
    get_document_history
)


# ==================== CITIZEN VIEWS ====================

@login_required
def citizen_dashboard(request):
    """Dashboard for citizens to view their submitted documents"""
    if request.user.user_type != 'individual':
        messages.error(request, "Access denied. Citizens only.")
        return redirect('home')
    
    # Get user's documents
    documents = LandDocument.objects.filter(submitted_by=request.user).order_by('-created_at')
    
    context = {
        'documents': documents,
        'pending_count': documents.filter(status='submitted').count(),
        'verified_count': documents.filter(status='verified').count(),
        'rejected_count': documents.filter(status='rejected').count(),
    }
    return render(request, 'blockchain/citizen_dashboard.html', context)


@login_required
def submit_land_document(request):
    """Citizen submits a new land document"""
    if request.user.user_type != 'individual':
        messages.error(request, "Access denied. Citizens only.")
        return redirect('home')
    
    if request.method == 'POST':
        try:
            # Create document in Django DB
            document = LandDocument()
            document.submitted_by = request.user
            document.full_name = request.POST.get('full_name')
            document.email = request.POST.get('email')
            document.phone_number = request.POST.get('phone_number')
            document.aadhar_number = request.POST.get('aadhar_number')
            document.dob = request.POST.get('dob')
            document.owner_name = request.POST.get('owner_name')
            document.survey_number = request.POST.get('survey_number')
            document.area = request.POST.get('area')
            document.address = request.POST.get('address')
            document.state = request.POST.get('state')
            document.city = request.POST.get('city')
            document.pincode = request.POST.get('pincode')
            
            # Handle file upload
            if 'document' in request.FILES:
                document.document = request.FILES['document']
            
            document.save()
            
            # Prepare data for blockchain
            document_data = {
                'full_name': document.full_name,
                'email': document.email,
                'phone_number': document.phone_number,
                'aadhar_number': document.aadhar_number,
                'dob': str(document.dob),
                'owner_name': document.owner_name,
                'survey_number': document.survey_number,
                'area': document.area,
                'address': document.address,
                'state': document.state,
                'city': document.city,
                'pincode': document.pincode,
            }
            
            # Submit to blockchain
            file_path = document.document.path if document.document else None
            blockchain_response = submit_document_to_blockchain(
                document.receipt_number,
                document_data,
                file_path
            )
            
            # Log the blockchain sync
            sync_log = BlockchainSyncLog.objects.create(
                receipt_number=document.receipt_number,
                action='submit',
                blockchain_response=blockchain_response,
                success=blockchain_response.get('success', False),
                error_message=blockchain_response.get('error', '')
            )
            
            if blockchain_response.get('success'):
                # Update document with blockchain data
                document.ipfs_hash = blockchain_response.get('ipfsHash', '')
                document.blockchain_tx_id = blockchain_response.get('receiptNumber', '')
                document.save()
                
                messages.success(request, f"Document submitted successfully! Receipt Number: {document.receipt_number}")
                return redirect('citizen_dashboard')
            else:
                # Blockchain submission failed
                document.delete()  # Remove from DB
                messages.error(request, f"Blockchain submission failed: {blockchain_response.get('error', 'Unknown error')}")
        
        except Exception as e:
            messages.error(request, f"Error submitting document: {str(e)}")
    
    return render(request, 'blockchain/submit_document.html')


@login_required
def view_document_status(request, receipt_number):
    """View status and history of a document"""
    document = get_object_or_404(LandDocument, receipt_number=receipt_number)
    
    # Check access permissions
    if request.user.user_type == 'individual' and document.submitted_by != request.user:
        messages.error(request, "You don't have permission to view this document.")
        return redirect('citizen_dashboard')
    
    # Get blockchain history
    blockchain_history = get_document_history(receipt_number)
    
    context = {
        'document': document,
        'blockchain_history': blockchain_history.get('history', []) if blockchain_history.get('success') else [],
        'ipfs_url': f"https://gateway.pinata.cloud/ipfs/{document.ipfs_hash}" if document.ipfs_hash else None,
    }
    return render(request, 'blockchain/document_status.html', context)


# ==================== VERIFIER VIEWS ====================

@login_required
def verifier_dashboard(request):
    """Dashboard for verifiers to see pending documents"""
    if request.user.user_type != 'verifier':
        messages.error(request, "Access denied. Verifiers only.")
        return redirect('home')
    
    # Get pending documents
    pending_docs = LandDocument.objects.filter(status='submitted').order_by('-created_at')
    
    # Get documents verified by this user
    my_verified_docs = LandDocument.objects.filter(
        verified_by=request.user
    ).order_by('-verified_at')
    
    context = {
        'pending_documents': pending_docs,
        'my_verified_documents': my_verified_docs[:10],  # Last 10
        'pending_count': pending_docs.count(),
        'verified_today': my_verified_docs.filter(verified_at__date=datetime.now().date()).count(),
    }
    return render(request, 'blockchain/verifier_dashboard.html', context)


@login_required
def verify_document_view(request, receipt_number):
    """Verifier reviews and approves/rejects a document"""
    if request.user.user_type != 'verifier':
        messages.error(request, "Access denied. Verifiers only.")
        return redirect('home')
    
    document = get_object_or_404(LandDocument, receipt_number=receipt_number)
    
    if document.status != 'submitted':
        messages.warning(request, f"This document is already {document.status}.")
        return redirect('verifier_dashboard')
    
    if request.method == 'POST':
        action = request.POST.get('action')  # 'verify' or 'reject'
        remarks = request.POST.get('remarks', '')
        
        try:
            verifier_id = request.user.verifier_id or request.user.username
            
            if action == 'verify':
                # Verify on blockchain
                blockchain_response = verify_document_on_blockchain(
                    receipt_number,
                    verifier_id,
                    remarks
                )
                
                if blockchain_response.get('success'):
                    # Update in Django DB
                    document.status = 'verified'
                    document.verified_by = request.user
                    document.verified_at = datetime.now()
                    document.verifier_remarks = remarks
                    document.save()
                    
                    # Generate receipt PDF
                    generate_receipt_pdf(document)
                    
                    # Log sync
                    BlockchainSyncLog.objects.create(
                        receipt_number=receipt_number,
                        action='verify',
                        blockchain_response=blockchain_response,
                        success=True
                    )
                    
                    messages.success(request, f"Document {receipt_number} verified successfully!")
                else:
                    messages.error(request, f"Blockchain verification failed: {blockchain_response.get('error')}")
            
            elif action == 'reject':
                # Reject on blockchain
                blockchain_response = reject_document_on_blockchain(
                    receipt_number,
                    verifier_id,
                    remarks
                )
                
                if blockchain_response.get('success'):
                    # Update in Django DB
                    document.status = 'rejected'
                    document.verified_by = request.user
                    document.verified_at = datetime.now()
                    document.verifier_remarks = remarks
                    document.save()
                    
                    # Log sync
                    BlockchainSyncLog.objects.create(
                        receipt_number=receipt_number,
                        action='reject',
                        blockchain_response=blockchain_response,
                        success=True
                    )
                    
                    messages.warning(request, f"Document {receipt_number} rejected.")
                else:
                    messages.error(request, f"Blockchain rejection failed: {blockchain_response.get('error')}")
            
            return redirect('verifier_dashboard')
        
        except Exception as e:
            messages.error(request, f"Error processing document: {str(e)}")
    
    # Get document from blockchain for verification
    blockchain_doc = get_document_from_blockchain(receipt_number)
    
    context = {
        'document': document,
        'blockchain_data': blockchain_doc.get('document', {}) if blockchain_doc.get('success') else {},
        'ipfs_url': f"https://gateway.pinata.cloud/ipfs/{document.ipfs_hash}" if document.ipfs_hash else None,
    }
    return render(request, 'blockchain/verify_document.html', context)


# ==================== RECEIPT GENERATION ====================

def generate_receipt_pdf(document):
    """Generate PDF receipt for verified document"""
    try:
        # Render HTML template
        html_string = render_to_string('blockchain/receipt_pdf.html', {
            'document': document,
            'generated_at': datetime.now(),
        })
        
        # Create PDF
        result = BytesIO()
        pdf = pisa.pisaDocument(BytesIO(html_string.encode("UTF-8")), result)
        
        if not pdf.err:
            # Save PDF to document
            pdf_content = ContentFile(result.getvalue())
            document.receipt_pdf.save(f'receipt_{document.receipt_number}.pdf', pdf_content)
            return True
        return False
    except Exception as e:
        print(f"Error generating receipt PDF: {str(e)}")
        return False


@login_required
def download_receipt(request, receipt_number):
    """Download receipt PDF"""
    document = get_object_or_404(LandDocument, receipt_number=receipt_number)
    
    # Check permissions
    if request.user.user_type == 'individual' and document.submitted_by != request.user:
        messages.error(request, "Access denied.")
        return redirect('citizen_dashboard')
    
    if not document.receipt_pdf:
        messages.error(request, "Receipt not available yet.")
        return redirect('view_document_status', receipt_number=receipt_number)
    
    response = HttpResponse(document.receipt_pdf.read(), content_type='application/pdf')
    response['Content-Disposition'] = f'attachment; filename="receipt_{receipt_number}.pdf"'
    return response


# ==================== API ENDPOINTS ====================

@require_http_methods(["GET"])
def api_document_status(request, receipt_number):
    """API endpoint to check document status"""
    try:
        document = LandDocument.objects.get(receipt_number=receipt_number)
        return JsonResponse({
            'success': True,
            'receipt_number': document.receipt_number,
            'status': document.status,
            'full_name': document.full_name,
            'survey_number': document.survey_number,
            'verified_by': document.verified_by.username if document.verified_by else None,
            'verified_at': document.verified_at.isoformat() if document.verified_at else None,
        })
    except LandDocument.DoesNotExist:
        return JsonResponse({
            'success': False,
            'error': 'Document not found'
        }, status=404)


@require_http_methods(["GET"])
def api_blockchain_health(request):
    """Check blockchain API connectivity"""
    try:
        # Try to get pending documents
        response = get_pending_documents()
        return JsonResponse({
            'success': response.get('success', False),
            'blockchain_api': 'connected' if response.get('success') else 'disconnected',
            'error': response.get('error', None)
        })
    except Exception as e:
        return JsonResponse({
            'success': False,
            'blockchain_api': 'disconnected',
            'error': str(e)
        }, status=500)
