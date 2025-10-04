import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:excel/excel.dart' as xls;
import 'package:file_saver/file_saver.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

class ExportService {
  Future<void> exportGroupToExcel(String groupId) async {
    final groupRef = FirebaseFirestore.instance
        .collection('groups')
        .doc(groupId);
    final groupSnap = await groupRef.get();
    final group = groupSnap.data() ?? {};

    final expensesSnap = await groupRef
        .collection('expenses')
        .orderBy('createdAt')
        .get();

    final excel = xls.Excel.createExcel();
    final sheet = excel['Expenses'];

    sheet.appendRow([
      xls.TextCellValue('Title'),
      xls.TextCellValue('Amount'),
      xls.TextCellValue('Paid By'),
      xls.TextCellValue('Date'),
    ]);
    for (final doc in expensesSnap.docs) {
      final e = doc.data();
      sheet.appendRow([
        xls.TextCellValue((e['title'] ?? '') as String),
        xls.DoubleCellValue(((e['amount'] as num?)?.toDouble() ?? 0)),
        xls.TextCellValue((e['paidByName'] ?? e['paidBy'] ?? '') as String),
        xls.TextCellValue(
          DateFormat.yMMMd().format(DateTime.parse(e['createdAt'])),
        ),
      ]);
    }

    final bytes = excel.encode()!;
    final data = Uint8List.fromList(bytes);

    if (kIsWeb) {
      await FileSaver.instance.saveFile(
        name: '${group['name'] ?? 'group'}-report.xlsx',
        bytes: data,
        mimeType: MimeType.microsoftExcel,
      );
    } else {
      await FileSaver.instance.saveFile(
        name: '${group['name'] ?? 'group'}-report.xlsx',
        bytes: data,
        mimeType: MimeType.microsoftExcel,
      );
    }
  }
}
