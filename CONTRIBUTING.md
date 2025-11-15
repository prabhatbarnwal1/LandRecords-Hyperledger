# Contributing to Land Record Management System

First off, thank you for considering contributing to the Land Record Management System! It's people like you that make this project such a great tool.

## Table of Contents

- [Code of Conduct](#code-of-conduct)
- [How Can I Contribute?](#how-can-i-contribute)
- [Development Setup](#development-setup)
- [Pull Request Process](#pull-request-process)
- [Coding Standards](#coding-standards)
- [Testing Guidelines](#testing-guidelines)

## Code of Conduct

This project and everyone participating in it is governed by our Code of Conduct. By participating, you are expected to uphold this code. Please report unacceptable behavior to the project maintainers.

### Our Pledge

We are committed to making participation in this project a harassment-free experience for everyone, regardless of level of experience, gender, gender identity and expression, sexual orientation, disability, personal appearance, body size, race, ethnicity, age, religion, or nationality.

## How Can I Contribute?

### Reporting Bugs

Before creating bug reports, please check the existing issues to avoid duplicates. When you create a bug report, include as many details as possible:

- **Use a clear and descriptive title**
- **Describe the exact steps to reproduce the problem**
- **Provide specific examples**
- **Describe the behavior you observed and what you expected**
- **Include screenshots if applicable**
- **Include your environment details** (OS, Python version, Django version, etc.)

**Bug Report Template:**

```markdown
**Description:**
A clear description of the bug.

**Steps to Reproduce:**
1. Go to '...'
2. Click on '...'
3. Scroll down to '...'
4. See error

**Expected Behavior:**
What you expected to happen.

**Actual Behavior:**
What actually happened.

**Environment:**
- OS: [e.g., Ubuntu 22.04]
- Python: [e.g., 3.12.3]
- Django: [e.g., 5.1.7]
- Blockchain: [e.g., Fabric 2.2]

**Screenshots:**
If applicable, add screenshots.

**Additional Context:**
Any other relevant information.
```

### Suggesting Enhancements

Enhancement suggestions are tracked as GitHub issues. When creating an enhancement suggestion:

- **Use a clear and descriptive title**
- **Provide a detailed description of the proposed enhancement**
- **Explain why this enhancement would be useful**
- **List some examples of how it would be used**

### Pull Requests

Pull requests are the best way to propose changes to the codebase:

1. Fork the repo and create your branch from `main`
2. If you've added code that should be tested, add tests
3. If you've changed APIs, update the documentation
4. Ensure the test suite passes
5. Make sure your code follows the coding standards
6. Issue the pull request!

## Development Setup

### Prerequisites

- Docker 20.10+
- Python 3.12+
- Node.js 16+
- Go 1.19+

### Setup Steps

1. **Fork and Clone**
   ```bash
   git clone https://github.com/prabhatbarnwal1/LandRecords-Hyperledger.git
   cd LandRecords-Hyperledger
   ```

2. **Run Setup Script**
   ```bash
   # Ubuntu/Linux
   ./setup-new-system.sh
   
   # macOS
   ./setup-macos.sh
   ```

3. **Start Development Environment**
   ```bash
   ./start-all-services.sh
   ```

4. **Create a Branch**
   ```bash
   git checkout -b feature/your-feature-name
   # or
   git checkout -b fix/your-bug-fix
   ```

## Pull Request Process

1. **Update Documentation**
   - Update the README.md with details of changes if applicable
   - Update DEPLOYMENT_GUIDE.md if deployment steps change
   - Update API documentation for any endpoint changes

2. **Follow Coding Standards**
   - Python code follows PEP 8
   - JavaScript follows ESLint standards
   - Go code follows gofmt standards

3. **Add Tests**
   - Add unit tests for new functionality
   - Ensure all tests pass before submitting PR
   - Maintain or improve code coverage

4. **Commit Messages**
   - Use clear and meaningful commit messages
   - Follow the format: `type(scope): description`
   
   Types:
   - `feat`: New feature
   - `fix`: Bug fix
   - `docs`: Documentation changes
   - `style`: Formatting changes
   - `refactor`: Code refactoring
   - `test`: Adding tests
   - `chore`: Maintenance tasks

   Example:
   ```
   feat(blockchain): add document versioning support
   fix(patta): correct Tamil Nadu logo alignment
   docs(readme): update installation instructions
   ```

5. **Pull Request Description**
   ```markdown
   ## Description
   Brief description of the changes
   
   ## Type of Change
   - [ ] Bug fix
   - [ ] New feature
   - [ ] Breaking change
   - [ ] Documentation update
   
   ## Testing
   Describe the tests you ran
   
   ## Checklist
   - [ ] My code follows the project's coding standards
   - [ ] I have performed a self-review
   - [ ] I have commented my code where necessary
   - [ ] I have updated the documentation
   - [ ] My changes generate no new warnings
   - [ ] I have added tests
   - [ ] All tests pass locally
   ```

6. **Review Process**
   - At least one maintainer review required
   - Address all review comments
   - Keep the PR focused and small when possible
   - Be responsive to feedback

## Coding Standards

### Python (Django)

```python
# Good
def process_land_document(request, document_id):
    """
    Process a land document through the approval workflow.
    
    Args:
        request: HttpRequest object
        document_id: ID of the document to process
        
    Returns:
        HttpResponse with processing result
    """
    try:
        document = LandRequest.objects.get(id=document_id)
        # Process document...
        return JsonResponse({'status': 'success'})
    except LandRequest.DoesNotExist:
        return JsonResponse({'error': 'Document not found'}, status=404)
```

**Standards:**
- Follow PEP 8
- Use type hints where applicable
- Write docstrings for all functions
- Use meaningful variable names
- Keep functions focused and small
- Handle exceptions properly

### JavaScript (Node.js)

```javascript
// Good
async function submitDocumentToBlockchain(receiptNumber, documentData) {
    try {
        const result = await contract.submitTransaction(
            'CreateDocument',
            receiptNumber,
            JSON.stringify(documentData)
        );
        return JSON.parse(result.toString());
    } catch (error) {
        logger.error(`Failed to submit document: ${error.message}`);
        throw new Error('Blockchain submission failed');
    }
}
```

**Standards:**
- Use async/await for asynchronous code
- Handle errors with try/catch
- Use meaningful function and variable names
- Add JSDoc comments
- Use const/let, never var

### Go (Chaincode)

```go
// Good
func (s *SmartContract) CreateDocument(ctx contractapi.TransactionContextInterface, 
    receiptNumber string, documentData string) error {
    
    // Check if document already exists
    exists, err := s.DocumentExists(ctx, receiptNumber)
    if err != nil {
        return fmt.Errorf("failed to check document existence: %v", err)
    }
    if exists {
        return fmt.Errorf("document %s already exists", receiptNumber)
    }
    
    // Create and save document
    document := Document{
        ReceiptNumber: receiptNumber,
        // ... other fields
    }
    
    return ctx.GetStub().PutState(receiptNumber, documentJSON)
}
```

**Standards:**
- Follow gofmt formatting
- Handle all errors explicitly
- Use meaningful names
- Add comments for exported functions
- Keep functions small and focused

## Testing Guidelines

### Django Tests

```python
# tests.py
from django.test import TestCase
from myapp.models import LandRequest

class LandRequestTestCase(TestCase):
    def setUp(self):
        self.user = User.objects.create_user(
            username='testuser',
            password='testpass123'
        )
        
    def test_create_land_request(self):
        """Test creating a new land request"""
        request = LandRequest.objects.create(
            user=self.user,
            owner_name="Test Owner",
            # ... other fields
        )
        self.assertIsNotNone(request.receipt_number)
        self.assertEqual(request.status, 'submitted')
```

### Run Tests

```bash
# Django tests
cd myproject
python manage.py test

# Blockchain API tests
cd fabric-network/api-server
npm test
```

## Areas for Contribution

We especially welcome contributions in these areas:

### High Priority
- [ ] Mobile app development (React Native)
- [ ] Advanced analytics and reporting
- [ ] Multi-language support (Tamil translation)
- [ ] Email notification system
- [ ] SMS OTP integration

### Medium Priority
- [ ] Bulk document upload
- [ ] Advanced search and filtering
- [ ] Document templates
- [ ] User activity logs
- [ ] API rate limiting

### Low Priority
- [ ] Theme customization
- [ ] Export to different formats
- [ ] Integration with other systems
- [ ] Performance optimizations

## Architecture Overview

Understanding the architecture helps make better contributions:

```
Django (Frontend + Backend)
    ↓
Blockchain API (Express.js)
    ↓
Hyperledger Fabric Network
    ↓
Chaincode (Smart Contracts)
    ↓
IPFS (Document Storage)
```

### Key Components

1. **Django Application** (`myproject/`)
   - User interface and business logic
   - Database management (SQLite)
   - PDF generation (WeasyPrint)

2. **Blockchain API** (`fabric-network/api-server/`)
   - Express.js REST API
   - Hyperledger Fabric SDK integration
   - 8 endpoints for blockchain operations

3. **Smart Contract** (`fabric-network/chaincode/landrecord/`)
   - Go-based chaincode
   - Document lifecycle management
   - 11-level approval workflow

4. **IPFS Integration**
   - Pinata API for document storage
   - Decentralized document retrieval

## Getting Help

- **Documentation**: Check README.md and other .md files
- **Issues**: Search existing issues before creating new ones
- **Discussions**: Use GitHub Discussions for questions
- **Discord**: Join our Discord server (if applicable)

## Recognition

Contributors will be recognized in:
- CONTRIBUTORS.md file
- Release notes
- GitHub contributors page

Thank you for contributing! 🎉
