import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/permission_provider.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const SmartMarketplaceApp());
}

class SmartMarketplaceApp extends StatelessWidget {
  const SmartMarketplaceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => PermissionProvider(),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Smart Marketplace',
        theme: ThemeData(
          primarySwatch: Colors.blue,
        ),
        home: const SplashScreen(),
      ),
    );
  }
}