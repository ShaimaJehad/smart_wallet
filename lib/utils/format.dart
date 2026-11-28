import 'package:intl/intl.dart';

const String currencySymbol = '₪';

final NumberFormat _numFmt = NumberFormat('#,##0', 'en');

String money(num v) => '${_numFmt.format(v.round())} $currencySymbol';

String monthName(DateTime d) => DateFormat('MMMM', 'ar').format(d);
String monthShort(DateTime d) => DateFormat('MMM', 'ar').format(d);
String dayLabel(DateTime d) => DateFormat('d MMM', 'ar').format(d);

/// يحوّل الأرقام العربية-الهندية والفاصلة العربية إلى أرقام قابلة للتحليل.
double? parseAmount(String input) {
  const arabicDigits = '٠١٢٣٤٥٦٧٨٩';
  var t = input.trim().replaceAll('٫', '.').replaceAll(',', '.');
  for (var i = 0; i < arabicDigits.length; i++) {
    t = t.replaceAll(arabicDigits[i], '$i');
  }
  return double.tryParse(t);
}
