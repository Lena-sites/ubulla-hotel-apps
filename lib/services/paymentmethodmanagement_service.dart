import 'package:supabase_flutter/supabase_flutter.dart';

//mengambil semua metode pembayaran, termasuk yang sedang nonaktif, supaya admin tetap bisa melihat dan mengelola
class PaymentMethodManagementService {
  final supabase = Supabase.instance.client;

  // Mengambil semua payment method
  Future<List<Map<String, dynamic>>> getPaymentMethods() async {
    final response = await supabase
        .from('payment_methods')
        .select()
        .order('id');

    return List<Map<String, dynamic>>.from(response);
  }

  // Menambahkan payment method
  Future<void> addPaymentMethod(String methodName) async {
    await supabase.from('payment_methods').insert({
      'method_name': methodName,
      'is_active': true,
    });
  }

  // Mengubah nama payment method
  //toggle Active/Non-active dengan pengecualian Credit/Debit Card
  Future<void> updatePaymentMethod(
      int id,
      String methodName,
      ) async {
    await supabase
        .from('payment_methods')
        .update({
      'method_name': methodName,
    })
        .eq('id', id);
  }

  // Mengubah status payment method
  Future<void> updatePaymentMethodStatus(
      int id,
      bool isActive,
      ) async {
    await supabase
        .from('payment_methods')
        .update({
      'is_active': isActive,
    })
        .eq('id', id);
  }

  // Menghapus payment method
  Future<void> deletePaymentMethod(int id) async {
    await supabase
        .from('payment_methods')
        .delete()
        .eq('id', id);
  }
}