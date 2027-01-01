import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/finance_model.dart';
import '../services/finance_storage_service.dart';
import '../widgets/terlinet_logo.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  List<Expense> _expenses = [];
  List<Saving> _savings = [];
  bool _isLoading = true;
  String _storagePath = r'C:\Users\acer\Documents\terlinet gastos';

  String _selectedPeriod = 'Este Mês';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    final data = await FinanceStorageService.loadData();
    final path = await FinanceStorageService.getDocumentsFolderPath();
    setState(() {
      _expenses = List<Expense>.from(data['expenses']);
      _savings = List<Saving>.from(data['savings']);
      _storagePath = path;
      _isLoading = false;
    });
  }

  Future<void> _saveToStorage() async {
    await FinanceStorageService.saveData(_expenses, _savings);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<Expense> get _filteredExpenses {
    final now = DateTime.now();
    return _expenses.where((e) {
      if (_selectedPeriod == 'Este Mês') {
        return e.date.year == now.year && e.date.month == now.month;
      } else if (_selectedPeriod == 'Últimos 7 Dias') {
        return e.date.isAfter(now.subtract(const Duration(days: 7)));
      }
      return true;
    }).toList();
  }

  List<Saving> get _filteredSavings {
    final now = DateTime.now();
    return _savings.where((s) {
      if (_selectedPeriod == 'Este Mês') {
        return s.date.year == now.year && s.date.month == now.month;
      } else if (_selectedPeriod == 'Últimos 7 Dias') {
        return s.date.isAfter(now.subtract(const Duration(days: 7)));
      }
      return true;
    }).toList();
  }

  double get _totalSpent => _filteredExpenses.fold(0, (sum, item) => sum + item.amount);
  double get _totalSaved => _filteredSavings.fold(0, (sum, item) => sum + item.amount);

  void _addExpenseDialog() {
    final titleController = TextEditingController();
    final amountController = TextEditingController();
    String category = 'Alimentação';
    DateTime selectedDate = DateTime.now();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Adicionar Gasto'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Descrição / Com o que gastou'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: amountController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Valor (R\$)'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: category,
                  decoration: const InputDecoration(labelText: 'Categoria'),
                  items: ['Alimentação', 'Transporte', 'Lazer', 'Moradia', 'Saúde', 'Outros']
                      .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setDialogState(() => category = val);
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Data: ${DateFormat('dd/MM/yyyy').format(selectedDate)}'),
                    TextButton(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          setDialogState(() => selectedDate = picked);
                        }
                      },
                      child: const Text('Alterar Data'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                final title = titleController.text.trim();
                final amount = double.tryParse(amountController.text.replaceAll(',', '.')) ?? 0.0;
                if (title.isNotEmpty && amount > 0) {
                  setState(() {
                    _expenses.add(Expense(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      title: title,
                      amount: amount,
                      category: category,
                      date: selectedDate,
                    ));
                  });
                  _saveToStorage();
                  Navigator.pop(context);
                }
              },
              child: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
  }

  void _addSavingDialog() {
    final noteController = TextEditingController();
    final amountController = TextEditingController();
    DateTime selectedDate = DateTime.now();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Registrar Valor Guardado'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: noteController,
                  decoration: const InputDecoration(labelText: 'Motivo / Objetivo (ex: Poupança, Reserva)'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: amountController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Quanto guardou? (R\$)'),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Data: ${DateFormat('dd/MM/yyyy').format(selectedDate)}'),
                    TextButton(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          setDialogState(() => selectedDate = picked);
                        }
                      },
                      child: const Text('Alterar Data'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                final note = noteController.text.trim();
                final amount = double.tryParse(amountController.text.replaceAll(',', '.')) ?? 0.0;
                if (note.isNotEmpty && amount > 0) {
                  setState(() {
                    _savings.add(Saving(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      note: note,
                      amount: amount,
                      date: selectedDate,
                    ));
                  });
                  _saveToStorage();
                  Navigator.pop(context);
                }
              },
              child: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const TerlineTLogoWidget(scale: 0.5),
            const SizedBox(width: 8),
            const Text(
              'Gastos',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          // Explicit Save Button
          TextButton.icon(
            onPressed: () async {
              try {
                final savedPath = await FinanceStorageService.saveCsvToDocumentsFolder(_expenses, _savings);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Planilha salva com sucesso!\nCaminho: $savedPath'),
                      duration: const Duration(seconds: 5),
                      backgroundColor: Colors.green.shade700,
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Erro ao salvar: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            icon: const Icon(Icons.save_rounded, color: Colors.green),
            label: const Text('Salvar', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
          ),
          // Explicit Export Button
          TextButton.icon(
            onPressed: () async {
              try {
                final savedPath = await FinanceStorageService.exportAndShareCsv(_expenses, _savings);
                if (context.mounted && savedPath != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Planilha exportada!\nSalvo em: $savedPath'),
                      duration: const Duration(seconds: 5),
                      backgroundColor: Colors.teal,
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Erro ao exportar: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            icon: const Icon(Icons.share_rounded, color: Colors.teal),
            label: const Text('Exportar', style: TextStyle(color: Colors.teal, fontWeight: FontWeight.bold)),
          ),
          PopupMenuButton<String>(
            initialValue: _selectedPeriod,
            onSelected: (val) {
              setState(() => _selectedPeriod = val);
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'Este Mês', child: Text('Este Mês')),
              const PopupMenuItem(value: 'Últimos 7 Dias', child: Text('Últimos 7 Dias')),
              const PopupMenuItem(value: 'Todos', child: Text('Todos os Registros')),
            ],
            icon: const Icon(Icons.filter_list),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.money_off), text: 'Gastos'),
            Tab(icon: Icon(Icons.savings), text: 'Valores Guardados'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Documents folder path info banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Colors.teal.shade50,
            child: Row(
              children: [
                const Icon(Icons.folder_open, size: 16, color: Colors.teal),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '📁 Pasta de salvamento: $_storagePath',
                    style: TextStyle(fontSize: 11, color: Colors.teal.shade900, fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),

          // Upper Central Comparison Chart
          FinancialComparisonChart(
            totalSpent: _totalSpent,
            totalSaved: _totalSaved,
          ),

          // Summary Cards Container
          Container(
            padding: const EdgeInsets.all(16.0),
            color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
            child: Row(
              children: [
                Expanded(
                  child: Card(
                    elevation: 2,
                    color: Colors.red.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.arrow_downward, color: Colors.red, size: 18),
                              SizedBox(width: 4),
                              Text('Total Gasto', style: TextStyle(fontSize: 12, color: Colors.red)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            currencyFormat.format(_totalSpent),
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.red.shade900),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Card(
                    elevation: 2,
                    color: Colors.green.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.savings, color: Colors.green, size: 18),
                              SizedBox(width: 4),
                              Text('Total Guardado', style: TextStyle(fontSize: 12, color: Colors.green)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            currencyFormat.format(_totalSaved),
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green.shade900),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Period badge
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Período: $_selectedPeriod',
                  style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.grey),
                ),
                Text(
                  '${_filteredExpenses.length} gastos | ${_filteredSavings.length} guardados',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),

          // Tab Views
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Expenses Tab
                _filteredExpenses.isEmpty
                    ? const Center(child: Text('Nenhum gasto registrado neste período.'))
                    : ListView.builder(
                        itemCount: _filteredExpenses.length,
                        itemBuilder: (context, index) {
                          final item = _filteredExpenses[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Colors.red.shade100,
                                child: const Icon(Icons.shopping_bag, color: Colors.red),
                              ),
                              title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text('${item.category} • ${DateFormat('dd/MM/yyyy').format(item.date)}'),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    currencyFormat.format(item.amount),
                                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, size: 20, color: Colors.grey),
                                    onPressed: () {
                                      setState(() {
                                        _expenses.removeWhere((e) => e.id == item.id);
                                      });
                                      _saveToStorage();
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),

                // Savings Tab
                _filteredSavings.isEmpty
                    ? const Center(child: Text('Nenhum valor guardado registrado neste período.'))
                    : ListView.builder(
                        itemCount: _filteredSavings.length,
                        itemBuilder: (context, index) {
                          final item = _filteredSavings[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Colors.green.shade100,
                                child: const Icon(Icons.savings, color: Colors.green),
                              ),
                              title: Text(item.note, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text('Guardado • ${DateFormat('dd/MM/yyyy').format(item.date)}'),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    currencyFormat.format(item.amount),
                                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, size: 20, color: Colors.grey),
                                    onPressed: () {
                                      setState(() {
                                        _savings.removeWhere((s) => s.id == item.id);
                                      });
                                      _saveToStorage();
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          if (_tabController.index == 0) {
            _addExpenseDialog();
          } else {
            _addSavingDialog();
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Adicionar'),
      ),
    );
  }
}

class FinancialComparisonChart extends StatelessWidget {
  const FinancialComparisonChart({
    super.key,
    required this.totalSpent,
    required this.totalSaved,
  });

  final double totalSpent;
  final double totalSaved;

  @override
  Widget build(BuildContext context) {
    final total = totalSpent + totalSaved;
    final spentRatio = total > 0 ? totalSpent / total : 0.0;
    final savedRatio = total > 0 ? totalSaved / total : 0.0;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.teal.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '📊 Balanço Gráfico (Gastos vs Guardados)',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.teal),
              ),
              Text(
                total > 0 ? '${(savedRatio * 100).toStringAsFixed(1)}% guardado' : 'Sem dados',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: savedRatio >= 0.5 ? Colors.green : Colors.orange,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              height: 12,
              child: total == 0
                  ? LinearProgressIndicator(
                      value: 0,
                      backgroundColor: Colors.grey.shade200,
                    )
                  : Row(
                      children: [
                        if (spentRatio > 0)
                          Expanded(
                            flex: (spentRatio * 100).round().clamp(1, 100),
                            child: Container(color: Colors.red.shade400),
                          ),
                        if (savedRatio > 0)
                          Expanded(
                            flex: (savedRatio * 100).round().clamp(1, 100),
                            child: Container(color: Colors.green.shade500),
                          ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(width: 8, height: 8, decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle)),
                  const SizedBox(width: 4),
                  const Text('Gastos', style: TextStyle(fontSize: 10, color: Colors.grey)),
                ],
              ),
              Row(
                children: [
                  Container(width: 8, height: 8, decoration: BoxDecoration(color: Colors.green.shade500, shape: BoxShape.circle)),
                  const SizedBox(width: 4),
                  const Text('Guardados', style: TextStyle(fontSize: 10, color: Colors.grey)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
