import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import '../main.dart';
import '../models/wheel_option.dart';
import '../widgets/wheel_painter.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late AnimationController _pulseController;
  late Animation<double> _animation;
  late Animation<double> _pulseAnimation;
  late Animation<double> _resultScaleAnimation;
  late Animation<double> _resultFadeAnimation;
  late AnimationController _resultController;
  double _currentAngle = 0;
  bool _isSpinning = false;
  String? _result;
  int? _winningIndex;
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    );
    _controller.addListener(() {
      setState(() {
        _currentAngle = _animation.value;
      });
    });
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _onSpinComplete();
      }
    });

    // Pulse animation for spin button
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.06).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _pulseController.repeat(reverse: true);

    // Result animations
    _resultController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _resultScaleAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _resultController, curve: Curves.elasticOut),
    );
    _resultFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _resultController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _pulseController.dispose();
    _resultController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _playTickSound() async {
    try {
      await _audioPlayer.play(AssetSource('audio/tick.mp3'));
    } catch (_) {
      // Sound file may not exist yet - that's fine
    }
  }

  Future<void> _playWinSound() async {
    try {
      await _audioPlayer.play(AssetSource('audio/win.mp3'));
    } catch (_) {
      // Sound file may not exist yet - that's fine
    }
  }

  void _spin() {
    final appState = DawarApp.of(context);
    if (appState == null || appState.options.isEmpty || _isSpinning) return;

    setState(() {
      _isSpinning = true;
      _result = null;
      _winningIndex = null;
    });

    final options = appState.options;
    final random = Random();
    _winningIndex = random.nextInt(options.length);

    final segmentAngle = 2 * pi / options.length;
    // The pointer is at top (270 degrees = 3π/2)
    final targetAngle =
        (3 * pi / 2) - (_winningIndex! * segmentAngle + segmentAngle / 2);
    final normalizedTarget =
        targetAngle < 0 ? targetAngle + 2 * pi : targetAngle;
    final fullSpins = (5 + random.nextInt(4)) * 2 * pi;
    final totalAngle = _currentAngle +
        fullSpins +
        normalizedTarget -
        (_currentAngle % (2 * pi));

    final speed = appState.spinSpeed;
    final duration = Duration(milliseconds: (4000 / speed).round());

    _animation = Tween<double>(
      begin: _currentAngle,
      end: totalAngle,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    ));

    _controller.duration = duration;
    _controller.reset();
    _controller.forward();

    if (appState.vibrationEnabled) {
      HapticFeedback.lightImpact();
    }

    if (appState.soundEnabled) {
      _playTickSound();
    }
  }

  void _onSpinComplete() {
    final appState = DawarApp.of(context);
    if (appState == null || _winningIndex == null) return;

    final winner = appState.options[_winningIndex!];
    setState(() {
      _isSpinning = false;
      _result = winner.name;
    });

    appState.addHistory(winner.name);

    if (appState.vibrationEnabled) {
      HapticFeedback.heavyImpact();
    }

    if (appState.soundEnabled) {
      _playWinSound();
    }

    _showResultDialog(winner.name);
  }

  void _showResultDialog(String winner) {
    _resultController.reset();
    _resultController.forward();

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => AnimatedBuilder(
        animation: _resultController,
        builder: (context, child) {
          return Transform.scale(
            scale: _resultScaleAnimation.value,
            child: Opacity(
              opacity: _resultFadeAnimation.value,
              child: AlertDialog(
                backgroundColor: const Color(0xFF151C30),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                title: const Text(
                  '🎉 النتيجة!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFFF8FAFC),
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cairo',
                  ),
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF8B5CF6), Color(0xFF22D3EE)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF8B5CF6).withOpacity(0.4),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Text(
                        winner,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Cairo',
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'الحظ اختار لك!',
                      style: TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 16,
                        fontFamily: 'Cairo',
                      ),
                    ),
                  ],
                ),
                actions: [
                  Center(
                    child: TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text(
                        'تم',
                        style: TextStyle(
                          color: Color(0xFF22D3EE),
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Cairo',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = DawarApp.of(context);
    final options = appState?.options ?? [];

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('🎡'),
            SizedBox(width: 8),
            Text('دوّر'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history, color: Color(0xFF94A3B8)),
            tooltip: 'سجل النتائج',
            onPressed: () => Navigator.pushNamed(context, '/history'),
          ),
          IconButton(
            icon: const Icon(Icons.settings, color: Color(0xFF94A3B8)),
            tooltip: 'الإعدادات',
            onPressed: () => Navigator.pushNamed(context, '/settings'),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const Text(
                'خلّي الحظ يختار!',
                style: TextStyle(
                  color: Color(0xFFF8FAFC),
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Cairo',
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'أضف خياراتك واترك القرار للعجلة',
                style: TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 16,
                  fontFamily: 'Cairo',
                ),
              ),
              const SizedBox(height: 24),
              // Pointer - custom painted triangle
              const SizedBox(
                width: 32,
                height: 28,
                child: CustomPaint(
                  painter: PointerPainter(color: Color(0xFF22D3EE), size: 28),
                ),
              ),
              // The Wheel
              GestureDetector(
                onTap: options.isNotEmpty && !_isSpinning ? _spin : null,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF8B5CF6).withOpacity(0.4),
                        blurRadius: 40,
                        spreadRadius: 8,
                      ),
                      BoxShadow(
                        color: const Color(0xFF22D3EE).withOpacity(0.15),
                        blurRadius: 60,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: CustomPaint(
                    size: const Size(320, 320),
                    painter: WheelPainter(
                      options: options,
                      currentAngle: _currentAngle,
                      winningIndex: _winningIndex,
                      isSpinning: _isSpinning,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // Spin button with pulse animation
              AnimatedBuilder(
                animation: _pulseAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _isSpinning ? 1.0 : _pulseAnimation.value,
                    child: SizedBox(
                      width: 200,
                      height: 56,
                      child: ElevatedButton(
                        onPressed:
                            options.isNotEmpty && !_isSpinning ? _spin : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _isSpinning
                              ? const Color(0xFF8B5CF6).withOpacity(0.5)
                              : const Color(0xFF8B5CF6),
                          disabledBackgroundColor:
                              const Color(0xFF8B5CF6).withOpacity(0.3),
                          elevation: _isSpinning ? 0 : 8,
                          shadowColor: const Color(0xFF8B5CF6).withOpacity(0.5),
                        ),
                        child: Text(
                          _isSpinning ? 'جاري الدوران...' : 'دوّر الآن',
                          style: const TextStyle(
                            fontSize: 20,
                            fontFamily: 'Cairo',
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              Text(
                '${options.length} خيارات',
                style: const TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 14,
                  fontFamily: 'Cairo',
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () async {
                  await Navigator.pushNamed(context, '/manage');
                  setState(() {});
                },
                icon: const Icon(Icons.list_alt, color: Color(0xFF22D3EE)),
                label: const Text(
                  'إدارة الخيارات',
                  style: TextStyle(
                    color: Color(0xFF22D3EE),
                    fontSize: 16,
                    fontFamily: 'Cairo',
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFF22D3EE)),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Last result with animation
              if (_result != null)
                AnimatedBuilder(
                  animation: _resultController,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _resultScaleAnimation.value,
                      child: Opacity(
                        opacity: _resultFadeAnimation.value,
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                const Color(0xFF8B5CF6).withOpacity(0.2),
                                const Color(0xFF22D3EE).withOpacity(0.2),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color:
                                  const Color(0xFF8B5CF6).withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                '🎯 آخر نتيجة: ',
                                style: TextStyle(
                                  color: Color(0xFF94A3B8),
                                  fontSize: 16,
                                  fontFamily: 'Cairo',
                                ),
                              ),
                              Text(
                                _result!,
                                style: const TextStyle(
                                  color: Color(0xFF22D3EE),
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Cairo',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
