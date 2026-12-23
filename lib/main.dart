import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const ZachetClickerApp());
}

class ZachetClickerApp extends StatelessWidget {
  const ZachetClickerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Зачёт или нет?',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF10111A),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8B7CFF),
          brightness: Brightness.dark,
        ),
        fontFamily: 'Roboto',
      ),
      home: const HomeScreen(),
    );
  }
}

class GameLevel {
  final String teacher;
  final String subject;
  final String difficulty;
  final int target;
  final Color accent;
  final IconData icon;

  const GameLevel({
    required this.teacher,
    required this.subject,
    required this.difficulty,
    required this.target,
    required this.accent,
    required this.icon,
  });
}

const levels = [
  GameLevel(
    teacher: 'Захарченко Александр Владимирович',
    subject: 'Разработка мобильных приложений',
    difficulty: 'Лёгкий уровень',
    target: 100,
    accent: Color(0xFF8B7CFF),
    icon: Icons.phone_android_rounded,
  ),
  GameLevel(
    teacher: 'Комарова Виктория Валентиновна',
    subject: 'Game-development',
    difficulty: 'Средний уровень',
    target: 250,
    accent: Color(0xFF4EABF8),
    icon: Icons.sports_esports_rounded,
  ),
  GameLevel(
    teacher: 'Андиева Елена Юрьевна',
    subject: 'Проектирование архитектуры цифровых решений',
    difficulty: 'Сложный уровень',
    target: 1000,
    accent: Color(0xFFFF7185),
    icon: Icons.account_tree_rounded,
  ),
];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  GameLevel? selectedLevel;
  final Set<int> completedLevels = {};
  bool isLoaded = false;

  @override
  void initState() {
    super.initState();
    loadProgress();
  }

  Future<void> loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLevels = prefs.getStringList('completed_levels') ?? [];
    if (!mounted) return;
    setState(() {
      completedLevels.addAll(savedLevels.map((value) => int.parse(value)));
      isLoaded = true;
    });
  }

  Future<void> saveCompletedLevels() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      'completed_levels',
      completedLevels.map((value) => value.toString()).toList(),
    );
  }

  Future<void> resetProgress() async {
    final shouldReset = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1C29),
        title: const Text('Сбросить прогресс?'),
        content: const Text('Все уровни будут заблокированы заново.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Сбросить'),
          ),
        ],
      ),
    );

    if (shouldReset != true) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!mounted) return;
    setState(() {
      completedLevels.clear();
      selectedLevel = null;
    });
  }

  void openLevel(GameLevel level) {
    final index = levels.indexOf(level);
    if (index > 0 && !completedLevels.contains(index - 1)) return;
    setState(() => selectedLevel = level);
  }

  Future<void> completeLevel(GameLevel level) async {
    setState(() => completedLevels.add(levels.indexOf(level)));
    await saveCompletedLevels();
  }

  void backToMenu() {
    setState(() => selectedLevel = null);
  }

  @override
  Widget build(BuildContext context) {
    if (!isLoaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: selectedLevel == null
          ? LevelSelectionScreen(
              key: const ValueKey('menu'),
              onSelect: openLevel,
              completedLevels: completedLevels,
              onReset: resetProgress,
            )
          : GameScreen(
              key: ValueKey(selectedLevel!.subject),
              level: selectedLevel!,
              onBack: backToMenu,
              onComplete: () => completeLevel(selectedLevel!),
            ),
    );
  }
}

class LevelSelectionScreen extends StatelessWidget {
  final ValueChanged<GameLevel> onSelect;
  final Set<int> completedLevels;
  final VoidCallback onReset;

