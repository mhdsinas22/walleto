import 'package:flutter/material.dart';
import 'package:walleto/models/expense.dart';
import 'package:walleto/utils/date_utils.dart';

/// Displays the key bits of an expense row inside the list on Home.
class ExpenseListTile extends StatelessWidget {
  const ExpenseListTile({
    super.key,
    required this.expense,
    this.onTap,
    this.onEdit, // <-- Added for the Edit button
    this.onDelete,
  });

  final Expense expense;
  final VoidCallback? onTap;
  final VoidCallback? onEdit; // <-- New property for Edit
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    // Determine if any action buttons will be shown
    final showActionButtons = onEdit != null || onDelete != null;

    return Card(
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: colorScheme.primaryContainer,
          foregroundColor: colorScheme.onPrimaryContainer,
          // Safely show the first letter of the category
          child: Text(
            expense.category.isNotEmpty
                ? expense.category.substring(0, 1)
                : '?',
          ),
        ),
        title: Text(expense.title),
        subtitle: Text(AppDateUtils.formatDay(expense.date)),

        // Use a Row in trailing to align elements horizontally
        trailing: Row(
          mainAxisSize:
              MainAxisSize.min, // Essential: only take up necessary width
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // 1. Column for Amount and Note (Primary Information)
            // Use Flexible to let the text adapt, or a fixed width (like 80) if needed.
            Flexible(
              child: Padding(
                padding: EdgeInsets.only(
                  right: showActionButtons ? 8.0 : 0.0,
                ), // Add padding only if buttons exist
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '\$${expense.amount.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.titleMedium!.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (expense.note?.isNotEmpty == true)
                      Text(
                        expense.note!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
            ),

            // 2. Action Buttons (Edit and Delete)
            if (onEdit != null)
              IconButton(
                icon: const Icon(Icons.edit_outlined, size: 20),
                onPressed: onEdit,
                visualDensity: VisualDensity.compact,
                tooltip: 'Edit Expense',
              ),

            if (onDelete != null)
              IconButton(
                icon: const Icon(Icons.delete_outline, size: 20),
                onPressed: onDelete,
                visualDensity: VisualDensity.compact,
                tooltip: 'Delete Expense',
                color: Theme.of(context).colorScheme.error,
              ),
          ],
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    );
  }
}
