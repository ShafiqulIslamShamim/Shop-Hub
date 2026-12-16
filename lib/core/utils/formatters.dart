import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class Formatters {
  static final NumberFormat _currency = NumberFormat('#,##0.00');

  /// e.g. ৳1,250.00
  static String currency(double amount) => '৳${_currency.format(amount)}';

  static String date(Timestamp? timestamp) {
    if (timestamp == null) return '—';
    return DateFormat('dd MMM yyyy, h:mm a').format(timestamp.toDate());
  }

  static String shortDate(Timestamp? timestamp) {
    if (timestamp == null) return '—';
    return DateFormat('dd MMM yyyy').format(timestamp.toDate());
  }

  static String coordinates(double latitude, double longitude) =>
      '${latitude.toStringAsFixed(6)}, ${longitude.toStringAsFixed(6)}';
}
