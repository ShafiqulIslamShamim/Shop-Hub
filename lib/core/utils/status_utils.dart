import 'package:flutter/material.dart';
import 'package:shop_hub/config/app_constants.dart';

class StatusUtils {
  static Color paymentColor(String status) {
    return status == AppConstants.paymentPaid ? Colors.green : Colors.orange;
  }

  static Color orderColor(String status) {
    switch (status) {
      case AppConstants.orderProcessing:
        return Colors.blue;
      case AppConstants.orderShipped:
        return Colors.indigo;
      case AppConstants.orderDelivered:
        return Colors.green;
      case AppConstants.orderCancelled:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
