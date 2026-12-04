import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'LABEXAM2_CARAS',
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFE5D0AC),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFA31D1D)),
      ),
      home: const TaskPage(),
    );
  }
}

class TaskPage extends StatefulWidget {
  const TaskPage({super.key});

  @override
  State<TaskPage> createState() => _TaskPageState();
}

class _TaskPageState extends State<TaskPage> {
  final TextEditingController _taskCtrl = TextEditingController();

  // Firestore collection that stores the tasks
  final CollectionReference<Map<String, dynamic>> _tasks =
      FirebaseFirestore.instance.collection('tasks');

  @override
  void dispose() {
    _taskCtrl.dispose();
    super.dispose();
  }

  // CREATE
  Future<void> _addTask() async {
    final text = _taskCtrl.text.trim();
    if (text.isEmpty) return;
    _taskCtrl.clear();
    await _tasks.add({
      'title': text,
      'createdAt': Timestamp.now(),
    });
  }

  // UPDATE
  Future<void> _updateTask(String id, String title) {
    return _tasks.doc(id).update({'title': title});
  }

  // DELETE
  Future<void> _deleteTask(String id) {
    return _tasks.doc(id).delete();
  }

  void _editTask(String id, String currentTitle) {
    final editCtrl = TextEditingController(text: currentTitle);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit task'),
        content: TextField(
          controller: editCtrl,
          autofocus: true,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(
            child: const Text('Cancel'),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            child: const Text('Save'),
            onPressed: () {
              final text = editCtrl.text.trim();
              if (text.isNotEmpty) {
                _updateTask(id, text);
              }
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 16, 12, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              const Text(
                'LABEXAM2_CARAS',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF6D2323),
                ),
              ),
              const SizedBox(height: 16),

              // Input row
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _taskCtrl,
                      onSubmitted: (_) => _addTask(),
                      decoration: InputDecoration(
                        hintText: 'Add a new task...',
                        hintStyle: const TextStyle(color: Color(0xFFA31D1D)),
                        filled: true,
                        fillColor: const Color(0xFFF0F3F5),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 18),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 52,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _addTask,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6D2323),
                        foregroundColor: const Color(0xFFE5D0AC),
                        padding: EdgeInsets.zero,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Icon(Icons.add_task, size: 18),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // READ: live list of tasks from Firestore
              Expanded(
                child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: _tasks.orderBy('createdAt').snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Center(
                        child: Text('Something went wrong:\n${snapshot.error}'),
                      );
                    }
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final docs = snapshot.data!.docs;
                    if (docs.isEmpty) {
                      return const Center(child: Text('No tasks yet'));
                    }

                    return ListView.builder(
                      itemCount: docs.length,
                      itemBuilder: (context, index) {
                        final doc = docs[index];
                        final title = (doc.data()['title'] ?? '') as String;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.only(
                              left: 16, right: 8, top: 10, bottom: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF3C0E0E),
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0xFFE5D0AC),
                                blurRadius: 6,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  title,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Color(0xFFE5D0AC),
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.edit_square,
                                    size: 20, color: Color(0xFFE5D0AC)),
                                onPressed: () => _editTask(doc.id, title),
                              ),
                              IconButton(
                                icon: const Icon(Icons.close,
                                    size: 20, color: Color(0xFFE5D0AC)),
                                onPressed: () => _deleteTask(doc.id),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}