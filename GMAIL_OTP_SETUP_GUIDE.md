# Gmail OTP Setup Guide

## 📧 Setting Up Gmail-Based OTP for Citizen Registration

This guide explains how to configure Gmail SMTP to send OTP emails for citizen registration in the Land Record Management System.

---

## ✅ Current Status

The system is **already configured** to use Gmail SMTP for sending OTP emails. You just need to set up a Gmail App Password.

### Configuration Files Updated:
- ✅ **settings.py** - Gmail SMTP settings enabled
- ✅ **.env** - Email credentials placeholder ready
- ✅ **views.py** - OTP generation and sending logic implemented
- ✅ **Registration flow** - Complete with OTP verification

---

## 🔐 Step 1: Generate Gmail App Password

**Important:** You CANNOT use your regular Gmail password. You must generate an App Password.

### Prerequisites:
- Gmail account with 2-Step Verification enabled

### Steps:

1. **Go to your Google Account**
   - Visit: https://myaccount.google.com/

2. **Enable 2-Step Verification** (if not already enabled)
   - Go to Security → 2-Step Verification
   - Follow the prompts to enable it

3. **Generate App Password**
   - Go to: https://myaccount.google.com/apppasswords
   - Or: Security → 2-Step Verification → App passwords
   - Select app: **Mail**
   - Select device: **Other** (custom name)
   - Enter: "Land Record System"
   - Click **Generate**

4. **Copy the 16-character password**
   - Example: `abcd efgh ijkl mnop` (remove spaces)
   - This becomes: `abcdefghijklmnop`

---

## 🔧 Step 2: Update .env File

Edit `/home/user/landrecord/myproject/.env`:

```bash
# Email Configuration for Gmail OTP System
EMAIL_HOST_USER=your_email@gmail.com
EMAIL_HOST_PASSWORD=your_16_char_app_password
```

**Example:**
```bash
EMAIL_HOST_USER=prabhatlucky013@gmail.com
EMAIL_HOST_PASSWORD=abcdefghijklmnop
```

---

## 📝 Step 3: Verify Configuration

### Check settings.py:
```bash
cd /home/user/landrecord/myproject
grep -A 5 "EMAIL_BACKEND" myproject/settings.py
```

Should show:
```python
EMAIL_BACKEND = 'django.core.mail.backends.smtp.EmailBackend'
EMAIL_HOST = 'smtp.gmail.com'
EMAIL_PORT = 587
EMAIL_USE_TLS = True
```

### Check .env file:
```bash
cat /home/user/landrecord/myproject/.env | grep EMAIL
```

---

## 🧪 Step 4: Test OTP System

### Method 1: Through Web Interface

1. **Start Django Server:**
   ```bash
   cd /home/user/landrecord/myproject
   venv/bin/python3 manage.py runserver
   ```

2. **Navigate to Registration:**
   - Open browser: http://127.0.0.1:8000/
   - Click "Register" or go to http://127.0.0.1:8000/register

3. **Fill Registration Form:**
   - Enter valid email address
   - Fill all required fields
   - Submit form

4. **Check Email:**
   - OTP will be sent to the email provided
   - Subject: "Your OTP for Registration"
   - Message: "Your OTP is: XXXXXX"

5. **Enter OTP:**
   - Enter the 6-digit OTP received
   - Complete registration

### Method 2: Test Email Sending via Django Shell

```bash
cd /home/user/landrecord/myproject
venv/bin/python3 manage.py shell
```

```python
from django.core.mail import send_mail
from django.conf import settings

# Test sending email
send_mail(
    subject='Test OTP Email',
    message='Your OTP is: 123456',
    from_email=settings.DEFAULT_FROM_EMAIL,
    recipient_list=['test@example.com'],  # Change to your test email
    fail_silently=False,
)
```

If successful, you'll see: `1` (email sent successfully)

---

## 🎯 Registration Flow Explained

### 1. **User Registers** (`/register`)
```python
# User fills form with:
- Username
- Email
- Password
- Personal details (DOB, Gender, Aadhar, etc.)
```

### 2. **OTP Generation**
```python
# System generates 6-digit OTP
otp = generate_otp()  # e.g., "847362"

# Stores in session
request.session['registration_data'] = form.cleaned_data
request.session['registration_otp'] = otp
request.session['otp_timestamp'] = datetime.now()
```

### 3. **Email Sent**
```python
send_mail(
    subject='Your OTP for Registration',
    message=f'Your OTP is: {otp}',
    from_email=settings.DEFAULT_FROM_EMAIL,
    recipient_list=[user_email],
)
```

### 4. **OTP Verification** (`/verify-otp`)
```python
# User enters OTP
# System verifies:
if entered_otp == session_otp:
    # Create user account
    # Login user
    # Redirect to dashboard
```

### 5. **Resend OTP Feature**
- User can resend OTP after 60 seconds
- New OTP generated and sent
- Old OTP invalidated

---

## 🔍 Troubleshooting

