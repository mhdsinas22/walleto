import 'package:flutter/material.dart';
import 'package:walleto/models/income.dart';
import 'package:walleto/utils/date_utils.dart';

/// Displays an income entry in the income list.
class IncomeListTile extends StatelessWidget {
  const IncomeListTile({
    super.key,
    required this.income,
    this.onTap,
    this.onEdit, // <-- Added for edit functionality
    this.onDelete,
  });

  final Income income;
  final VoidCallback? onTap;
  final VoidCallback? onEdit; // <-- New property
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    print("kfskfnsd");
    final colorScheme = Theme.of(context).colorScheme;

    // Determine if any action buttons will be shown
    final showActionButtons = onEdit != null || onDelete != null;

    return Card(
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          // Safely show the first letter of the category
          child: Text(
            income.category.isNotEmpty ? income.category.substring(0, 1) : '?',
          ),
        ),
        title: Text(income.title),
        subtitle: Text(AppDateUtils.formatDay(income.date)),

        // Use a Row in trailing to align elements horizontally and fix layout issues
        trailing: Row(
          mainAxisSize:
              MainAxisSize.min, // Essential: only take up necessary width
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // 1. Column for Amount and Note (Primary Information)
            // Use Flexible/Padding to manage space for text
            Flexible(
              child: Padding(
                // Add horizontal padding to separate text from buttons
                padding: EdgeInsets.only(right: showActionButtons ? 8.0 : 0.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '+\$${income.amount.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.titleMedium!.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary, // Highlight income amount
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (income.note?.isNotEmpty == true)
                      Text(
                        income.note!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
            ),

            // 2. Edit Button
            if (onEdit != null)
              IconButton(
                icon: const Icon(Icons.edit_outlined, size: 20),
                onPressed: onEdit,
                visualDensity: VisualDensity.compact,
                tooltip: 'Edit Income',
              ),

            // 3. Delete Button
            if (onDelete != null)
              IconButton(
                icon: const Icon(Icons.delete_outline, size: 20),
                onPressed: onDelete,
                visualDensity: VisualDensity.compact,
                tooltip: 'Delete Income',
                color:
                    Theme.of(
                      context,
                    ).colorScheme.error, // Use error color for deletion
              ),
          ],
        ),

        // Simplified contentPadding for standard ListTile
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8, // Adjusted vertical padding
        ),
      ),
    );
  }
}
