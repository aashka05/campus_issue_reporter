// Handles all authentication-related operations

// UI screens should call only these methods and not firebase directly
class AuthService {
  Future<void> signIn() async {
    // add firebase Auth logic here
  }

  Future<void> signOut() async {
    // add firebase Auth logic here
  }

  String get currentUserId => 'dummy_user';
}