### Issue: Emails Not Sending

**Check 1: App Password Correct?**
```bash
cd /home/user/landrecord/myproject
cat .env | grep EMAIL_HOST_PASSWORD
```
- Should be 16 characters (no spaces)
- Should NOT be your regular Gmail password

**Check 2: Gmail Account Settings**
```
1. 2-Step Verification enabled?
2. App Password generated correctly?
3. "Less secure app access" is NOT needed (App Passwords bypass this)
```

**Check 3: Django Settings Loaded?**
```bash
cd /home/user/landrecord/myproject
venv/bin/python3 manage.py shell
```
```python
from django.conf import settings
print(settings.EMAIL_HOST_USER)
print(settings.EMAIL_HOST_PASSWORD)
print(settings.EMAIL_BACKEND)
```

**Check 4: Network/Firewall**
```bash
telnet smtp.gmail.com 587
# Should connect successfully
```

### Issue: OTP Expired

OTP is valid for **5 minutes** (configurable in `utils.py`).

To change timeout:
```python
# In myapp/utils.py
def send_otp(user):
    otp = random.randint(100000, 999999)
    cache.set(user.username, otp, 600)  # 600 seconds = 10 minutes
```

### Issue: "Invalid OTP" Error

**Possible causes:**
1. Wrong OTP entered
2. OTP expired (5 minutes)
3. Session cleared
4. Multiple OTP requests (only latest is valid)

**Solution:**
- Use "Resend OTP" button
- Check spam/junk folder for email
- Ensure email address is correct

---

## 📊 Current Implementation Details

### Files Involved:

1. **`myapp/views.py`**
   - `registration()` - Handles form submission & OTP generation
   - `verify_otp()` - Validates OTP & creates user

2. **`myapp/utils.py`**
   - `generate_otp()` - Generates 6-digit random OTP
   - `send_otp()` - Sends OTP via email (cached)
   - `verify_otp_pass()` - Verifies cached OTP

3. **`myapp/forms.py`**
   - `IndividualUserCreationForm` - Registration form validation

4. **`myproject/settings.py`**
   - Email SMTP configuration
   - Gmail settings

5. **`templates/register.html`**
   - Registration form UI

6. **`templates/verify_otp.html`**
   - OTP verification page

### Database Models:

```python
class CustomUser(AbstractUser):
    user_type = 'individual' or 'official'
    # Personal fields
    middle_name, dob, gender, phone, aadhar, address
    # Official fields (for officials only)
    designation, department, office_id
```

---

## 🎨 Customizing OTP Email Template

Current email is plain text. To customize:

### Edit `myapp/views.py` - `registration()` function:

```python
from django.template.loader import render_to_string

# Replace the simple send_mail with:
html_message = render_to_string('emails/otp_email.html', {
    'otp': otp,
    'user_name': reg_data['first_name'],
})

send_mail(
    subject='🔐 Land Record System - OTP Verification',
    message=f'Your OTP is: {otp}',
    from_email=settings.DEFAULT_FROM_EMAIL,
    recipient_list=[reg_data['email']],
    html_message=html_message,
    fail_silently=False,
)
```

### Create template: `templates/emails/otp_email.html`

```html
<!DOCTYPE html>
<html>
<head>
    <style>
        body { font-family: Arial, sans-serif; }
        .container { max-width: 600px; margin: 0 auto; padding: 20px; }
        .otp-box { background: #f0f0f0; padding: 20px; text-align: center; font-size: 24px; font-weight: bold; }
    </style>
</head>
<body>
    <div class="container">
        <h2>Welcome to Land Record Management System!</h2>
        <p>Hello {{ user_name }},</p>
        <p>Your One-Time Password (OTP) for registration is:</p>
        <div class="otp-box">{{ otp }}</div>
        <p>This OTP is valid for 5 minutes.</p>
        <p>If you didn't request this, please ignore this email.</p>
    </div>
</body>
</html>
```

---

## 🚀 Quick Start Commands

```bash
# Navigate to project
cd /home/user/landrecord/myproject

# Update .env with your Gmail App Password
nano .env

# Start Django server
venv/bin/python3 manage.py runserver

# Open browser
http://127.0.0.1:8000/register

# Test registration with your real email
```

---

## 📞 Support & Resources

- **Gmail App Passwords:** https://support.google.com/accounts/answer/185833
- **Django Email Documentation:** https://docs.djangoproject.com/en/5.1/topics/email/
- **SMTP Settings:** [Gmail SMTP: smtp.gmail.com:587 with TLS]

---

## ✅ Checklist

- [ ] 2-Step Verification enabled on Gmail
- [ ] App Password generated
- [ ] .env file updated with App Password
- [ ] Django server restarted
- [ ] Test registration with real email
- [ ] OTP received in inbox
- [ ] OTP verification successful
- [ ] User account created

---

**System Status:** ✅ OTP system configured and ready to use!

**Last Updated:** December 18, 2025
