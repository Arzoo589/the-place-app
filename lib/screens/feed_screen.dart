import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'add_post_screen.dart';
// Note: If you have a separate Post model file, keep that import. 
// Otherwise, we handle the data directly from the Map below for stability.

class FeedScreen extends StatelessWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    // Extracting the domain (e.g., pcu.edu.in) to keep the garden "Walled"
    final String userDomain = user?.email?.split('@').last ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text("Verified Feed"),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none),
            onPressed: () {
              // Future: Link to Notification Settings
            },
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        // CORE SECURITY: Only fetching posts belonging to this college domain
        stream: FirebaseFirestore.instance
            .collection('posts')
            .where('collegeDomain', isEqualTo: userDomain) 
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text("Error loading feed. Check internet."));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.forum_outlined, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text("The campus is quiet today.", style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              var doc = snapshot.data!.docs[index];
              var data = doc.data() as Map<String, dynamic>;
              
              // Handle Timestamp formatting safely
              DateTime date = (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now();

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: Padding(
                  padding: const EdgeInsets.all(15.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const CircleAvatar(
                            backgroundColor: Colors.indigo,
                            child: Icon(Icons.person, color: Colors.white),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Trust Indicator: Simplified display of the author
                                Text(
                                  data['authorEmail']?.split('@')[0] ?? "Verified Student",
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  "${date.day}/${date.month}/${date.year}",
                                  style: const TextStyle(color: Colors.grey, fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                          // Highlighting "Official News"
                          if (data['isOfficial'] == true)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.amber[100],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text("OFFICIAL", 
                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.orange)),
                            ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      Text(
                        data['title'] ?? 'No Title', 
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.indigo)
                      ),
                      const SizedBox(height: 8),
                      Text(
                        data['content'] ?? '',
                        style: const TextStyle(height: 1.4, fontSize: 15),
                      ),
                      const Divider(height: 30),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton.icon(
                            onPressed: () {}, // Future: Open Discussion Thread
                            icon: const Icon(Icons.chat_bubble_outline, size: 18),
                            label: const Text("Discuss"),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
     floatingActionButton: FloatingActionButton(
  heroTag: "btn_feed", // Unique ID
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AddPostScreen()), // Removed 'const'
    );
  },
  backgroundColor: Colors.indigo,
  child: const Icon(Icons.create, color: Colors.white),
),
    );
  }
}