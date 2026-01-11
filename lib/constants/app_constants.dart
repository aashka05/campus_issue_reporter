// File where I've mentioned constants used across UI and backend integration, to avoid typing and hardcoding the values in every single page

// make sure values along with backend remain consistent with the frontend

// Issue Categories
const List<String> issueCategories = [
  'Cleanliness',
  'Infrastructure',
  'WiFi',
  'Classroom',
  'Library',
  'Hostel',
  'Canteen',
  'Sports',
  'Transport',
  'Other',
];

// Issue Status - IMPORTANT: These must match exactly with Firebase values
const List<String> issueStatus = [
  'pending',
  'in-progress',
  'resolved',
];

// Status display names (for UI)
const Map<String, String> statusDisplayNames = {
  'pending': 'Pending',
  'in-progress': 'In Progress',
  'resolved': 'Resolved',
};

// Status colors (for UI styling)
const Map<String, int> statusColors = {
  'pending': 0xFFFFA726, // Orange
  'in-progress': 0xFF42A5F5, // Blue
  'resolved': 0xFF66BB6A, // Green
};

// User Roles
const List<String> userRoles = [
  'student',
  'admin',
];

// Role display names
const Map<String, String> roleDisplayNames = {
  'student': 'Student',
  'admin': 'Admin',
};

// Firebase Collection Names
class FirebaseCollections {
  static const String users = 'users';
  static const String issues = 'issues';
}

// Firebase Field Names
class FirebaseFields {
  // Issue fields
  static const String issueTitle = 'title';
  static const String issueDescription = 'description';
  static const String issueCategory = 'category';
  static const String issueStatus = 'status';
  static const String issueLocation = 'location';
  static const String issueImageUrl = 'imageUrl';
  static const String issueCreatedBy = 'createdBy';
  static const String issueCreatedAt = 'createdAt';

  // User fields
  static const String userName = 'name';
  static const String userEmail = 'email';
  static const String userRole = 'role';
  static const String userCreatedAt = 'createdAt';
}

// Default Values
class DefaultValues {
  static const String defaultStatus = 'pending';
  static const String defaultRole = 'student';
  static const String defaultImageUrl = '';
  static const String defaultCategory = 'Other';
}

// Validation Constants
class ValidationConstants {
  static const int minTitleLength = 5;
  static const int maxTitleLength = 100;
  static const int minDescriptionLength = 10;
  static const int maxDescriptionLength = 500;
  static const int minPasswordLength = 6;
  static const int maxImageSizeMB = 5;
}

// Error Messages
class ErrorMessages {
  static const String titleTooShort = 'Title must be at least 5 characters';
  static const String titleTooLong = 'Title must not exceed 100 characters';
  static const String descriptionTooShort = 'Description must be at least 10 characters';
  static const String descriptionTooLong = 'Description must not exceed 500 characters';
  static const String selectCategory = 'Please select a category';
  static const String selectLocation = 'Please select a location';
  static const String invalidEmail = 'Please enter a valid email';
  static const String passwordTooShort = 'Password must be at least 6 characters';
  static const String networkError = 'Network error. Please check your connection';
  static const String unknownError = 'An unknown error occurred';
}

// Success Messages
class SuccessMessages {
  static const String issueReported = 'Issue reported successfully';
  static const String issueUpdated = 'Issue updated successfully';
  static const String issueDeleted = 'Issue deleted successfully';
  static const String statusUpdated = 'Status updated successfully';
  static const String loginSuccess = 'Login successful';
  static const String signupSuccess = 'Account created successfully';
}

// App Strings
class AppStrings {
  static const String appName = 'Campus Issue Reporter';
  static const String reportIssue = 'Report Issue';
  static const String myIssues = 'My Issues';
  static const String allIssues = 'All Issues';
  static const String adminPanel = 'Admin Panel';
  static const String login = 'Login';
  static const String signup = 'Sign Up';
  static const String logout = 'Logout';
  static const String submit = 'Submit';
  static const String cancel = 'Cancel';
  static const String delete = 'Delete';
  static const String edit = 'Edit';
  static const String save = 'Save';
  static const String update = 'Update';
}

// Helper Functions
String getStatusDisplayName(String status) {
  return statusDisplayNames[status] ?? status;
}

int getStatusColor(String status) {
  return statusColors[status] ?? 0xFF9E9E9E; // Grey as default
}

String getRoleDisplayName(String role) {
  return roleDisplayNames[role] ?? role;
}

bool isValidStatus(String status) {
  return issueStatus.contains(status);
}

bool isValidCategory(String category) {
  return issueCategories.contains(category);
}

bool isValidRole(String role) {
  return userRoles.contains(role);
}