import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../state/auth_state.dart';
import 'add_task_screen.dart';

class TaskBoardScreen extends StatelessWidget {
  final String? jobId;
  const TaskBoardScreen({super.key, this.jobId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text(
          jobId == null ? "All Your Assignments" : "Project Workflow",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: (jobId != null)
            ? FirebaseFirestore.instance
                  .collection('tasks')
                  .where('jobId', isEqualTo: jobId)
                  .snapshots()
            : FirebaseFirestore.instance
                  .collection('tasks')
                  .where(
                    'freelancerId',
                    isEqualTo: Provider.of<AuthState>(
                      context,
                      listen: false,
                    ).currentUser?.id,
                  )
                  .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final allTasks = snapshot.data?.docs ?? [];

          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTaskColumn(context, "To-Do", allTasks, Colors.orange),
                _buildTaskColumn(context, "In-Progress", allTasks, Colors.blue),
                _buildTaskColumn(context, "Completed", allTasks, Colors.green),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => AddTaskScreen(jobId: jobId)),
        ),
        backgroundColor: Colors.orange,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildTaskColumn(
    BuildContext context,
    String status,
    List<QueryDocumentSnapshot> tasks,
    Color color,
  ) {
    final filteredTasks = tasks.where((t) {
      final data = t.data() as Map<String, dynamic>;
      return (data['status'] ?? 'To-Do') == status;
    }).toList();

    return Container(
      width: 300,
      margin: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.orange.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  status,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    "${filteredTasks.length}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              child: filteredTasks.isEmpty
                  ? Center(
                      key: const ValueKey('empty'),
                      child: Text(
                        "Empty",
                        style: TextStyle(color: Colors.grey.shade500),
                      ),
                    )
                  : ListView.builder(
                      key: ValueKey(status),
                      padding: const EdgeInsets.all(10),
                      itemCount: filteredTasks.length,
                      itemBuilder: (context, index) {
                        final taskDoc = filteredTasks[index];
                        final task = taskDoc.data() as Map<String, dynamic>;
                        return Hero(
                          tag: 'task_${taskDoc.id}',
                          child: Card(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 2,
                            margin: const EdgeInsets.only(bottom: 12),
                            child: Material(
                              color: Colors.transparent,
                              child: ListTile(
                                title: Text(
                                  task['taskName'] ??
                                      task['taskTitle'] ??
                                      task['title'] ??
                                      "Untitled Task",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                subtitle: Text(
                                  "Assigned: ${task['assignedTo'] ?? 'Freelancer'}",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                trailing: const Icon(Icons.more_vert, size: 18),
                                onTap: () => _showStatusUpdateDialog(
                                  context,
                                  taskDoc.id,
                                  status,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }

  void _showStatusUpdateDialog(
    BuildContext context,
    String taskId,
    String currentStatus,
  ) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Update Task Status",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 20),
              _statusOption(
                context,
                taskId,
                "To-Do",
                Icons.list_alt,
                Colors.orange,
              ),
              _statusOption(
                context,
                taskId,
                "In-Progress",
                Icons.trending_up,
                Colors.blue,
              ),
              _statusOption(
                context,
                taskId,
                "Completed",
                Icons.check_circle,
                Colors.green,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _statusOption(
    BuildContext context,
    String taskId,
    String status,
    IconData icon,
    Color color,
  ) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text("Move to $status"),
      onTap: () {
        FirebaseFirestore.instance.collection('tasks').doc(taskId).update({
          'status': status,
        });
        Navigator.pop(context);
      },
    );
  }
}
