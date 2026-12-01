import 'package:flutter/material.dart';
import 'package:hotelapps/ui/screens/payment.dart';
import 'package:hotelapps/models/hotels.dart';
import 'package:hotelapps/models/hotelrooms.dart';
import 'package:hotelapps/services/transaction_service.dart';

class CustomPage extends StatefulWidget {
  //mengambil data hotel yang telah dipilih sebelumnya di search page
  final Hotels hotel;
  final HotelRooms selectedRoom;

  const CustomPage({
    super.key,
    required this.hotel,
    required this.selectedRoom,
  });

  @override
  State<CustomPage> createState() => _CustomPage();
}

class _CustomPage extends State<CustomPage> {
  //variabel
  int guest=1;
  int room=1;
  int day=1;
  DateTime? checkInDate;
  DateTime? checkOutDate;

  final TransactionService _transactionService = TransactionService();

  int availableRooms = 0;
  bool isCheckingRooms = false;

  int get totalPrice => widget.selectedRoom.pricePerNight * day * room;



  //fungsi pilih tanggal Check-in
  Future<void> pilihCheckIn() async {
    final now = DateTime.now();

    //Membuka kalender bawaan Flutter
    final picked = await showDatePicker(
      context: context,
      initialDate: checkInDate ?? now, //Tidak mengizinkan pengguna memilih tanggal yang sudah lewat.
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 2),
    );

