import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/home/home_screen.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://ymnnvelzkevzdjsunjlr.supabase.co',
    publishableKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inltbm52ZWx6a2V2emRqc3VuamxyIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODUwNzA4NjQsImV4cCI6MjEwMDY0Njg2NH0.i8AWY5gIAnynbVh1X7i6UFZT6qRITWakHzYFCZfC_d8',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      title: 'TestLync',
      home: Supabase.instance.client.auth.currentSession != null
          ? HomeScreen()
          : const LoginScreen(),
    );
  }
}
