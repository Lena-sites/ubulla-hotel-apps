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
        title: const Text(
          'Partner Details',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF10A05A),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // PARTNER INFORMATION
            Card(
              color: Colors.white,
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: const Color(0xFFE4F5EC),
                      backgroundImage:
                      partner['avatar_url'] != null &&
                          partner['avatar_url'].toString().isNotEmpty
                          ? NetworkImage(partner['avatar_url'])
                          : null,
                      child: partner['avatar_url'] == null ||
                          partner['avatar_url'].toString().isEmpty
                          ? const Icon(
                        Icons.person,
                        color: Color(0xFF10A05A),
                        size: 30,
                      )
                          : null,
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            partner['name'] ?? 'Unnamed Partner',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(partner['email'] ?? '-'),
                          const SizedBox(height: 5),
                          Text(
                            'Joined: ${partner['created_at']?.toString().substring(0, 10) ?? '-'}',
                            style: const TextStyle(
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

            const SizedBox(height: 24),

            const Text(
              'Partner Hotels',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: Color(0xFF10A05A),
              ),
            ),

            const SizedBox(height: 12),

            FutureBuilder<List<Map<String, dynamic>>>(
              future: _getPartnerHotels(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(30),
                      child: CircularProgressIndicator(
                        color: Color(0xFF10A05A),
                      ),
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Failed to load hotels: ${snapshot.error}',
                    ),
                  );
                }

                final hotels = snapshot.data ?? [];

                if (hotels.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(30),
                      child: Text('This partner has no hotels yet.'),
                    ),
                  );
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: hotels.length,
                  itemBuilder: (context, index) {
                    final hotel = hotels[index];

                    return Card(
                      color: Colors.white,
                      margin: const EdgeInsets.only(bottom: 12),
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: hotel['image_url'] != null
                                  ? Image.network(
                                hotel['image_url'],
                                width: 85,
                                height: 85,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    width: 85,
                                    height: 85,
                                    color: Colors.grey[200],
                                    child: const Icon(Icons.hotel),
                                  );
                                },
                              )
                                  : Container(
                                width: 85,
                                height: 85,
                                color: Colors.grey[200],
                                child: const Icon(Icons.hotel),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    hotel['name'] ?? '-',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    '${hotel['city'] ?? '-'}, ${hotel['country'] ?? '-'}',
                                    style: const TextStyle(
                                      color: Colors.grey,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.star,
                                        color: Colors.amber,
                                        size: 16,
                                      ),
                                      Text(
                                        ' ${hotel['hotel_stars'] ?? '-'} Stars',
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    'Status: ${hotel['status'] ?? '-'}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: hotel['status'] == 'Active'
                                          ? Colors.green
                                          : Colors.red,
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
