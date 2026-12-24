import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  late Animation<double> _animation;
  double _currentAngle = 0;
  bool _isSpinning = false;
  String? _result;
  int? _winningIndex;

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
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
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
    // We need the winning segment's center to align with the pointer
    final targetAngle = (3 * pi / 2) - (_winningIndex! * segmentAngle + segmentAngle / 2);
    // Normalize to positive
    final normalizedTarget = targetAngle < 0 ? targetAngle + 2 * pi : targetAngle;
    // Add full rotations (5-8 full spins) + the target
    final fullSpins = (5 + random.nextInt(4)) * 2 * pi;
    final totalAngle = _currentAngle + fullSpins + normalizedTarget - (_currentAngle % (2 * pi));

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

    // Haptic feedback
    if (appState.vibrationEnabled) {
      HapticFeedback.lightImpact();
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

    _showResultDialog(winner.name);
  }

  void _showResultDialog(String winner) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF151C30),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          '🎉 النتيجة!',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFFF8FAFC),
            fontSize: 24,
            fontWeight: FontWeight.bold,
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
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                winner,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'الحظ اختار لك!',
              style: TextStyle(color: Color(0xFF94A3B8), fontSize: 16),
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
                ),
              ),
            ),
          ),
        ],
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
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'أضف خياراتك واترك القرار للعجلة',
                style: TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 24),
              // The Wheel
              GestureDetector(
                onTap: options.isNotEmpty && !_isSpinning ? _spin : null,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF8B5CF6).withOpacity(0.3),
                        blurRadius: 30,
                        spreadRadius: 5,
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
              const SizedBox(height: 8),
              // Pointer indicator
              const Icon(
                Icons.arrow_drop_down,
                color: Color(0xFF22D3EE),
                size: 40,
              ),
              const SizedBox(height: 16),
              // Spin button
              SizedBox(
                width: 200,
                height: 56,
                child: ElevatedButton(
                  onPressed: options.isNotEmpty && !_isSpinning ? _spin : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isSpinning
                        ? const Color(0xFF8B5CF6).withOpacity(0.5)
                        : const Color(0xFF8B5CF6),
                    disabledBackgroundColor:
                        const Color(0xFF8B5CF6).withOpacity(0.3),
                  ),
                  child: Text(
                    _isSpinning ? 'جاري الدوران...' : 'دوّر الآن',
                    style: const TextStyle(fontSize: 20),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Options count
              Text(
                '${options.length} خيارات',
                style: const TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 16),
              // Manage options button
              OutlinedButton.icon(
                onPressed: () async {
                  await Navigator.pushNamed(context, '/manage');
                  setState(() {});
                },
                icon: const Icon(Icons.list_alt, color: Color(0xFF22D3EE)),
                label: const Text(
                  'إدارة الخيارات',
                  style: TextStyle(color: Color(0xFF22D3EE), fontSize: 16),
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
              // Last result
              if (_result != null)
                Container(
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
                      color: const Color(0xFF8B5CF6).withOpacity(0.3),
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
                        ),
                      ),
                      Text(
                        _result!,
                        style: const TextStyle(
                          color: Color(0xFF22D3EE),
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}