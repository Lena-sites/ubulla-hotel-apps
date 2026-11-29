import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
// import 'package:file_saver/file_saver.dart';


class TicketService {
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
    final pdf = pw.Document();

    // Membuat QR Code dari ID transaksi langsung, jadi ga perlu diubah ke gambar dulu
    final qrImage = pw.BarcodeWidget(
      barcode: pw.Barcode.qrCode(),
      data: 'Transaction ID: $transactionId\n'
          'Customer Username: $username\n'
          'Hotel Name: $hotelName\n'
          'Room Type: $roomType\n'
          'Number of Guests: $guest\n'
          'Number of Rooms: $room\n'
          'Check-in: ${checkInDate.toString().split(' ')[0]}\n'
          'Check-out: ${checkOutDate.toString().split(' ')[0]}',
      width: 180,
      height: 180,
    );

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
    // Simpan sementara di folder app, lalu buka share sheet Android
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/ticket_$transactionId.pdf');
    await file.writeAsBytes(pdfBytes);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/pdf')],
        subject: 'Ticket UBULLA #$transactionId',
      ),
    );
    // await FileSaver.instance.saveToDownloads(
    //   name: 'ticket_$transactionId',
    //   bytes: pdfBytes,
    //   fileExtension: 'pdf',
    //   mimeType: MimeType.pdf,
    // );
  }
}
