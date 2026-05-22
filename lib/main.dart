import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'login_screen.dart';
import 'home_screen.dart';
import 'register_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url:'https://xemlfycyqnzckhofjqaj.supabase.co',              
    anonKey:'sb_publishable_nYoGgWgTbkv9Xj967rkMKg__Mfqp6Ll' ,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    
    final session = Supabase.instance.client.auth.currentSession;

    return MaterialApp(
      title:'Eczane Stok Yönetimi',
      debugShowCheckedModeBanner: false,
      theme:ThemeData(
        primarySwatch:Colors.teal,
        scaffoldBackgroundColor: Colors.grey[50],
      ),
      
      home:session != null ? const HomeScreen():const LoginScreen(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/register':(context) => const RegisterScreen(),
        '/home': (context) => const HomeScreen(),
      },
    );
  }
}