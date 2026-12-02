import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:hotelapps/ui/ui_admin/partnerdetail.dart';

class PartnerManagementPage extends StatefulWidget {
  const PartnerManagementPage({super.key});

  @override
  State<PartnerManagementPage> createState() => _PartnerManagementPageState();
}

class _PartnerManagementPageState extends State<PartnerManagementPage> {
  // Mengambil seluruh data partner yang terdaftar dari tabel profiles
  Future<List<Map<String, dynamic>>> _getPartners() async {
    final response = await Supabase.instance.client
        .from('profiles')
        .select('id, name, email, created_at, avatar_url')
        .eq('role', 'partner')
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(response);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text('Partner Management', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Color(0xFF10A05A),
        foregroundColor: Colors.white,
      ),
      // Mengambil dan menampilkan data partner menggunakan FutureBuilder
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _getPartners(),
        builder: (context, snapshot) {
          // Menampilkan indikator loading selama data partner diambil
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(
                color: Color(0xFF10A05A),
              ),
            );
          }

          // Menampilkan pesan jika terjadi kesalahan saat mengambil data partner
          if (snapshot.hasError) {
            return Center(
              child: Text('Failed to load partners: ${snapshot.error}'),
            );
          }

          final partners = snapshot.data ?? [];

          // Menampilkan pesan jika belum ada partner yang terdaftar
          if (partners.isEmpty) {
            return Center(
              child: Text('No partners registered yet.'),
            );
          }

          // Menampilkan seluruh partner dalam bentuk daftar kartu
          return ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: partners.length,
            itemBuilder: (context, index) {
              final partner = partners[index];

              return Card(
                color: Colors.white,
                margin: EdgeInsets.only(bottom: 12),
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: ListTile(
                  contentPadding: EdgeInsets.all(14),
                  // Membuka halaman detail ketika data partner dipilih
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => PartnerDetailPage(partner: partner)));
                  },
                  // Menampilkan foto profil partner atau ikon pengganti jika foto tidak tersedia
                  leading: CircleAvatar(
                    radius: 25,
                    backgroundColor: Color(0xFFE4F5EC),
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
                    )
                        : null,
                  ),
                  // Menampilkan nama dan email partner
                  title: Text(
                    partner['name'] ?? 'Unnamed Partner',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(partner['email'] ?? '-'),
                  // Ikon penanda bahwa kartu dapat ditekan untuk melihat detail partner
                  trailing: Icon(Icons.chevron_right_rounded, color: Color(0xFF10A05A)),
                ),
              );
            },
          );
        },
      ),
    );
  }
}