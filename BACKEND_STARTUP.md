# 🚀 Quick Backend Startup Guide

## Prerequisites Check

Before starting, ensure you have:
- ✅ Python 3.8+ installed: `python3 --version`
- ✅ MongoDB installed: `mongod --version`
- ✅ pip installed: `pip --version`

---

## 🎯 First Time Setup (One-time only)

### 1. Start MongoDB
```bash
# Check if MongoDB is running
sudo systemctl status mongod

# If not running, start it
sudo systemctl start mongod

# Enable MongoDB to start on boot
sudo systemctl enable mongod
```

**Alternative (Docker)**:
```bash
docker run -d -p 27017:27017 --name timber_mongo mongo:6.0
```

### 2. Setup Backend
```bash
cd /home/wizarddev/Othina/tyard/timber_yard_backend

# Create virtual environment
python3 -m venv venv

# Activate virtual environment
source venv/bin/activate

# Install dependencies
pip install --upgrade pip
pip install -r requirements.txt

# Create directories
mkdir -p media/timber_images media/profiles logs

# Run migrations
python manage.py makemigrations
python manage.py migrate

# Create admin user
python manage.py createsuperuser
# Enter:
#   Email: admin@timberyard.com
#   Username: admin
#   Password: admin123
#   Phone: +254700000000
#   User type: seller
```

---

## ⚡ Daily Startup (Every time you work)

### Terminal 1: Start Backend
```bash
cd /home/wizarddev/Othina/tyard/timber_yard_backend
source venv/bin/activate
python manage.py runserver
```

**Backend will be available at**: http://localhost:8000

### Terminal 2: Start Flutter App
```bash
cd /home/wizarddev/Othina/tyard
flutter pub get
flutter run
```

---

## 🧪 Test Backend is Working

### Method 1: Browser
Open: http://localhost:8000/swagger/

### Method 2: Command Line
```bash
# Test registration endpoint
curl -X POST http://localhost:8000/api/auth/register/ \
  -H "Content-Type: application/json" \
  -d '{
    "email": "buyer@test.com",
    "username": "buyer",
    "password": "Test123!",
    "password_confirm": "Test123!",
    "phone_number": "+254712345678",
    "first_name": "Test",
    "last_name": "Buyer",
    "user_type": "buyer"
  }'
```

### Method 3: Create Test Users via Python
```bash
cd /home/wizarddev/Othina/tyard/timber_yard_backend
source venv/bin/activate
python manage.py shell
```

Then in Python shell:
```python
from apps.users.models import User

# Create a buyer
buyer = User.objects.create_user(
    email='buyer@test.com',
    username='buyer',
    password='Test123!',
    phone_number='+254712345678',
    first_name='Test',
    last_name='Buyer',
    user_type='buyer'
)

# Create a seller
seller = User.objects.create_user(
    email='seller@test.com',
    username='seller',
    password='Test123!',
    phone_number='+254712345679',
    first_name='Test',
    last_name='Seller',
    user_type='seller'
)

print("✅ Test users created!")
exit()
```

---

## 🔍 Useful Commands

### Check Backend Status
```bash
# Check if server is running
curl http://localhost:8000/api/auth/login/

# Should return: {"detail":"Method \"GET\" not allowed."}
# This means the endpoint exists and is working
```

### View Logs
```bash
# Backend logs
tail -f /home/wizarddev/Othina/tyard/timber_yard_backend/logs/timber_yard.log

# MongoDB logs
sudo journalctl -u mongod -f
```

### Database Management
```bash
# Access MongoDB shell
mongosh

# In MongoDB shell:
use timber_yard_db
db.users.find()  # View all users
db.users.count()  # Count users
exit
```

### Reset Database (if needed)
```bash
cd /home/wizarddev/Othina/tyard/timber_yard_backend
source venv/bin/activate

# Drop all tables
python manage.py flush

# Re-run migrations
python manage.py migrate

# Create superuser again
python manage.py createsuperuser
```

---

## 🐛 Troubleshooting

### Problem: "Port 8000 already in use"
```bash
# Find process using port 8000
lsof -i :8000

# Kill the process
kill -9 <PID>

# Or use different port
python manage.py runserver 8001
```

### Problem: "MongoDB connection failed"
```bash
# Check MongoDB status
sudo systemctl status mongod

# Restart MongoDB
sudo systemctl restart mongod

# Check MongoDB logs
sudo journalctl -u mongod -n 50
```

### Problem: "Module not found"
```bash
# Make sure virtual environment is activated
source venv/bin/activate

# Reinstall dependencies
pip install -r requirements.txt
```

### Problem: "Migration errors"
```bash
# Reset migrations
python manage.py migrate --fake
python manage.py makemigrations
python manage.py migrate
```

---

## 📊 API Endpoints Quick Reference

### Authentication
- POST `/api/auth/register/` - Register new user
- POST `/api/auth/login/` - Login
- POST `/api/auth/logout/` - Logout
- GET `/api/auth/me/` - Get current user
- PATCH `/api/auth/me/` - Update profile
- POST `/api/auth/change-password/` - Change password
- POST `/api/auth/token/refresh/` - Refresh token

### Timber Listings
- GET `/api/timber/` - List all timber
- POST `/api/timber/create/` - Create listing (seller only)
- GET `/api/timber/{id}/` - Get timber details
- PATCH `/api/timber/{id}/update/` - Update listing
- DELETE `/api/timber/{id}/delete/` - Delete listing

### Orders
- GET `/api/orders/` - List orders
- POST `/api/orders/create/` - Create order
- GET `/api/orders/{id}/` - Get order details
- PATCH `/api/orders/{id}/status/` - Update status

### Chat
- GET `/api/chat/conversations/` - List conversations
- POST `/api/chat/conversations/create/` - Create conversation
- GET `/api/chat/conversations/{id}/messages/` - Get messages
- POST `/api/chat/conversations/{id}/messages/send/` - Send message

---

## 🎯 Test Credentials

After creating test users, use these to test the app:

**Buyer Account**:
- Email: buyer@test.com
- Password: Test123!

**Seller Account**:
- Email: seller@test.com
- Password: Test123!

**Admin Account**:
- Email: admin@timberyard.com
- Password: admin123

---

## 📱 Flutter App Configuration

The Flutter app is configured to connect to:
- **Android Emulator**: http://10.0.2.2:8000
- **iOS Simulator**: http://localhost:8000
- **Physical Device**: Update `baseUrl` in `lib/core/constants/api_endpoints.dart` to your computer's IP

To find your IP:
```bash
# Linux/Mac
ifconfig | grep "inet "

# Windows
ipconfig
```

Then update:
```dart
static const String baseUrl = 'http://YOUR_IP:8000';
```

---

## ✅ Verification Checklist

Before testing the app, verify:

- [ ] MongoDB is running: `sudo systemctl status mongod`
- [ ] Backend server is running: `curl http://localhost:8000/swagger/`
- [ ] Virtual environment is activated: `(venv)` appears in terminal
- [ ] Test users are created
- [ ] Flutter app can reach backend (check console logs)

---

## 🎓 Next Steps

1. ✅ Start backend server
2. ✅ Create test users
3. ✅ Start Flutter app
4. ✅ Test registration flow
5. ✅ Test login flow
6. ✅ Test seller dashboard
7. ✅ Test buyer dashboard
8. ⏭️ Add timber listings
9. ⏭️ Test order placement
10. ⏭️ Configure M-PESA payments

---

**Need Help?**
- Check logs: `tail -f logs/timber_yard.log`
- API Docs: http://localhost:8000/swagger/
- Admin Panel: http://localhost:8000/admin/
