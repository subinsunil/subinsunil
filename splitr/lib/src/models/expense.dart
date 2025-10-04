import 'package:equatable/equatable.dart';

class Expense extends Equatable {
  final String id;
  final String title;
  final double amount;
  final DateTime createdAt;
  final String paidBy;
  final String? paidByName;
  final List<String> participants;
  final String splitMode; // equal, exact, percent

  const Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.createdAt,
    required this.paidBy,
    this.paidByName,
    required this.participants,
    required this.splitMode,
  });

  factory Expense.fromMap(String id, Map<String, dynamic> map) {
    return Expense(
      id: id,
      title: (map['title'] as String?) ?? '',
      amount: (map['amount'] as num).toDouble(),
      createdAt: DateTime.parse(map['createdAt'] as String),
      paidBy: map['paidBy'] as String,
      paidByName: map['paidByName'] as String?,
      participants: (map['participants'] as List).cast<String>(),
      splitMode: (map['splitMode'] as String?) ?? 'equal',
    );
  }

  Map<String, dynamic> toMap() => {
    'title': title,
    'amount': amount,
    'createdAt': createdAt.toIso8601String(),
    'paidBy': paidBy,
    'paidByName': paidByName,
    'participants': participants,
    'splitMode': splitMode,
  };

  @override
  List<Object?> get props => [
    id,
    title,
    amount,
    createdAt,
    paidBy,
    paidByName,
    participants,
    splitMode,
  ];
}
