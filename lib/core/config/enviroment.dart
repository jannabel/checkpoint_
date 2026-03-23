import 'package:flutter_dotenv/flutter_dotenv.dart';

class Enviroment {
  // static const String apiUrl =
  //     'https://checkpointbackend-production.up.railway.app/';
  static String apiUrl = dotenv.env['BASE_API_URL']!;
  static String supabaseUrl = dotenv.env['SUPABASE_URL']!;
  static String supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY']!;
}

class Services {
  static const String employees = 'employees';
  static const String log = 'log';
  static const String visitors = 'visitors';
  static const String breaks = 'breaks';
  static const String punches = 'punches';
  static const String wallet = 'wallet';
  static const String auth = 'auth';
}
