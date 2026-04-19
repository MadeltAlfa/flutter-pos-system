import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class CurrencyInputFormatter extends TextInputFormatter {
  CurrencyInputFormatter({this.allowEmpty = false})
    : _numberFormat = NumberFormat.decimalPattern('id_ID');

  final bool allowEmpty;
  final NumberFormat _numberFormat;

  static String digitsOnly(String value) {
    return value.replaceAll(RegExp(r'[^0-9]'), '');
  }

  static int parseToInt(String value) {
    final digits = digitsOnly(value);
    return digits.isEmpty ? 0 : int.parse(digits);
  }

  static double parseToDouble(String value) {
    final digits = digitsOnly(value);
    return digits.isEmpty ? 0 : double.parse(digits);
  }

  static String formatFromNumber(num value) {
    return NumberFormat.decimalPattern('id_ID').format(value);
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = digitsOnly(newValue.text);

    if (digits.isEmpty) {
      return allowEmpty
          ? const TextEditingValue(
              text: '',
              selection: TextSelection.collapsed(offset: 0),
            )
          : const TextEditingValue(
              text: '0',
              selection: TextSelection.collapsed(offset: 1),
            );
    }

    final formatted = _numberFormat.format(int.parse(digits));
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
