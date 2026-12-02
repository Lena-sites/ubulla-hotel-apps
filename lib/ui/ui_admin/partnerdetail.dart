import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PartnerDetailPage extends StatefulWidget {
  final Map<String, dynamic> partner;

  const PartnerDetailPage({
    super.key,
    required this.partner,
  });

  @override
  State<PartnerDetailPage> createState() => _PartnerDetailPageState();
}

class _PartnerDetailPageState extends State<PartnerDetailPage> {
  // Mengambil daftar hotel yang dimiliki oleh partner dari database Supabase
  Future<List<Map<String, dynamic>>> _getPartnerHotels() async {
    final response = await Supabase.instance.client
        .from('hotels')
        .select('id, name, address, city, country, hotel_stars, status, image_url')
        .eq('partner_id', widget.partner['id'])
        .order('name');

    return List<Map<String, dynamic>>.from(response);
  }

  @override
  Widget build(BuildContext context) {
    final partner = widget.partner;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text('Partner Details', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // PARTNER INFORMATION (Menampilkan informasi profil partner, email, dan tanggal bergabung)
            Card(
              color: Colors.white,
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: EdgeInsets.all(18),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: Color(0xFFE4F5EC),
                      backgroundImage:
                      partner['avatar_url'] != null &&
                          partner['avatar_url'].toString().isNotEmpty
                          ? NetworkImage(partner['avatar_url'])
                          : null,
                      child: partner['avatar_url'] == null ||
                          partner['avatar_url'].toString().isEmpty
                          ? Icon(Icons.person, color: Colors.green, size: 30)
                          : null,
                    ),
                    SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            partner['name'] ?? 'Unnamed Partner',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 5),
                          Text(partner['email'] ?? '-'),
                          SizedBox(height: 5),
                          Text(
                            'Joined: ${partner['created_at']?.toString().substring(0, 10) ?? '-'}',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 24),
            // Judul bagian daftar hotel yang dimiliki oleh partner
            Text('Partner Hotels',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: Color(0xFF10A05A),
              ),
            ),

            SizedBox(height: 12),
            // Mengambil dan menampilkan daftar hotel menggunakan FutureBuilder
            FutureBuilder<List<Map<String, dynamic>>>(
              future: _getPartnerHotels(),
              builder: (context, snapshot) {
                // Menampilkan indikator loading selama data hotel diambil
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: Padding(
                      padding: EdgeInsets.all(30),
                      child: CircularProgressIndicator(
                        color: Color(0xFF10A05A),
                      ),
                    ),
                  );
                }

                // Menampilkan pesan jika terjadi kesalahan saat mengambil data hotel
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Failed to load hotels: ${snapshot.error}',
                    ),
                  );
                }

                final hotels = snapshot.data ?? [];
                // Menampilkan pesan jika partner belum memiliki hotel
                if (hotels.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: EdgeInsets.all(30),
                      child: Text('This partner has no hotels yet.'),
                    ),
                  );
                }

                // Menampilkan seluruh hotel partner dalam bentuk daftar kartu
                return ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: hotels.length,
                  itemBuilder: (context, index) {
                    final hotel = hotels[index];

                    return Card(
                      color: Colors.white,
                      margin: EdgeInsets.only(bottom: 12),
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(12),
                        child: Row(
                          children: [
                            // Menampilkan foto hotel atau ikon pengganti jika foto tidak tersedia
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: hotel['image_url'] != null
                                  ? Image.network(
                                hotel['image_url'],
                                width: 85,
                                height: 85,
                                fit: BoxFit.cover,
                                //errorBuilder [Sumber : Code saat praktikum]
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    width: 85,
                                    height: 85,
                                    color: Colors.grey[200],
                                    child: Icon(Icons.hotel),
                                  );
                                },
                              )
                                  : Container(
                                width: 85,
                                height: 85,
                                color: Colors.grey[200],
                                child: Icon(Icons.hotel),
                              ),
                            ),
                            SizedBox(width: 12),
                            // Menampilkan nama, lokasi, jumlah bintang, dan status hotel
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(hotel['name'] ?? '-', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                  SizedBox(height: 5),
                                  Text('${hotel['city'] ?? '-'}, ${hotel['country'] ?? '-'}', style: TextStyle(color: Colors.grey, fontSize: 12)),
                                  SizedBox(height: 5),
                                  Row(
                                    children: [
                                      Icon(Icons.star, color: Colors.amber, size: 16),
                                      Text(' ${hotel['hotel_stars'] ?? '-'} Stars', style: TextStyle(fontSize: 12)),
                                    ],
                                  ),
                                  SizedBox(height: 5),
                                  Text('Status: ${hotel['status'] ?? '-'}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: hotel['status'] == 'Active' ? Colors.green : Colors.red,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}