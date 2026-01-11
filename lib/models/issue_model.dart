// Data model representing a single campus issue
// This model is shared between frontend UI and Firebase
// Any field that you add here should also be handled in backend services
import 'package:cloud_firestore/cloud_firestore.dart';

class Issue {
  final String id;
  final String title;
  final String description;
  final String category;
  final GeoPoint location; // Changed to GeoPoint to match Firebase schema
  final String status;
  final String imageUrl;
  final String createdBy; // Changed from reportedBy to match Firebase schema
  final DateTime createdAt;
  final bool anonymous;

  Issue({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.location,
    required this.status,
    required this.imageUrl,
    required this.createdBy,
    required this.createdAt,
    required this.anonymous,
  });

  // Factory constructor to create Issue from Firestore DocumentSnapshot

  factory Issue.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Issue(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      category: data['category'] ?? '',
      status: data['status'] ?? 'pending',
      createdBy: data['createdBy'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      location: data['location'] ?? const GeoPoint(0, 0),
      imageUrl: data['imageUrl'] ?? '',
      anonymous: data['anonymous'] ?? true,
    );
  }

  // Convert Issue object to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'category': category,
      'status': status,
      'createdBy': createdBy,
      'createdAt': Timestamp.fromDate(createdAt),
      'location': location,
      'imageUrl': imageUrl,
      'anonymous': anonymous,
    };
  }

  // Helper method to create a copy with updated fields
  Issue copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    GeoPoint? location,
    String? status,
    String? imageUrl,
    String? createdBy,
    DateTime? createdAt,
    bool? anonymous,
  }) {
    return Issue(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      location: location ?? this.location,
      status: status ?? this.status,
      imageUrl: imageUrl ?? this.imageUrl,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      anonymous: anonymous ?? this.anonymous,
    );

  }
}