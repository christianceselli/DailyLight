import 'package:flutter/material.dart';
import '../database.dart';
import '../theme/app_theme.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _headerFade;
  late final Animation<Offset> _headerSlide;
  late final Animation<double> _listFade;
  late final Animation<Offset> _listSlide;

  List<Map<String, dynamic>> _notes = [];
  bool _isLoading = true;
  int _selectedFilter = 0; // 0 all, 1 independent, 2 linked

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );

    _headerFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.35, curve: Curves.easeOut),
    );

    _headerSlide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.4, curve: Curves.easeOutCubic),
    ));

    _listFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.2, 0.7, curve: Curves.easeOut),
    );

    _listSlide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.2, 0.75, curve: Curves.easeOutCubic),
    ));

    _loadNotes();
    _controller.forward();
  }

  Future<void> _loadNotes() async {
    setState(() => _isLoading = true);

    List<Map<String, dynamic>> notes;

    if (_selectedFilter == 1) {
      notes = await AppDatabase.instance.getIndependentNotes();
    } else if (_selectedFilter == 2) {
      notes = await AppDatabase.instance.getTaskLinkedNotes();
    } else {
      notes = await AppDatabase.instance.getAllNotes();
    }

    if (!mounted) return;

    setState(() {
      _notes = notes;
      _isLoading = false;
    });
  }

  Future<void> _showCreateOrEditNoteDialog({Map<String, dynamic>? note}) async {
    final titleController =
        TextEditingController(text: note?['title']?.toString() ?? '');
    final contentController =
        TextEditingController(text: note?['content']?.toString() ?? '');

    bool isLinkedToTask = note?['task_id'] != null;
    int? selectedTaskId = note?['task_id'] as int?;
    final allTasks = await AppDatabase.instance.getAllTasksWithEventTitles();

    if (!mounted) return;

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white.withOpacity(0.97),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              title: Text(
                note == null ? 'New Note' : 'Edit Note',
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontSize: 13),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        hintText: 'Title (optional)',
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: contentController,
                      maxLines: 6,
                      decoration: const InputDecoration(
                        hintText: 'Write your note...',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryPurple.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Switch(
                                value: isLinkedToTask,
                                onChanged: (value) {
                                  setDialogState(() {
                                    isLinkedToTask = value;
                                    if (!value) selectedTaskId = null;
                                  });
                                },
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Link this note to a task',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyLarge
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                              ),
                            ],
                          ),
                          if (isLinkedToTask) ...[
                            const SizedBox(height: 10),
                            DropdownButtonFormField<int>(
                              value: selectedTaskId,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                hintText: 'Choose a task',
                              ),
                              items: allTasks.map((task) {
                                final taskId = task['id'] as int;
                                final taskTitle = task['title']?.toString() ?? '';
                                final eventTitle =
                                    task['event_title']?.toString() ?? '';
                                return DropdownMenuItem<int>(
                                  value: taskId,
                                  child: Text(
                                    '$taskTitle • $eventTitle',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setDialogState(() {
                                  selectedTaskId = value;
                                });
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final title = titleController.text.trim();
                    final content = contentController.text.trim();

                    if (content.isEmpty) {
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        const SnackBar(
                          content: Text('Please write something in the note'),
                        ),
                      );
                      return;
                    }

                    if (isLinkedToTask && selectedTaskId == null) {
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        const SnackBar(
                          content: Text('Choose a task for this note'),
                        ),
                      );
                      return;
                    }

                    final now = DateTime.now().toIso8601String();

                    try {
                      if (note == null) {
                        await AppDatabase.instance.insertNote({
                          'title': title.isEmpty ? null : title,
                          'content': content,
                          'task_id': isLinkedToTask ? selectedTaskId : null,
                          'created_at': now,
                          'updated_at': now,
                        });
                      } else {
                        await AppDatabase.instance.updateNote({
                          'id': note['id'],
                          'title': title.isEmpty ? null : title,
                          'content': content,
                          'task_id': isLinkedToTask ? selectedTaskId : null,
                          'created_at': note['created_at'],
                          'updated_at': now,
                        });
                      }

                      if (!mounted) return;

                      Navigator.of(dialogContext).pop();
                      await _loadNotes();

                      ScaffoldMessenger.of(this.context).showSnackBar(
                        SnackBar(
                          content: Text(
                            note == null
                                ? 'Note saved successfully'
                                : 'Note updated successfully',
                          ),
                        ),
                      );
                    } catch (e) {
                      debugPrint('Error saving note: $e');
                      if (!mounted) return;
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        SnackBar(
                          content: Text('Error saving note: $e'),
                        ),
                      );
                    }
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _deleteNote(int id) async {
    await AppDatabase.instance.deleteNote(id);
    await _loadNotes();
  }

  String _formatDate(String iso) {
    final date = DateTime.parse(iso);
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _setFilter(int index) {
    setState(() => _selectedFilter = index);
    _loadNotes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('NOTES'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateOrEditNoteDialog(),
        backgroundColor: AppTheme.softPeach,
        foregroundColor: AppTheme.textDark,
        child: const Icon(Icons.add),
      ),
      body: Stack(
        children: [
          _buildBackground(),
          _buildGlow(
            top: -100,
            left: -60,
            width: 280,
            height: 280,
            color: Colors.white.withOpacity(0.18),
            shadow: Colors.white.withOpacity(0.55),
            blur: 120,
            spread: 30,
          ),
          _buildGlow(
            bottom: -120,
            right: -70,
            width: 320,
            height: 320,
            color: AppTheme.softPeach.withOpacity(0.16),
            shadow: AppTheme.softPeach.withOpacity(0.35),
            blur: 130,
            spread: 35,
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                children: [
                  FadeTransition(
                    opacity: _headerFade,
                    child: SlideTransition(
                      position: _headerSlide,
                      child: _buildHeader(context),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Expanded(
                    child: FadeTransition(
                      opacity: _listFade,
                      child: SlideTransition(
                        position: _listSlide,
                        child: _isLoading
                            ? const Center(child: CircularProgressIndicator())
                            : _notes.isEmpty
                                ? _buildEmptyState(context)
                                : ListView.builder(
                                    physics: const BouncingScrollPhysics(),
                                    itemCount: _notes.length,
                                    itemBuilder: (context, index) =>
                                        _buildNoteCard(context, _notes[index]),
                                  ),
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

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.72),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withOpacity(0.65), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppTheme.softPeach.withOpacity(0.9),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFFFBA9E), width: 1.5),
            ),
            child: Text(
              'Your Notes',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Write free notes or connect them to a task',
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .bodyLarge
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              _buildFilterChip('All', 0),
              _buildFilterChip('Independent', 1),
              _buildFilterChip('Task Notes', 2),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, int index) {
    final isSelected = _selectedFilter == index;

    return GestureDetector(
      onTap: () => _setFilter(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primaryPurple.withOpacity(0.22)
              : Colors.white.withOpacity(0.55),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white.withOpacity(0.75),
            width: 1.2,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: AppTheme.textDark,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _buildNoteCard(BuildContext context, Map<String, dynamic> note) {
    final title = note['title']?.toString();
    final content = note['content']?.toString() ?? '';
    final taskTitle = note['task_title']?.toString();
    final eventTitle = note['event_title']?.toString();
    final updatedAt = note['updated_at']?.toString() ?? note['created_at'];

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 14,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            color: Colors.white.withOpacity(0.82),
            border: Border.all(
              color: Colors.white.withOpacity(0.75),
              width: 1.4,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: () => _showCreateOrEditNoteDialog(note: note),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title != null && title.isNotEmpty) ...[
                    Text(
                      title,
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(fontSize: 12),
                    ),
                    const SizedBox(height: 8),
                  ],
                  Text(
                    content,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context)
                        .textTheme
                        .bodyLarge
                        ?.copyWith(fontWeight: FontWeight.w600, height: 1.45),
                  ),
                  const SizedBox(height: 12),
                  if (taskTitle != null && taskTitle.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.softPink.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        eventTitle != null && eventTitle.isNotEmpty
                            ? 'Task: $taskTitle • Event: $eventTitle'
                            : 'Task: $taskTitle',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.softPeach.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Independent note',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                      ),
                    ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text(
                        'Updated ${_formatDate(updatedAt)}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontSize: 12,
                              color: AppTheme.textDark.withOpacity(0.55),
                            ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () => _deleteNote(note['id'] as int),
                        icon: const Icon(Icons.delete_outline_rounded),
                        color: Colors.redAccent,
                        splashRadius: 20,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.68),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: Colors.white.withOpacity(0.65),
            width: 1.5,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.sticky_note_2_outlined,
              size: 52,
              color: AppTheme.textDark.withOpacity(0.8),
            ),
            const SizedBox(height: 16),
            Text(
              'No notes yet',
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(fontSize: 13),
            ),
            const SizedBox(height: 12),
            Text(
              'Tap + to create your first note.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackground() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFDCCBFF),
            Color(0xFFF5C2E7),
            Color(0xFFFFD8C2),
          ],
        ),
      ),
    );
  }

  Widget _buildGlow({
    double? top,
    double? bottom,
    double? left,
    double? right,
    required double width,
    required double height,
    required Color color,
    required Color shadow,
    required double blur,
    required double spread,
  }) {
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          boxShadow: [
            BoxShadow(color: shadow, blurRadius: blur, spreadRadius: spread),
          ],
        ),
      ),
    );
  }
}