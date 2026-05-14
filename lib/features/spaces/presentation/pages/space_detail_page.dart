import 'package:flutter/material.dart';
import 'package:allflow/data/mock_data.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/space.dart';

class SpaceDetailPage extends StatelessWidget {
  const SpaceDetailPage({super.key, required this.space});

  final Space space;

  List<SharedTask> get _tasks =>
      mockSharedTasks.where((task) => task.spaceName == space.name).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          space.name,
          style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: space.type == 'class'
                        ? const Color(0xFF5D5FEF)
                        : const Color(0xFFFF5D5D),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    space.type == 'class' ? Icons.school_outlined : Icons.groups_outlined,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        space.name,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${space.memberCount} members · ${space.type == 'class' ? 'Class' : 'Group'}',
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          const Text(
            'Shared Tasks',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ..._tasks.map((task) => _SharedTaskCard(task: task)),
          if (_tasks.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 20),
              child: Center(
                child: Text(
                  'No shared tasks yet',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SharedTaskCard extends StatelessWidget {
  const _SharedTaskCard({required this.task});

  final SharedTask task;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  task.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                    height: 1.3,
                  ),
                ),
              ),
              if (task.isImportant)
                const Icon(Icons.star, color: Colors.orange, size: 20),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.calendar_today, size: 14, color: Colors.red),
              const SizedBox(width: 6),
              Text(
                formatSharedDue(task.dueAt),
                style: const TextStyle(
                  color: Colors.red,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              CircleAvatar(
                radius: 12,
                backgroundColor: Colors.grey[200],
                child: Text(
                  task.postedBy.substring(0, 1),
                  style: const TextStyle(fontSize: 10, color: Colors.black),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Posted by ${task.postedBy}',
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => debugPrint('Ignore ${task.title}'),
                child: const Text(
                  'Ignore',
                  style: TextStyle(color: Color(0xFF5D5FEF)),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () => debugPrint('Add to My Todo: ${task.title}'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  elevation: 0,
                  side: BorderSide(color: Colors.grey[100]!),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
                child: const Text(
                  'Add to My Todo',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
