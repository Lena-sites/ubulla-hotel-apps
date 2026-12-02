import 'package:flutter/material.dart';
import 'package:hotelapps/services/reservation_service.dart';

class ReservationReportsPage extends StatefulWidget {
  const ReservationReportsPage({super.key});

  @override
  State<ReservationReportsPage> createState() => _ReservationReportsPageState();
}

class _ReservationReportsPageState extends State<ReservationReportsPage> {
  final reservationService = ReservationService();

  late Future<List<Map<String, dynamic>>> reservationsFuture;

  // Mengambil data reservasi partner saat halaman pertama kali dibuk
  @override
  void initState() {
    super.initState();
    reservationsFuture = reservationService.getPartnerReservations();
  }

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF10B981);

    return Scaffold(
      backgroundColor: Color(0xFFF5F3EC),
      appBar: AppBar(
        title: Text(
          'Reservation Reports',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF394438),
          ),
        ),
        backgroundColor: Color(0xFFF5F3EC),
        foregroundColor: Color(0xFF394438),
        elevation: 0,
      ),

      // Menangani kondisi loading, error, dan data reservasi
      body: FutureBuilder(
        future: reservationsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // Menampilkan pesan jika terjadi kesalahan saat mengambil data
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final reservations = snapshot.data ?? [];

          // Menampilkan pesan jika belum ada reservas
          if (reservations.isEmpty) {
            return Center(child: Text('No reservations yet.'));
          }

          // Menampilkan seluruh data reservasi dalam bentuk daftar
          return ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: reservations.length,
            itemBuilder: (context, index) {
              final item = reservations[index];
              final customer = item['customer'];
              final roomInfo = item['room_info'];

              return Card(
                color: Colors.white,
                margin: EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['hotel_name'] ?? 'Hotel',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Divider(),

                      // Menampilkan informasi customer dan detail reservasi
                      Text('Customer: ${customer?['name'] ?? '-'}'),
                      Text('Email: ${customer?['email'] ?? '-'}'),
                      Text('Room: ${roomInfo?['room_type'] ?? '-'}'),
                      Text('Check-in: ${item['check_in'] ?? '-'}'),
                      Text('Check-out: ${item['check_out'] ?? '-'}'),
                      Text('Guests: ${item['guest'] ?? 0}'),
                      Text('Rooms: ${item['room'] ?? 0}'),

                      Divider(),

                      // Menampilkan total harga reservasi
                      Text(
                        'Total Price: Rp ${item['total_price'] ?? 0}',
                        style: TextStyle(
                          color: green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),

                      // Menampilkan status pembayaran dan status booking
                      Text('Payment Status: ${item['status'] ?? '-'}'),
                      Text('Booking Status: ${item['booking_status'] ?? '-'}'),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
