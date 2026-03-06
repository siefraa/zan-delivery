import 'package:flutter/material.dart';

class ProductProvider with ChangeNotifier {
  final List<String> _products = [];

  List<String> get products => _products;

  void addProduct(String name) {
    _products.add(name);
    notifyListeners();
  }
}