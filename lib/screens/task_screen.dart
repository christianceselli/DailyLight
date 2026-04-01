import 'package:flutter/material.dart';
import '../database.dart';
import '../theme/app_theme.dart';

// ─────────────────────────────────────────────────────────────
// TaskScreen — shows events for a selected date, tap one to manage its tasks
// ─────────────────────────────────────────────────────────────

class TaskScreen extends StatefulWidget {
  const TaskScreen({super.key});

  @override
  State<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends State<TaskScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _headerFade;
  late final Animation<Offset> _headerSlide;
  late final Animation<double> _listFade;
  late final Animation<Offset> _listSlide;

  List<Map<String, dynamic>> _events = [];
  bool _isLoading = true;
  DateTime _selectedDay = DateTime.now();

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _headerFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.35, curve: Curves.easeOut),
    );
    _headerSlide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.4, curve: Curves.easeOutCubic),
      ),
    );
    _listFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.2, 0.7, curve: Curves.easeOut),
    );
    _listSlide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.2, 0.75, curve: Curves.easeOutCubic),
      ),
    );

    _loadEvents();
    _controller.forward();
  }

  Future<void> _loadEvents() async {
    setState(() => _isLoading = true);

    final events = await AppDatabase.instance.getEventsByDate(_selectedDay);

    if (!mounted) return;

    setState(() {
      _events = events;
      _isLoading = false;
    });
  }

  void _changeDay(int offset) {
    setState(() {
      _selectedDay = _selectedDay.add(Duration(days: offset));
    });
    _loadEvents();
  }

  Future<void> _pickDay() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDay,
      firstDate: DateTime(2024),
      lastDate: DateTime(2035),
    );

    if (picked != null) {
      setState(() {
        _selectedDay = picked;
      });
      _loadEvents();
    }
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return now.year == date.year &&
        now.month == date.month &&
        now.day == date.day;
  }

  String _formatSelectedDay() {
    if (_isToday(_selectedDay)) return 'Today';

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${_selectedDay.day} ${months[_selectedDay.month - 1]} ${_selectedDay.year}';
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _formatDate(String isoString) {
    final date = DateTime.parse(isoString);
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _formatTime(String isoString) {
    final date = DateTime.parse(isoString);
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  void _openEventTasks(Map<String, dynamic> event) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _EventTasksScreen(event: event),
      ),
    );
    await _loadEvents();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TASKS'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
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
            color: AppTheme.softPink.withOpacity(0.16),
            shadow: AppTheme.softPink.withOpacity(0.35),
            blur: 130,
            spread: 35,
          ),
          _buildGlow(
            top: 180,
            right: -50,
            width: 220,
            height: 220,
            color: AppTheme.primaryPurple.withOpacity(0.12),
            shadow: AppTheme.primaryPurple.withOpacity(0.25),
            blur: 90,
            spread: 20,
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
                            : _events.isEmpty
                                ? _buildEmptyState(context)
                                : ListView.builder(
                                    physics: const BouncingScrollPhysics(),
                                    itemCount: _events.length,
                                    itemBuilder: (context, index) =>
                                        _buildEventTile(context, _events[index]),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: () => _changeDay(-1),
                icon: const Icon(Icons.chevron_left_rounded),
                color: AppTheme.textDark,
                splashRadius: 20,
              ),
              GestureDetector(
                onTap: _pickDay,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.softPink.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFFF08ACA),
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    _formatSelectedDay(),
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => _changeDay(1),
                icon: const Icon(Icons.chevron_right_rounded),
                color: AppTheme.textDark,
                splashRadius: 20,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            _events.isEmpty
                ? 'No events on this day'
                : 'Select an event to manage its tasks',
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .bodyLarge
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppTheme.softPink.withOpacity(0.18),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              '${_events.length} event${_events.length == 1 ? '' : 's'} on this day ✨',
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEventTile(BuildContext context, Map<String, dynamic> event) {
    return FutureBuilder<Map<String, int>>(
      future: AppDatabase.instance.getTaskCountsForEvent(event['id'] as int),
      builder: (context, snapshot) {
        final total = snapshot.data?['total'] ?? 0;
        final done = snapshot.data?['done'] ?? 0;
        final progress = total == 0 ? 0.0 : done / total;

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
                color: Colors.white.withOpacity(0.80),
                border: Border.all(
                  color: Colors.white.withOpacity(0.75),
                  width: 1.4,
                ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: () => _openEventTasks(event),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: AppTheme.softPink.withOpacity(0.22),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.checklist_rounded,
                          color: AppTheme.textDark,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              event['title'] ?? '',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(fontSize: 12),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${_formatDate(event['event_date'])} • ${_formatTime(event['event_date'])}',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            if (total > 0) ...[
                              const SizedBox(height: 10),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(99),
                                child: LinearProgressIndicator(
                                  value: progress,
                                  minHeight: 6,
                                  backgroundColor:
                                      AppTheme.softPink.withOpacity(0.2),
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    AppTheme.softPink,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$done/$total done',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(fontSize: 12),
                              ),
                            ] else ...[
                              const SizedBox(height: 6),
                              Text(
                                'No tasks yet',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(fontSize: 12),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: AppTheme.textDark,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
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
              Icons.checklist_rounded,
              size: 52,
              color: AppTheme.textDark.withOpacity(0.8),
            ),
            const SizedBox(height: 16),
            Text(
              'No events on this day',
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(fontSize: 13),
            ),
            const SizedBox(height: 12),
            Text(
              'Choose another date or create an event in the Calendar first.',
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
            BoxShadow(
              color: shadow,
              blurRadius: blur,
              spreadRadius: spread,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// _EventTasksScreen — the to-do list for a single event
// ─────────────────────────────────────────────────────────────

class _EventTasksScreen extends StatefulWidget {
  final Map<String, dynamic> event;

  const _EventTasksScreen({required this.event});

  @override
  State<_EventTasksScreen> createState() => _EventTasksScreenState();
}

class _EventTasksScreenState extends State<_EventTasksScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  List<Map<String, dynamic>> _tasks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
    );
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.65, curve: Curves.easeOutCubic),
      ),
    );
    _loadTasks();
    _controller.forward();
  }

  Future<void> _loadTasks() async {
    final tasks =
        await AppDatabase.instance.getTasksByEvent(widget.event['id'] as int);
    if (!mounted) return;
    setState(() {
      _tasks = tasks.map((t) => Map<String, dynamic>.from(t)).toList();
      _isLoading = false;
    });
  }

  Future<void> _showAddTaskDialog() async {
    final titleController = TextEditingController();
    TimeOfDay? selectedTime;

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white.withOpacity(0.96),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              title: Text(
                'New Task',
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontSize: 13),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      hintText: 'Task title',
                    ),
                  ),
                  const SizedBox(height: 14),
                  InkWell(
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay.now(),
                      );
                      if (picked != null) {
                        setDialogState(() {
                          selectedTime = picked;
                        });
                      }
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.softPink.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        selectedTime == null
                            ? 'Set a time (optional)'
                            : 'Time: ${selectedTime!.format(context)}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final title = titleController.text.trim();

                    if (title.isEmpty) {
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        const SnackBar(
                          content: Text('Please enter a task title'),
                        ),
                      );
                      return;
                    }

                    try {
                      await AppDatabase.instance.insertTask({
                        'event_id': widget.event['id'],
                        'title': title,
                        'is_completed': 0,
                        'due_time': selectedTime != null
                            ? '${selectedTime!.hour.toString().padLeft(2, '0')}:${selectedTime!.minute.toString().padLeft(2, '0')}'
                            : null,
                        'created_at': DateTime.now().toIso8601String(),
                      });

                      if (!mounted) return;

                      Navigator.of(dialogContext).pop();
                      await _loadTasks();

                      ScaffoldMessenger.of(this.context).showSnackBar(
                        const SnackBar(
                          content: Text('Task added successfully'),
                        ),
                      );
                    } catch (e) {
                      debugPrint('Error inserting task: $e');

                      if (!mounted) return;

                      ScaffoldMessenger.of(this.context).showSnackBar(
                        SnackBar(
                          content: Text('Error saving task: $e'),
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

  Future<void> _toggleTask(int id, bool currentValue) async {
    await AppDatabase.instance.toggleTaskCompleted(id, !currentValue);
    await _loadTasks();
  }

  Future<void> _deleteTask(int id) async {
    await AppDatabase.instance.deleteTask(id);
    await _loadTasks();
  }

  Future<void> _onReorder(int oldIndex, int newIndex) async {
    if (newIndex > oldIndex) newIndex -= 1;
    setState(() {
      final item = _tasks.removeAt(oldIndex);
      _tasks.insert(newIndex, item);
    });
    final ids = _tasks.map((t) => t['id'] as int).toList();
    await AppDatabase.instance.reorderTasks(widget.event['id'] as int, ids);
  }

  int get _doneCount => _tasks.where((t) => t['is_completed'] == 1).length;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _formatEventDateTime(String isoString) {
    final date = DateTime.parse(isoString);
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    final time =
        '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

    return '${date.day} ${months[date.month - 1]} ${date.year} • $time';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.event['title']?.toString().toUpperCase() ?? 'TASKS',
          overflow: TextOverflow.ellipsis,
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTaskDialog,
        backgroundColor: AppTheme.softPink,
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
            color: AppTheme.softPink.withOpacity(0.16),
            shadow: AppTheme.softPink.withOpacity(0.35),
            blur: 130,
            spread: 35,
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                children: [
                  FadeTransition(
                    opacity: _fade,
                    child: SlideTransition(
                      position: _slide,
                      child: _buildHeader(context),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Expanded(
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : _tasks.isEmpty
                            ? _buildEmptyState(context)
                            : ReorderableListView.builder(
                                physics: const BouncingScrollPhysics(),
                                itemCount: _tasks.length,
                                onReorder: _onReorder,
                                proxyDecorator: (child, index, animation) =>
                                    Material(
                                  color: Colors.transparent,
                                  child: child,
                                ),
                                itemBuilder: (context, index) {
                                  final task = _tasks[index];
                                  return _buildTaskCard(context, task, index);
                                },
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
    final total = _tasks.length;
    final done = _doneCount;
    final progress = total == 0 ? 0.0 : done / total;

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
              color: AppTheme.softPink.withOpacity(0.9),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFF08ACA), width: 1.5),
            ),
            child: Text(
              widget.event['title'] ?? '',
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            _formatEventDateTime(widget.event['event_date']),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textDark.withOpacity(0.65),
                ),
          ),
          const SizedBox(height: 16),
          if (total > 0) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: AppTheme.softPink.withOpacity(0.2),
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.softPink),
              ),
            ),
            const SizedBox(height: 10),
          ],
          Text(
            total == 0
                ? 'No tasks yet — tap + to add one'
                : '$done of $total task${total == 1 ? '' : 's'} completed',
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .bodyLarge
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppTheme.primaryPurple.withOpacity(0.18),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              'Hold & drag to reorder ✨',
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskCard(
    BuildContext context,
    Map<String, dynamic> task,
    int index,
  ) {
    final bool isDone = task['is_completed'] == 1;
    final String? dueTime = task['due_time'] as String?;

    return Container(
      key: ValueKey(task['id']),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: isDone
                ? Colors.white.withOpacity(0.55)
                : Colors.white.withOpacity(0.82),
            border: Border.all(
              color: Colors.white.withOpacity(0.75),
              width: 1.4,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Icon(
                  Icons.drag_handle_rounded,
                  color: AppTheme.textDark.withOpacity(0.3),
                  size: 22,
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: () => _toggleTask(task['id'] as int, isDone),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color:
                          isDone ? AppTheme.softPink : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isDone
                            ? AppTheme.softPink
                            : AppTheme.textDark.withOpacity(0.3),
                        width: 2,
                      ),
                    ),
                    child: isDone
                        ? const Icon(
                            Icons.check_rounded,
                            size: 16,
                            color: Colors.white,
                          )
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task['title'] ?? '',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              decoration: isDone
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: isDone
                                  ? AppTheme.textDark.withOpacity(0.45)
                                  : AppTheme.textDark,
                            ),
                      ),
                      if (dueTime != null && dueTime.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.access_time_rounded,
                              size: 13,
                              color: AppTheme.textDark.withOpacity(0.5),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              dueTime,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    fontSize: 12,
                                    color:
                                        AppTheme.textDark.withOpacity(0.55),
                                  ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => _deleteTask(task['id'] as int),
                  icon: const Icon(Icons.delete_outline_rounded),
                  color: Colors.redAccent,
                  splashRadius: 20,
                ),
              ],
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
              Icons.checklist_rounded,
              size: 52,
              color: AppTheme.textDark.withOpacity(0.8),
            ),
            const SizedBox(height: 16),
            Text(
              'No tasks yet',
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(fontSize: 13),
            ),
            const SizedBox(height: 12),
            Text(
              'Tap + to add your first task for this event.',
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