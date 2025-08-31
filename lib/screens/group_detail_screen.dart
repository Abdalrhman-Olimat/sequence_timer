import 'package:flutter/material.dart';
import '../models/timer_group.dart';
import '../models/timer_item.dart';
import '../services/database_helper.dart';

/// Screen for creating and editing timer groups
class GroupDetailScreen extends StatefulWidget {
  final TimerGroup? group;

  const GroupDetailScreen({super.key, this.group});

  @override
  State<GroupDetailScreen> createState() => _GroupDetailScreenState();
}

class _GroupDetailScreenState extends State<GroupDetailScreen> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final TextEditingController _groupNameController = TextEditingController();
  List<TimerItem> _timers = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.group != null) {
      _groupNameController.text = widget.group!.name;
      _timers = List.from(widget.group!.timers);
    }
  }

  @override
  void dispose() {
    _groupNameController.dispose();
    super.dispose();
  }

  Future<void> _saveGroup() async {
    if (_groupNameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a group name')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      TimerGroup group;
      
      if (widget.group == null) {
        // Create new group
        group = TimerGroup(name: _groupNameController.text.trim());
        final groupId = await _databaseHelper.insertTimerGroup(group);
        group = group.copyWith(id: groupId);
      } else {
        // Update existing group
        group = widget.group!.copyWith(name: _groupNameController.text.trim());
        await _databaseHelper.updateTimerGroup(group);
        
        // Delete existing timers
        for (final timer in widget.group!.timers) {
          if (timer.id != null) {
            await _databaseHelper.deleteTimer(timer.id!);
          }
        }
      }

      // Insert new timers
      for (final timer in _timers) {
        final timerWithGroupId = timer.copyWith(groupId: group.id!);
        await _databaseHelper.insertTimer(timerWithGroupId);
      }

      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving group: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _addTimer() {
    showDialog(
      context: context,
      builder: (context) => _TimerDialog(
        onSave: (timer) {
          setState(() {
            _timers.add(timer);
          });
        },
      ),
    );
  }

  void _editTimer(int index) {
    showDialog(
      context: context,
      builder: (context) => _TimerDialog(
        timer: _timers[index],
        onSave: (timer) {
          setState(() {
            _timers[index] = timer;
          });
        },
      ),
    );
  }

  void _deleteTimer(int index) {
    setState(() {
      _timers.removeAt(index);
    });
  }

  void _reorderTimers(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }
      final timer = _timers.removeAt(oldIndex);
      _timers.insert(newIndex, timer);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.group == null ? 'New Group' : 'Edit Group'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          if (_isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.only(right: 16),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else
            TextButton(
              onPressed: _saveGroup,
              child: const Text('Save'),
            ),
        ],
      ),
      body: Column(
        children: [
          // Group name input
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _groupNameController,
              decoration: const InputDecoration(
                labelText: 'Group Name',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.group),
              ),
            ),
          ),
          
          // Timers section
          Expanded(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Timers (${_timers.length})',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      ElevatedButton.icon(
                        onPressed: _addTimer,
                        icon: const Icon(Icons.add),
                        label: const Text('Add Timer'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                
                Expanded(
                  child: _timers.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.timer_outlined,
                                size: 48,
                                color: Colors.grey,
                              ),
                              SizedBox(height: 8),
                              Text(
                                'No timers yet',
                                style: TextStyle(color: Colors.grey),
                              ),
                              Text(
                                'Add your first timer above',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                        )
                      : ReorderableListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _timers.length,
                          onReorder: _reorderTimers,
                          itemBuilder: (context, index) {
                            final timer = _timers[index];
                            return Card(
                              key: ValueKey(timer.hashCode + index),
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                leading: CircleAvatar(
                                  child: Text('${index + 1}'),
                                ),
                                title: Text(timer.name),
                                subtitle: Text(timer.formattedDuration),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit),
                                      onPressed: () => _editTimer(index),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.red),
                                      onPressed: () => _deleteTimer(index),
                                    ),
                                    const Icon(Icons.drag_handle),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Dialog for adding/editing a timer
class _TimerDialog extends StatefulWidget {
  final TimerItem? timer;
  final Function(TimerItem) onSave;

  const _TimerDialog({this.timer, required this.onSave});

  @override
  State<_TimerDialog> createState() => _TimerDialogState();
}

class _TimerDialogState extends State<_TimerDialog> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _minutesController = TextEditingController();
  final TextEditingController _secondsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.timer != null) {
      _nameController.text = widget.timer!.name;
      final totalSeconds = widget.timer!.durationInSeconds;
      _minutesController.text = (totalSeconds ~/ 60).toString();
      _secondsController.text = (totalSeconds % 60).toString();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _minutesController.dispose();
    _secondsController.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameController.text.trim();
    final minutes = int.tryParse(_minutesController.text) ?? 0;
    final seconds = int.tryParse(_secondsController.text) ?? 0;

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a timer name')),
      );
      return;
    }

    if (minutes == 0 && seconds == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Timer duration must be greater than 0')),
      );
      return;
    }

    final totalSeconds = (minutes * 60) + seconds;
    final timer = TimerItem(
      id: widget.timer?.id,
      name: name,
      durationInSeconds: totalSeconds,
      groupId: widget.timer?.groupId ?? 0,
    );

    widget.onSave(timer);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.timer == null ? 'Add Timer' : 'Edit Timer'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Timer Name',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _minutesController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Minutes',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextField(
                  controller: _secondsController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Seconds',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
