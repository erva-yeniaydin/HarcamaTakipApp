
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/models/expense.dart';
import '../../data/models/category.dart';

class RecentExpenseTile extends StatelessWidget {
  final Expense expense;
  final Category? category;

  const RecentExpenseTile({
    super.key,
    required this.expense,
    this.category,
  });

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('d MMM', 'tr_TR');
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Text(category?.icon ?? '📦',
                style: const TextStyle(fontSize: 26)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(expense.title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w500, fontSize: 14)),
                  Text(
                    '${category?.name ?? ''} • ${fmt.format(expense.date)}',
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: Colors.grey),
                  ),
                ],
              ),
            ),
            Text(
              '-₺${expense.amount.toStringAsFixed(2)}',
              style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: Colors.red),
            ),
          ],
        ),
      ),
    );
  }
}
