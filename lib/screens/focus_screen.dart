import 'package:flutter/material.dart';
import '../database.dart';
import '../theme/app_theme.dart';

class FocusScreen extends StatefulWidget {
  const FocusScreen({super.key});

  @override
  State<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends State<FocusScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _headerFade;
  late final Animation<Offset> _headerSlide;
  late final Animation<double> _contentFade;
  late final Animation<Offset> _contentSlide;

  bool _isLoading = true;
  List<Map<String, dynamic>> _bibleNotes = [];
  List<Map<String, dynamic>> _weeklyReading = [];

  final Map<String, List<String>> _verseCategories = const {
    'If you are brokenhearted': [
      'Psalm 34:18',
      'Matthew 11:28',
      'Isaiah 41:10',
      'Psalm 147:3',
    ],
    'If you are hurt': [
      'Psalm 147:3',
      'Romans 8:28',
      '2 Corinthians 1:3-4',
      'Isaiah 61:1',
    ],
    'If you are anxious': [
      'Philippians 4:6-7',
      '1 Peter 5:7',
      'Psalm 56:3',
      'Matthew 6:34',
    ],
    'If you need peace': [
      'John 14:27',
      'Isaiah 26:3',
      'Colossians 3:15',
      'Psalm 29:11',
    ],
    'If you need hope': [
      'Romans 15:13',
      'Jeremiah 29:11',
      'Isaiah 40:31',
      'Psalm 42:11',
    ],
    'If you feel weak': [
      '2 Corinthians 12:9',
      'Isaiah 40:29',
      'Philippians 4:13',
      'Psalm 46:1',
    ],
    'If you need strength': [
      'Joshua 1:9',
      'Nehemiah 8:10',
      'Isaiah 41:10',
      'Ephesians 6:10',
    ],
    'If you are afraid': [
      'Isaiah 41:10',
      'Psalm 27:1',
      '2 Timothy 1:7',
      'Psalm 56:3-4',
    ],
    'If you feel alone': [
      'Deuteronomy 31:6',
      'Psalm 139:7-10',
      'Matthew 28:20',
      'John 14:18',
    ],
    'If you are confused': [
      'James 1:5',
      'Proverbs 3:5-6',
      'Psalm 119:105',
      '1 Corinthians 14:33',
    ],
    'If you need wisdom': [
      'James 1:5',
      'Proverbs 2:6',
      'Ecclesiastes 7:12',
      'Colossians 1:9',
    ],
    'If you need healing': [
      'Jeremiah 17:14',
      'Psalm 103:2-3',
      'Isaiah 53:5',
      'James 5:14-15',
    ],
    'If you need forgiveness': [
      '1 John 1:9',
      'Psalm 103:12',
      'Ephesians 1:7',
      'Isaiah 1:18',
    ],
    'If you feel guilty': [
      'Romans 8:1',
      '1 John 1:9',
      'Psalm 32:5',
      'Micah 7:18-19',
    ],
    'If you are angry': [
      'Ephesians 4:26',
      'James 1:19-20',
      'Proverbs 15:1',
      'Psalm 37:8',
    ],
    'If you are tired': [
      'Matthew 11:28-30',
      'Isaiah 40:31',
      'Psalm 62:1',
      'Exodus 33:14',
    ],
    'If you are discouraged': [
      'Galatians 6:9',
      'Psalm 31:24',
      'Romans 8:31',
      '2 Thessalonians 3:13',
    ],
    'If you are waiting on God': [
      'Psalm 27:14',
      'Isaiah 40:31',
      'Lamentations 3:25-26',
      'Habakkuk 2:3',
    ],
    'If you want to trust God': [
      'Proverbs 3:5-6',
      'Psalm 37:5',
      'Isaiah 26:4',
      'Romans 8:28',
    ],
    'If you want to grow in faith': [
      'Romans 10:17',
      'Hebrews 11:1',
      'Mark 9:24',
      '2 Corinthians 5:7',
    ],
    'If you want to love better': [
      '1 Corinthians 13',
      'Colossians 3:14',
      'John 13:34-35',
      '1 John 4:7',
    ],
    'If you want joy': [
      'Psalm 16:11',
      'Nehemiah 8:10',
      'Philippians 4:4',
      'Romans 15:13',
    ],
    'If you want gratitude': [
      '1 Thessalonians 5:18',
      'Psalm 100:4',
      'Colossians 3:15-17',
      'Psalm 107:1',
    ],
    'If you are tempted': [
      '1 Corinthians 10:13',
      'James 4:7',
      'Psalm 119:11',
      'Matthew 26:41',
    ],
    'If you need comfort': [
      '2 Corinthians 1:3-4',
      'Psalm 23:4',
      'John 14:16',
      'Revelation 21:4',
    ],
    'If you are in love': [
      '1 Corinthians 13',
      'Song of Songs 2:10',
      'Colossians 3:14',
      'Ephesians 4:2-3',
    ],
  };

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
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.4, curve: Curves.easeOutCubic),
      ),
    );

    _contentFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.2, 0.8, curve: Curves.easeOut),
    );

    _contentSlide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.2, 0.85, curve: Curves.easeOutCubic),
      ),
    );

    _loadAll();
    _controller.forward();
  }

  Future<void> _loadAll() async {
    setState(() => _isLoading = true);

    List<Map<String, dynamic>> notes = [];
    List<Map<String, dynamic>> weekly = [];

    try {
      notes = await AppDatabase.instance.getAllBibleNotes();

      notes.sort((a, b) {
        final aDate = DateTime.tryParse(a['created_at']?.toString() ?? '');
        final bDate = DateTime.tryParse(b['created_at']?.toString() ?? '');

        if (aDate == null && bDate == null) return 0;
        if (aDate == null) return 1;
        if (bDate == null) return -1;

        return bDate.compareTo(aDate);
      });
    } catch (e) {
      debugPrint('Error loading bible notes: $e');
    }

    try {
      weekly =
          await AppDatabase.instance.getWeeklyReadingsForDate(DateTime.now());
    } catch (e) {
      debugPrint('Error loading weekly readings: $e');
    }

    if (!mounted) return;

    setState(() {
      _bibleNotes = notes;
      _weeklyReading = weekly;
      _isLoading = false;
    });
  }

  String _formatDate(String iso) {
    final date = DateTime.parse(iso);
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

  String _formatDateOnly(DateTime date) {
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

  Future<void> _showBibleNoteDialog({Map<String, dynamic>? note}) async {
    final titleController =
        TextEditingController(text: note?['title']?.toString() ?? '');
    final referenceController = TextEditingController(
      text: note?['scripture_reference']?.toString() ?? '',
    );
    final scriptureTextController =
        TextEditingController(text: note?['scripture_text']?.toString() ?? '');
    final contentController =
        TextEditingController(text: note?['note_content']?.toString() ?? '');

    DateTime selectedReflectionDate =
        DateTime.tryParse(note?['created_at']?.toString() ?? '') ??
            DateTime.now();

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
                note == null ? 'New Bible Note' : 'Edit Bible Note',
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
                    const SizedBox(height: 12),
                    TextField(
                      controller: referenceController,
                      decoration: const InputDecoration(
                        hintText: 'Scripture reference (ex. John 15:5)',
                      ),
                    ),
                    const SizedBox(height: 12),

                    InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: dialogContext,
                          initialDate: selectedReflectionDate,
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                        );

                        if (picked != null) {
                          setDialogState(() {
                            selectedReflectionDate = DateTime(
                              picked.year,
                              picked.month,
                              picked.day,
                              12,
                            );
                          });
                        }
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.grey.shade400),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_today_outlined, size: 18),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Reflection date: ${_formatDateOnly(selectedReflectionDate)}',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),
                    TextField(
                      controller: scriptureTextController,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        hintText: 'Scripture text (optional)',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: contentController,
                      maxLines: 6,
                      decoration: const InputDecoration(
                        hintText: 'Your notes / reflections...',
                        alignLabelWithHint: true,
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
                    final reference = referenceController.text.trim();
                    final scriptureText = scriptureTextController.text.trim();
                    final content = contentController.text.trim();

                    if (content.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please write something in your note'),
                        ),
                      );
                      return;
                    }

                    final reflectionDateIso =
                        selectedReflectionDate.toIso8601String();
                    final now = DateTime.now().toIso8601String();

                    try {
                      if (note == null) {
                        await AppDatabase.instance.insertBibleNote({
                          'title': title.isEmpty ? null : title,
                          'scripture_reference':
                              reference.isEmpty ? null : reference,
                          'scripture_text':
                              scriptureText.isEmpty ? null : scriptureText,
                          'note_content': content,
                          'created_at': reflectionDateIso,
                          'updated_at': now,
                        });
                      } else {
                        await AppDatabase.instance.updateBibleNote({
                          'id': note['id'],
                          'title': title.isEmpty ? null : title,
                          'scripture_reference':
                              reference.isEmpty ? null : reference,
                          'scripture_text':
                              scriptureText.isEmpty ? null : scriptureText,
                          'note_content': content,
                          'created_at': reflectionDateIso,
                          'updated_at': now,
                        });
                      }

                      if (!mounted) return;

                      Navigator.of(dialogContext).pop();
                      await _loadAll();

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            note == null
                                ? 'Bible note saved successfully'
                                : 'Bible note updated successfully',
                          ),
                        ),
                      );
                    } catch (e) {
                      debugPrint('Error saving bible note: $e');
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Error saving bible note: $e'),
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

  Future<void> _deleteBibleNote(int id) async {
    await AppDatabase.instance.deleteBibleNote(id);
    await _loadAll();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('BIBBIA'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showBibleNoteDialog(),
        backgroundColor: AppTheme.softYellow,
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
            color: AppTheme.softYellow.withOpacity(0.16),
            shadow: AppTheme.softYellow.withOpacity(0.35),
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
                      opacity: _contentFade,
                      child: SlideTransition(
                        position: _contentSlide,
                        child: _isLoading
                            ? const Center(child: CircularProgressIndicator())
                            : ListView(
                                physics: const BouncingScrollPhysics(),
                                children: [
                                  _buildWeeklyReadingCard(context),
                                  const SizedBox(height: 16),
                                  _buildCategoriesCard(context),
                                  const SizedBox(height: 16),
                                  _buildBibleNotesSection(context),
                                ],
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
              color: AppTheme.softYellow.withOpacity(0.9),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE4C95D), width: 1.5),
            ),
            child: Text(
              'Bibbia',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            '7 random verses each week, verses by category, and space for your reflections',
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .bodyLarge
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyReadingCard(BuildContext context) {
    return _buildSectionContainer(
      context,
      title: 'Weekly Random Verses',
      child: Column(
        children: _weeklyReading.map((item) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Container(
                  width: 9,
                  height: 9,
                  decoration: const BoxDecoration(
                    color: AppTheme.primaryPurple,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 90,
                  child: Text(
                    item['day_name']?.toString() ?? '',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textDark.withOpacity(0.65),
                        ),
                  ),
                ),
                Expanded(
                  child: Text(
                    item['reading']?.toString() ?? '',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCategoriesCard(BuildContext context) {
    return _buildSectionContainer(
      context,
      title: 'Verses by Category',
      child: Column(
        children: _verseCategories.entries.map((entry) {
          return Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.softYellow.withOpacity(0.14),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.key,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 8),
                ...entry.value.map(
                  (verse) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Text(
                      '• $verse',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            height: 1.5,
                          ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildBibleNotesSection(BuildContext context) {
    return _buildSectionContainer(
      context,
      title: 'Bible Notes',
      trailing: TextButton(
        onPressed: () => _showBibleNoteDialog(),
        child: const Text('New'),
      ),
      child: _bibleNotes.isEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'No Bible notes yet. Tap + to create your first one.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            )
          : Column(
              children: _bibleNotes.map((note) {
                final title = note['title']?.toString();
                final reference = note['scripture_reference']?.toString();
                final scriptureText = note['scripture_text']?.toString();
                final content = note['note_content']?.toString() ?? '';

                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    color: Colors.white.withOpacity(0.78),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.75),
                      width: 1.3,
                    ),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(22),
                      onTap: () => _showBibleNoteDialog(note: note),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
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
                            if (reference != null && reference.isNotEmpty) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      AppTheme.primaryPurple.withOpacity(0.16),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  reference,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12,
                                      ),
                                ),
                              ),
                              const SizedBox(height: 10),
                            ],
                            if (scriptureText != null &&
                                scriptureText.isNotEmpty) ...[
                              Text(
                                scriptureText,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      fontStyle: FontStyle.italic,
                                      height: 1.5,
                                      color:
                                          AppTheme.textDark.withOpacity(0.75),
                                    ),
                              ),
                              const SizedBox(height: 10),
                            ],
                            Text(
                              content,
                              maxLines: 4,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyLarge
                                  ?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    height: 1.45,
                                  ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Text(
                                  'Reflection: ${_formatDate(note['created_at'])}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        fontSize: 12,
                                        color:
                                            AppTheme.textDark.withOpacity(0.55),
                                      ),
                                ),
                                const Spacer(),
                                IconButton(
                                  onPressed: () =>
                                      _deleteBibleNote(note['id'] as int),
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
                );
              }).toList(),
            ),
    );
  }

  Widget _buildSectionContainer(
    BuildContext context, {
    required String title,
    required Widget child,
    Widget? trailing,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.72),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withOpacity(0.65), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 14,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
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