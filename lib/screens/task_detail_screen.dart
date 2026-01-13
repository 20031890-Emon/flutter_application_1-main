import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/task_provider.dart';
import '../theme/app_theme.dart';

class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final taskId = ModalRoute.of(context)!.settings.arguments as String;
    final taskProvider = context.watch<TaskProvider>();
    final task = taskProvider.getTaskById(taskId);

    if (task == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Task Not Found'),
        ),
        body: const Center(
          child: Text('This task no longer exists'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(
          task.title,
          style: const TextStyle(fontSize: 20),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with Category and Priority
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppTheme.primaryBlue,
                    AppTheme.darkBlue,
                  ],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tags
                  Wrap(
                    spacing: 8,
                    children: [
                      _buildTag(task.category, AppTheme.lightBlue),
                      _buildTag(task.priority, _getPriorityColor(task.priority)),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Task Details
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status Row
                  _buildDetailRow('Status', task.isCompleted ? 'Completed' : 'In Progress'),
                  const SizedBox(height: 16),
                  
                  // Due Date Row
                  _buildDetailRow('Due Date', DateFormat('MMM d, y').format(task.dueDate)),
                  const SizedBox(height: 16),
                  
                  // Created Row
                  _buildDetailRow('Created', DateFormat('MMM d, y').format(task.createdDate)),
                  const SizedBox(height: 16),
                  
                  // Reminder Row
                  _buildDetailRow('Reminder', task.reminderEnabled ? 'On' : 'Off'),
                  
                  const SizedBox(height: 32),
                  
                  // Description Section
                  const Text(
                    'Description',
                    style: AppTheme.headingSmall,
                  ),
                  const SizedBox(height: 12),
                  
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      task.description.isEmpty 
                          ? 'No description provided'
                          : task.description,
                      style: AppTheme.bodyMedium.copyWith(
                        color: task.description.isEmpty 
                            ? AppTheme.textLight 
                            : AppTheme.textPrimary,
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // Mark as Complete Button
                  if (!task.isCompleted)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          taskProvider.toggleTaskCompletion(task.id);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.completeGreen,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text(
                          'Mark as Complete',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  
                  if (!task.isCompleted) const SizedBox(height: 16),
                  
                  // Delete Task Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        _showDeleteConfirmation(context, taskProvider, task.id);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.deleteRed,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text(
                        'Delete Task',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTag(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTheme.bodyMedium,
        ),
        Text(
          value,
          style: AppTheme.bodyLarge.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'High':
        return AppTheme.priorityHigh;
      case 'Medium':
        return AppTheme.priorityMedium;
      case 'Low':
        return AppTheme.priorityLow;
      default:
        return AppTheme.textLight;
    }
  }

  void _showDeleteConfirmation(BuildContext context, TaskProvider taskProvider, String taskId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task'),
        content: const Text('Are you sure you want to delete this task?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              taskProvider.deleteTask(taskId);
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Return to home
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: AppTheme.deleteRed),
            ),
          ),
        ],
      ),
    );
  }
}
