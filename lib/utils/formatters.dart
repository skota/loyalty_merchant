String formatCurrency(num amount) {
  return '\$${amount.toStringAsFixed(2)}';
}

String formatSignedCurrency(num amount) {
  final prefix = amount >= 0 ? '+' : '-';
  return '$prefix${formatCurrency(amount.abs())}';
}

String formatShortDate(DateTime value) {
  const months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  return '${months[value.month - 1]} ${value.day}, ${value.year}';
}
