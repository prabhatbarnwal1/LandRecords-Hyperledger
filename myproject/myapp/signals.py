# myapp/signals.py
# DISABLED: Old multi-level approval system signals
# These are replaced by the new blockchain-based single-verifier system
# See views_blockchain.py for the new implementation

# from django.db.models.signals import post_save
# from django.dispatch import receiver
# from .models import LandRequest, LandRequestHistory
# from .blockchain_api import create_land_request , update_land_status

# @receiver(post_save, sender=LandRequest)
# def send_land_request_to_blockchain(sender, instance, created, **kwargs):
#     # DISABLED - Using new blockchain workflow instead
#     pass

# @receiver(post_save, sender=LandRequestHistory)
# def send_land_history_to_blockchain(sender, instance, created, **kwargs):
#     # DISABLED - Using new blockchain workflow instead
#     pass
