# Simplified constants for blockchain-based workflow

NATURE_CHOICES = (
    ('electronic', 'Electronic'),
    ('physical', 'Physical'),
)

# Simplified status - only 3 states instead of multi-level approval
STATUS_CHOICES = (
    ('submitted', 'Submitted'),           # Citizen submitted
    ('verified', 'Verified'),             # Verifier approved
    ('rejected', 'Rejected'),             # Verifier rejected
)

# Only need one verifier role now - no more multi-level hierarchy
ROLE_CHOICES = [
    ("verifier", "Document Verifier"),
    ("citizen", "Citizen"),
]

# User types
USER_TYPE_CHOICES = (
    ('individual', 'Individual/Citizen'),
    ('verifier', 'Document Verifier'),
)
