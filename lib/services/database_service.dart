import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final user = FirebaseAuth.instance.currentUser;

  // 1. Post to the Verified Feed
  Future<void> addPost(String title, String content, bool isOfficial) async {
    await _db.collection('posts').add({
      'title': title,
      'content': content,
      'isOfficial': isOfficial,
      'authorEmail': user?.email,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  // 2. Add to the Academic Vault (Notes)
  Future<void> addNote(String subject, String topic, String fileUrl, String type) async {
    await _db.collection('notes').add({
      'subject': subject,
      'topic': topic,
      'fileUrl': fileUrl,
      'type': type,
      'uploaderEmail': user?.email,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  // 3. List in the Marketplace
  Future<void> addProduct(String name, int price, String category, String desc) async {
    await _db.collection('products').add({
      'itemName': name,
      'price': price,
      'category': category,
      'description': desc,
      'sellerEmail': user?.email,
      'collegeDomain': user?.email?.split('@').last, // The "Walled Garden" secret
      'timestamp': FieldValue.serverTimestamp(),
    });
  }
}