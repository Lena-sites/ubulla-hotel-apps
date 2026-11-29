import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:hotelapps/ui/ui_admin/partnerdetail.dart';

class PartnerManagementPage extends StatefulWidget {
  const PartnerManagementPage({super.key});

  @override
  State<PartnerManagementPage> createState() =>
      _PartnerManagementPageState();
}

class _PartnerManagementPageState extends State<PartnerManagementPage> {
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
        title: const Text(
          'Partner Management',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF10A05A),
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _getPartners(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF10A05A),
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Failed to load partners: ${snapshot.error}'),
            );
          }

          final partners = snapshot.data ?? [];

          if (partners.isEmpty) {
            return const Center(
              child: Text('No partners registered yet.'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: partners.length,
            itemBuilder: (context, index) {
              final partner = partners[index];

              return Card(
                color: Colors.white,
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(14),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PartnerDetailPage(
                          partner: partner,
                        ),
                      ),
                    );
                  },
                  leading: CircleAvatar(
                    radius: 25,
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
                    )
                        : null,
                  ),
                  title: Text(
                    partner['name'] ?? 'Unnamed Partner',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    partner['email'] ?? '-',
                  ),
                  trailing: const Icon(
                    Icons.chevron_right_rounded,
                    color: Color(0xFF10A05A),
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
