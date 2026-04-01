import 'package:flutter/material.dart';
import '../database.dart';
import '../theme/app_theme.dart';
import 'calendar_screen.dart';
import 'task_screen.dart';
import 'notes_screen.dart';
import 'focus_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  late final Animation<double> _headerFade;
  late final Animation<Offset> _headerSlide;

  late final Animation<double> _card1Fade;
  late final Animation<Offset> _card1Slide;

  late final Animation<double> _card2Fade;
  late final Animation<Offset> _card2Slide;

  late final Animation<double> _card3Fade;
  late final Animation<Offset> _card3Slide;

  late final Animation<double> _card4Fade;
  late final Animation<Offset> _card4Slide;

  int? _pressedCardIndex;

  DateTime _selectedDay = DateTime.now();
  List<Map<String, dynamic>> _dayEvents = [];
  bool _isLoadingCounts = true;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    );

    _headerFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.00, 0.30, curve: Curves.easeOut),
    );
    _headerSlide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.00, 0.35, curve: Curves.easeOutCubic),
      ),
    );

    _card1Fade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.18, 0.48, curve: Curves.easeOut),
    );
    _card1Slide = Tween<Offset>(
      begin: const Offset(0, 0.10),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.18, 0.52, curve: Curves.easeOutCubic),
      ),
    );

    _card2Fade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.28, 0.58, curve: Curves.easeOut),
    );
    _card2Slide = Tween<Offset>(
      begin: const Offset(0, 0.10),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.28, 0.62, curve: Curves.easeOutCubic),
      ),
    );

    _card3Fade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.38, 0.68, curve: Curves.easeOut),
    );
    _card3Slide = Tween<Offset>(
      begin: const Offset(0, 0.10),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.38, 0.72, curve: Curves.easeOutCubic),
      ),
    );

    _card4Fade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.48, 0.78, curve: Curves.easeOut),
    );
    _card4Slide = Tween<Offset>(
      begin: const Offset(0, 0.10),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.48, 0.82, curve: Curves.easeOutCubic),
      ),
    );

    _controller.forward();
    _loadDayEvents();
  }

  Future<void> _openNotesScreen() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const NotesScreen()),
    );
    await _loadDayEvents();
  }

  Future<void> _openFocusScreen() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const FocusScreen()),
    );
    await _loadDayEvents();
  }

  Future<void> _loadDayEvents() async {
    setState(() => _isLoadingCounts = true);

    try {
      final events = await AppDatabase.instance.getEventsByDate(_selectedDay);

      if (!mounted) return;

      setState(() {
        _dayEvents = events;
        _isLoadingCounts = false;
      });
    } catch (e) {
      debugPrint('Error loading day events: $e');

      if (!mounted) return;

      setState(() {
        _dayEvents = [];
        _isLoadingCounts = false;
      });
    }
  }

  void _changeDay(int offset) {
    setState(() {
      _selectedDay = _selectedDay.add(Duration(days: offset));
    });
    _loadDayEvents();
  }

  Future<void> _pickDay() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDay,
      firstDate: DateTime(2024),
      lastDate: DateTime(2035),
    );

    if (picked != null) {
      setState(() => _selectedDay = picked);
      _loadDayEvents();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _setPressedCard(int? index) {
    if (_pressedCardIndex != index) {
      setState(() => _pressedCardIndex = index);
    }
  }

  Future<void> _openCalendarScreen() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CalendarScreen()),
    );
    await _loadDayEvents();
  }

  Future<void> _openTaskScreen() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const TaskScreen()),
    );
    await _loadDayEvents();
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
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

    return '${_selectedDay.day} ${months[_selectedDay.month - 1]}';
  }

  String _formatEventTime(String isoString) {
    final date = DateTime.parse(isoString);
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  Widget _buildDaySummaryContent(BuildContext context) {
    if (_isLoadingCounts) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: CircularProgressIndicator(),
      );
    }

    if (_dayEvents.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Text(
          'No events for this day ✨',
          textAlign: TextAlign.center,
          style: Theme.of(context)
              .textTheme
              .bodyLarge
              ?.copyWith(fontWeight: FontWeight.w700, height: 1.5),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: _dayEvents.map((event) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppTheme.primaryPurple,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                _formatEventTime(event['event_date']),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textDark.withOpacity(0.6),
                    ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  event['title'] ?? '',
                  style: Theme.of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(fontWeight: FontWeight.w700, height: 1.4),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MY PLANNER'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          Container(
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
          ),
          Positioned(
            top: -100,
            left: -60,
            child: _buildSoftGlow(
              width: 280,
              height: 280,
              color: Colors.white.withOpacity(0.18),
              shadowColor: Colors.white.withOpacity(0.55),
              blurRadius: 120,
              spreadRadius: 30,
            ),
          ),
          Positioned(
            bottom: -120,
            right: -70,
            child: _buildSoftGlow(
              width: 320,
              height: 320,
              color: AppTheme.softPink.withOpacity(0.16),
              shadowColor: AppTheme.softPink.withOpacity(0.35),
              blurRadius: 130,
              spreadRadius: 35,
            ),
          ),
          Positioned(
            top: 180,
            right: -50,
            child: _buildSoftGlow(
              width: 220,
              height: 220,
              color: AppTheme.primaryPurple.withOpacity(0.12),
              shadowColor: AppTheme.primaryPurple.withOpacity(0.25),
              blurRadius: 90,
              spreadRadius: 20,
            ),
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
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.72),
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.65),
                            width: 1.5,
                          ),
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
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          AppTheme.softYellow.withOpacity(0.9),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: const Color(0xFFE4C95D),
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Text(
                                      _formatSelectedDay(),
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineMedium,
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
                            const SizedBox(height: 16),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 350),
                              child: _buildDaySummaryContent(context),
                            ),
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryPurple.withOpacity(0.18),
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Text(
                                _isLoadingCounts
                                    ? 'Syncing your planner...'
                                    : '${_dayEvents.length} event${_dayEvents.length == 1 ? '' : 's'} on this day ✨',
                                textAlign: TextAlign.center,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Expanded(
                    child: GridView.count(
                      physics: const BouncingScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      children: [
                        FadeTransition(
                          opacity: _card1Fade,
                          child: SlideTransition(
                            position: _card1Slide,
                            child: _buildSectionCard(
                              context,
                              index: 0,
                              title: 'Calendar',
                              icon: Icons.calendar_month_rounded,
                              color: AppTheme.primaryPurple,
                              accent: const Color(0xFFB89CFF),
                              onTap: _openCalendarScreen,
                            ),
                          ),
                        ),
                        FadeTransition(
                          opacity: _card2Fade,
                          child: SlideTransition(
                            position: _card2Slide,
                            child: _buildSectionCard(
                              context,
                              index: 1,
                              title: 'Tasks',
                              icon: Icons.check_circle_outline_rounded,
                              color: AppTheme.softPink,
                              accent: const Color(0xFFF08ACA),
                              onTap: _openTaskScreen,
                            ),
                          ),
                        ),
                        FadeTransition(
                          opacity: _card3Fade,
                          child: SlideTransition(
                            position: _card3Slide,
                            child: _buildSectionCard(
                              context,
                              index: 2,
                              title: 'Notes',
                              icon: Icons.sticky_note_2_outlined,
                              color: AppTheme.softPeach,
                              accent: const Color(0xFFFFBA9E),
                              onTap: _openNotesScreen,
                            ),
                          ),
                        ),
                        FadeTransition(
                          opacity: _card4Fade,
                          child: SlideTransition(
                            position: _card4Slide,
                            child: _buildSectionCard(
                              context,
                              index: 3,
                              title: 'Bibbia',
                              icon: Icons.menu_book_rounded,
                              color: AppTheme.softYellow,
                              accent: const Color(0xFFF1D86A),
                              onTap: _openFocusScreen,
                            ),
                          ),
                        ),
                      ],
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

  Widget _buildSoftGlow({
    required double width,
    required double height,
    required Color color,
    required Color shadowColor,
    required double blurRadius,
    required double spreadRadius,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [
          BoxShadow(
            color: shadowColor,
            blurRadius: blurRadius,
            spreadRadius: spreadRadius,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard(
    BuildContext context, {
    required int index,
    required String title,
    required IconData icon,
    required Color color,
    required Color accent,
    required VoidCallback onTap,
  }) {
    final bool isPressed = _pressedCardIndex == index;

    return AnimatedScale(
      scale: isPressed ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOut,
      child: AnimatedOpacity(
        opacity: isPressed ? 0.82 : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOut,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: Ink(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    color.withOpacity(0.82),
                    Colors.white.withOpacity(0.95),
                  ],
                ),
                border: Border.all(
                  color: Colors.white.withOpacity(0.75),
                  width: 1.5,
                ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(28),
                onTap: onTap,
                onTapDown: (_) => _setPressedCard(index),
                onTapUp: (_) => _setPressedCard(null),
                onTapCancel: () => _setPressedCard(null),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        curve: Curves.easeOut,
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: accent.withOpacity(isPressed ? 0.34 : 0.22),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(icon, size: 28, color: AppTheme.textDark),
                      ),
                      const Spacer(),
                      Text(
                        title,
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(fontSize: 13),
                      ),
                      const SizedBox(height: 10),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        curve: Curves.easeOut,
                        width: isPressed ? 54 : 42,
                        height: 5,
                        decoration: BoxDecoration(
                          color: accent.withOpacity(0.75),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}