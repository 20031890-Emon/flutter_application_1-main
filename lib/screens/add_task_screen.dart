import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/priority_button.dart';

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _categoryController = TextEditingController();
  final _dueDateController = TextEditingController();
  
  String _selectedPriority = AppConstants.priorityMedium;
  DateTime? _selectedDueDate;

  @override
  void initState() {
    super.initState();
    _selectedDueDate = DateTime.now();
    _dueDateController.text = 'today';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    _dueDateController.dispose();
    super.dispose();
  }

  Future<void> _selectDueDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDueDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    
    if (picked != null) {
      setState(() {
        _selectedDueDate = picked;
        _dueDateController.text = _formatDate(picked);
      });
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final pickedDate = DateTime(date.year, date.month, date.day);

    if (pickedDate == today) {
      return 'today';
    } else if (pickedDate == tomorrow) {
      return 'tomorrow';
    } else {
      return '${date.month}/${date.day}/${date.year}';
    }
  }

  Future<void> _saveTask() async {
    // Validation
    if (_titleController.text.trim().isEmpty) {
      _showError('Please enter a task title');
      return;
    }

    final task = Task(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      category: _categoryController.text.trim().isEmpty
          ? 'personal'
          : _categoryController.text.trim(),
      priority: _selectedPriority,
      dueDate: _selectedDueDate ?? DateTime.now(),
      createdDate: DateTime.now(),
    );

    await context.read<TaskProvider>().addTask(task);
    
    if (mounted) {
      Navigator.pop(context);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.deleteRed,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('New Task'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _saveTask,
            child: const Text(
              'Save',
              style: TextStyle(
                color: AppTheme.primaryBlue,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Task Title
            CustomTextField(
              label: 'Task Title',
              hint: 'Complete project report',
              controller: _titleController,
            ),
            
            const SizedBox(height: 20),
            
            // Description
            CustomTextField(
              label: 'Description',
              hint: 'Have to complete the report',
              controller: _descriptionController,
              maxLines: 4,
            ),
            
            const SizedBox(height: 20),
            
            // Category Selection
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Category',
                  style: AppTheme.bodyMedium.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () async {
                    final selected = await _showCategoryPicker(context);
                    if (selected != null) {
                      setState(() {
                        _categoryController.text = selected;
                      });
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              _getCategoryIcon(_categoryController.text),
                              color: AppTheme.primaryBlue,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              _categoryController.text.isEmpty 
                                  ? 'Select category'
                                  : _categoryController.text,
                              style: AppTheme.bodyMedium.copyWith(
                                color: _categoryController.text.isEmpty 
                                    ? AppTheme.textLight 
                                    : AppTheme.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        const Icon(
                          Icons.arrow_drop_down,
                          color: AppTheme.textLight,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Priority Section
            Text(
              'Priority',
              style: AppTheme.bodyMedium.copyWith(
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                PriorityButton(
                  label: AppConstants.priorityHigh,
                  isSelected: _selectedPriority == AppConstants.priorityHigh,
                  onTap: () {
                    setState(() {
                      _selectedPriority = AppConstants.priorityHigh;
                    });
                  },
                  color: AppTheme.priorityHigh,
                ),
                const SizedBox(width: 12),
                PriorityButton(
                  label: AppConstants.priorityMedium,
                  isSelected: _selectedPriority == AppConstants.priorityMedium,
                  onTap: () {
                    setState(() {
                      _selectedPriority = AppConstants.priorityMedium;
                    });
                  },
                  color: AppTheme.priorityMedium,
                ),
                const SizedBox(width: 12),
                PriorityButton(
                  label: AppConstants.priorityLow,
                  isSelected: _selectedPriority == AppConstants.priorityLow,
                  onTap: () {
                    setState(() {
                      _selectedPriority = AppConstants.priorityLow;
                    });
                  },
                  color: AppTheme.priorityLow,
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Due Date
            CustomTextField(
              label: 'Due Date',
              hint: 'today',
              controller: _dueDateController,
              suffixIcon: IconButton(
                icon: const Icon(Icons.calendar_today),
                onPressed: _selectDueDate,
              ),
            ),
            
            const SizedBox(height: 40),
            
            // Create Task Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveTask,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryBlue,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text(
                  'Create Task',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Show category picker dialog
  Future<String?> _showCategoryPicker(BuildContext context) async {
    return await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Category'),
        content: SizedBox(
          width: double.maxFinite,
          child: GridView.builder(
            shrinkWrap: true,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.2,
            ),
            itemCount: AppConstants.categories.length,
            itemBuilder: (context, index) {
              final category = AppConstants.categories[index];
              return GestureDetector(
                onTap: () {
                  Navigator.pop(context, category);
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: AppTheme.lightBlue.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _categoryController.text == category
                          ? AppTheme.primaryBlue
                          : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _getCategoryIcon(category),
                        size: 40,
                        color: AppTheme.primaryBlue,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        category,
                        style: AppTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  // Get category icon
  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'work':
        return Icons.work_outline;
      case 'personal':
        return Icons.person_outline;
      case 'education':
        return Icons.school_outlined;
      case 'shopping':
        return Icons.shopping_cart_outlined;
      case 'health':
        return Icons.favorite_outline;
      case 'other':
        return Icons.more_horiz;
      default:
        return Icons.category_outlined;
    }
  }
}
