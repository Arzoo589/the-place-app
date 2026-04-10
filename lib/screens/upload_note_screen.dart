import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/storage_service.dart'; // We are linking the 'Vault' engine
import 'package:cloud_firestore/cloud_firestore.dart';

class UploadNoteScreen extends StatefulWidget {
  const UploadNoteScreen({super.key});

  @override
  State<UploadNoteScreen> createState() => _UploadNoteScreenState();
}

class _UploadNoteScreenState extends State<UploadNoteScreen> {
  final _subjectController = TextEditingController();
  final _topicController = TextEditingController();
  String _selectedType = 'Notes';
  PlatformFile? _selectedFile; // Stores the chosen PDF/Image
  bool _isUploading = false; // To show a loading spinner

  // Logic to let students pick a file from their device
  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'png'],
      withData: true, // Required for Web uploads
    );

    if (result != null) {
      setState(() {
        _selectedFile = result.files.first;
      });
    }
  }

  // The "Walled Garden" logic: Uploading the file and saving the details
  Future<void> _handleUpload() async {
    if (_selectedFile == null || _subjectController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a file and enter a subject")),
      );
      return;
    }

    setState(() => _isUploading = true);

    try {
      // 1. Upload the file to the Vault
      String? fileUrl = await StorageService().uploadNote(
        _selectedFile!, 
        _subjectController.text.trim()
      );

      if (fileUrl != null) {
        // 2. Save the details to the Database (Firestore)
        await FirebaseFirestore.instance.collection('notes').add({
          'subject': _subjectController.text.trim(),
          'topic': _topicController.text.trim(),
          'type': _selectedType,
          'fileUrl': fileUrl,
          'uploaderEmail': FirebaseAuth.instance.currentUser?.email ?? "Anonymous Peer",
          'timestamp': FieldValue.serverTimestamp(),
        });

        Navigator.pop(context); // Go back after success
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Upload failed: $e")),
      );
    } finally {
      setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Share Resources"), 
        backgroundColor: Colors.indigo, 
        foregroundColor: Colors.white
      ),
      body: _isUploading 
        ? const Center(child: CircularProgressIndicator()) // Shows while uploading
        : Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                DropdownButton<String>(
                  value: _selectedType,
                  isExpanded: true,
                  items: ['Notes', 'PYQ'].map((String value) {
                    return DropdownMenuItem<String>(value: value, child: Text(value));
                  }).toList(),
                  onChanged: (newValue) => setState(() => _selectedType = newValue!),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _subjectController, 
                  decoration: const InputDecoration(labelText: "Subject (e.g. DBMS)", border: OutlineInputBorder())
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _topicController, 
                  decoration: const InputDecoration(labelText: "Topic Name", border: OutlineInputBorder())
                ),
                const SizedBox(height: 20),
                
                // Show the name of the file once selected
                if (_selectedFile != null)
                  Text("Selected: ${_selectedFile!.name}", style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: _pickFile,
                  icon: const Icon(Icons.upload_file),
                  label: const Text("Select Document"),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo),
                    onPressed: _handleUpload,
                    child: const Text("Upload to The Place", style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
    );
  }
}