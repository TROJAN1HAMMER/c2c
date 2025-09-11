import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../widgets/custom_appbar.dart';

class MetricsPage extends StatefulWidget {
  const MetricsPage({super.key});

  @override
  State<MetricsPage> createState() => _MetricsPageState();
}

class _MetricsPageState extends State<MetricsPage> {
  final String backendUrl = "http://localhost:3000"; // 🔹 Change to your cloud endpoint
  final List<String> deviceIds = ["ESP1", "ESP2", "ESP3", "ESP4"];

  // Storage for device data
  Map<String, List<Map<String, dynamic>>> deviceHistory = {};

  @override
  void initState() {
    super.initState();
    _fetchAllDevices();
  }

  Future<void> _fetchAllDevices() async {
    for (var id in deviceIds) {
      try {
        final response = await http.get(Uri.parse("$backendUrl/history/$id"));
        if (response.statusCode == 200) {
          final List data = jsonDecode(response.body);
          setState(() {
            deviceHistory[id] = data.cast<Map<String, dynamic>>();
          });
        }
      } catch (e) {
        debugPrint("❌ Error fetching history for $id: $e");
      }
    }
  }

  List<FlSpot> _extractSpots(List<Map<String, dynamic>> history, String key) {
    return history.asMap().entries.map((entry) {
      final index = entry.key.toDouble();
      final value = (entry.value[key] ?? 0).toDouble();
      return FlSpot(index, value);
    }).toList();
  }

  Widget _buildChart(String title, String key, List<Color> colors) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 6,
      margin: const EdgeInsets.symmetric(vertical: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(title,
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            SizedBox(
              height: 220,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(show: true),
                  titlesData: FlTitlesData(show: false),
                  borderData: FlBorderData(show: true),
                  lineBarsData: deviceIds.asMap().entries.map((entry) {
                    final deviceId = entry.value;
                    final color = colors[entry.key % colors.length];
                    final history = deviceHistory[deviceId] ?? [];
                    final spots = _extractSpots(history, key);

                    return LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      color: color,
                      barWidth: 3,
                      dotData: FlDotData(show: false),
                      belowBarData: BarAreaData(show: false),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              children: deviceIds.map((deviceId) {
                final deviceColor =
                    colors[deviceIds.indexOf(deviceId) % colors.length];
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(radius: 5, backgroundColor: deviceColor),
                    const SizedBox(width: 4),
                    Text(deviceId, style: const TextStyle(fontSize: 12)),
                  ],
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: "📊 Metrics Dashboard"),
      backgroundColor: Colors.black,
      body: RefreshIndicator(
        onRefresh: _fetchAllDevices,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildChart("❤️ Heart Rate", "heartRate",
                  [Colors.redAccent, Colors.orange, Colors.pink, Colors.deepOrange]),
              _buildChart("⚡ Speed", "speed",
                  [Colors.blueAccent, Colors.teal, Colors.cyan, Colors.indigo]),
              _buildChart("🔥 Calories", "calories",
                  [Colors.purpleAccent, Colors.deepPurple, Colors.amber, Colors.brown]),
            ],
          ),
        ),
      ),
    );
  }
}
