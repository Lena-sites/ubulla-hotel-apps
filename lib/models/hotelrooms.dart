class HotelRooms {
  //atribut
  final int id;
  final int hotelId;
  final String roomType;
  final int totalRooms;
  final int pricePerNight;
  final String currency;

  //constructor
  HotelRooms({
    required this.id,
    required this.hotelId,
    required this.roomType,
    required this.totalRooms,
    required this.pricePerNight,
    required this.currency,
  });

  //membuat objek HotelRooms dari data JSON
  factory HotelRooms.fromJson(Map<String, dynamic> json) {
    //mengambil data hotel_prices
    final rawPrices = json['hotel_prices'];

    //Memeriksa bentuk data harga
    //Ambil data pertama jika list tidak kosong. Kalau kosong, hasilnya null
    //yang map artinya gunakan data secara langsung
    //bukan list ataupun map, hasilnya null
    final price = rawPrices is List
        ? (rawPrices.isNotEmpty ? rawPrices.first : null)
        : rawPrices is Map
        ? rawPrices
        : null;

    return HotelRooms(
      id: (json['id'] as num).toInt(),
      hotelId: (json['hotel_id'] as num).toInt(),
      roomType: json['room_type'] ?? '',
      totalRooms: (json['total_rooms'] as num?)?.toInt() ?? 0,
      pricePerNight:
      (price?['price_per_night'] as num?)?.toInt() ?? 0,
      currency: price?['currency'] ?? 'IDR',
    );
  }
}