import 'package:flutter/material.dart';
import 'package:hotelapps/ui/ui_partner/myhotels.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:hotelapps/ui/screens/splashscreen.dart';
import 'package:hotelapps/ui/ui_partner/profile.dart';
import 'package:hotelapps/ui/ui_partner/partnerhelp.dart';
import 'package:hotelapps/ui/ui_partner/reservationreports.dart';

class PartnerDashboard extends StatefulWidget {
  const PartnerDashboard({super.key});

  @override
  State<PartnerDashboard> createState() => _PartnerDashboardState();
}

//note : ada penggunaan animation efek shimmer gitu di bagian welcome card partner
//[sumber inspirasi : AI]
class _PartnerDashboardState extends State<PartnerDashboard> with SingleTickerProviderStateMixin{

  static const Color primaryGreen = Color(0xFF68745B);
  static const Color darkGreen = Color(0xFF394438);

  late AnimationController shineController; //efek kea shimmer atau moving light reflection

  @override
  void initState() {
    super.initState();

    // Mengatur durasi animasi kilauan selama 3 detik dan mengulangnya terus-menerus
    shineController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3), //Kilatan bergerak selama 3 detik
    )..repeat(); //membuatnya terus berulang
  }

  //menghentikan animasi dan membersihkan controller saat halaman ditutup.
  @override
  void dispose() {
    shineController.dispose();
    super.dispose();
  }

  Future<void> _signOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Sign Out'),
          content: Text('Are you sure you want to sign out?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: Text('Sign Out'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      await Supabase.instance.client.auth.signOut();

      if (!context.mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const SplashScreen(),
        ),
            (route) => false,
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to sign out: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F3EC),
      appBar: AppBar(
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        title: Row(
          children: [
            ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  'assets/images/app_icon.png',
                  width: 40,
                  height: 40,
                )
            ),
            SizedBox(width: 5,),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('UBULLA',
                    style: TextStyle(fontFamily: 'Cormorant_Garamond', fontSize: 18),
                  ),
                  Text('Hotel and Resort',
                    style: TextStyle(fontFamily: 'Cormorant_Garamond', fontSize: 9),
                  )
                ],
              ),
            ),
          ],
        ),
        automaticallyImplyLeading: false, //matiin tanda panah back otomatis
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Section
              LayoutBuilder(
                builder: (context, constraints) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Stack(
                      children: [
                        // Container Welcome asli
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Color(0xFF193B40),
                                Color(0xFF31565A),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.waving_hand_rounded,
                                color: Colors.white,
                                size: 30,
                              ),
                              SizedBox(height: 16),
                              Text(
                                'Welcome, Partner!',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 23,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Manage your properties and reservations with UBULLA.',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: 14,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Menjalankan animasi kilauan berdasarkan nilai AnimationController
                        AnimatedBuilder(
                          animation: shineController,
                          builder: (context, child) {
                            //mengatur posisi vertikal Container kilauan di dalam Stack, melalui widget Positioned
                            return Positioned(
                              top: -20, // bagian atas kilauan digeser 20 pixel ke atas, melewati batas Stack
                              bottom: -20, //bagian bawah kilauan juga diperpanjang 20 pixel melewati batas Stack
                              left: -80 + (constraints.maxWidth + 160) * shineController.value, //mengatur pergerakan kilauan dari kiri ke kanan pada Welcome Card
                              child: Transform.rotate(
                                // Memiringkan kilauan agar terlihat seperti pantulan cahaya
                                angle: 0.3,
                                child: Container(
                                  width: 55,
                                  decoration: BoxDecoration(
                                    // Membuat gradasi transparan-putih-transparan sebagai efek shimmer
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.transparent,
                                        Colors.white.withOpacity(0.3),
                                        Colors.transparent,
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),

              SizedBox(height: 28),

              Text(
                'Your Business',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF394438),
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Manage your hotel activities',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 13,
                ),
              ),
              SizedBox(height: 18),

              // My Hotels
              Card(
                color: Colors.white,
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  contentPadding: EdgeInsets.all(16),
                  leading: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: primaryGreen.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.apartment_rounded,
                      color: primaryGreen,
                      size: 25,
                    ),
                  ),
                  title: Text(
                    'My Hotels',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    'Manage your hotel information, rooms, and prices.',
                  ),
                  trailing: Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const MyHotelsPage(),
                      ),
                    );
                  },
                ),
              ),
              SizedBox(height: 14),

              // Reservation Reports
              Card(
                color: Colors.white,
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  contentPadding: EdgeInsets.all(16),
                  leading: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: primaryGreen.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.receipt_long_rounded,
                      color: primaryGreen,
                      size: 25,
                    ),
                  ),
                  title: Text(
                    'Reservation Reports',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    'View incoming reservations and booking details.',
                  ),
                  trailing: Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ReservationReportsPage(),
                      ),
                    );
                  },
                ),
              ),
              SizedBox(height: 28),

              Text(
                'Account',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),

              SizedBox(height: 14),

              // My Profile
              Card(
                color: Colors.white,
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  contentPadding: EdgeInsets.all(16),
                  leading: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.person_outline_rounded,
                      color: Colors.blue,
                      size: 25,
                    ),
                  ),
                  title: Text(
                    'My Profile',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    'Manage your account information.',
                  ),
                  trailing: Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const PartnerProfilePage(),
                      ),
                    );
                  },
                ),
              ),
              SizedBox(height: 14),

              // Help & Support
              Card(
                color: Colors.white,
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  contentPadding: EdgeInsets.all(16),
                  leading: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.support_agent_rounded,
                      color: Colors.orange,
                      size: 25,
                    ),
                  ),
                  title: Text(
                    'Help & Support',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    'Report an issue or get assistance.',
                  ),
                  trailing: Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const PartnerHelpPage(),
                      ),
                    );
                  },
                ),
              ),
              SizedBox(height: 28),

              // Logout
              Card(
                color: Colors.white,
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  contentPadding: EdgeInsets.all(16),
                  leading: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.logout_rounded,
                      color: Colors.red,
                      size: 25,
                    ),
                  ),
                  title: Text(
                    'Logout',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                  subtitle: Text(
                    'Sign out from your partner account.',
                  ),
                  trailing: Icon(Icons.chevron_right_rounded),
                  onTap: () => _signOut(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
