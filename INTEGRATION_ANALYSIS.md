# Frontend-Backend Integration Analysis

## 🔍 Analysis Summary

**Status**: ⚠️ **CRITICAL ISSUES FOUND** - Backend and Frontend have mismatched field names

---

## 🚨 Critical Issues

### 1. **User Registration Field Mismatch**

**Backend expects** (Django serializer):
```python
{
  "email": "user@example.com",
  "username": "username",
  "password": "password123",
  "password_confirm": "password123",
  "phone_number": "+254712345678",
  "first_name": "John",
  "last_name": "Doe",
  "user_type": "seller"  # ← Backend uses 'user_type'
}
```

**Frontend sends** (Flutter):
```dart
{
  "email": email,
  "password": password,
  "first_name": firstName,
  "last_name": lastName,
  "phone_number": phoneNumber,
  "role": role  # ← Frontend sends 'role' instead of 'user_type'
}
```

**Impact**: Registration will fail with 400 Bad Request

---

### 2. **User Model Field Mismatch**

**Backend returns** (Django User model):
```python
{
  "id": 1,
  "email": "user@example.com",
  "first_name": "John",
  "last_name": "John",
  "phone_number": "+254712345678",
  "user_type": "seller",  # ← Backend uses 'user_type'
  "is_seller": true,
  "is_buyer": false,
  "created_at": "2024-01-01T00:00:00Z"
}
```

**Frontend expects** (Flutter UserModel):
```dart
{
  "id": "1",
  "email": "user@example.com",
  "first_name": "John",
  "last_name": "Doe",
  "phone_number": "+254712345678",
  "role": "seller",  # ← Frontend expects 'role'
  "created_at": "2024-01-01T00:00:00Z"
}
```

**Impact**: User data parsing will fail after login

---

### 3. **Login Response Structure Mismatch**

**Backend returns**:
```python
{
  "success": true,
  "message": "Login successful",
  "data": {
    "user": { ... },
    "tokens": {
      "access": "...",
      "refresh": "..."
    }
  }
}
```

**Frontend expects**:
```dart
{
  "access": "...",
  "refresh": "...",
  // Direct access to tokens
}
```

**Impact**: Token extraction will fail

---

### 4. **Missing Username Field**

**Backend requires**: `username` field in registration (REQUIRED_FIELDS)
**Frontend sends**: No username field

**Impact**: Registration will fail

---

## ✅ What Works Correctly

1. ✅ API endpoint URLs match perfectly
2. ✅ JWT authentication flow is properly implemented
3. ✅ Token refresh mechanism is correct
4. ✅ HTTP methods (GET, POST, PATCH, DELETE) are consistent
5. ✅ Error handling structure is compatible
6. ✅ CORS is configured to allow Flutter app

---

## 🔧 Required Fixes

### Fix 1: Update Frontend Auth Service

**File**: `/home/wizarddev/Othina/tyard/lib/core/services/auth_service.dart`

Change registration payload:
```dart
return await _apiService.post(
  ApiEndpoints.register,
  body: {
    'email': email,
    'password': password,
    'password_confirm': password,  // ADD THIS
    'username': email.split('@')[0],  // ADD THIS - generate from email
    'first_name': firstName,
    'last_name': lastName,
    'phone_number': phoneNumber,
    'user_type': role,  // CHANGE from 'role' to 'user_type'
  },
);
```

Fix login token extraction:
```dart
if (response.success && response.data != null) {
  // Extract tokens from nested structure
  final tokens = response.data['data']['tokens'];  // ADD 'data' level
  await _apiService.setTokens(
    access: tokens['access'],
    refresh: tokens['refresh'],
  );
}
```

### Fix 2: Update Frontend User Model

**File**: `/home/wizarddev/Othina/tyard/lib/models/user_model.dart`

Update fromJson method:
```dart
factory UserModel.fromJson(Map<String, dynamic> json) {
  // Handle nested data structure from backend
  final data = json['data'] ?? json;
  
  return UserModel(
    id: data['id']?.toString() ?? '',
    email: data['email'] ?? '',
    firstName: data['first_name'] ?? '',
    lastName: data['last_name'] ?? '',
    phoneNumber: data['phone_number'] ?? '',
    role: data['user_type'] ?? 'buyer',  // CHANGE from 'role' to 'user_type'
    isEmailVerified: data['is_verified'] ?? false,
    isPhoneVerified: data['is_verified'] ?? false,
    isActive: data['is_active'] ?? true,
    profilePicture: data['profile_picture'],
    createdAt: DateTime.parse(data['created_at'] ?? DateTime.now().toIso8601String()),
    profile: data['profile'] != null ? UserProfile.fromJson(data['profile']) : null,
  );
}
```

### Fix 3: Update Auth Provider

**File**: `/home/wizarddev/Othina/tyard/lib/providers/auth_provider.dart`

Update getCurrentUser call:
```dart
Future<void> loadUser() async {
  try {
    _isLoading = true;
    notifyListeners();

    print('🔵 Loading user data...');
    final response = await _authService.getCurrentUser();
    
    if (response != null) {
      _user = response;
      print('🔵 User loaded successfully: ${_user!.email}, Role: ${_user!.role}');
    } else {
      print('🔴 User data is null');
    }

    _isLoading = false;
    notifyListeners();
  } catch (e) {
    print('🔴 Error loading user: $e');
    _isLoading = false;
    notifyListeners();
  }
}
```

---

## 📋 Backend Setup Instructions

### Prerequisites
1. **Python 3.8+** installed
2. **MongoDB 4.4+** installed and running
3. **pip** package manager

### Step-by-Step Setup

