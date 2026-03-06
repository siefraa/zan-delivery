import 'package:flutter/material.dart';

class CartProvider with ChangeNotifier {
  final List<String> _cart = [];

  List<String> get cart => _cart;

  void addToCart(String item) {
    _cart.add(item);
    notifyListeners();
  }
}