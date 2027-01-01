import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../models/finance_model.dart';

class FinanceStorageService {
  static const String _expensesKey = 'terlinet_expenses_key';
  static const String _savingsKey = 'terlinet_savings_key';

  static Future<void> saveData(List<Expense> expenses, List<Saving> savings) async {
    final prefs = await SharedPreferences.getInstance();
    final expensesJson = jsonEncode(expenses.map((e) => e.toJson()).toList());
    final savingsJson = jsonEncode(savings.map((s) => s.toJson()).toList());
    await prefs.setString(_expensesKey, expensesJson);
    await prefs.setString(_savingsKey, savingsJson);
  }

  static Future<Map<String, dynamic>> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final expensesString = prefs.getString(_expensesKey);
    final savingsString = prefs.getString(_savingsKey);

    List<Expense> expenses = [];
    List<Saving> savings = [];

    if (expensesString != null) {
      final List decoded = jsonDecode(expensesString);
      expenses = decoded.map((e) => Expense.fromJson(e)).toList();
    }

    if (savingsString != null) {
      final List decoded = jsonDecode(savingsString);
      savings = decoded.map((s) => Saving.fromJson(s)).toList();
    }

    return {'expenses': expenses, 'savings': savings};
  }

  static Future<String> getDocumentsFolderPath() async {
    if (kIsWeb) {
      return r'C:\Users\Documents\terlinet gastos (Web)';
    }
    try {
      final docDir = await getApplicationDocumentsDirectory();
      final targetDir = Directory('${docDir.path}${Platform.pathSeparator}terlinet gastos');
      if (!await targetDir.exists()) {
        await targetDir.create(recursive: true);
      }
      return targetDir.path;
    } catch (e) {
      return r'C:\Users\Documents\terlinet gastos';
    }
  }

  static Future<String?> exportAndShareCsv(List<Expense> expenses, List<Saving> savings) async {
    final buffer = StringBuffer();
    buffer.writeln('=== RELATORIO FINANCEIRO TERLINET ===');
    buffer.writeln('Tipo,Descricao/Categoria,Valor (R\$),Data');

    final dateFormat = DateFormat('dd/MM/yyyy');

    for (var e in expenses) {
      buffer.writeln('Gasto,"${e.title} (${e.category})",${e.amount.toStringAsFixed(2)},${dateFormat.format(e.date)}');
    }

    for (var s in savings) {
      buffer.writeln('Guardado,"${s.note}",${s.amount.toStringAsFixed(2)},${dateFormat.format(s.date)}');
    }

    final totalSpent = expenses.fold(0.0, (sum, e) => sum + e.amount);
    final totalSaved = savings.fold(0.0, (sum, s) => sum + s.amount);

    buffer.writeln();
    buffer.writeln('TOTAL GASTO,,${totalSpent.toStringAsFixed(2)},');
    buffer.writeln('TOTAL GUARDADO,,${totalSaved.toStringAsFixed(2)},');

    if (kIsWeb) {
      try {
        final path = 'terlinet_controle_gastos.csv';
        final file = File(path);
        await file.writeAsString(buffer.toString(), encoding: utf8);
        await Share.shareXFiles([XFile(path)], text: 'Planilha de Controle Financeiro - TerlineT');
        return r'C:\Users\Documents\terlinet gastos\terlinet_controle_gastos.csv';
      } catch (e) {
        await Share.share(buffer.toString(), subject: 'Relatorio Financeiro TerlineT');
        return r'C:\Users\Documents\terlinet gastos\terlinet_controle_gastos.csv';
      }
    } else {
      final folderPath = await getDocumentsFolderPath();
      final filePath = '$folderPath${Platform.pathSeparator}terlinet_controle_gastos_${DateTime.now().millisecondsSinceEpoch}.csv';
      final file = File(filePath);
      await file.writeAsString(buffer.toString(), encoding: utf8);

      await Share.shareXFiles(
        [XFile(filePath)],
        text: 'Planilha de Controle Financeiro - TerlineT',
        subject: 'Relatorio Financeiro TerlineT',
      );

      return filePath;
    }
  }
}
