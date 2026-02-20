import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'api_service.dart';
import 'login_screen.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ApiService>(create: (_) => ApiService()),
      ],
      child: MaterialApp(
        title: 'Clube do Livro',
        theme: ThemeData(
          primaryColor: const Color(0xFF537D96),
          scaffoldBackgroundColor: const Color(0xFFF4F0E4),
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF537D96),
            primary: const Color(0xFF537D96),
            secondary: const Color(0xFF44A194),
            surface: const Color(0xFFF4F0E4),
            error: const Color(0xFFEC8F8D),
          ),
          useMaterial3: true,
        ),
        home: const LoginScreen(),
      ),
    );
  }
}
