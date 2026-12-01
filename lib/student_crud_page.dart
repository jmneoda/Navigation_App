import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class StudentCrudPage extends StatefulWidget {
  const StudentCrudPage({super.key});

  @override
  State<StudentCrudPage> createState() => _StudentCrudPageState();
}

class _StudentCrudPageState extends State<StudentCrudPage> {
  late final CollectionReference<Map<String, dynamic>> students;
  late final Stream<QuerySnapshot<Map<String, dynamic>>> studentStream;

  @override
  void initState() {
    super.initState();

    final uid = FirebaseAuth.instance.currentUser!.uid;

    students = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('students');

    studentStream = students.snapshots();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // Create (doc == null) or Update (doc != null)
  Future<void> showStudentDialog({
    DocumentSnapshot<Map<String, dynamic>>? doc,
  }) async {
    final nameController =
        TextEditingController(text: doc?.data()?['name'] as String? ?? '');
    final courseController =
        TextEditingController(text: doc?.data()?['course'] as String? ?? '');

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(doc == null ? 'Add Student' : 'Edit Student'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                maxLength: 80,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              TextField(
                controller: courseController,
                maxLength: 80,
                decoration: const InputDecoration(labelText: 'Course'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    final name = nameController.text.trim();
    final course = courseController.text.trim();

    nameController.dispose();
    courseController.dispose();

    if (saved != true) return;

    if (name.isEmpty || course.isEmpty) {
      showMessage('Name and course are required.');
      return;
    }

    try {
      if (doc == null) {
        await students.add({'name': name, 'course': course});
      } else {
        await students.doc(doc.id).update({
          'name': name,
          'course': course,
        });
      }
    } catch (_) {
      if (!mounted) return;
      showMessage('Unable to save the record.');
    }
  }

  Future<void> deleteStudent(String id) async {
    try {
      await students.doc(id).delete();
    } catch (_) {
      if (!mounted) return;
      showMessage('Unable to delete the record.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Student Records')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showStudentDialog(),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: studentStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Unable to load student records.'),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];

          if (docs.isEmpty) {
            return const Center(child: Text('No student records yet.'));
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data();

              return ListTile(
                title: Text(data['name'] as String? ?? ''),
                subtitle: Text(data['course'] as String? ?? ''),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () => showStudentDialog(doc: doc),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () => deleteStudent(doc.id),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}