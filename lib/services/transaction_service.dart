import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:hotelapps/models/transaction.dart';

class TransactionService {
  final SupabaseClient supabase = Supabase.instance.client;

  //Flutter memanggil function create_booking_with_stock_check yg di create di dalam sql supabase
  //Supabase mengecek stok terlebih dahulu
  //Jika stok cukup, transaksi disimpan dan ID transaksi dikembalikan untuk QR Code
  //Jika stok tidak cukup, Supabase mengembalikan error dan transaksi tidak dibuat
  Future<int> addTransaction(Transaction transaction) async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw Exception('User belum login.');
    }

    final response = await supabase.rpc(
      'create_booking_with_stock_check',
      params: {
        'p_hotel_id': transaction.hotelId,
        'p_room_id': transaction.roomId,
        'p_hotel_name': transaction.hotelName,
        'p_guest': transaction.guest,
        'p_room': transaction.room,
        'p_check_in': transaction.checkIn.toIso8601String().split('T')[0],
        'p_check_out': transaction.checkOut.toIso8601String().split('T')[0],
        'p_total_price': transaction.totalPrice,
        'p_payment_method': transaction.paymentMethod,
        'p_payment_method_id': transaction.paymentMethodId,
      },
    );

    return (response as num).toInt();
  }

  // function untuk mengambil transaksi milik user yang sedang login
  Future<List<Map<String, dynamic>>> getTransactions() async {
    //auth.currentUser mengambil akun yang sedang login.
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw Exception('User belum login.');
    }

    final response = await supabase
        .from('transactions')
        .select('*, hotel_rooms!transactions_room_id_fkey(room_type)')
        .eq('user_id', user.id) //memastikan hanya transaksi milik pengguna tersebut yang diambil.
        .order('created_at', ascending: false); //.order('created_at', ascending: false) mengurutkan transaksi dari yang terbaru (jadi nnti di booking page, yg terbaru jd teratas)

    return List<Map<String, dynamic>>.from(response); //return mengembalikan daftar transaksi dari Supabase
  }

  // function untuk membatalkan booking
  Future<void> cancelBooking(int transactionId) async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw Exception('User belum login.');
    }

    // Memanggil function cancel_booking di Supabase
    await supabase.rpc(
      'cancel_booking',
      params: {
        'p_transaction_id': transactionId,
      },
    );
  }

  // Mengambil transaksi yang tidak dibatalkan (untuk home page, recently book)
  Future<List<Map<String, dynamic>>> getActiveTransactions({
    int? limit,
  }) async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw Exception('User belum login.');
    }

    var query = supabase
        .from('transactions')
        .select('*, hotel_rooms!inner(room_type, hotels!inner(*, hotel_categories(category_name)), hotel_prices(price_per_night, currency))')
        .eq('user_id', user.id)
        .eq('hotel_rooms.hotels.status', 'Active')
        .neq('booking_status', 'canceled')
        .order('created_at', ascending: false);

    if (limit != null) {
      query = query.limit(limit);
    }

    final response = await query;

    return List<Map<String, dynamic>>.from(response);
  }

  // Mengecek jumlah kamar yang masih tersedia
  Future<int> getAvailableRooms({
    required int roomId,
    required int totalRooms,
    required DateTime checkIn,
    required DateTime checkOut,
  }) async {
    final response = await supabase
        .from('transactions')
        .select('room')
        .eq('room_id', roomId)
        .neq('booking_status', 'canceled')
        .lt('check_in', checkOut.toIso8601String().split('T')[0])
        .gt('check_out', checkIn.toIso8601String().split('T')[0]);

    int bookedRooms = 0; // // Variabel untuk menghitung total kamar yang sudah dipesan

    //Melakukan perulangan untuk setiap transaksi yang ditemukan
    for (final transaction in response) {
      bookedRooms += (transaction['room'] as num).toInt();
    }

    // Menghitung jumlah kamar yang masih tersedia
    final availableRooms = totalRooms - bookedRooms;

    // Jika hasil perhitungan kurang dari 0, kembalikan 0
    // Jika tidak, kembalikan jumlah kamar yang tersedia
    return availableRooms < 0 ? 0 : availableRooms;
  }
}
