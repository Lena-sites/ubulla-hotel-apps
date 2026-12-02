import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BecomePartnerPage extends StatefulWidget {
  const BecomePartnerPage({super.key});

  @override
  State<BecomePartnerPage> createState() => _BecomePartnerPageState();
}

class _BecomePartnerPageState extends State<BecomePartnerPage> {
  final _formKey = GlobalKey<FormState>();
  final supabase = Supabase.instance.client;
  bool _isSubmitting = false;

  final TextEditingController _hotelNameController = TextEditingController();
  final TextEditingController _hotelAddressController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  final List<Map<String, TextEditingController>> _roomControllers = [];

  // Menambahkan form baru untuk mengisi informasi tipe kamar hotel
  void _addRoom() {
    setState(() {
      _roomControllers.add({
        'type': TextEditingController(),
        'total': TextEditingController(text: '5'),
        'price': TextEditingController(),
      });
    });
  }

  // Menghapus form tipe kamar beserta seluruh controller yang digunakan
  void _removeRoom(int index) {
    setState(() {
      for (final controller in _roomControllers[index].values) {
        controller.dispose();
      }

      _roomControllers.removeAt(index);
    });
  }

  // Memvalidasi dan mengirimkan pengajuan hotel partner ke database Supabase
  Future<void> _submitApplication() async {
    if (!_formKey.currentState!.validate()) return;

    if (_roomControllers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add at least one room type'),
        ),
      );
      return;
    }

    // Memastikan partner sudah menambahkan Standard Room
    final hasStandardRoom = _roomControllers.any(
          (room) => room['type']!.text == 'Standard',
    );

    if (!hasStandardRoom) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Standard Room is required'),
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final userId = supabase.auth.currentUser!.id;

      // Mengubah data setiap tipe kamar menjadi format yang akan disimpan ke database
      final rooms = _roomControllers.map((room) {
        return {
          'room_type': room['type']!.text.trim(),
          'total_rooms': int.parse(room['total']!.text),
          'price_per_night': double.parse(room['price']!.text),
          'currency': 'IDR',
        };
      }).toList();

      // Menyimpan data pengajuan partner beserta informasi hotel dan kamar ke Supabase
      await supabase.from('partner_applications').insert({
        'user_id': userId,
        'hotel_name': _hotelNameController.text.trim(),
        'hotel_address': _hotelAddressController.text.trim(),
        'description': _descriptionController.text.trim(),
        'rooms': rooms,
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Partner application submitted successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to submit application: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Become a Partner'),
        backgroundColor: Color(0xFF10A05A),
        foregroundColor: Colors.white,
      ),

      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Register Your Hotel',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              SizedBox(height: 8),

              Text(
                'Fill in your hotel information to become one of our partners.',
                style: TextStyle(color: Colors.grey),
              ),

              SizedBox(height: 24),

              // HOTEL INFORMATION
              // Bagian untuk mengisi nama, alamat, dan deskripsi hotel
              Text(
                'Hotel Name',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 8),

              TextFormField(
                controller: _hotelNameController,
                validator: (value) => value == null || value.trim().isEmpty ? 'Hotel name is required' : null,
                decoration: InputDecoration(
                  hintText: 'Enter hotel name',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 16),

              Text(
                'Hotel Address',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 8),

              TextFormField(
                controller: _hotelAddressController,
                maxLines: 2,
                validator: (value) => value == null || value.trim().isEmpty ? 'Hotel address is required' : null,
                decoration: InputDecoration(
                  hintText: 'Enter hotel address',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 16),

              Text(
                'Hotel Description',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),

              SizedBox(height: 8),

              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Describe your hotel',
                  border: OutlineInputBorder(),
                ),
              ),

              SizedBox(height: 28),

              // ROOM DETAILS
              Text(
                'Room Details',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              SizedBox(height: 8),

              Text(
                'Add the room types available at your hotel. Standard Room is required.',
                style: TextStyle(color: Colors.grey),
              ),

              SizedBox(height: 16),
              // Menampilkan form kamar sesuai jumlah tipe kamar yang ditambahkan
              ...List.generate(_roomControllers.length, (index) {
                final room = _roomControllers[index];

                return Card(
                  margin: EdgeInsets.only(bottom: 16),
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Room ${index + 1}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            // Tombol untuk menghapus tipe kamar dari form
                            IconButton(
                              onPressed: () => _removeRoom(index),
                              icon: Icon(Icons.delete_outline, color: Colors.red),
                            ),
                          ],
                        ),

                        // Memilih tipe kamar yang tersedia di hotel
                        DropdownButtonFormField<String>(
                          value: room['type']!.text.isEmpty ? null : room['type']!.text,
                          decoration: InputDecoration(
                            labelText: 'Room Type',
                            border: OutlineInputBorder(),
                          ),
                          items: [
                            DropdownMenuItem(
                              value: 'Standard',
                              child: Text('Standard'),
                            ),
                            DropdownMenuItem(
                              value: 'Deluxe',
                              child: Text('Deluxe'),
                            ),
                            DropdownMenuItem(
                              value: 'Suite',
                              child: Text('Suite'),
                            ),
                          ],
                          onChanged: (value) {
                            room['type']!.text = value ?? '';
                          },
                          validator: (value) =>
                          value == null ? 'Please select a room type' : null,
                        ),
                        SizedBox(height: 12),

                        // Mengisi harga sewa kamar per malam dalam Rupiah
                        TextFormField(
                          controller: room['total'],
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          validator: (value) => (int.tryParse(value ?? '') ?? 0) <= 0 ? 'Enter a valid quantity' : null,
                          decoration: InputDecoration(
                            labelText: 'Total Rooms',
                          ),
                        ),
                        SizedBox(height: 12),

                        TextFormField(
                          controller: room['price'],
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          validator: (value) => (int.tryParse(value ?? '') ?? 0) <= 0 ? 'Enter a valid price' : null,
                          decoration: InputDecoration(
                            labelText: 'Price per Night (IDR)',
                            hintText: 'Example: 750000',
                          ),
                        ),
                        SizedBox(height: 12),
                      ],
                    ),
                  ),
                );
              }),
              // Tombol untuk menambahkan form tipe kamar baru
              OutlinedButton.icon(
                onPressed: _addRoom,
                icon: Icon(Icons.add),
                label: Text('Add Room Type'),
              ),
              SizedBox(height: 24),

              // Tombol untuk mengirim pengajuan partner dengan indikator loading
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitApplication,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF10A05A),
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isSubmitting ? CircularProgressIndicator(color: Colors.white) : Text('Submit Application'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}