class Validators {
  // Email validator
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Enter a valid email';
    }
    
    return null;
  }

  // Password validator
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    
    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }
    
    return null;
  }

  // Phone number validator
  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone number is required';
    }
    
    // Kenyan phone number format
    final phoneRegex = RegExp(r'^(?:254|\+254|0)?([71](?:(?:[129][0-9])|(?:0[0-8])|(4[0-1]))[0-9]{6})$');
    if (!phoneRegex.hasMatch(value.replaceAll(' ', ''))) {
      return 'Enter a valid Kenyan phone number';
    }
    
    return null;
  }

  // Name validator
  static String? validateName(String? value, {String field = 'Name'}) {
    if (value == null || value.isEmpty) {
      return '$field is required';
    }
    
    if (value.length < 2) {
      return '$field must be at least 2 characters';
    }
    
    return null;
  }

  // Required field validator
  static String? validateRequired(String? value, {String field = 'Field'}) {
    if (value == null || value.isEmpty) {
      return '$field is required';
    }
    
    return null;
  }

  // Number validator
  static String? validateNumber(String? value, {String field = 'Value'}) {
    if (value == null || value.isEmpty) {
      return '$field is required';
    }
    
    if (double.tryParse(value) == null) {
      return 'Enter a valid number';
    }
    
    return null;
  }

  // Confirm password validator
  static String? validateConfirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Confirm password is required';
    }
    
    if (value != password) {
      return 'Passwords do not match';
    }
    
    return null;
  }

  // Format Kenyan phone number to international format
  static String formatPhoneNumber(String phone) {
    // Remove spaces and special characters
    phone = phone.replaceAll(RegExp(r'[^\d]'), '');
    
    // Convert to international format
    if (phone.startsWith('0')) {
      return '254${phone.substring(1)}';
    } else if (phone.startsWith('254')) {
      return phone;
    } else if (phone.startsWith('+254')) {
      return phone.substring(1);
    }
    
    return phone;
  }
}
