import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:logger/logger.dart';

class SupabaseEmployeeRepository {
  final _logger = Logger();
  final SupabaseClient _client;

  SupabaseEmployeeRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  Future<String?> uploadDocuments(
      String filename, Uint8List file, String userId) async {
    try {
      final now = DateTime.now();
      final dateFolder =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

      final path = '$dateFolder/user_$userId/$filename';

      return await _client.storage.from('images').uploadBinary(
            path,
            file,
            fileOptions: const FileOptions(
              cacheControl: '3600',
              upsert: true,
            ),
          );
    } catch (e, st) {
      _logger.e('Error uploading documents', error: e, stackTrace: st);
      // return false; // Return false if upload fails
    }
    return null;
  }
}

enum FileName {
  frontIdPhoto,
  backIdPhoto,
  signature,
}
