import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/issue_model.dart';
import '../models/user_model.dart';

// Handles all issue-related database operations
// Backend logic for Firestore you have to implement here
// UI should not directly talk to Firestore, it should call it here
class IssueService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final CollectionReference _issuesRef =
      FirebaseFirestore.instance.collection('issues');
  final CollectionReference _usersRef =
      FirebaseFirestore.instance.collection('users');

  // --- ISSUES CRUD ---

  // Add a new issue
  Future<String> addIssue(Issue issue) async {
    try {
      DocumentReference docRef = await _issuesRef.add(issue.toMap());
      return docRef.id; // Return the generated issue ID
    } catch (e) {
      throw 'Error adding issue: $e';
    }
  }

  // Get all issues (for admin view)
  Stream<List<Issue>> getAllIssues() {
    try {
      return _issuesRef
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map((snapshot) =>
              snapshot.docs.map((doc) => Issue.fromFirestore(doc)).toList());
    } catch (e) {
      throw 'Error fetching all issues: $e';
    }
  }

  // Get issues created by a specific user
  Stream<List<Issue>> getMyIssues(String userId) {
    return _db
        .collection('issues')
        .where('createdBy', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => Issue.fromFirestore(doc.id, doc.data()))
              .toList();
        });
  }

  // Get issues by status (pending, in-progress, resolved)
  Stream<List<Issue>> getIssuesByStatus(String status) {
    try {
      return _issuesRef
          .where('status', isEqualTo: status)
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map((snapshot) =>
              snapshot.docs.map((doc) => Issue.fromFirestore(doc)).toList());
    } catch (e) {
      throw 'Error fetching issues by status: $e';
    }
  }

  // Get issues by category
  Stream<List<Issue>> getIssuesByCategory(String category) {
    try {
      return _issuesRef
          .where('category', isEqualTo: category)
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map((snapshot) =>
              snapshot.docs.map((doc) => Issue.fromFirestore(doc)).toList());
    } catch (e) {
      throw 'Error fetching issues by category: $e';
    }
  }

  // Get a single issue by ID
  Future<Issue?> getIssueById(String issueId) async {
    try {
      DocumentSnapshot doc = await _issuesRef.doc(issueId).get();
      if (doc.exists) {
        return Issue.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw 'Error fetching issue: $e';
    }
  }

  // Update issue status
  Future<void> updateIssueStatus(String issueId, String status) async {
    try {
      await _issuesRef.doc(issueId).update({
        'status': status,
      });
    } catch (e) {
      throw 'Error updating issue status: $e';
    }
  }

  // Update entire issue
  Future<void> updateIssue(String issueId, Issue issue) async {
    try {
      await _issuesRef.doc(issueId).update(issue.toMap());
    } catch (e) {
      throw 'Error updating issue: $e';
    }
  }

  // Delete an issue
  Future<void> deleteIssue(String issueId) async {
    try {
      await _issuesRef.doc(issueId).delete();
    } catch (e) {
      throw 'Error deleting issue: $e';
    }
  }

  // Get issue count by status
  Future<Map<String, int>> getIssueCountsByStatus() async {
    try {
      final snapshot = await _issuesRef.get();
      Map<String, int> counts = {
        'pending': 0,
        'in-progress': 0,
        'resolved': 0,
      };

      for (var doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final status = data['status'] ?? 'pending';
        counts[status] = (counts[status] ?? 0) + 1;
      }

      return counts;
    } catch (e) {
      throw 'Error fetching issue counts: $e';
    }
  }

  // --- USERS CRUD ---

  // Add a new user (usually called during signup)
  Future<void> addUser(UserModel user) async {
    try {
      await _usersRef.doc(user.id).set(user.toMap());
    } catch (e) {
      throw 'Error adding user: $e';
    }
  }

  // Get a single user by UID
  Future<UserModel?> getUser(String uid) async {
    try {
      final doc = await _usersRef.doc(uid).get();
      if (doc.exists) {
        return UserModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw 'Error fetching user: $e';
    }
  }

  // Get all users (for admin view)
  Stream<List<UserModel>> getAllUsers() {
    try {
      return _usersRef.snapshots().map((snapshot) => snapshot.docs
          .map((doc) => UserModel.fromFirestore(doc))
          .toList());
    } catch (e) {
      throw 'Error fetching all users: $e';
    }
  }

  // Update user role (admin functionality)
  Future<void> updateUserRole(String uid, String role) async {
    try {
      await _usersRef.doc(uid).update({'role': role});
    } catch (e) {
      throw 'Error updating user role: $e';
    }
  }

  // Delete a user
  Future<void> deleteUser(String uid) async {
    try {
      await _usersRef.doc(uid).delete();
    } catch (e) {
      throw 'Error deleting user: $e';
    }
  }

  // Get user by email
  Future<UserModel?> getUserByEmail(String email) async {
    try {
      final snapshot =
          await _usersRef.where('email', isEqualTo: email).limit(1).get();
      if (snapshot.docs.isNotEmpty) {
        return UserModel.fromFirestore(snapshot.docs.first);
      }
      return null;
    } catch (e) {
      throw 'Error fetching user by email: $e';
    }
  }

  // --- STATISTICS (useful for admin dashboard) ---

  // Get total issue count
  Future<int> getTotalIssueCount() async {
    try {
      final snapshot = await _issuesRef.get();
      return snapshot.docs.length;
    } catch (e) {
      throw 'Error fetching total issue count: $e';
    }
  }

  // Get total user count
  Future<int> getTotalUserCount() async {
    try {
      final snapshot = await _usersRef.get();
      return snapshot.docs.length;
    } catch (e) {
      throw 'Error fetching total user count: $e';
    }
  }

  // Get issues created in the last N days
  Stream<List<Issue>> getRecentIssues(int days) {
    try {
      final cutoffDate = DateTime.now().subtract(Duration(days: days));
      return _issuesRef
          .where('createdAt',
              isGreaterThanOrEqualTo: Timestamp.fromDate(cutoffDate))
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map((snapshot) =>
              snapshot.docs.map((doc) => Issue.fromFirestore(doc)).toList());
    } catch (e) {
      throw 'Error fetching recent issues: $e';
    }
  }
}