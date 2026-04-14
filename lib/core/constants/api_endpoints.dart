class ApiEndpoints {
  // Base URL - Change this to your backend URL
  static const String baseUrl = 'http://127.0.0.1:8000';
  // static const String baseUrl = 'http://localhost:8000'; // iOS simulator
  // static const String baseUrl = 'https://your-production-url.com'; // Production

  // Authentication Endpoints
  static const String register = '/api/auth/register/';
  static const String login = '/api/auth/login/';
  static const String logout = '/api/auth/logout/';
  static const String refreshToken = '/api/auth/token/refresh/';
  static const String currentUser = '/api/auth/me/';
  static const String updateProfile = '/api/auth/me/';
  static const String changePassword = '/api/auth/change-password/';
  static const String sendVerification = '/api/auth/send-verification/';
  static const String passwordReset = '/api/auth/password-reset/';

  // Timber Endpoints
  static const String timberList = '/api/timber/';
  static const String timberCreate = '/api/timber/create/';
  static const String timberDetail = '/api/timber/'; // + {id}/
  static const String timberSearch = '/api/timber/search/';
  static const String timberFeatured = '/api/timber/featured/';
  static const String timberPopular = '/api/timber/popular/';
  static const String timberFavorite = '/api/timber/'; // + {id}/favorite/
  static const String timberReview = '/api/timber/'; // + {id}/review/
  static const String myListings = '/api/timber/my-listings/';
  static const String timberUpdate = '/api/timber/'; // + {id}/update/

  // Order Endpoints
  static const String orderList = '/api/orders/';
  static const String orderCreate = '/api/orders/create/';
  static const String orderDetail = '/api/orders/'; // + {id}/
  static const String orderUpdateStatus = '/api/orders/'; // + {id}/update-status/
  static const String orderCancel = '/api/orders/'; // + {id}/cancel/

  // Chat Endpoints
  static const String conversationList = '/api/chat/conversations/';
  static const String conversationCreate = '/api/chat/conversations/create/';
  static const String conversationDetail = '/api/chat/conversations/'; // + {id}/
  static const String messageList = '/api/chat/conversations/'; // + {id}/messages/
  static const String sendMessage = '/api/chat/conversations/'; // + {id}/messages/send/
  static const String markAsRead = '/api/chat/conversations/'; // + {id}/mark-read/

  // Payment Endpoints
  static const String paymentsInitiate = '/api/payments/initiate/';
  static const String paymentsStatus = '/api/payments/status/'; // + {id}/
  static const String initiatePayment = '/api/payments/initiate/';
  static const String paymentCallback = '/api/payments/callback/';
  static const String paymentStatus = '/api/payments/status/';

  // Analytics Endpoints
  static const String dashboardStats = '/api/analytics/dashboard-stats/';
  static const String marketInsights = '/api/analytics/market-insights/';

  // Build full URL
  static String getUrl(String endpoint) {
    return baseUrl + endpoint;
  }

  // Build URL with ID
  static String getUrlWithId(String endpoint, String id) {
    return baseUrl + endpoint + id + '/';
  }

  // Build URL with query parameters
  static String getUrlWithQuery(String endpoint, Map<String, dynamic> queryParams) {
    final uri = Uri.parse(baseUrl + endpoint);
    final newUri = uri.replace(queryParameters: queryParams.map((key, value) => MapEntry(key, value.toString())));
    return newUri.toString();
  }
}
