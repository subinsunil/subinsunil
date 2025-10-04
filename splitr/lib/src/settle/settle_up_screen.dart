import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class SettleUpScreen extends StatelessWidget {
  final String groupId;
  const SettleUpScreen({super.key, required this.groupId});

  Future<List<_Balance>> _computeBalances() async {
    final expensesSnap = await FirebaseFirestore.instance
        .collection('groups')
        .doc(groupId)
        .collection('expenses')
        .get();

    final Map<String, double> userPaid = {};
    final Map<String, double> userShare = {};

    for (final doc in expensesSnap.docs) {
      final exp = doc.data();
      final amount = (exp['amount'] as num).toDouble();
      final paidBy = exp['paidBy'] as String;
      final participants = (exp['participants'] as List).cast<String>();
      final perHead = amount / (participants.isEmpty ? 1 : participants.length);
      userPaid.update(paidBy, (v) => v + amount, ifAbsent: () => amount);
      for (final uid in participants) {
        userShare.update(uid, (v) => v + perHead, ifAbsent: () => perHead);
      }
    }

    final allUsers = {...userPaid.keys, ...userShare.keys};
    final List<_Balance> balances = [];
    for (final uid in allUsers) {
      final paid = userPaid[uid] ?? 0;
      final owes = userShare[uid] ?? 0;
      balances.add(_Balance(uid: uid, net: paid - owes));
    }
    return balances;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settle up')),
      body: FutureBuilder<List<_Balance>>(
        future: _computeBalances(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final balances = snapshot.data!;
          if (balances.isEmpty) {
            return const Center(child: Text('Nothing to settle'));
          }
          balances.sort((a, b) => a.net.compareTo(b.net));
          return ListView.separated(
            itemBuilder: (context, index) {
              final b = balances[index];
              final currency = NumberFormat.simpleCurrency().format(
                b.net.abs(),
              );
              return ListTile(
                title: Text(
                  b.net >= 0
                      ? 'User ${b.uid} should receive'
                      : 'User ${b.uid} should pay',
                ),
                trailing: Text(currency),
              );
            },
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemCount: balances.length,
          );
        },
      ),
    );
  }
}

class _Balance {
  final String uid;
  final double net;
  _Balance({required this.uid, required this.net});
}
