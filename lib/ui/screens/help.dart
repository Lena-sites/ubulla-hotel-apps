import 'package:flutter/material.dart';
import 'package:hotelapps/services/help_service.dart';

class HelpPage extends StatefulWidget {
  const HelpPage({super.key});

  @override
  State<HelpPage> createState() => _HelpPageState();
}

class _HelpPageState extends State<HelpPage> {
  // Membuat objek service untuk mengirim pesan bantuan
  final supportService = SupportService();

  // Controller untuk mengambil input judul dan isi pesan
  final subjectController = TextEditingController();
  final messageController = TextEditingController();

  // Kategori laporan yang dipilih dan status pengiriman pesan
  String category = 'Booking'; //default sementara
  bool isSending = false;

  //list pilihan kategori pelaporan (untuk drop down)
  final categories = [
    'Booking',
    'Payment',
    'Account',
    'Hotel Information',
    'Other',
  ];

  @override
  void dispose() {
    subjectController.dispose();
    messageController.dispose();
    super.dispose();
  }

  // Fungsi untuk memvalidasi dan mengirim pesan bantuan melalui service
  Future<void> sendMessage() async {
    final subject = subjectController.text.trim();
    final message = messageController.text.trim();

    // Memastikan judul dan pesan sudah diisi
    if (subject.isEmpty || message.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please complete all fields.'),
        ),
      );
      return;
    }

    // Mengaktifkan loading selama proses pengiriman
    setState(() => isSending = true);

    try {
      // Mengirim judul, kategori, dan isi pesan melalui SupportService
      // pemanggilan service sendSupportEmail() help_service.dart
      await supportService.sendSupportEmail(
        subject: subject,
        category: category,
        message: message,
      );

      if (!mounted) return;

      // Mengosongkan input setelah pesan berhasil dikirim
      subjectController.clear();
      messageController.clear();

      // Menampilkan pesan keberhasilan
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Your message has been sent successfully!'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      // Menampilkan notifikasi jika pengiriman pesan gagal
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to send message: $e')),
      );
    } finally {
      // Menghentikan loading setelah proses selesai
      if (mounted) {
        setState(() => isSending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    //dark mode atau light mode
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final subTextColor = isDark ? Colors.white60 : Colors.black54;
    final fieldColor = isDark ? Colors.grey.shade900 : Colors.grey.shade100;

    return Scaffold(
      backgroundColor: isDark ? Colors.black : Colors.white,
      appBar: AppBar(
        title: Text('Help & Support', style: TextStyle(fontWeight: FontWeight.bold),),
        backgroundColor: isDark ? Colors.black : Colors.white,
        foregroundColor: textColor,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.support_agent, size: 48),
            SizedBox(height: 16),
            Text(
              'How can we help?',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Have a question or an issue? Send us a message and our support team will get back to you via email.',
              style: TextStyle(color: subTextColor),
            ),
            SizedBox(height: 28),
            // Input untuk judul atau topik laporan
            Text(
              'Subject',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
            SizedBox(height: 8),
            TextField(
              controller: subjectController,
              decoration: InputDecoration(
                hintText: 'Enter your issue title',
                filled: true,
                fillColor: fieldColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            SizedBox(height: 20),
            // Dropdown untuk memilih kategori laporan
            Text(
              'Category',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
            SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: category,
              decoration: InputDecoration(
                filled: true,
                fillColor: fieldColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: categories.map((item) {
                return DropdownMenuItem(
                  value: item,
                  child: Text(item),
                );
              }).toList(),
              // Memperbarui kategori ketika pengguna memilih pilihan lain
              onChanged: (value) {
                if (value != null) {
                  setState(() => category = value);
                }
              },
            ),
            SizedBox(height: 20),

            // Input untuk menjelaskan permasalahan secara lengkap
            Text(
              'Message',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
            SizedBox(height: 8),
            TextField(
              controller: messageController,
              maxLines: 6,
              decoration: InputDecoration(
                hintText: 'Describe your issue here...',
                filled: true,
                fillColor: fieldColor,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12),),
              ),
            ),
            SizedBox(height: 28),
            // Tombol untuk mengirim pesan ke tim support
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isSending ? null : sendMessage,
                // Mengatur tampilan tombol berdasarkan tema aplikasi
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDark
                      ? const Color(0xFF10B981)
                      : Colors.black,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                  ),
                  side: BorderSide(
                    color: isDark ? const Color(0xFF10B981) : Colors.black,
                    width: 1,
                  ),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: isSending
                    ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : const Text(
                  'Send Message',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            SizedBox(height: 20),
            // Keterangan bahwa tim support akan membalas melalui email
            Center(
              child: Text(
                'Our support team will reply to your email.',
                style: TextStyle(
                  fontSize: 12,
                  color: subTextColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
