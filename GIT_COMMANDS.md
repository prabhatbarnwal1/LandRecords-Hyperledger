# 🚀 Git Commands - Quick Reference

## Initialize and Push to GitHub

```bash
# Navigate to project directory
cd /home/pk473/landrecord

# Initialize git repository (if not already done)
git init

# Add all files
git add .

# Create initial commit
git commit -m "Initial commit: Land Record Management System with Blockchain

- Hyperledger Fabric 2.2 blockchain integration
- Django 5.1.7 web application
- 11-level approval workflow
- Tamil Nadu Government Patta generation
- IPFS document storage via Pinata
- Complete deployment automation scripts
- Chaincode v6.0 with multi-level approvals"

# Add remote repository
git remote add origin https://github.com/prabhatbarnwal1/LandRecords-Hyperledger.git

# Or using SSH
git remote add origin git@github.com:prabhatbarnwal1/LandRecords-Hyperledger.git

# Verify remote
git remote -v

# Rename branch to main (if needed)
git branch -M main

# Push to GitHub
git push -u origin main
```

## Common Git Commands

### Check Status
```bash
git status
```

### Add Files
```bash
# Add all files
git add .

# Add specific file
git add filename

# Add all files in directory
git add directory/
```

### Commit Changes
```bash
# Commit with message
git commit -m "Your commit message"

# Commit with detailed message
git commit -m "Title

Detailed description of changes"
```

### Push Changes
```bash
# Push to main branch
git push origin main

# Push all branches
git push --all
```

### Pull Changes
```bash
# Pull from main branch
git pull origin main
```

### Create Branch
```bash
# Create and switch to new branch
git checkout -b feature/new-feature

# Switch to existing branch
git checkout branch-name
```

### Merge Branches
```bash
# Switch to main branch
git checkout main

# Merge feature branch
git merge feature/new-feature
```

### View History
```bash
# View commit history
git log

# View concise history
git log --oneline

# View last 5 commits
git log -5
```

### Undo Changes
```bash
# Undo changes in working directory
git checkout -- filename

# Unstage file
git reset HEAD filename

# Undo last commit (keep changes)
git reset --soft HEAD~1

# Undo last commit (discard changes)
git reset --hard HEAD~1
```

### Tags (for Releases)
```bash
# Create tag
git tag -a v1.0.0 -m "Version 1.0.0"

# Push tag to GitHub
git push origin v1.0.0

# Push all tags
git push --tags

# List tags
git tag
```

## GitHub Specific

### Create Release
1. Go to: https://github.com/prabhatbarnwal1/LandRecords-Hyperledger/releases/new
2. Choose tag: v1.0.0
3. Release title: "v1.0.0 - Initial Production Release"
4. Add description
5. Attach deployment package (optional)
6. Publish release

### Clone Repository
```bash
# HTTPS
git clone https://github.com/prabhatbarnwal1/LandRecords-Hyperledger.git

# SSH
git clone git@github.com:prabhatbarnwal1/LandRecords-Hyperledger.git
```

### Fork and Contribute
```bash
# Fork on GitHub, then clone your fork
git clone https://github.com/YOUR_USERNAME/LandRecords-Hyperledger.git
cd LandRecords-Hyperledger

# Add upstream remote
git remote add upstream https://github.com/prabhatbarnwal1/LandRecords-Hyperledger.git

# Sync with upstream
git fetch upstream
git merge upstream/main
```

## Before First Push - Checklist

- [ ] Remove sensitive data (.env files, API keys)
- [ ] Update .gitignore
- [ ] Test that project builds/runs
- [ ] Update README.md
- [ ] Add LICENSE file
- [ ] Review all files being committed

## Troubleshooting

### If you get "remote origin already exists"
```bash
git remote remove origin
git remote add origin https://github.com/prabhatbarnwal1/LandRecords-Hyperledger.git
```

### If you need to change commit message
```bash
# Change last commit message
git commit --amend -m "New commit message"

# If already pushed (use with caution)
git push --force
```

### If files are too large
```bash
# Remove file from git but keep locally
git rm --cached large-file

# Add to .gitignore
echo "large-file" >> .gitignore
git add .gitignore
git commit -m "Remove large file"
```

## Repository Information

- **Repository**: https://github.com/prabhatbarnwal1/LandRecords-Hyperledger
- **Author**: Prabhat Kumar Barnwal
- **GitHub**: @prabhatbarnwal1
- **Branch**: main
- **License**: MIT

---

**Ready to push? Run the commands in order from the "Initialize and Push to GitHub" section!**
