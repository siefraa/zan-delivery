import 'package:flutter/material.dart';
class AdminDashboard extends StatelessWidget {
  const AdminDashboard({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Dashboard')),
      body: Center(
        child: ElevatedButton(
          onPressed: () => Navigator.pushNamed(context, '/admin/permissions'),
          child: const Text('🌟 Go to Permission Management'),
        ),
      ),
    );
  }
}
