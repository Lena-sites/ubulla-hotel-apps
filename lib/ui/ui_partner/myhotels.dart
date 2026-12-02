import 'package:flutter/material.dart';
import 'package:hotelapps/models/hotels.dart';
import 'package:hotelapps/services/partnerhotel_service.dart';
import 'package:hotelapps/ui/ui_partner/addhotel.dart';
import 'package:hotelapps/ui/ui_partner/partnerhoteldetail.dart';

class MyHotelsPage extends StatefulWidget {
  const MyHotelsPage({super.key});

  @override
  State<MyHotelsPage> createState() => _MyHotelsPageState();
}

class _MyHotelsPageState extends State<MyHotelsPage> {
  final PartnerHotelService _service = PartnerHotelService();

  List<Hotels> _hotels = [];
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';
  String _selectedStatus = 'Active';
  bool _isLoading = true;

  // Mengambil data hotel partner ketika halaman pertama kali dibuka
  @override
  void initState() {
    super.initState();
    _loadHotels();
  }

  // Mengambil seluruh hotel yang dimiliki oleh partner dari database
  Future<void> _loadHotels() async {
    try {
      final result = await _service.getPartnerHotels();

      if (!mounted) return;

      setState(() {
        _hotels = result;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load hotels: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredHotels = _hotels.where((hotel) {
      final query = _searchQuery.toLowerCase();

      final matchesSearch =
          hotel.name.toLowerCase().contains(query) ||
              hotel.address.toLowerCase().contains(query) ||
              hotel.city.toLowerCase().contains(query) ||
              hotel.country.toLowerCase().contains(query);

      final matchesStatus = hotel.status == _selectedStatus;

      return matchesSearch && matchesStatus;
    }).toList();

    return Scaffold(
      backgroundColor: Color(0xFFF5F3EC),
      appBar: AppBar(
        title: Text(
          'My Hotels',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF394438),
          ),
        ),
        backgroundColor: Color(0xFFF5F3EC),
        foregroundColor: Color(0xFF394438),
        elevation: 0,
      ),

      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Manage Your Properties',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5),
                Text('View and manage all your registered hotels.', style: TextStyle(color: Colors.grey)),
                SizedBox(height: 18),

                // Search (Mencari hotel berdasarkan nama, alamat, kota, atau negara)
                TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Search hotel name or location...',
                    prefixIcon: Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                      icon: Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _searchQuery = '';
                        });
                      },
                    )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                SizedBox(height: 16),
                // Status Filters (Menyaring daftar hotel berdasarkan status Active, Non-active, atau Suspend)
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _selectedStatus = 'Active';
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _selectedStatus == 'Active' ? Color(0xFF10B981) : Colors.white,
                          foregroundColor: _selectedStatus == 'Active' ? Colors.white : Colors.black87,
                          elevation: 0,
                          padding: EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text('Active'),
                      ),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _selectedStatus = 'Non-active';
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _selectedStatus == 'Non-active'
                              ? Color(0xFF10B981)
                              : Colors.white,
                          foregroundColor: _selectedStatus == 'Non-active'
                              ? Colors.white
                              : Colors.black87,
                          elevation: 0,
                          padding: EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text('Non-active'),
                      ),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _selectedStatus = 'Suspend';
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _selectedStatus == 'Suspend'
                              ? Color(0xFF10B981)
                              : Colors.white,
                          foregroundColor: _selectedStatus == 'Suspend'
                              ? Colors.white
                              : Colors.black87,
                          elevation: 0,
                          padding: EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text('Suspend'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Hotel Count (Menampilkan jumlah hotel yang sesuai dengan pencarian dan filter)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${filteredHotels.length} Hotels',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                // Membuka halaman untuk menambahkan hotel baru
                TextButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                        const AddHotelPage(),
                      ),
                    );
                  },
                  icon: Icon(Icons.add, size: 18),
                  label: Text('Add New Hotel'),
                  style: TextButton.styleFrom(
                    foregroundColor: Color(0xFF10B981),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 8),

          // Hotel List (Menampilkan daftar hotel atau pesan jika tidak ada hasil yang ditemukan)
          Expanded(
            child: filteredHotels.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.apartment_rounded,
                    size: 55,
                    color: Colors.grey.shade400,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'No hotels found',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Try changing your search or filter.',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            )
                : RefreshIndicator( // Memungkinkan partner memperbarui daftar hotel dengan menarik layar ke bawah
              onRefresh: _loadHotels,
              child: ListView.builder(
                padding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                itemCount: filteredHotels.length,
                itemBuilder: (context, index) {
                  final hotel = filteredHotels[index];

                  return Card(
                    color: Colors.white,
                    elevation: 1,
                    margin: EdgeInsets.only(bottom: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ListTile(
                      contentPadding: EdgeInsets.all(16),
                      // Membuka halaman detail hotel yang dipilih
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PartnerHotelDetailPage(
                              hotel: hotel,
                            ),
                          ),
                        );
                      },
                      // Menampilkan ikon hotel
                      leading: Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: Color(0xFF10B981).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.hotel_rounded,
                          color: Color(0xFF10B981),
                          size: 28,
                        ),
                      ),
                      // Menampilkan nama dan lokasi hotel
                      title: Text(
                        hotel.name,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      subtitle: Padding(
                        padding: EdgeInsets.only(top: 6),
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${hotel.city}, ${hotel.country}',
                            ),
                            SizedBox(height: 8),
                            // Menampilkan status hotel dengan warna sesuai statusnya
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: hotel.status == 'Active'
                                    ? Colors.green.withOpacity(0.1)
                                    : Colors.orange.withOpacity(0.1),
                                borderRadius:
                                BorderRadius.circular(20),
                              ),
                              child: Text(
                                hotel.status,
                                style: TextStyle(
                                  color: hotel.status == 'Active'
                                      ? Colors.green
                                      : Colors.orange,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        color: Colors.grey,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
