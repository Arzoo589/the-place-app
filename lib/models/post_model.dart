import 'package:cloud_firestore/cloud_firestore.dart';

class Post {
  final String id;
  final String title;
  final String content;
  final String authorEmail; // Used for "Trust Through Verification" [cite: 36]
  final bool isOfficial; // Distinguishes "Verified News" from student posts [cite: 22, 32]
  final DateTime timestamp;

  Post({
    required this.id,
    required this.title,
    required this.content,
    required this.authorEmail,
    required this.isOfficial,
    required this.timestamp,
  });

  // Converts Firebase data into a Post object
  factory Post.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map;
    return Post(
      id: doc.id,
      title: data['title'] ?? '',
      content: data['content'] ?? '',
      authorEmail: data['authorEmail'] ?? '',
      isOfficial: data['isOfficial'] ?? false,
      timestamp: (data['timestamp'] as Timestamp).toDate(),
    );
  }
}