#### 1. Start MongoDB
```bash
# Option A: Using system service
sudo systemctl start mongod
sudo systemctl status mongod

# Option B: Using Docker
docker run -d -p 27017:27017 --name timber_mongo mongo:6.0

# Option C: Direct command
mongod --dbpath /path/to/data/directory
```

#### 2. Navigate to Backend Directory
```bash
cd /home/wizarddev/Othina/tyard/timber_yard_backend
```

#### 3. Create Virtual Environment
```bash
python3 -m venv venv
source venv/bin/activate  # On Linux/Mac
# OR
venv\Scripts\activate  # On Windows
```

#### 4. Install Dependencies
```bash
pip install --upgrade pip
pip install -r requirements.txt
```

#### 5. Configure Environment Variables
The `.env` file is already configured. Verify these settings:
```bash
cat .env
```

Key settings:
- `DEBUG=True` (for development)
- `MONGO_HOST=localhost`
- `MONGO_PORT=27017`
- `MONGO_DB_NAME=timber_yard_db`

#### 6. Create Required Directories
```bash
mkdir -p media/timber_images media/profiles media/chat_attachments
mkdir -p logs static staticfiles
```

#### 7. Run Database Migrations
```bash
python manage.py makemigrations
python manage.py migrate
```

#### 8. Create Superuser (Admin)
```bash
python manage.py createsuperuser
```
Enter:
- Email: admin@timberyard.com
- Username: admin
- Password: (your secure password)
- Phone number: +254700000000
- User type: seller

#### 9. Start Development Server
```bash
python manage.py runserver
```

The backend will be available at: **http://localhost:8000**

#### 10. Verify Backend is Running
Open browser and visit:
- API Root: http://localhost:8000/api/
- Swagger Docs: http://localhost:8000/swagger/
- Admin Panel: http://localhost:8000/admin/

---

## 🧪 Testing the Integration

### Test 1: Backend Health Check
```bash
curl http://localhost:8000/api/auth/register/
```
Should return: Method not allowed (GET) - confirms endpoint exists

### Test 2: Register a Test User
```bash
curl -X POST http://localhost:8000/api/auth/register/ \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "username": "testuser",
    "password": "TestPass123!",
    "password_confirm": "TestPass123!",
    "phone_number": "+254712345678",
    "first_name": "Test",
    "last_name": "User",
    "user_type": "buyer"
  }'
```

### Test 3: Login
```bash
curl -X POST http://localhost:8000/api/auth/login/ \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "password": "TestPass123!"
  }'
```

Should return tokens and user data.

---

## 🔄 Quick Start Commands

### Start Backend (Every Time)
```bash
cd /home/wizarddev/Othina/tyard/timber_yard_backend
source venv/bin/activate
python manage.py runserver
```

### Start Frontend (Every Time)
```bash
cd /home/wizarddev/Othina/tyard
flutter pub get
flutter run
```

---

## 🐛 Common Issues & Solutions

### Issue 1: MongoDB Connection Failed
**Error**: `pymongo.errors.ServerSelectionTimeoutError`

**Solution**:
```bash
# Check if MongoDB is running
sudo systemctl status mongod

# Start MongoDB
sudo systemctl start mongod

# Or use Docker
docker start timber_mongo
```

### Issue 2: Port 8000 Already in Use
**Error**: `Error: That port is already in use`

**Solution**:
```bash
# Find process using port 8000
lsof -i :8000

# Kill the process
kill -9 <PID>

# Or use different port
python manage.py runserver 8001
```

### Issue 3: Module Not Found
**Error**: `ModuleNotFoundError: No module named 'rest_framework'`

**Solution**:
```bash
# Ensure virtual environment is activated
source venv/bin/activate

# Reinstall dependencies
pip install -r requirements.txt
```

### Issue 4: Migration Errors
**Error**: `django.db.utils.OperationalError`

**Solution**:
```bash
# Reset migrations
python manage.py migrate --fake
python manage.py makemigrations
python manage.py migrate
```

---

## 📊 API Response Examples

### Successful Registration
```json
{
  "success": true,
  "message": "Registration successful",
  "data": {
    "user": {
      "id": 1,
      "email": "test@example.com",
      "first_name": "Test",
      "last_name": "User",
      "phone_number": "+254712345678",
      "user_type": "buyer",
      "is_seller": false,
      "is_buyer": true
    },
    "tokens": {
      "access": "eyJ0eXAiOiJKV1QiLCJhbGc...",
      "refresh": "eyJ0eXAiOiJKV1QiLCJhbGc..."
    }
  }
}
```

### Successful Login
```json
{
  "success": true,
  "message": "Login successful",
  "data": {
    "user": {
      "id": 1,
      "email": "test@example.com",
      "user_type": "buyer"
    },
    "tokens": {
      "access": "eyJ0eXAiOiJKV1QiLCJhbGc...",
      "refresh": "eyJ0eXAiOiJKV1QiLCJhbGc..."
    }
  }
}
```

---

## 🎯 Next Steps

1. ✅ Fix the field name mismatches in Flutter code
2. ✅ Test registration flow end-to-end
3. ✅ Test login flow end-to-end
4. ✅ Verify user role-based navigation works
5. ⏭️ Test timber listing creation
6. ⏭️ Test order placement
7. ⏭️ Configure M-PESA for payments
8. ⏭️ Set up Firebase for push notifications

---

## 📞 Support

If you encounter issues:
1. Check the logs: `timber_yard_backend/logs/timber_yard.log`
2. Enable Django debug mode: `DEBUG=True` in `.env`
3. Check MongoDB logs: `sudo journalctl -u mongod`
4. Review Flutter console output for API errors

---

**Last Updated**: 2024
**Status**: Ready for fixes and testing
