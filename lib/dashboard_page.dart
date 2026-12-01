import 'package:flutter/material.dart';

import 'student_crud_page.dart';
import 'image_upload_page.dart';

class DashboardPage extends StatelessWidget {
  final String username;

  const DashboardPage({
    super.key,
    required this.username,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Icon(
            Icons.account_circle,
            size: 80,
            color: Colors.indigo,
          ),
          const SizedBox(height: 16),
          const Text(
            'Signed in as',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            username,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const StudentCrudPage(),
                ),
              );
            },
            child: const Text('Manage Student Records'),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const ImageUploadPage(),
                ),
              );
            },
            child: const Text('Upload Image'),
          ),
        ],
      ),
    );
  }
}