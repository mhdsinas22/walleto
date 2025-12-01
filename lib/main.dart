import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:walleto/app.dart';
// import 'package:walleto/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase with placeholder options so the app can boot.
  await Supabase.initialize(
    url: "https://hzdvfrklvglkljopmaoe.supabase.co",
    anonKey:
        "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imh6ZHZmcmtsdmdsa2xqb3BtYW9lIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjQ0MTQ2OTIsImV4cCI6MjA3OTk5MDY5Mn0.vplVFTqrz_EgVPHQ6AIZQiORYQ4lSVjl6WDYPArpEZY",
  );

  // Start the widget tree.
  runApp(WalletoApp());
}

final supabase = Supabase.instance.client;
