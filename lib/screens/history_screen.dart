import 'package:flutter/material.dart';
import '../main.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = DawarApp.of(context);
    final history = appState?.history ?? [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('سجل النتائج'),
        actions: [
          if (history.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep, color: Color(0xFFF43F5E)),
              tooltip: 'مسح السجل',
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    backgroundColor: const Color(0xFF151C30),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    title: const Text(
                      'مسح السجل',
                      style: TextStyle(color: Color(0xFFF8FAFC)),
                    ),
                    content: const Text(
                      'هل أنت متأكد من مسح جميع النتائج السابقة؟',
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
                          appState?.clearHistory();
                          Navigator.pop(ctx);
                        },
                        child: const Text('مسح',
                            style: TextStyle(color: Color(0xFFF43F5E))),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
      body: history.isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.history, size: 64, color: Color(0xFF94A3B8)),
                  SizedBox(height: 16),
                  Text(
                    'لا توجد نتائج سابقة',
                    style: TextStyle(color: Color(0xFF94A3B8), fontSize: 18),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'دوّر العجلة وستظهر النتائج هنا',
                    style: TextStyle(color: Color(0xFF64748B), fontSize: 14),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: history.length,
              itemBuilder: (context, index) {
                final entry = history[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF8B5CF6), Color(0xFF22D3EE)],
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Text(
                          '${index + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    title: Text(
                      entry,
                      style: const TextStyle(
                        color: Color(0xFFF8FAFC),
                        fontSize: 14,
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}