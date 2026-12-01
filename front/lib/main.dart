import 'package:Sirkula/screens/navigation.dart';
import 'package:flutter/material.dart';
import 'package:device_preview/device_preview.dart';
import 'package:provider/provider.dart';
import 'providers/toko_provider.dart';
import 'providers/auth_provider.dart';
import 'screens/beranda.dart';
import 'screens/auth/loginScreen.dart';
import 'providers/pesanan_provider.dart';

void main() {
  DevicePreview.enable();
  runApp(
    MultiProvider(
      providers: [
      ChangeNotifierProvider(create: (_) => AuthProvider()..muatSesi()),
      ChangeNotifierProvider(create: (_) => TokoProvider()..muatToko()),
      ChangeNotifierProvider(create: (_) => PesananProvider()),
      ],
      child: const Sirkula(),
    ),
  );
}

class Sirkula extends StatelessWidget {
  const Sirkula({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'sirkula',
      home: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          if (auth.isLoading) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return auth.isLoggedIn ? const navigation() : const LoginScreen();
        },
      ),
    );
  }
}
