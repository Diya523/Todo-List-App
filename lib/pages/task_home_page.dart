
import 'package:flutter/material.dart';
import '../models/task.dart';
import 'task_editor_page.dart';

class TaskHomePage extends StatefulWidget {
  const TaskHomePage({super.key});

  @override
  State<TaskHomePage> createState() => _TaskHomePageState();
}

class _TaskHomePageState extends State<TaskHomePage> {

  List<Task> taskList = [];

  String selectedFilter = 'All';

  List<Task> get visibleTasks {

    if (selectedFilter == 'Active') {
      return taskList.where((task) {
        return task.completed == false;
      }).toList();
    }

    if (selectedFilter == 'Completed') {
      return taskList.where((task) {
        return task.completed == true;
      }).toList();
    }

    return taskList;
  }

  int get completedCount {
    return taskList.where((task) {
      return task.completed;
    }).length;
  }

  Future<void> openEditor({Task? selectedTask}) async {

    TaskResult? result = await Navigator.push<TaskResult>(
      context,
      MaterialPageRoute(
        builder: (context) {
          return TaskEditorPage(task: selectedTask);
        },
      ),
    );

    if (!mounted || result == null) {
      return;
    }

    if (result.wasDeleted && selectedTask != null) {

      int oldPosition = taskList.indexWhere((task) {
        return task.id == selectedTask.id;
      });

      setState(() {
        taskList.removeWhere((task) {
          return task.id == selectedTask.id;
        });
      });

      showUndo(selectedTask, oldPosition);
    }

    else if (result.task != null) {

      setState(() {

        int position = taskList.indexWhere((task) {
          return task.id == result.task!.id;
        });

        if (position == -1) {
          taskList.add(result.task!);
        } else {
          taskList[position] = result.task!;
        }
      });
    }
  }

  void changeStatus(Task task, bool? value) {

    setState(() {
      task.completed = value ?? false;
    });
  }

  void deleteTask(Task task) {

    int oldPosition = taskList.indexOf(task);

    setState(() {
      taskList.remove(task);
    });

    showUndo(task, oldPosition);
  }

  void showUndo(Task task, int oldPosition) {

    ScaffoldMessenger.of(context).clearSnackBars();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Task deleted'),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () {

            bool exists = taskList.any((item) {
              return item.id == task.id;
            });

            if (!exists) {
              setState(() {

                if (oldPosition >= 0 &&
                    oldPosition <= taskList.length) {
                  taskList.insert(oldPosition, task);
                } else {
                  taskList.add(task);
                }
              });
            }
          },
        ),
      ),
    );
  }

  String formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Widget buildFilter(String name) {

    bool isSelected = selectedFilter == name;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedFilter = name;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFF5267D8)
                : Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Text(
            name,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.black54,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget buildTaskCard(Task task) {

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Checkbox(
            value: task.completed,
            onChanged: (value) {
              changeStatus(task, value);
            },
            shape: const CircleBorder(),
          ),

          Expanded(
            child: GestureDetector(
              onTap: () {
                openEditor(selectedTask: task);
              },

              child: Padding(
                padding: const EdgeInsets.only(top: 9),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        decoration: task.completed
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                        color: task.completed
                            ? Colors.grey
                            : const Color(0xFF252A3A),
                      ),
                    ),

                    if (task.description.isNotEmpty) ...[

                      const SizedBox(height: 5),

                      Text(
                        task.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 13,
                        ),
                      ),
                    ],

                    if (task.deadline != null) ...[

                      const SizedBox(height: 10),

                      Row(
                        children: [

                          const Icon(
                            Icons.calendar_today_outlined,
                            size: 14,
                            color: Color(0xFF5267D8),
                          ),

                          const SizedBox(width: 6),

                          Text(
                            formatDate(task.deadline!),
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF5267D8),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),

          PopupMenuButton<String>(
            icon: const Icon(
              Icons.more_horiz,
              color: Colors.grey,
            ),
            onSelected: (value) {

              if (value == 'edit') {
                openEditor(selectedTask: task);
              }

              if (value == 'delete') {
                deleteTask(task);
              }
            },
            itemBuilder: (context) {
              return const [
                PopupMenuItem(
                  value: 'edit',
                  child: Text('Edit'),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Text('Delete'),
                ),
              ];
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    List<Task> displayedTasks = visibleTasks;

    double progress = taskList.isEmpty
        ? 0
        : completedCount / taskList.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Daily Tasks',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        actions: [

          IconButton(
            onPressed: () {
              setState(() {
                selectedFilter = 'All';
              });
            },
            icon: const Icon(Icons.refresh),
            tooltip: 'Show all tasks',
          ),

          const SizedBox(width: 8),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF252D50),
                borderRadius: BorderRadius.circular(20),
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  const Text(
                    'YOUR OVERVIEW',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      letterSpacing: 1.2,
                    ),
                  ),

                  const SizedBox(height: 14),

                  Text(
                    '$completedCount of ${taskList.length} tasks completed',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 15),

                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 9,
                      backgroundColor: Colors.white24,
                      valueColor: const AlwaysStoppedAnimation(
                        Color(0xFF8EA2FF),
                      ),
                    ),
                  ),

                  const SizedBox(height: 9),

                  Text(
                    '${(progress * 100).round()}% completed',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [

                const Text(
                  'My tasks',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                Text(
                  '${taskList.length} total',
                  style: const TextStyle(
                    color: Colors.black54,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            Row(
              children: [
                buildFilter('All'),
                const SizedBox(width: 8),
                buildFilter('Active'),
                const SizedBox(width: 8),
                buildFilter('Completed'),
              ],
            ),

            const SizedBox(height: 18),

            Expanded(
              child: displayedTasks.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [

                          Icon(
                            selectedFilter == 'Completed'
                                ? Icons.emoji_events_outlined
                                : Icons.inbox_outlined,
                            size: 65,
                            color: Colors.grey.shade400,
                          ),

                          const SizedBox(height: 12),

                          Text(
                            selectedFilter == 'All'
                                ? 'No tasks created'
                                : 'No $selectedFilter tasks',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          const SizedBox(height: 6),

                          const Text(
                            'Your tasks will appear here.',
                            style: TextStyle(
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: displayedTasks.length,
                      itemBuilder: (context, index) {
                        return buildTaskCard(displayedTasks[index]);
                      },
                    ),
            ),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          openEditor();
        },
        icon: const Icon(Icons.add),
        label: const Text('New task'),
      ),
    );
  }
}
