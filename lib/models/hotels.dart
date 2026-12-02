//ini atribut data hotels
import 'package:hotelapps/models/hotelrooms.dart';

class Hotels {
  // atribut
  final int id;
  final String name;
  final String address;
  final String city;
  final String country;
  final double latitude;
  final double longitude;
  final int? hotelStars;
  final int pricePerNight;
  final String currency;
  final String category;
  final String imageUrl;
  final String details;
  final List<String> facilities; //satu objek hotel bisa memiliki banyak data facilities yang hardcode by system
  final List<HotelRooms> rooms; //satu objek hotel bisa memiliki banyak data kamar yang menggunakan model HotelRooms
  final String status;
  final String? partnerId;
  final String? ownerName;

  //constructor
  Hotels({
      required this.id,
      required this.name,
      required this.address,
      required this.city,
      required this.country,
      required this.latitude,
      required this.longitude,
      required this.hotelStars,
      required this.pricePerNight,
      required this.currency,
      required this.category,
      required this.imageUrl,
      required this.details,
      required this.facilities,
      required this.rooms,
      required this.status,
      this.partnerId,
      this.ownerName,
  });

  //membuat objek Hotels dari data JSON
  factory Hotels.fromJson(Map<String, dynamic> json) {
    //mengambil data hotel_rooms
    final rawRooms = json['hotel_rooms'];

    //klo list, langsung rawRooms.. klo map, bungkus jd list.. klo gak keduanya, list kosong
    //kita ingin memastikan bahwa variabel rooms selalu berbentuk List
    final rooms = rawRooms is List
        ? rawRooms
        : rawRooms is Map
        ? [rawRooms]
        : [];

    final hotelRooms = rooms.map((room) {
      return HotelRooms.fromJson(
        Map<String, dynamic>.from(room),
      );
    }).toList();

    //mencari kamar dengan tipe Standard, lalu mengambil data kamar Standard yang ditemukan
    //ambil yg tipe standard karna harga kamar hotel utamanya itu yg standard untuk harga pernight yg ditampilkan
    final standardRoom = hotelRooms.where(
          (room) => room.roomType == 'Standard',
    ).toList();

    final standardPrice = standardRoom.isNotEmpty
        ? standardRoom.first
        : null;

    return Hotels(
      id: (json['id'] as num).toInt(),
      name: json['name'] ?? 'Unnamed Hotel',
      address: json['address'] ?? '',
      city: json['city'] ?? '',
      country: json['country'] ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      hotelStars: json['hotel_stars'] as int?,

      pricePerNight: standardPrice?.pricePerNight ?? 0,
      currency: standardPrice?.currency ?? 'IDR',
      category: json['hotel_categories']?['category_name'] ?? '',
      imageUrl: json['image_url'] ?? '',
      details: json['details'] ?? '',
      facilities: List<String>.from(json['facilities'] ?? []),
      rooms: hotelRooms,
      status: json['status'] ?? 'Active',
      partnerId: json['partner_id']?.toString(),
      ownerName: json['owner']?['name'],
    );
  }
}

