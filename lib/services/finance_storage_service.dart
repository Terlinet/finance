import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../models/finance_model.dart';
import 'package:web/web.dart' as web;
import 'dart:js_interop';

class FinanceStorageService {
  static const String _expensesKey = 'terlinet_expenses_key';
  static const String _savingsKey = 'terlinet_savings_key';

  static Future<void> saveData(List<Expense> expenses, List<Saving> savings) async {
    final prefs = await SharedPreferences.getInstance();
    final expensesJson = jsonEncode(expenses.map((e) => e.toJson()).toList());
    final savingsJson = jsonEncode(savings.map((s) => s.toJson()).toList());
    await prefs.setString(_expensesKey, expensesJson);
    await prefs.setString(_savingsKey, savingsJson);

    if (!kIsWeb) {
      await saveCsvToDocumentsFolder(expenses, savings);
    }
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
      return r'Pasta de Downloads do Navegador (Versão Web)';
    }
    try {
      final docDir = await getApplicationDocumentsDirectory();
      final targetDir = Directory('${docDir.path}${Platform.pathSeparator}terlinet gastos');
      if (!await targetDir.exists()) {
        await targetDir.create(recursive: true);
      }
      return targetDir.path;
    } catch (e) {
      return r'C:\Users\acer\Documents\terlinet gastos';
    }
  }

  static Future<String> saveCsvToDocumentsFolder(List<Expense> expenses, List<Saving> savings) async {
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

    // Human-readable summary text file so users without spreadsheet programs see physical files in the folder
    final textBuffer = StringBuffer();
    textBuffer.writeln('========================================');
    textBuffer.writeln('   TERLINET - CONTROLE DE GASTOS        ');
    textBuffer.writeln('========================================');
    textBuffer.writeln('Ultima atualizacao: ${DateFormat('dd/MM/yyyy HH:mm:ss').format(DateTime.now())}');
    textBuffer.writeln('Total Gasto: R\$ ${totalSpent.toStringAsFixed(2)}');
    textBuffer.writeln('Total Guardado: R\$ ${totalSaved.toStringAsFixed(2)}');
    textBuffer.writeln('Total de Registros de Gastos: ${expenses.length}');
    textBuffer.writeln('Total de Registros Guardados: ${savings.length}');
    textBuffer.writeln('========================================');

    if (kIsWeb) {
      _downloadFileWeb('terlinet_controle_gastos.csv', buffer.toString(), 'text/csv');
      _downloadFileWeb('dados_salvos.txt', textBuffer.toString(), 'text/plain');
      return 'Pasta de Downloads do seu Navegador (Web)';
    } else {
      final folderPath = await getDocumentsFolderPath();

      // Save CSV file
      final csvPath = '$folderPath${Platform.pathSeparator}terlinet_controle_gastos.csv';
      await File(csvPath).writeAsString(buffer.toString(), encoding: utf8);

      // Save TXT summary file
      final txtPath = '$folderPath${Platform.pathSeparator}dados_salvos.txt';
      await File(txtPath).writeAsString(textBuffer.toString(), encoding: utf8);

      return folderPath;
    }
  }

  static void _downloadFileWeb(String filename, String content, String mimeType) {
    try {
      final bytes = utf8.encode(content);
      final blob = web.Blob([bytes.toJS].toJS, web.BlobPropertyBag(type: '$mimeType;charset=utf-8'));
      final url = web.URL.createObjectURL(blob);
      final anchor = web.document.createElement('a') as web.HTMLAnchorElement
        ..href = url
        ..style.display = 'none'
        ..download = filename;
      web.document.body!.appendChild(anchor);
      anchor.click();
      web.document.body!.removeChild(anchor);
      web.URL.revokeObjectURL(url);
    } catch (e) {
      debugPrint("Error downloading file on web: $e");
    }
  }

  static Future<String?> exportAndShareCsv(List<Expense> expenses, List<Saving> savings) async {
    final folderPath = await saveCsvToDocumentsFolder(expenses, savings);

    if (!kIsWeb) {
      final filePath = '$folderPath${Platform.pathSeparator}terlinet_controle_gastos.csv';
      await Share.shareXFiles(
        [XFile(filePath)],
        text: 'Planilha de Controle Financeiro - TerlineT',
        subject: 'Relatorio Financeiro TerlineT',
      );
      return filePath;
    }

    return folderPath;
  }
}
