import 'package:flutter/material.dart';
import '../models/user_model.dart';

class PermissionProvider with ChangeNotifier {
  bool isLoading = false;

  List<AppUser> users = [];

  Future<void> loadAllUsers() async {
    isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));

    users = [
      AppUser(
        id: "1",
        name: "Admin",
        email: "admin@demo.com",
        role: "admin",
      ),
      AppUser(
        id: "2",
        name: "Seller",
        email: "seller@demo.com",
        role: "seller",
      ),
    ];

    isLoading = false;
    notifyListeners();
  }

  AppUser getUserById(String id) {
    return users.firstWhere((user) => user.id == id);
  }

  Future<bool> addPermission(String userId, String permission) async {
    final user = getUserById(userId);
    user.permissions.add(permission);
    notifyListeners();
    return true;
  }

  Future<bool> removePermission(String userId, String permission) async {
    final user = getUserById(userId);
    user.permissions.remove(permission);
    notifyListeners();
    return true;
  }

  Future<bool> updateUserPermissions(
      String userId, List<String> newPermissions) async {
    final user = getUserById(userId);
    user.permissions = newPermissions;
    notifyListeners();
    return true;
  }
}