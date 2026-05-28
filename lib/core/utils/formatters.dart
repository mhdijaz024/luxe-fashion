import 'package:intl/intl.dart';

import '../constants/app_constants.dart';

String formatCurrency(double value) {
  return NumberFormat.currency(
    locale: 'en_US',
    symbol: AppConstants.currencySymbol,
  ).format(value);
}

String formatOrderDate(DateTime? value) {
  if (value == null) {
    return 'Pending confirmation';
  }

  return DateFormat('dd MMM yyyy • hh:mm a').format(value);
}
