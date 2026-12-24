import 'package:flutter/material.dart';
import '../main.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final appState = DawarApp.of(context);
    if (appState == null) return const SizedBox.shrink();

    return Scaffold(
      appBar: AppBar(
        title: const Text('الإعدادات'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Sound
          Card(
            child: SwitchListTile(
              title: const Text(
                'المؤثرات الصوتية',
                style: TextStyle(color: Color(0xFFF8FAFC)),
              ),
              subtitle: const Text(
                'تشغيل صوت عند الدوران',
                style: TextStyle(color: Color(0xFF94A3B8)),
              ),
              value: appState.soundEnabled,
              onChanged: (v) => appState.updateSound(v),
              activeColor: const Color(0xFF22D3EE),
              secondary: const Icon(Icons.volume_up, color: Color(0xFF8B5CF6)),
            ),
          ),
          const SizedBox(height: 8),

          // Vibration
          Card(
            child: SwitchListTile(
              title: const Text(
                'الاهتزاز',
                style: TextStyle(color: Color(0xFFF8FAFC)),
              ),
              subtitle: const Text(
                'اهتزاز عند بدء الدوران والتوقف',
                style: TextStyle(color: Color(0xFF94A3B8)),
              ),
              value: appState.vibrationEnabled,
              onChanged: (v) => appState.updateVibration(v),
              activeColor: const Color(0xFF22D3EE),
              secondary: const Icon(Icons.vibration, color: Color(0xFF8B5CF6)),
            ),
          ),
          const SizedBox(height: 8),

          // Spin speed
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.speed, color: Color(0xFF8B5CF6)),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'سرعة الدوران',
                          style: TextStyle(
                            color: Color(0xFFF8FAFC),
                            fontSize: 16,
                          ),
                        ),
                      ),
                      Text(
                        '${appState.spinSpeed.toStringAsFixed(1)}x',
                        style: const TextStyle(
                          color: Color(0xFF22D3EE),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: appState.spinSpeed,
                    min: 0.5,
                    max: 2.0,
                    divisions: 6,
                    activeColor: const Color(0xFF8B5CF6),
                    inactiveColor: const Color(0xFF8B5CF6).withOpacity(0.2),
                    onChanged: (v) => appState.updateSpinSpeed(v),
                  ),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('بطيء', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
                      Text('سريع', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Reset
          OutlinedButton.icon(
            onPressed: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  backgroundColor: const Color(0xFF151C30),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  title: const Text(
                    'إعادة ضبط',
                    style: TextStyle(color: Color(0xFFF8FAFC)),
                  ),
                  content: const Text(
                    'سيتم إعادة جميع الإعدادات والخيارات إلى الوضع الافتراضي. هل أنت متأكد؟',
                    style: TextStyle(color: Color(0xFF94A3B8)),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('إلغاء',
                          style: TextStyle(color: Color(0xFF94A3B8))),
                    ),
                    TextButton(
                      onPressed: () {
                        appState.resetToDefaults();
                        Navigator.pop(ctx);
                      },
                      child: const Text('إعادة ضبط',
                          style: TextStyle(color: Color(0xFFF43F5E))),
                    ),
                  ],
                ),
              );
            },
            icon: const Icon(Icons.restart_alt, color: Color(0xFFF43F5E)),
            label: const Text(
              'إعادة ضبط الإعدادات',
              style: TextStyle(color: Color(0xFFF43F5E)),
            ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFFF43F5E)),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
          const SizedBox(height: 24),

          // About
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text(
                    '🎡 دوّر',
                    style: TextStyle(
                      color: Color(0xFFF8FAFC),
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'عجلة الحظ الذكية',
                    style: TextStyle(color: Color(0xFF94A3B8)),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF8B5CF6).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'الإصدار 1.0.0',
                      style: TextStyle(color: Color(0xFF8B5CF6), fontSize: 12),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'تم التطوير بواسطة الغراب 🦅',
                    style: TextStyle(color: Color(0xFF64748B), fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}