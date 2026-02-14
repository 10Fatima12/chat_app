class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'FlutterChat';
  static const String appVersion = '1.0.0';

  // Firebase Collections
  static const String usersCollection = 'users';
  static const String chatsCollection = 'chats';
  static const String messagesCollection = 'messages';

  // Storage Keys
  static const String userIdKey = 'user_id';
  static const String userEmailKey = 'user_email';
  static const String userNameKey = 'user_name';
  static const String isLoggedInKey = 'is_logged_in';

  // Timeouts
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // Pagination
  static const int messagesPerPage = 50;
  static const int usersPerPage = 20;

  // Message Types
  static const String textMessage = 'text';
  static const String imageMessage = 'image';

  // Date Formats
  static const String dateFormat = 'MMM dd, yyyy';
  static const String timeFormat = 'hh:mm a';
  static const String dateTimeFormat = 'MMM dd, yyyy hh:mm a';

  // Validation
  static const int minPasswordLength = 6;
  static const int maxMessageLength = 1000;
  static const int minNameLength = 2;
  static const int maxNameLength = 50;

  // Image
  static const int maxImageSizeInMB = 5;
  static const String defaultAvatarPath = 'assets/images/default_avatar.png';

  // Error Messages
  static const String networkError = 'No internet connection';
  static const String serverError = 'Server error occurred';
  static const String unknownError = 'An unknown error occurred';
  static const String authError = 'Authentication failed';

  // Success Messages
  static const String loginSuccess = 'Login successful';
  static const String signupSuccess = 'Account created successfully';
  static const String messageSent = 'Message sent';

  // Field Labels
  static const String emailLabel = 'Email';
  static const String passwordLabel = 'Password';
  static const String nameLabel = 'Name';
  static const String messageLabel = 'Message';

  // Hints
  static const String emailHint = 'Enter your email';
  static const String passwordHint = 'Enter your password';
  static const String nameHint = 'Enter your name';
  static const String messageHint = 'Type a message...';

  // Buttons
  static const String loginButton = 'Login';
  static const String signupButton = 'Sign Up';
  static const String sendButton = 'Send';
  static const String logoutButton = 'Logout';

  // ObjectBox
  static const String objectBoxStoreName = 'chat_app_db';
}
