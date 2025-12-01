/// Central list of allowed categories so UI + Firestore stay in sync.
class ExpenseCategories {
  static const List<String> values = <String>[
    'Food',
    'Travel',
    'Shopping',
    'Bills',
    'Other',
  ];
}

class IncomeCategories {
  static const List<String> values = <String>[
    'Salary',
    'Freelance',
    'Investments',
    'Gifts',
    'Other',
  ];
}
