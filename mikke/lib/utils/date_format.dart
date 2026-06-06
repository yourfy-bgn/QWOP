import 'package:intl/intl.dart';

String formatDate(DateTime dateTime) {
  return DateFormat('yyyy/MM/dd HH:mm').format(dateTime);
}
