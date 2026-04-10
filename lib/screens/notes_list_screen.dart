import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart'; // To open the PDF links

class NotesListScreen extends StatefulWidget {
  const NotesListScreen({super.key});

  @override
  State<NotesListScreen> createState() => _NotesListScreenState();
}

class _NotesListScreenState extends State<NotesListScreen> {
  String _filter = 'All'; // Keeps the Treasure Trove organized

  // Function to open the hosted PDF in the browser
  Future<void> _openFile(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Academic Vault"),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Filter Chips: The "Organization Layer"
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: ['All', 'Notes', 'PYQ'].map((type) {
                return ChoiceChip(
                  label: Text(type),
                  selected: _filter == type,
                  selectedColor: Colors.indigo.withOpacity(0.2),
                  onSelected: (selected) {
                    setState(() => _filter = type);
                  },
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('notes')
                  .orderBy('timestamp', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Text("Vault is empty. Help your peers by uploading!"),
                  );
                }

                // Filtering the "Walled Garden" content
                var docs = snapshot.data!.docs.where((doc) {
                  return _filter == 'All' || doc['type'] == _filter;
                }).toList();

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    var note = docs[index].data() as Map<String, dynamic>;
                    
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      elevation: 3,
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.indigo[50],
                          child: Icon(
                            note['type'] == 'PYQ' ? Icons.history_edu : Icons.description,
                            color: Colors.indigo,
                          ),
                        ),
                        title: Text(
                          note['subject'] ?? 'No Subject',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text("${note['topic']} • By ${note['uploaderEmail'].split('@')[0]}"),
                        trailing: const Icon(Icons.file_open_outlined, color: Colors.indigo),
                        onTap: () {
                          if (note['fileUrl'] != null) {
                            _openFile(note['fileUrl']);
                          }
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}