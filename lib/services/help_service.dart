import 'package:supabase_flutter/supabase_flutter.dart';

class SupportService {
  final supabase = Supabase.instance.client;

  //fungsi untuk mengirimkan email berisi Support and Help ke gmail admin aplikasi
  Future<void> sendSupportEmail({
    required String subject,
    required String category,
    required String message,
  }) async {
    final user = supabase.auth.currentUser;

    if (user == null || user.email == null) {
      throw Exception('Please login first.');
    }

    //pengiriman json ke supabase melalui edge function 'send-support-email'
    final response = await supabase.functions.invoke(
      'send-support-email',
      body: {
        'subject': subject,
        'category': category,
        'message': message,
      },
    );

    if (response.status != 200) {
      throw Exception(
        response.data?['error'] ?? 'Failed to send support email.',
      );
    }
  }
}
