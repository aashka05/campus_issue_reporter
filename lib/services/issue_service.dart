import '../models/issue_model.dart';

// Handles all issue-related database operations
// Backend logic for Firestore you have to implement here
// UI should not directly talk to Firestore, it should call it here
class IssueService {
  Future<void> addIssue(Issue issue) async {
    //logic adddd
  }

  Stream<List<Issue>> getAllIssues() {
    return const Stream.empty();
  }

  Stream<List<Issue>> getMyIssues(String userId) {
    return const Stream.empty();
  }

  Future<void> updateIssueStatus(String issueId, String status) async {
    //addd backenddd
  }
}
