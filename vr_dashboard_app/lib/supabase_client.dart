import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseManager {
  static const String supabaseUrl = 'https://lzxtcflzcktcjecwmrzr.supabase.co';
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imx6eHRjZmx6Y2t0Y2plY3dtcnpyIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTc1MTk0NjIsImV4cCI6MjA3MzA5NTQ2Mn0.ti_Rn4MN6Ck4eshJ_wq4lmuMWzjhErAQEm1RylYoXag';

  static Future<void> init() async {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
    );
  }

  static SupabaseClient get client => Supabase.instance.client;
}