  const LevelSelectionScreen({
    super.key,
    required this.onSelect,
    required this.completedLevels,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Background(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(22, 38, 22, 30),
                children: [
                  const Icon(
                    Icons.school_rounded,
                    size: 38,
                    color: Color(0xFF9B8EFF),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'ЗАЧЁТ ИЛИ НЕТ?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Выбери предмет и докажи, что готов к зачёту.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.58),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 34),
                  const SectionCaption('ВЫБЕРИ УРОВЕНЬ'),
                  const SizedBox(height: 14),
                  for (int i = 0; i < levels.length; i++) ...[
                    LevelCard(
                      level: levels[i],
                      number: '0${i + 1}',
                      locked: i > 0 && !completedLevels.contains(i - 1),
                      completed: completedLevels.contains(i),
                      onTap: () => onSelect(levels[i]),
                    ),
                    const SizedBox(height: 12),
                  ],
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: onReset,
                    icon: const Icon(Icons.restart_alt_rounded),
                    label: const Text('Сбросить весь прогресс'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white70,
                      side: BorderSide(
                        color: Colors.white.withValues(alpha: 0.16),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Каждое нажатие приближает тебя к зачёту.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.38),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class LevelCard extends StatelessWidget {
  final GameLevel level;
  final String number;
  final bool locked;
  final bool completed;
  final VoidCallback onTap;

  const LevelCard({
    super.key,
    required this.level,
    required this.number,
    required this.locked,
    required this.completed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF1A1C29),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: level.accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  locked
                      ? Icons.lock_rounded
                      : completed
                      ? Icons.check_rounded
                      : level.icon,
                  color: locked ? Colors.white38 : level.accent,
                  size: 25,
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      number,
                      style: TextStyle(
                        color: level.accent,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      level.subject,
                      style: TextStyle(
                        color: locked ? Colors.white38 : Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      level.teacher,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.48),
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 9),
                    Text(
                      locked
                          ? 'Заверши предыдущий уровень'
                          : completed
                          ? 'Пройдено · ${level.target} нажатий'
                          : '${level.difficulty} · ${level.target} нажатий',
                      style: TextStyle(
                        color: locked ? Colors.white38 : level.accent,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                locked
                    ? Icons.lock_outline_rounded
                    : completed
                    ? Icons.check_circle_rounded
                    : Icons.arrow_forward_ios_rounded,
                color: locked
                    ? Colors.white24
                    : completed
                    ? const Color(0xFF57D6A0)
                    : Colors.white.withValues(alpha: 0.45),
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class GameScreen extends StatefulWidget {
  final GameLevel level;
  final VoidCallback onBack;
  final VoidCallback onComplete;

  const GameScreen({
    super.key,
    required this.level,
    required this.onBack,
    required this.onComplete,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  int clicks = 0;
  late final AnimationController _pressController;
  late final AnimationController _floatController;
  late final Animation<double> _scaleAnimation;

  bool get isComplete => clicks >= widget.level.target;

  double get progress =>
      (clicks / widget.level.target).clamp(0.0, 1.0).toDouble();

  @override
  void initState() {
    super.initState();
    loadClicks();
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 110),
      lowerBound: 0,
      upperBound: 1,
    );
    _scaleAnimation = Tween<double>(
      begin: 1,
      end: 0.92,
    ).animate(CurvedAnimation(parent: _pressController, curve: Curves.easeOut));
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  Future<void> loadClicks() async {
    final prefs = await SharedPreferences.getInstance();
    final savedClicks =
        prefs.getInt('clicks_${levels.indexOf(widget.level)}') ?? 0;
    if (!mounted) return;
    setState(() => clicks = savedClicks.clamp(0, widget.level.target));
    if (clicks == widget.level.target) {
      widget.onComplete();
    }
  }

  Future<void> saveClicks() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('clicks_${levels.indexOf(widget.level)}', clicks);
  }

  void addClick() {
    if (isComplete) return;

    setState(() => clicks++);
    saveClicks();
    if (clicks == widget.level.target) {
      widget.onComplete();
    }
    _pressController.forward().then((_) {
      if (mounted) _pressController.reverse();
    });
    _floatController.forward(from: 0);
  }

  Future<void> resetGame() async {
    setState(() => clicks = 0);
    await saveClicks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Background(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 16, 22, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: widget.onBack,
                          icon: const Icon(Icons.arrow_back_rounded),
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.white.withValues(
                              alpha: 0.06,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          'УРОВЕНЬ ${levels.indexOf(widget.level) + 1}',
                          style: TextStyle(
                            color: widget.level.accent,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.4,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Text(
                      widget.level.subject,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        height: 1.2,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 9),
                    Text(
                      widget.level.teacher,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.5),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 30),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A1C29),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.06),
                        ),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const SectionCaption('ПРОГРЕСС'),
                              Text(
                                '${(progress * 100).round()}%',
                                style: TextStyle(
                                  color: widget.level.accent,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 13),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: progress),
                              duration: const Duration(milliseconds: 250),
                              builder: (context, value, child) {
                                return LinearProgressIndicator(
                                  value: value,
                                  minHeight: 9,
                                  backgroundColor: Colors.white.withValues(
                                    alpha: 0.08,
                                  ),
                                  valueColor: AlwaysStoppedAnimation(
                                    widget.level.accent,
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 17),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '$clicks',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 38,
                                  height: 1,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(
                                  bottom: 4,
                                  left: 7,
                                ),
                                child: Text(
                                  '/ ${widget.level.target}',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.42),
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Text(
                            'нажатий до зачёта',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.42),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    if (isComplete) _buildSuccess() else _buildClickButton(),
                    const Spacer(),
                    Text(
                      isComplete
                          ? 'Результат сохранён до выхода с экрана.'
                          : 'Нажимай на кнопку, чтобы заполнить шкалу.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.38),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildClickButton() {
    return Center(
      child: SizedBox(
        width: 250,
        height: 250,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.level.accent.withValues(alpha: 0.07),
              ),
            ),
            Container(
              width: 218,
              height: 218,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: widget.level.accent.withValues(alpha: 0.22),
                  width: 1,
                ),
              ),
            ),
            ScaleTransition(
              scale: _scaleAnimation,
              child: GestureDetector(
                onTap: addClick,
                child: Container(
                  width: 184,
                  height: 184,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        widget.level.accent,
                        Color.lerp(widget.level.accent, Colors.black, 0.42)!,
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: widget.level.accent.withValues(alpha: 0.3),
                        blurRadius: 38,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.touch_app_rounded,
                        size: 43,
                        color: Colors.white,
                      ),
                      SizedBox(height: 9),
                      Text(
                        'ЖМИ',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 23,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 13,
              right: 23,
              child: FadeTransition(
                opacity: ReverseAnimation(_floatController),
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: Offset.zero,
                    end: const Offset(0, -1.2),
                  ).animate(_floatController),
                  child: Text(
                    '+1',
                    style: TextStyle(
                      color: widget.level.accent,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccess() {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1C29),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFF57D6A0).withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.check_circle_rounded,
            color: Color(0xFF57D6A0),
            size: 58,
          ),
          const SizedBox(height: 15),
          const Text(
            'ЗАЧЁТ ПОЛУЧЕН',
            style: TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.w900,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Ты справился с предметом!',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.55),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: resetGame,
              style: FilledButton.styleFrom(
                backgroundColor: widget.level.accent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text('Пройти ещё раз'),
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: widget.onBack,
            child: const Text('Вернуться к выбору предмета'),
          ),
        ],
      ),
    );
  }
}

class SectionCaption extends StatelessWidget {
  final String text;

  const SectionCaption(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        color: Colors.white.withValues(alpha: 0.42),
        fontSize: 10,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.5,
      ),
    );
  }
}

class Background extends StatelessWidget {
  final Widget child;

  const Background({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF171827), Color(0xFF10111A), Color(0xFF151421)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -110,
            right: -90,
            child: _GlowCircle(
              color: const Color(0xFF7667E8).withValues(alpha: 0.13),
              size: 280,
            ),
          ),
          Positioned(
            bottom: -130,
            left: -100,
            child: _GlowCircle(
              color: const Color(0xFF347FC7).withValues(alpha: 0.10),
              size: 300,
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _GlowCircle extends StatelessWidget {
  final Color color;
  final double size;

  const _GlowCircle({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: color, blurRadius: 100, spreadRadius: 35),
          ],
        ),
      ),
    );
  }
}
