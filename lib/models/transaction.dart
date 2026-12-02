class Transaction {
  //atribut
  final int hotelId;
  final int roomId;
  final String hotelName;
  final int guest;
  final int room;
  final DateTime checkIn;
  final DateTime checkOut;
  final int totalPrice;
  final String paymentMethod;
  final int paymentMethodId;

  //constructor
  Transaction({
    required this.hotelId,
    required this.roomId,
    required this.hotelName,
    required this.guest,
    required this.room,
    required this.checkIn,
    required this.checkOut,
    required this.totalPrice,
    required this.paymentMethod,
    required this.paymentMethodId,
  });

  Map<String, dynamic> toJson(String userId) { //toJson itu mengubah data menjadi format yang bisa dikirim ke Supabase
    return {
      'user_id': userId,
      'room_id': roomId,
      'hotel_id': hotelId,
      'hotel_name': hotelName,
      'guest': guest,
      'room': room,
      'check_in': checkIn.toIso8601String().split('T')[0], //Mengubah objek DateTime menjadi String dengan format ISO 8601
      'check_out': checkOut.toIso8601String().split('T')[0], //toIso8601String() menghasilkan tanggal + waktu, sedangkan .split('T')[0] mengambil tanggalnya saja
      'total_price': totalPrice,
      'payment_method': paymentMethod,
      'payment_method_id': paymentMethodId,
      'status': 'success',
      'booking_status': 'ongoing',
    };
  }
}
