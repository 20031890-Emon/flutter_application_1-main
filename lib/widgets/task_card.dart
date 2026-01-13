import 'package:flutter/material.dart';
import '../models/task.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onTap;
  final Function(bool?) onCheckboxChanged;

  const TaskCard({
    super.key,
    required this.task,
    required this.onTap,
    required this.onCheckboxChanged,
  });

  Color _getPriorityColor() {
    switch (task.priority) {
      case AppConstants.priorityHigh:
        return AppTheme.priorityHigh;
      case AppConstants.priorityMedium:
        return AppTheme.priorityMedium;
      case AppConstants.priorityLow:
        return AppTheme.priorityLow;
      default:
        return AppTheme.textLight;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Checkbox
              Checkbox(
                value: task.isCompleted,
                onChanged: onCheckboxChanged,
                shape: const CircleBorder(),
                activeColor: AppTheme.completeGreen,
              ),
              const SizedBox(width: 12),
              
              // Task Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Task Title
                    Text(
                      task.title,
                      style: AppTheme.bodyLarge.copyWith(
                        decoration: task.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                        color: task.isCompleted
                            ? AppTheme.textLight
                            : AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    
                    // Category and Due Date
                    Row(
                      children: [
                        Text(
                          task.category,
                          style: AppTheme.bodySmall,
                        ),
                        Text(
                          ' • ',
                          style: AppTheme.bodySmall,
                        ),
                        Text(
                          task.getFormattedDueDate(),
                          style: AppTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              // Priority Indicator
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: _getPriorityColor(),
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
