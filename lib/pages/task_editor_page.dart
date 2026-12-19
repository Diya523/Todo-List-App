
import 'package:flutter/material.dart';
import '../models/task.dart';

class TaskEditorPage extends StatefulWidget {

  final Task? task;

  const TaskEditorPage({
    super.key,
    this.task,
  });

  @override
  State<TaskEditorPage> createState() => _TaskEditorPageState();
}

class _TaskEditorPageState extends State<TaskEditorPage> {

  final TextEditingController nameController =
      TextEditingController();

  final TextEditingController descriptionController =
      TextEditingController();

  DateTime? selectedDeadline;

  @override
  void initState() {
    super.initState();

    if (widget.task != null) {
      nameController.text = widget.task!.title;
      descriptionController.text = widget.task!.description;
      selectedDeadline = widget.task!.deadline;
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> chooseDate() async {

    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDeadline ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      setState(() {
        selectedDeadline = pickedDate;
      });
    }
  }

  void saveTask() {

    String taskTitle = nameController.text.trim();

    if (taskTitle.isEmpty) {
      return;
    }

    Task updatedTask = Task(
      id: widget.task == null
          ? DateTime.now().microsecondsSinceEpoch.toString()
          : widget.task!.id,
      title: taskTitle,
      description: descriptionController.text.trim(),
      deadline: selectedDeadline,
      completed: widget.task?.completed ?? false,
    );

    Navigator.pop(
      context,
      TaskResult(task: updatedTask),
    );
  }

  void removeTask() {

    Navigator.pop(
      context,
      TaskResult(wasDeleted: true),
    );
  }

  String get dateLabel {

    if (selectedDeadline == null) {
      return 'No deadline selected';
    }

    return '${selectedDeadline!.day}/'
        '${selectedDeadline!.month}/'
        '${selectedDeadline!.year}';
  }

  @override
  Widget build(BuildContext context) {

    bool isEditing = widget.task != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),

      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(Icons.arrow_back),
        ),
        title: Text(
          isEditing ? 'Update task' : 'Create task',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: Column(
        children: [

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 15, 20, 25),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE5E9FF),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [

                        const Icon(
                          Icons.edit_note,
                          size: 35,
                          color: Color(0xFF5267D8),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: Text(
                            isEditing
                                ? 'Make changes to your task.'
                                : 'Write down something you want to accomplish.',
                            style: const TextStyle(
                              color: Color(0xFF303B72),
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  const Text(
                    'TASK TITLE',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                      color: Colors.black54,
                    ),
                  ),

                  const SizedBox(height: 10),

                  TextField(
                    controller: nameController,
                    maxLines: 2,
                    minLines: 1,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Enter task title',
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.all(16),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: (value) {
                      setState(() {});
                    },
                  ),

                  const SizedBox(height: 25),

                  const Text(
                    'DESCRIPTION',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                      color: Colors.black54,
                    ),
                  ),

                  const SizedBox(height: 10),

                  TextField(
                    controller: descriptionController,
                    maxLines: 5,
                    decoration: InputDecoration(
                      hintText: 'Add details about this task...',
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.all(16),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  const Text(
                    'DUE DATE',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                      color: Colors.black54,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),

                    child: Row(
                      children: [

                        Container(
                          padding: const EdgeInsets.all(11),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE5E9FF),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.calendar_month,
                            color: Color(0xFF5267D8),
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [

                              const Text(
                                'Deadline',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),

                              const SizedBox(height: 4),

                              Text(
                                dateLabel,
                                style: const TextStyle(
                                  color: Colors.black54,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),

                        TextButton(
                          onPressed: chooseDate,
                          child: const Text('Select'),
                        ),
                      ],
                    ),
                  ),

                  if (selectedDeadline != null)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          setState(() {
                            selectedDeadline = null;
                          });
                        },
                        child: const Text('Clear date'),
                      ),
                    ),
                ],
              ),
            ),
          ),

          Container(
            padding: const EdgeInsets.fromLTRB(20, 15, 20, 20),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(
                  color: Color(0xFFE6E7EC),
                ),
              ),
            ),

            child: SafeArea(
              top: false,
              child: Row(
                children: [

                  if (isEditing)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: removeTask,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          padding: const EdgeInsets.symmetric(
                            vertical: 15,
                          ),
                        ),
                        child: const Text('Delete'),
                      ),
                    ),

                  if (isEditing)
                    const SizedBox(width: 12),

                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      onPressed: nameController.text.trim().isEmpty
                          ? null
                          : saveTask,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          vertical: 15,
                        ),
                        backgroundColor: const Color(0xFF5267D8),
                      ),
                      child: Text(
                        isEditing ? 'Save changes' : 'Create task',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
