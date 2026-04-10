import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'add_product_screen.dart';

class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({super.key});

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  String _selectedFilter = 'All';
  final user = FirebaseAuth.instance.currentUser;

  @override
  Widget build(BuildContext context) {
    // Extracting the domain (e.g., pcu.edu.in) to keep the garden "Walled"
    final String userDomain = user?.email?.split('@').last ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text("Campus Marketplace"),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // 1. Category Filter Bar (The Anti-Clutter Tool)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            child: Row(
              children: ['All', 'Books', 'Electronics', 'Cycles', 'Lab Gear'].map((cat) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: _selectedFilter == cat,
                    selectedColor: Colors.indigo[100],
                    onSelected: (bool selected) {
                      setState(() => _selectedFilter = cat);
                    },
                  ),
                );
              }).toList(),
            ),
          ),

          // 2. The Live Marketplace Stream
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('products')
                  .where('collegeDomain', isEqualTo: userDomain) // Security Gate
                  .orderBy('timestamp', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return _buildEmptyState();
                }

                // Client-side category filtering
                var docs = snapshot.data!.docs.where((doc) {
                  var data = doc.data() as Map<String, dynamic>;
                  return _selectedFilter == 'All' || data['category'] == _selectedFilter;
                }).toList();

                return GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.72,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    var data = docs[index].data() as Map<String, dynamic>;
                    return _buildProductCard(data);
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: "btn_market", // Unique ID fixed
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddProductScreen()),
          );
        },
        backgroundColor: Colors.indigo,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text("Sell Item", style: TextStyle(color: Colors.white)),
      ),
    );
  }

  // Helper Methods moved INSIDE the _MarketplaceScreenState class
  Widget _buildProductCard(Map<String, dynamic> data) {
    return Card(
      elevation: 3,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 110,
            width: double.infinity,
            color: Colors.indigo[50],
            child: Icon(
              _getCategoryIcon(data['category']), 
              size: 40, 
              color: Colors.indigo
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data['itemName'] ?? 'Item',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                Text(
                  "₹${data['price']}",
                  style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 6),
                const Row(
                  children: [
                    Icon(Icons.verified_user, size: 12, color: Colors.blue),
                    SizedBox(width: 4),
                    Text("Verified Peer", style: TextStyle(fontSize: 9, color: Colors.blue, fontWeight: FontWeight.w600)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(String? category) {
    switch (category) {
      case 'Books': return Icons.menu_book;
      case 'Electronics': return Icons.devices;
      case 'Cycles': return Icons.directions_bike;
      case 'Lab Gear': return Icons.science;
      default: return Icons.inventory_2_outlined;
    }
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_basket_outlined, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text("No items in your campus yet.", style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}