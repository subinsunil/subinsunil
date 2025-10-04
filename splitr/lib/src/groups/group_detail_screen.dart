import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:splitr/src/services/export_service.dart';

class GroupDetailScreen extends StatelessWidget {
  final String groupId;
  const GroupDetailScreen({super.key, required this.groupId});

  @override
  Widget build(BuildContext context) {
    final groupDoc = FirebaseFirestore.instance
        .collection('groups')
        .doc(groupId);
    final expensesCol = groupDoc
        .collection('expenses')
        .orderBy('createdAt', descending: true);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Group details'),
        actions: [
          IconButton(
            tooltip: 'Export to Excel',
            onPressed: () async {
              final exporter = ExportService();
              await exporter.exportGroupToExcel(groupId);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Exported report')),
                );
              }
            },
            icon: const Icon(Icons.file_download),
          ),
          IconButton(
            tooltip: 'Stats',
            onPressed: () => context.go('/group/$groupId/stats'),
            icon: const Icon(Icons.pie_chart),
          ),
        ],
      ),
      body: Column(
        children: [
          FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            future: groupDoc.get(),
            builder: (context, snapshot) {
              final data = snapshot.data?.data();
              return ListTile(
                title: Text(data?['name'] ?? 'Group'),
                subtitle: Text(
                  'Members: ${(data?['members'] as List?)?.length ?? 0}',
                ),
              );
            },
          ),
          const Divider(height: 1),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: expensesCol.snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snapshot.data!.docs;
                if (docs.isEmpty) {
                  return const Center(child: Text('No expenses yet'));
                }
                return ListView.separated(
                  itemBuilder: (context, index) {
                    final exp = docs[index].data();
                    return ListTile(
                      title: Text(exp['title'] ?? 'Expense'),
                      subtitle: Text(
                        '${exp['paidByName']} • ${DateFormat.yMMMd().format(DateTime.parse(exp['createdAt']))}',
                      ),
                      trailing: Text(
                        NumberFormat.simpleCurrency().format(
                          (exp['amount'] as num?)?.toDouble() ?? 0,
                        ),
                      ),
                    );
                  },
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemCount: docs.length,
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/group/$groupId/add'),
        icon: const Icon(Icons.add),
        label: const Text('Add expense'),
      ),
    );
  }
}
