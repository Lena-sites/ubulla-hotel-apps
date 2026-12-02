import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw; //mengimpor library pdf untuk membuat dokumen PDF menggunakan widget, kemudian memberikan nama singkat pw untuk mengakses widget-widget dari library tersebut
import 'package:file_saver/file_saver.dart';

class TicketService {

  //Fungsi untuk membuat dan mengunduh tiket reservasi dalam bentuk PDF
  Future<void> downloadTicket({
    required int transactionId,
    required String username,
    required String email,
    required String hotelName,
    required String roomType,
    required int guest,
    required int room,
    required DateTime checkInDate,
    required DateTime checkOutDate,
  }) async {
    // Membuat dokumen PDF baru
    final pdf = pw.Document();

    // Membuat QR Code dari ID transaksi langsung, jadi ga perlu diubah ke gambar dulu
    final qrImage = pw.BarcodeWidget(
      // Menentukan jenis barcode yang digunakan, yaitu QR Code
      barcode: pw.Barcode.qrCode(),

      // Menentukan informasi yang akan disimpan di dalam QR Code
      data: 'Transaction ID: $transactionId\n'
          'Customer Username: $username\n'
          'Hotel Name: $hotelName\n'
          'Room Type: $roomType\n'
          'Number of Guests: $guest\n'
          'Number of Rooms: $room\n'
          'Check-in: ${checkInDate.toString().split(' ')[0]}\n'
          'Check-out: ${checkOutDate.toString().split(' ')[0]}',

      // Mengatur lebar dan tinggi QR Code
      width: 180,
      height: 180,
    );

    // Menambahkan halaman baru ke dalam dokumen PDF
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              pw.Text(
                'UBULLA',
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Text('HOTEL AND RESORT'),
              pw.SizedBox(height: 20),
              pw.Text(
                'CHECK-IN TICKET',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 20),
              qrImage,
              pw.SizedBox(height: 25),
              pw.Text('Booking ID: $transactionId'),
              pw.Text('Name: $username'),
              pw.Text('Email: $email'),
              pw.Text('Hotel: $hotelName'),
              pw.Text('Guest: $guest'),
              pw.Text('Check In: ${checkInDate.toString().split(' ')[0]}'),
              pw.Text('Check Out: ${checkOutDate.toString().split(' ')[0]}'),
            ],
          );
        },
      ),
    );

    final pdfBytes = await pdf.save();

    // Muncul pemilih lokasi bawaan Android, tanpa permission storage
    final path = await FileSaver.instance.saveAs(
      name: 'ticket_$transactionId',
      bytes: pdfBytes,
      fileExtension: 'pdf',
      mimeType: MimeType.pdf,
    );

    if (path == null) {
      throw 'Penyimpanan dibatalkan';
    }
  }
}
