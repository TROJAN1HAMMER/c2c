import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final String backendUrl = "http://localhost:3000";
  final List<String> deviceIds = ["ESP1", "ESP2", "ESP3", "ESP4"];

  Future<List<Map<String, dynamic>>> fetchHistory(String id) async {
    final response = await http.get(Uri.parse("$backendUrl/history/$id"));
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.cast<Map<String, dynamic>>();
    } else {
      throw Exception("Failed to load history for $id");
    }
  }

  String _formatTimestamp(dynamic ts) {
    if (ts == null) return "--";
    try {
      if (ts is Map && ts.containsKey("_seconds")) {
        final seconds = ts["_seconds"] ?? ts["seconds"];
        final date = DateTime.fromMillisecondsSinceEpoch(seconds * 1000);
        return DateFormat("HH:mm:ss").format(date);
      } else if (ts is String) {
        final date = DateTime.tryParse(ts);
        if (date != null) {
          return DateFormat("HH:mm:ss").format(date);
        }
      }
    } catch (_) {}
    return "--";
  }

  Widget _buildDeviceCard(
      String id, AsyncSnapshot<List<Map<String, dynamic>>> snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Card(
        color: Colors.black,
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Center(
            child: CircularProgressIndicator(color: Colors.purpleAccent),
          ),
        ),
      );
    }

    if (snapshot.hasError) {
      return Card(
        color: Colors.black,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Text("⚠ Error loading $id: ${snapshot.error}",
              style: const TextStyle(color: Colors.redAccent)),
        ),
      );
    }

    final history = snapshot.data ?? [];
    if (history.isEmpty) {
      return Card(
        color: Colors.black,
        child: const Padding(
          padding: EdgeInsets.all(12),
          child: Text("No data yet",
              style: TextStyle(color: Colors.white70)),
        ),
      );
    }

    final latest = history.first;
    final timestamp = _formatTimestamp(latest['timestamp']);
    final heartRates = history
        .map((entry) => (entry['heartRate'] ?? 0).toDouble())
        .toList()
        .reversed
        .toList();

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 6,
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF1A1A2E), Color(0xFF0F0F1F), Colors.black],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Device: $id",
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.purpleAccent)),
                Text("⏱ $timestamp",
                    style: const TextStyle(
                        fontSize: 11, color: Colors.white54)),
              ],
            ),
            const SizedBox(height: 8),

            // Chart
            SizedBox(
              height: 100,
              child: LineChart(
                LineChartData(
                  backgroundColor: Colors.transparent,
                  gridData: FlGridData(show: false),
                  titlesData: FlTitlesData(show: false),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: List.generate(
                        heartRates.length,
                        (i) => FlSpot(i.toDouble(), heartRates[i]),
                      ),
                      isCurved: true,
                      gradient: const LinearGradient(
                        colors: [
                          Colors.purpleAccent,
                          Colors.deepPurple,
                          Colors.indigo,
                        ],
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        gradient: LinearGradient(
                          colors: [
                            Colors.purpleAccent.withOpacity(0.25),
                            Colors.transparent
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                      dotData: FlDotData(show: false),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Stats row (moved to bottom)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatBox("❤️", "${latest['heartRate']} bpm",
                    Colors.pinkAccent),
                _buildStatBox("⚡", "${latest['speed']} m/s",
                    Colors.lightBlueAccent),
                _buildStatBox("🔥", "${latest['calories']} cal",
                    Colors.orangeAccent),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatBox(String emoji, String value, Color glowColor) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: glowColor.withOpacity(0.3),
            blurRadius: 6,
            spreadRadius: 0.5,
          )
        ],
      ),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 2),
          Text(value,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Colors.white)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("📊 JOSHUA - ESP32 Dashboard"),
        centerTitle: true,
        backgroundColor: Colors.black,
        foregroundColor: Colors.purpleAccent,
        elevation: 6,
      ),
      body: ListView(
        children: deviceIds
            .map((id) => FutureBuilder<List<Map<String, dynamic>>>(
                  future: fetchHistory(id),
                  builder: (context, snapshot) =>
                      _buildDeviceCard(id, snapshot),
                ))
            .toList(),
      ),
    );
  }
}
