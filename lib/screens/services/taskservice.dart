import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class TaskDetailScreen extends StatefulWidget {
  final String taskId;

  const TaskDetailScreen({super.key, required this.taskId});

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  @override
  void initState() {
    super.initState();
    startTask();
  }

  void startTask() async {
    var taskRef = FirebaseFirestore.instance
        .collection('tasks')
        .doc(widget.taskId);

    var snapshot = await taskRef.get();

    if (snapshot['status'] == "pending") {
      await taskRef.update({
        "status": "in_progress",
        "startedAt": Timestamp.now(),
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Task Detail")),
      body: const Center(child: Text("Task Information")),
    );
  }
}
