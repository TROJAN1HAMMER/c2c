import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  Map<String, dynamic> espData = {};
  Timer? timer;

  /// Fetch data from Node.js backend
  Future<void> fetchData() async {
    try {
      final response = await http.get(
        Uri.parse("http://10.65.136.223:3000/data"), // <-- replace with your PC/server IP
      );

      if (response.statusCode == 200) {
        setState(() {
          espData = jsonDecode(response.body);
        });
      } else {
        debugPrint("Error: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Fetch error: $e");
    }
  }

  @override
  void initState() {
    super.initState();
    fetchData();

    // Poll every 2 seconds for real-time updates
    timer = Timer.periodic(const Duration(seconds: 2), (t) => fetchData());
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Widget _buildDeviceCard(String id, Map<String, dynamic> data) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 6,
      margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Device: $id",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
            const SizedBox(height: 8),
            Text("❤️ Heart Rate: ${data['heartRate']} bpm",
                style: const TextStyle(fontSize: 16)),
            Text("⚡ Speed: ${data['speed']} m/s",
                style: const TextStyle(fontSize: 16)),
            Text("🔥 Calories: ${data['calories']}",
                style: const TextStyle(fontSize: 16)),
            Text("⏱ Timestamp: ${data['timestamp']}",
                style: const TextStyle(fontSize: 14, color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final devices = espData.entries.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("📊 JOSHUA - ESP32 Dashboard"),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: devices.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: fetchData,
              child: ListView(
                children: devices
                    .map((entry) => _buildDeviceCard(
                          entry.key,
                          entry.value as Map<String, dynamic>,
                        ))
                    .toList(),
              ),
            ),
    );
  }
}
