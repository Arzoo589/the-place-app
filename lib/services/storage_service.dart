import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:file_picker/file_picker.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // This is the "Engine" that moves a file to the Cloud
  Future<String?> uploadNote(PlatformFile file, String subject) async {
    try {
      // 1. Create a unique path in the Walled Garden
      String fileName = '${DateTime.now().millisecondsSinceEpoch}_${file.name}';
      Reference ref = _storage.ref().child('notes/$subject/$fileName');

      // 2. Upload the bytes (Works for Web and Mobile)
      UploadTask uploadTask = ref.putData(file.bytes!);
      
      // 3. Get the link to share with other students
      TaskSnapshot snapshot = await uploadTask;
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      print("Upload Error: $e");
      return null;
    }
  }
}