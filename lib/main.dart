import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:running_watch/auth/login_page.dart';
import 'package:running_watch/auth/register_page.dart';
import 'package:running_watch/auth_gate.dart';
import 'package:running_watch/firebase_options.dart';
import 'package:running_watch/screens/home.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const AuthGate(),
      routes: {
        '/auth/login_page': (context) => const LoginPage(),
        '/auth/register_page': (context) => const RegisterPage(),
        '/home': (context) => const HomePage(),
      },
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {


  @override
  Widget build(BuildContext context) {
    return const Scaffold(
    );
  }
}