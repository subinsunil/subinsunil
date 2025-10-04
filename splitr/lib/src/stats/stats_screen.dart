import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class StatsScreen extends StatelessWidget {
  final String groupId;
  const StatsScreen({super.key, required this.groupId});

  Future<List<_Slice>> _loadSlices() async {
    final query = await FirebaseFirestore.instance
        .collection('groups')
        .doc(groupId)
        .collection('expenses')
        .get();
    final Map<String, double> totalsByPayer = {};
    for (final doc in query.docs) {
      final e = doc.data();
      final amount = (e['amount'] as num?)?.toDouble() ?? 0;
      final who = (e['paidByName'] ?? e['paidBy'] ?? 'Unknown') as String;
      totalsByPayer.update(who, (v) => v + amount, ifAbsent: () => amount);
    }
    final colors = [
      Colors.blue,
      Colors.purple,
      Colors.teal,
      Colors.orange,
      Colors.pink,
      Colors.green,
      Colors.indigo,
    ];
    int i = 0;
    return totalsByPayer.entries.map((entry) {
      final color = colors[i % colors.length];
      i++;
      return _Slice(label: entry.key, value: entry.value, color: color);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Stats')),
      body: FutureBuilder<List<_Slice>>(
        future: _loadSlices(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final slices = snapshot.data!;
          if (slices.isEmpty) return const Center(child: Text('No data yet'));
          final total = slices.fold<double>(0, (s, e) => s + e.value);
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AspectRatio(
                      aspectRatio: 1.2,
                      child: PieChart(
                        PieChartData(
                          sectionsSpace: 2,
                          centerSpaceRadius: 48,
                          sections: slices
                              .map(
                                (s) => PieChartSectionData(
                                  color: s.color,
                                  value: s.value,
                                  title: total == 0
                                      ? ''
                                      : '${(s.value / total * 100).toStringAsFixed(0)}%',
                                  radius: 90,
                                  titleStyle: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        for (final s in slices)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: s.color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${s.label} (${s.value.toStringAsFixed(2)})',
                              ),
                            ],
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Slice {
  final String label;
  final double value;
  final Color color;
  _Slice({required this.label, required this.value, required this.color});
}