    //Mengosongkan tanggal check-out jika tanggalnya tidak lagi valid setelah check-in diubah
    if (picked != null) {
      setState(() {
        checkInDate = picked;

        if (checkOutDate != null &&
            !checkOutDate!.isAfter(picked)) {
          checkOutDate = null;
        }
      });
      //pastikan kalau pengguna mengganti tanggal check-in, stok kamar juga diperiksa ulang
      if (checkOutDate != null) {
        await checkAvailableRoom();
      }
    }
  }

  //pilih tanggal Check-out
  Future<void> pilihCheckOut() async {

    //Check-out hanya bisa dipilih setelah Check-in
    if (checkInDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Pilih tanggal check-in terlebih dahulu'),
        ),
      );
      return;
    }

    //Tanggal check-out harus minimal satu hari setelah check-in
    final picked = await showDatePicker(
      context: context,
      initialDate: checkOutDate ?? checkInDate!.add(Duration(days: 1)),
      firstDate: checkInDate!.add(Duration(days: 1)),
      lastDate: DateTime.now().add(Duration(days: 365 * 2)),
    );

    //day otomatis menghitung jumlah malam
    //dan setiap pengguna memilih tanggal check-out, aplikasi langsung mengecek berapa kamar yang masih tersedia
    if (picked != null) {
      setState(() {
        checkOutDate = picked;
        day = checkOutDate!.difference(checkInDate!).inDays;
      });

      await checkAvailableRoom();
    }
  }

  //8000 jadi 8.000 ada titiknya
  String formatRupiah(int harga) {
    return harga.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (match) => '.',
    );
  }

  //fungsi pengecekan stok room yang dipilih
  Future<void> checkAvailableRoom() async {
    if (checkInDate == null || checkOutDate == null) return;

    setState(() {
      isCheckingRooms = true;
    });

    try {
      final result = await _transactionService.getAvailableRooms(
        roomId: widget.selectedRoom.id,
        totalRooms: widget.selectedRoom.totalRooms,
        checkIn: checkInDate!,
        checkOut: checkOutDate!,
      );

      if (!mounted) return;

      setState(() {
        availableRooms = result;

        if (room > availableRooms) {
          room = availableRooms > 0 ? availableRooms : 1;
        }

        isCheckingRooms = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isCheckingRooms = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to check room availability: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {

    //dark mode and light mode
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121212) : Colors.white;
    final cardColor = Theme.of(context).cardColor;
    final textColor = Theme.of(context).colorScheme.onSurface;
    final secondaryTextColor = Theme.of(context).colorScheme.onSurfaceVariant;
    final borderColor = isDark ? Colors.white24 : Colors.grey.shade200;
    final dateBoxColor = isDark ? const Color(0xFF2A2A2A) : Colors.grey.shade100;
    final counterButtonColor = isDark ? const Color(0xFF164B38) : Colors.greenAccent.shade100;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        title: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('UBULLA', style: TextStyle(fontFamily: 'Cormorant_Garamond', fontSize: 18,)),
                  Text('Hotel and Resort', style: TextStyle(fontFamily: 'Cormorant_Garamond', fontSize: 9,)),
                ],
              ),
            ),
            SizedBox(width: 5),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                'assets/images/app_icon.png',
                width: 40,
                height: 40,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Container(
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  'Select Date',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                SizedBox(height: 20),
                // CALENDAR
                SizedBox(height: 20,),
                Row(
                  children: [
                    // CHECK IN
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Check in', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold,),),
                          SizedBox(height: 10),
                          GestureDetector(
                            onTap: pilihCheckIn,
                            child: Container(
                              height: 50,
                              padding: EdgeInsets.symmetric(horizontal: 15),
                              decoration: BoxDecoration(
                                color: dateBoxColor,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    checkInDate == null
                                        ? 'Select date'
                                        : '${checkInDate!.day.toString().padLeft(2, '0')}/'
                                        '${checkInDate!.month.toString().padLeft(2, '0')}/'
                                        '${checkInDate!.year}',
                                    style: TextStyle(color: textColor),
                                  ),
                                  Spacer(),
                                  Icon(Icons.calendar_month_outlined, size: 20),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 20),
                    // panah tengah
                    Padding(
                      padding: EdgeInsets.only(top: 30),
                      child: Icon(Icons.arrow_right_alt, size: 25),
                    ),
                    SizedBox(width: 20),
                    // CHECK OUT
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Check out', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold,),),
                          SizedBox(height: 10),
                          GestureDetector(
                            onTap: pilihCheckOut,
                            child: Container(
                              height: 50,
                              padding: EdgeInsets.symmetric(horizontal: 15),
                              decoration: BoxDecoration(
                                color: dateBoxColor,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    checkOutDate == null
                                        ? 'Select date'
                                        : '${checkOutDate!.day.toString().padLeft(2, '0')}/'
                                        '${checkOutDate!.month.toString().padLeft(2, '0')}/'
                                        '${checkOutDate!.year}',
                                    style: TextStyle(color: textColor),
                                  ),
                                  Spacer(),
                                  Icon(Icons.calendar_month_outlined, size: 20),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20,),
                //masukin jumlah GUEST
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Guest', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold,color: textColor,)),
                    SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      height: 70,
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: borderColor),
                      ),
                      child:Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // TOMBOL MINUS
                          GestureDetector(
                            onTap: () {
                              if (guest > 1) {
                                setState(() {
                                  guest--;
                                });
                              }
                            },
                            child: Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: counterButtonColor,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Center(
                                child: Text(
                                  '−',
                                  style: TextStyle(
                                    color: isDark ? Colors.greenAccent.shade100 : Colors.green,
                                    fontSize: 24,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 40),
                          // JUMLAH GUEST
                          Text(
                            '$guest',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),
                          SizedBox(width: 40),
                          // TOMBOL PLUS
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                guest++;
                              });
                            },
                            child: Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: counterButtonColor,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Center(
                                child: Text(
                                  '+',
                                  style: TextStyle(
                                    color: Colors.green,
                                    fontSize: 24,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20,),
                //masukin jumlah kamar/room yang dipesann
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Room', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold,color: textColor,)),
                    SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      height: 70,
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: borderColor),
                      ),
                      child:Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // TOMBOL MINUS
                          GestureDetector(
                            onTap: () {
                              if (room > 1) {
                                setState(() {
                                  room--;
                                });
                              }
                            },
                            child: Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: counterButtonColor,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Center(
                                child: Text(
                                  '−',
                                  style: TextStyle(
                                    color: isDark ? Colors.greenAccent.shade100 : Colors.green,
                                    fontSize: 24,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 40),
                          // JUMLAH ROOM
                          Text(
                            '$room',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),
                          SizedBox(width: 40),
                          // TOMBOL PLUS
                          GestureDetector(
                            onTap: () {
                              if (checkInDate == null || checkOutDate == null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Please select check-in and check-out dates first.'),
                                  ),
                                );
                                return;
                              }

                              if (isCheckingRooms) return;

                              if (room < availableRooms) {
                                setState(() {
                                  room++;
                                });
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('No more rooms available for the selected dates.'),
                                  ),
                                );
                              }
                            },
                            child: Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: counterButtonColor,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Center(
                                child: Text(
                                  '+',
                                  style: TextStyle(
                                    color: isDark ? Colors.greenAccent.shade100 : Colors.green,
                                    fontSize: 24,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20,),
                Text('Rp ${formatRupiah(totalPrice)}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: textColor),textAlign: TextAlign.center,),
                ElevatedButton(
                  onPressed: () async {
                    // Cek apakah tanggal check-in dan check-out sudah dipilih
                    if (checkInDate == null || checkOutDate == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Please select check-in and check-out dates first.'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    // Cek ulang stok kamar sebelum melanjutkan
                    await checkAvailableRoom();

                    if (!mounted) return;

                    if (availableRooms <= 0 || room > availableRooms) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Not enough rooms available for the selected dates.'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PaymentPage(
                          hotel: widget.hotel,
                          guest: guest,
                          room: room,
                          roomId: widget.selectedRoom.id,
                          roomType: widget.selectedRoom.roomType,
                          totalPrice: totalPrice,
                          checkInDate: checkInDate!,
                          checkOutDate: checkOutDate!,
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green,   minimumSize: Size(double.infinity, 50)),
                    child: Text('Continue',
                      style: TextStyle(color: Colors.white, fontSize: 20),
                    ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}