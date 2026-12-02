import 'package:flutter/material.dart';
import 'package:hotelapps/models/hotels.dart';
import 'package:hotelapps/services/hotelmanagement_service.dart';
import 'package:hotelapps/ui/ui_admin/hoteldetail.dart';

class HotelManagementPage extends StatefulWidget {
  const HotelManagementPage({super.key});

  @override
  State<HotelManagementPage> createState() => _HotelManagementPageState();
}

class _HotelManagementPageState extends State<HotelManagementPage> {
  final HotelManagementService _service = HotelManagementService();

  List<Hotels> _hotels = [];
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedStatus = 'All';
  bool _isLoading = true;

  // Mengambil data hotel ketika halaman pertama kali dibuka
  @override
  void initState() {
    super.initState();
    _loadHotels();
  }

  // Mengambil seluruh data hotel dari database Supabase
  Future<void> _loadHotels() async {
    try {
      final result = await _service.getAllHotels();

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
        SnackBar(content: Text('Gagal mengambil data hotel: $e')),
      );
    }
  }

  // Menghapus hotel setelah memastikan hotel tidak memiliki riwayat transaksi
  Future<void> _deleteHotel(Hotels hotel) async {
    //ini handling error dari supabase nya kalau misalnya hotel tersebut sudah bertransaksi (integritas tabel transaksi)
    try {
      final hasTransactions = await _service.hasTransactions(hotel.id);

      if (!mounted) return;

      if (hasTransactions) {
        await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text('Cannot Delete Hotel'),
            //bakal ada spasi di antara kedua kalimat ini
            content: Text(
              'This hotel has transaction history and cannot be deleted. '
                  'Please change its status to Non-active instead.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('OK'),
              ),
            ],
          ),
        );

        return;
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to check hotel transactions: $e'),
        ),
      );

      return;
    }
    // Meminta konfirmasi sebelum menghapus data hotel
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Hotel'),
        content: Text(
          'Are you sure you want to delete "${hotel.name}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await _service.deleteHotel(hotel.id);

      if (!mounted) return;

      setState(() {
        _hotels.removeWhere((item) => item.id == hotel.id);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Hotel deleted successfully'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete hotel: $e'),
        ),
      );
    }
  }

  // Mengubah status hotel melalui pilihan pada dialog
  Future<void> _changeHotelStatus(Hotels hotel) async {
    String selectedStatus = hotel.status;

    final newStatus = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: Text('Change Hotel Status'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Hotel: ${hotel.name}'),
                  SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: selectedStatus,
                    decoration: InputDecoration(
                      labelText: 'Hotel Status',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      DropdownMenuItem(
                        value: 'Active',
                        child: Text('Active'),
                      ),
                      DropdownMenuItem(
                        value: 'Non-active',
                        child: Text('Non-active'),
                      ),
                      DropdownMenuItem(
                        value: 'Suspend',
                        child: Text('Suspend'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() {
                          selectedStatus = value;
                        });
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, selectedStatus);
                  },
                  child: Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );

    if (newStatus == null || newStatus == hotel.status) return;

    try {
      await _service.updateHotelStatus(hotel.id, newStatus);

      if (!mounted) return;

      await _loadHotels();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Hotel status changed to $newStatus'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to change hotel status: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    //Filter hotel berdasarkan nama
    final filteredHotels = _hotels.where((hotel) {
      final query = _searchQuery.toLowerCase();

      final matchesSearch =
          hotel.name.toLowerCase().contains(query) ||
              hotel.address.toLowerCase().contains(query) ||
              hotel.city.toLowerCase().contains(query) ||
              hotel.country.toLowerCase().contains(query) ||
              (hotel.ownerName ?? '').toLowerCase().contains(query);

      final matchesStatus = _selectedStatus == 'All' ||
          hotel.status == _selectedStatus;

      return matchesSearch && matchesStatus;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('Hotel Management'),
        backgroundColor: Color(0xFF10A05A),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : Column(
        children: [
          // Kolom pencarian hotel berdasarkan nama, alamat, kota, negara, atau pemilik
          Padding(
            padding: EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Cari nama hotel...',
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
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: DropdownButtonFormField<String>(
              value: _selectedStatus,
              decoration: InputDecoration(
                labelText: 'Filter by Status',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: [
                DropdownMenuItem(value: 'All', child: Text('All Status')),
                DropdownMenuItem(value: 'Active', child: Text('Active')),
                DropdownMenuItem(value: 'Non-active', child: Text('Non-active')),
                DropdownMenuItem(value: 'Suspend', child: Text('Suspend')),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedStatus = value!;
                });
              },
            ),
          ),
          SizedBox(height: 12),
          // Menampilkan daftar hotel yang sudah difilter
          Expanded(
            child: filteredHotels.isEmpty
                ? Center(child: Text('Hotel tidak ditemukan'))
                : ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: 16),
              itemCount: filteredHotels.length,
              itemBuilder: (context, index) {
                final hotel = filteredHotels[index];

                return Card(
                  child: ListTile(
                    onTap: () {
                      // Membuka halaman detail hotel ketika item dipilih
                      Navigator.push(context, MaterialPageRoute(builder: (context) => HotelDetailPage(hotel: hotel)));
                    },
                    title: Text(hotel.name, style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${hotel.city}, ${hotel.country}'),
                        Text('Owner: ${hotel.ownerName ?? 'Not assigned'}'),
                        // Menampilkan label status hotel dengan warna berbeda
                        Container(
                          margin: EdgeInsets.only(top: 6),
                          padding: EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: hotel.status == 'Active'
                                ? Colors.green.withOpacity(0.1)
                                : hotel.status == 'Suspend'
                                ? Colors.red.withOpacity(0.1)
                                : Colors.orange.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            hotel.status,
                            style: TextStyle(
                              color: hotel.status == 'Active'
                                  ? Colors.green
                                  : hotel.status == 'Suspend'
                                  ? Colors.red
                                  : Colors.orange,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Tombol untuk mengubah status hotel
                        IconButton(
                          icon: Icon(
                            Icons.edit_note,
                            color: Color(0xFF10A05A),
                          ),
                          tooltip: 'Change Status',
                          onPressed: () => _changeHotelStatus(hotel),
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                          ),
                          tooltip: 'Delete Hotel',
                          onPressed: () => _deleteHotel(hotel),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
