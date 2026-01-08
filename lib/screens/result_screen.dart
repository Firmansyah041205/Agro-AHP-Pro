import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class ResultScreen extends StatelessWidget {
  final Map<String, dynamic> resultData;
  final List<String> alternativeNames;

  const ResultScreen({super.key, required this.resultData, required this.alternativeNames});

  @override
  Widget build(BuildContext context) {
    if (resultData['status'] == 'error') {
      return Scaffold(
        appBar: AppBar(title: const Text("Error")),
        body: Center(child: Text("Error: ${resultData['message']}\nDetails: ${resultData['details']}")),
      );
    }

    final globalRanking = resultData['global_ranking'] as List;
    final consistency = resultData['consistency_criteria'];
    // Assuming backend returns criteria_weights too if we want to show them.

    return Scaffold(
      appBar: AppBar(title: const Text("Hasil Keputusan AHP")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Consistency Card
            Card(
              color: consistency['consistent'] ? Colors.green[50] : Colors.red[50],
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text("Consistency Ratio (CR): ${consistency['cr']}", 
                      style: TextStyle(fontWeight: FontWeight.bold, color: consistency['consistent'] ? Colors.green : Colors.red)),
                    Text(consistency['consistent'] ? "Konsisten (Valid)" : "Tidak Konsisten (Ulangi!)"),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text("Peringkat Prioritas Mesin", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            
            // Chart
            AspectRatio(
              aspectRatio: 1.5,
              child: BarChart(
                BarChartData(
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                     bottomTitles: AxisTitles(
                       sideTitles: SideTitles(
                         showTitles: true,
                         getTitlesWidget: (val, meta) {
                           int idx = val.toInt();
                           if (idx >= 0 && idx < globalRanking.length) {
                             return Text("Rank ${globalRanking[idx]['rank']}");
                           }
                           return const Text("");
                         },
                       ),
                     ),
                  ),
                  barGroups: globalRanking.asMap().entries.map((entry) {
                    int index = entry.key;
                    var item = entry.value;
                    return BarChartGroupData(
                      x: index,
                      barRods: [BarChartRodData(toY: (item['score'] as num).toDouble(), color: Colors.blue)],
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 20),
            
            // List view
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: globalRanking.length,
              itemBuilder: (context, index) {
                var item = globalRanking[index];
                int idx = item['alternative_index'];
                String name = (idx >= 0 && idx < alternativeNames.length) ? alternativeNames[idx] : "Unknown";
                return ListTile(
                  leading: CircleAvatar(child: Text("${item['rank']}")),
                  title: Text(name), 
                  subtitle: Text("Score: ${item['score']}"),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
