
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../data/models/expense.dart';
import '../../providers/expense_provider.dart';
import 'add_edit_expense_screen.dart';

class ExpenseDetailScreen extends StatelessWidget {
  final Expense expense;
  const ExpenseDetailScreen({super.key, required this.expense});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<ExpenseProvider>();
    final category = provider.getCategoryById(expense.categoryId);
    final dateFmt = DateFormat('d MMMM yyyy, EEEE', 'tr_TR');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Harcama Detayı'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                  builder: (_) =>
                      AddEditExpenseScreen(expense: expense)),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outlined, color: Colors.red),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Sil'),
                  content:
                      const Text('Bu harcama kalıcı olarak silinecek.'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('İptal')),
                    TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Sil',
                            style: TextStyle(color: Colors.red))),
                  ],
                ),
              );
              if (confirm == true && expense.id != null) {
                context
                    .read<ExpenseProvider>()
                    .deleteExpense(expense.id!);
                if (context.mounted) Navigator.pop(context);
              }
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  Text(category?.icon ?? '📦',
                      style: const TextStyle(fontSize: 56)),
                  const SizedBox(height: 8),
                  Text(
                    '₺${expense.amount.toStringAsFixed(2)}',
                    style: Theme.of(context)
                        .textTheme
                        .headlineLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    expense.title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            const Divider(),
            _DetailRow(
                icon: Icons.category_outlined,
                label: 'Kategori',
                value: category?.name ?? 'Bilinmiyor'),
            _DetailRow(
                icon: Icons.calendar_today_outlined,
                label: 'Tarih',
                value: dateFmt.format(expense.date)),
            if (expense.note != null && expense.note!.isNotEmpty)
              _DetailRow(
                  icon: Icons.note_outlined,
                  label: 'Not',
                  value: expense.note!),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey),
          const SizedBox(width: 12),
          Text('$label:',
              style: const TextStyle(color: Colors.grey, fontSize: 14)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(value,
                style: const TextStyle(fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }
}
