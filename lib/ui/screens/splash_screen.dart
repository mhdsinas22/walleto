import 'package:flutter/material.dart';
import 'package:walleto/main.dart';
import 'package:walleto/ui/screens/home_screen.dart';
import 'package:walleto/ui/screens/login_screen.dart';
import 'package:walleto/utils/navigator.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    redirect();
  }

  Future<void> redirect() async {
    await Future.delayed(Duration.zero);
    final session = supabase.auth.currentSession;
    if (!mounted) return;
    if (session != null) {
      Appnavigotor.pushreplace(context, HomeScreen());
    } else {
      Appnavigotor.pushreplace(context, LoginScreen());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
