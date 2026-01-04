// Data model representing a single campus issue
// This model is shared between frontend UI and Firebase
// Any field that you add here should also be handled in backend services
class Issue {
  final String issueId;
  final String title;
  final String description;
  final String category;
  final String location;
  final String status;
  final String imageUrl;
  final String reportedBy;
  final bool anonymous;

  Issue({
    required this.issueId,
    required this.title,
    required this.description,
    required this.category,
    required this.location,
    required this.status,
    required this.imageUrl,
    required this.reportedBy,
    required this.anonymous,
  });

  factory Issue.fromMap(Map<String, dynamic> data, String id) {
    return Issue(
      issueId: id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      category: data['category'] ?? '',
      location: data['location'] ?? '',
      status: data['status'] ?? 'Reported',
      imageUrl: data['imageUrl'] ?? '',
      reportedBy: data['reportedBy'] ?? '',
      anonymous: data['anonymous'] ?? false,
    );
  }
}
