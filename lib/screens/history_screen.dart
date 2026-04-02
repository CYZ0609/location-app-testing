import 'package:flutter/material.dart';
import '../services/checkin_service.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Map<String, dynamic>> history = [];

  @override
  void initState() {
    super.initState();
    loadHistory();
  }

  // --- 这里完全使用老师提供的 loadHistory() 代码 ---
  Future<void> loadHistory() async {
    final data = await CheckInService.getHistory();
    setState(() {
      history = data.toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Check-In History'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: history.isEmpty
          ? const Center(child: Text("No check-in history found."))
          : ListView.builder(
              itemCount: history.length,
              itemBuilder: (context, index) {
                final entry = history[index];
                return ListTile(
                  leading: const Icon(Icons.location_on),
                  title: Text(entry['location'] ?? "Unknown Location"),
                  subtitle: Text(entry['time'] ?? "Unknown Time"),
                );
              },
            ),
    );
  }
}