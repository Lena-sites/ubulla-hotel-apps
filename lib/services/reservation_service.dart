import 'package:supabase_flutter/supabase_flutter.dart';

class ReservationService {
  //Menghubungkan aplikasi dengan Supabase
  final supabase = Supabase.instance.client;

  // Fungsi mengambil semua reservasi milik hotel yang dikelola partner
  // Hasil berupa List yang berisi Map dengan key String dan value dynamic
  Future<List<Map<String, dynamic>>> getPartnerReservations() async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Please login first.');
    }

    // Mengambil ID semua hotel yang dimiliki oleh partner yang sedang login
    final hotels = await supabase
        .from('hotels')
        .select('id')
        .eq('partner_id', user.id);

    // Mengambil nilai ID dari setiap hotel
    // Hasilnya berupa List ID hotel milik partner
    final hotelIds = hotels.map((hotel) => hotel['id']).toList();

    // Memeriksa apakah partner memiliki hotel. Jika tidak ada hotel, kembalikan List kosong
    if (hotelIds.isEmpty) return [];

    // Mengambil data transaksi berdasarkan ID hotel milik partner
    final data = await supabase
        .from('transactions')
        .select('*, customer:profiles!transactions_profiles_fkey(name, email), room_info:hotel_rooms!transactions_room_id_fkey(room_type)')
        .inFilter('hotel_id', hotelIds)
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(data);
  }
}
