import 'package:flutter/material.dart';
import '../main.dart';
import '../models/wheel_option.dart';

class ManageOptionsScreen extends StatefulWidget {
  const ManageOptionsScreen({super.key});

  @override
  State<ManageOptionsScreen> createState() => _ManageOptionsScreenState();
}

class _ManageOptionsScreenState extends State<ManageOptionsScreen> {
  final TextEditingController _singleController = TextEditingController();
  final TextEditingController _batchController = TextEditingController();
  int _nextId = 1000;

  @override
  void dispose() {
    _singleController.dispose();
    _batchController.dispose();
    super.dispose();
  }

  void _addOption() {
    final text = _singleController.text.trim();
    if (text.isEmpty) return;

    final appState = DawarApp.of(context);
    if (appState == null) return;

    if (appState.options.length >= 50) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('وصلت للحد الأقصى (٥٠ خيار)'),
          backgroundColor: Color(0xFFF43F5E),
        ),
      );
      return;
    }

    final newOptions = List<WheelOption>.from(appState.options)
      ..add(WheelOption(id: '${_nextId++}', name: text));
    appState.updateOptions(newOptions);
    _singleController.clear();
  }

  void _addBatch() {
    final text = _batchController.text.trim();
    if (text.isEmpty) return;

    final appState = DawarApp.of(context);
    if (appState == null) return;

    final lines = text.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
    if (lines.isEmpty) return;

    final remaining = 50 - appState.options.length;
    if (remaining <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('وصلت للحد الأقصى (٥٠ خيار)'),
          backgroundColor: Color(0xFFF43F5E),
        ),
      );
      return;
    }

    final toAdd = lines.length > remaining ? lines.sublist(0, remaining) : lines;
    final newOptions = List<WheelOption>.from(appState.options);
    for (final line in toAdd) {
      newOptions.add(WheelOption(id: '${_nextId++}', name: line));
    }
    appState.updateOptions(newOptions);
    _batchController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تمت إضافة ${toAdd.length} خيارات'),
        backgroundColor: const Color(0xFF10B981),
      ),
    );
  }

  void _editOption(int index) {
    final appState = DawarApp.of(context);
    if (appState == null) return;

    final controller = TextEditingController(text: appState.options[index].name);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF151C30),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'تعديل الخيار',
          style: TextStyle(color: Color(0xFFF8FAFC)),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: Color(0xFFF8FAFC)),
          decoration: const InputDecoration(
            hintText: 'اسم الخيار',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء', style: TextStyle(color: Color(0xFF94A3B8))),
          ),
          TextButton(
            onPressed: () {
              final text = controller.text.trim();
              if (text.isNotEmpty) {
                final newOptions = List<WheelOption>.from(appState.options);
                newOptions[index] = WheelOption(id: newOptions[index].id, name: text);
                appState.updateOptions(newOptions);
              }
              Navigator.pop(ctx);
            },
            child: const Text('حفظ', style: TextStyle(color: Color(0xFF22D3EE))),
          ),
        ],
      ),
    );
  }

  void _deleteOption(int index) {
    final appState = DawarApp.of(context);
    if (appState == null) return;

    final newOptions = List<WheelOption>.from(appState.options)..removeAt(index);
    appState.updateOptions(newOptions);
  }

  void _deleteAll() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF151C30),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'تأكيد الحذف',
          style: TextStyle(color: Color(0xFFF8FAFC)),
        ),
        content: const Text(
          'هل أنت متأكد من حذف جميع الخيارات؟',
          style: TextStyle(color: Color(0xFF94A3B8)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء', style: TextStyle(color: Color(0xFF94A3B8))),
          ),
          TextButton(
            onPressed: () {
              final appState = DawarApp.of(context);
              appState?.updateOptions([]);
              Navigator.pop(ctx);
            },
            child: const Text('حذف الكل', style: TextStyle(color: Color(0xFFF43F5E))),
          ),
        ],
      ),
    );
  }

  void _loadPreset(List<WheelOption> preset) {
    final appState = DawarApp.of(context);
    if (appState == null) return;
    appState.updateOptions(preset);
  }

  @override
  Widget build(BuildContext context) {
    final appState = DawarApp.of(context);
    final options = appState?.options ?? [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('إدارة الخيارات'),
        actions: [
          if (options.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_forever, color: Color(0xFFF43F5E)),
              tooltip: 'حذف الكل',
              onPressed: _deleteAll,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Single add
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _singleController,
                    style: const TextStyle(color: Color(0xFFF8FAFC)),
                    decoration: const InputDecoration(
                      hintText: 'أضف خياراً جديداً...',
                    ),
                    onSubmitted: (_) => _addOption(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _addOption,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(16),
                    shape: const CircleBorder(),
                  ),
                  child: const Icon(Icons.add, size: 24),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Batch add
            TextField(
              controller: _batchController,
              maxLines: 4,
              style: const TextStyle(color: Color(0xFFF8FAFC)),
              decoration: const InputDecoration(
                hintText: 'أضف عدة خيارات دفعة واحدة...\nكل خيار في سطر',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _addBatch,
              icon: const Icon(Icons.playlist_add, color: Color(0xFF22D3EE)),
              label: const Text(
                'إضافة الكل',
                style: TextStyle(color: Color(0xFF22D3EE)),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF22D3EE)),
              ),
            ),
            const SizedBox(height: 20),

            // Presets
            const Text(
              'مجموعات جاهزة:',
              style: TextStyle(
                color: Color(0xFFF8FAFC),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _presetChip('🍽️ مطاعم', WheelOption.defaultOptions()),
                _presetChip('👥 أصدقاء', WheelOption.friendsPreset()),
                _presetChip('🎮 ألعاب', WheelOption.gamesPreset()),
                _presetChip('📋 أنشطة', WheelOption.activitiesPreset()),
              ],
            ),
            const SizedBox(height: 20),

            // Options list
            Row(
              children: [
                const Text(
                  'الخيارات الحالية',
                  style: TextStyle(
                    color: Color(0xFFF8FAFC),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF8B5CF6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${options.length}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            if (options.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'لا توجد خيارات بعد. أضف خياراتك!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF94A3B8), fontSize: 16),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: options.length,
                itemBuilder: (context, index) {
                  final option = options[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: WheelPainterColors.colors[
                            index % WheelPainterColors.colors.length],
                        child: Text(
                          '${index + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Text(
                        option.name,
                        style: const TextStyle(
                          color: Color(0xFFF8FAFC),
                          fontSize: 16,
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit,
                                color: Color(0xFF22D3EE), size: 20),
                            onPressed: () => _editOption(index),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete,
                                color: Color(0xFFF43F5E), size: 20),
                            onPressed: () => _deleteOption(index),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _presetChip(String label, List<WheelOption> preset) {
    return ActionChip(
      label: Text(label, style: const TextStyle(color: Color(0xFFF8FAFC))),
      backgroundColor: const Color(0xFF151C30),
      side: const BorderSide(color: Color(0xFF8B5CF6)),
      onPressed: () => _loadPreset(preset),
    );
  }
}

// Helper for colors
class WheelPainterColors {
  static const List<Color> colors = [
    Color(0xFF8B5CF6),
    Color(0xFF22D3EE),
    Color(0xFFF43F5E),
    Color(0xFF10B981),
    Color(0xFFF59E0B),
    Color(0xFF3B82F6),
    Color(0xFFEC4899),
    Color(0xFF14B8A6),
    Color(0xFFF97316),
    Color(0xFF6366F1),
    Color(0xFF84CC16),
    Color(0xFFA855F7),
  ];
}