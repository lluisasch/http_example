import 'package:flutter/material.dart';

class ClimaViewmodel extends ChangeNotifier {
  String cidade = '';

  void updateCidade(String value) {
    cidade = value;
    notifyListeners();
  }

  bool isValid() => cidade.isNotEmpty;
}
