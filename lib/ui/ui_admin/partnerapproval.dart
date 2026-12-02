import 'package:flutter/material.dart';
import 'package:hotelapps/models/partnerapplications.dart';
import 'package:hotelapps/services/partnerapproval_service.dart';

class PartnerApprovalPage extends StatefulWidget {
  const PartnerApprovalPage({super.key});

  @override
  State<PartnerApprovalPage> createState() => _PartnerApprovalPageState();
}

class _PartnerApprovalPageState extends State<PartnerApprovalPage> {
  final PartnerApprovalService _service = PartnerApprovalService();

  List<PartnerApplications> _applications = [];
  bool _isLoading = true;

  // Mengambil data pengajuan partner ketika halaman pertama kali dibuka
  @override
  void initState() {
    super.initState();
    _loadApplications();
  }

  // Mengambil seluruh data pengajuan partner dari database
  Future<void> _loadApplications() async {
    try {
      final result = await _service.getAllApplications();

      if (!mounted) return;

      setState(() {
        _applications = result;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load applications: $e'),
        ),
      );
    }
  }

  // Memproses persetujuan atau penolakan pengajuan partner
  Future<void> _reviewApplication(
      PartnerApplications application,
      String status,
      ) async {
    final isApproved = status == 'approved';

    // Meminta konfirmasi admin sebelum menyetujui atau menolak pengajuan
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isApproved ? 'Approve Application' : 'Reject Application'),
        content: Text(
          'Are you sure you want to ${isApproved ? 'approve' : 'reject'} '
              '${application.hotelName} application?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor:
              isApproved ? Colors.green: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: Text(isApproved ? 'Approve' : 'Reject'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await _service.updateApplicationStatus(
        applicationId: application.id,
        status: status,
      );

      if (!mounted) return;

      await _loadApplications();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isApproved ? 'Application approved successfully' : 'Application rejected successfully',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to review application: $e'),
        ),
      );
    }
  }

  // Menentukan warna berdasarkan status pengajuan partner
  Color _statusColor(String status) {
    switch (status) {
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Partner Approval'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      // Menampilkan loading, pesan kosong, atau daftar pengajuan partner
      body: _isLoading
          ? Center(
        child: CircularProgressIndicator(),
      )
          : _applications.isEmpty
          ? Center(
        child: Text('No partner applications yet'),
      )
          : RefreshIndicator(
        onRefresh: _loadApplications,
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _applications.length,
          itemBuilder: (context, index) {
            final application = _applications[index];
            final isPending = application.status == 'pending';

            return Card(
              margin: EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    // Menampilkan nama hotel dan status pengajuannya
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            application.hotelName,
                            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: _statusColor(application.status).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            application.status.toUpperCase(),
                            style: TextStyle(
                              color: _statusColor(application.status),
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    // Menampilkan alamat hotel yang diajukan
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.location_on_outlined, size: 18, color: Colors.grey),
                        SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            application.hotelAddress,
                          ),
                        ),
                      ],
                    ),
                    // Menampilkan deskripsi hotel jika tersedia
                    if (application.description != null &&
                        application.description!.isNotEmpty) ...[
                      SizedBox(height: 10),
                      Text(application.description!),
                    ],
                    SizedBox(height: 28),

                    // Menampilkan detail tipe kamar, jumlah kamar, dan harga
                    Text('Room Details', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),

                    SizedBox(height: 8),

                    ...application.rooms.map((room) {
                      final price = double.tryParse(room['price_per_night'].toString()) ?? 0;

                      return Padding(
                        padding: EdgeInsets.only(bottom: 8),
                        child: Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                room['room_type'] ?? '-',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              SizedBox(height: 4),
                              Text('Total Rooms: ${room['total_rooms']}'),
                              Text('Price per Night: Rp ${price.toStringAsFixed(0)}'),
                            ],
                          ),
                        ),
                      );
                    }),
                    // Menampilkan tanggal pengajuan dibuat
                    Text(
                      'Submitted: ${application.createdAt?.toLocal().toString().split('.').first ?? '-'}',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                    // Tombol persetujuan dan penolakan hanya muncul untuk pengajuan pending
                    if (isPending) ...[
                      SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => _reviewApplication(application, 'rejected'),
                              style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                              child: Text('Reject'),
                            ),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => _reviewApplication(application, 'approved'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                              ),
                              child: Text('Approve'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}