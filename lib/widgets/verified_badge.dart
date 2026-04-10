import 'package:flutter/material.dart';

class VerifiedBadge extends StatelessWidget {
  const VerifiedBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.verified, size: 14, color: Colors.blue[700]),
        const SizedBox(width: 4),
        const Text(
          "Verified Student", // Ensures only verified students are part of the community [cite: 13]
          style: TextStyle(fontSize: 12, color: Colors.blue, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}