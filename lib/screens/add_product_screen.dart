import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>(); // Added for professional validation
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _descController = TextEditingController();
  
  String _selectedCategory = 'Books'; // Standardizing categories
  bool _isLoading = false;

  final List<String> _categories = [
    'Books',
    'Electronics',
    'Cycles',
    'Lab Gear',
    'Drafters/Sets',
    'Other'
  ];

  Future<void> _uploadProduct() async {
    // 1. Check Form Validation
    if (!_formKey.currentState!.validate()) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.email == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("You must be logged in to sell items.")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // 2. Upload to the "Walled Garden"
      await FirebaseFirestore.instance.collection('products').add({
        'itemName': _nameController.text.trim(),
        'price': int.parse(_priceController.text.trim()),
        'description': _descController.text.trim(),
        'category': _selectedCategory, // Added category tracking
        'sellerEmail': user.email,
        'collegeDomain': user.email!.split('@').last, // Critical for multi-campus isolation
        'timestamp': FieldValue.serverTimestamp(),
      });
      
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Item listed successfully in your campus!")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error listing item. Check your internet.")),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("List an Item"),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form( // Wrapped in Form for validation
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Item Details", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.indigo)),
                    const SizedBox(height: 20),
                    
                    // Category Selector
                    DropdownButtonFormField<String>(
                      value: _selectedCategory,
                      decoration: const InputDecoration(labelText: "Category", border: OutlineInputBorder()),
                      items: _categories.map((cat) => DropdownMenuItem(value: cat, child: Text(cat))).toList(),
                      onChanged: (val) => setState(() => _selectedCategory = val!),
                    ),
                    const SizedBox(height: 16),

                    // Name Input
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(labelText: "Item Name", hintText: "e.g. Drafter, Physics Vol 1", border: OutlineInputBorder()),
                      validator: (val) => val == null || val.isEmpty ? "Please enter item name" : null,
                    ),
                    const SizedBox(height: 16),

                    // Price Input
                    TextFormField(
                      controller: _priceController,
                      decoration: const InputDecoration(labelText: "Price (₹)", border: OutlineInputBorder()),
                      keyboardType: TextInputType.number,
                      validator: (val) {
                        if (val == null || val.isEmpty) return "Please enter price";
                        if (int.tryParse(val) == null) return "Enter a valid number";
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Description Input
                    TextFormField(
                      controller: _descController,
                      decoration: const InputDecoration(labelText: "Description", hintText: "Condition, age of item, etc.", border: OutlineInputBorder()),
                      maxLines: 3,
                      validator: (val) => val == null || val.isEmpty ? "Please describe the item" : null,
                    ),
                    const SizedBox(height: 30),

                    ElevatedButton(
                      onPressed: _uploadProduct,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                        backgroundColor: Colors.indigo,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text("Post to Marketplace", style: TextStyle(color: Colors.white, fontSize: 16)),
                    ),
                  ],
                ),
              ),
            ),
          ),
    );
  }
}