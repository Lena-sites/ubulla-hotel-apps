import 'package:flutter/material.dart';
import 'package:hotelapps/ui/screens/onboarding2.dart';
import 'package:hotelapps/ui/screens/home.dart';
import 'package:hotelapps/ui/authentication/login.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:hotelapps/ui/authentication/resetpassword.dart';
import 'package:hotelapps/services/auth_state.dart';
import 'package:hotelapps/ui/ui_admin/admindashboard.dart';
import 'package:hotelapps/ui/ui_partner/partnerdashboard.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  // Variabel splash nya
  bool showLogo = false;
  bool showLoading = false;

  @override
  void initState() {
    super.initState();

    // Animasi logo muncul setelah 300 ms
    Future.delayed(Duration(milliseconds: 300), () {
      if (!mounted) return;
      setState(() => showLogo = true);
    });

    // Loading muncul setelah 1300 ms
    Future.delayed(Duration(milliseconds: 1300), () {
      if (!mounted) return;
      setState(() => showLoading = true);
    });

    // Navigasi setelah splash screen selesai
    navigateAfterSplash();
  }

  // Fungsi menentukan halaman selanjutnya
  Future<void> navigateAfterSplash() async {
    await Future.delayed(Duration(seconds: 3));

    if (!mounted) return; //Memastikan Splash Screen masih aktif setelah menunggu 3 detik

    final prefs = await SharedPreferences.getInstance();
    final hasSeenOnboarding = prefs.getBool('hasSeenOnboarding') ?? false;
    final session = Supabase.instance.client.auth.currentSession;

    Widget nextPage;

    if (isPasswordRecovery) {
      // Jika pengguna sedang reset password
      nextPage = ResetPasswordPage();

    }  else if (session != null) {
      final userId = session.user.id;

      final profile = await Supabase.instance.client
          .from('profiles')
          .select('role')
          .eq('id', userId)
          .single();

      final role = profile['role'];

      //Admin >> Admin Dashboard
      // Partner >> Partner Dashboard
      // Customer >> Home Page
      // Belum login >> Login Page atau Onboarding sesuai status onboarding
      // Reset password >> Reset Password Page
      if (role == 'admin') {
        nextPage = const AdminDashboard();
      } else if (role == 'partner') {
        nextPage = const PartnerDashboard();
      } else if (role == 'customer') {
        nextPage = const HomePage();
      } else {
        nextPage = LoginPage();
      }

    } else if (hasSeenOnboarding) {
      // Jika sudah pernah onboarding
      nextPage = LoginPage();

    } else {
      // Jika pertama kali membuka aplikasi
      nextPage = Onboarding2();
    }

    if (!mounted) return; //Memastikan Splash Screen masih aktif setelah proses asynchronous lainnya selesai

    Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => nextPage));
  }

  @override
  Widget build(BuildContext context) {

    //dark atau light mode
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? Color(0xFF121212) : Colors.white; //0xFF121212 kode warna dark charcoal
    final textColor = Theme.of(context).colorScheme.onSurface;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: SizedBox(
          width: double.infinity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo dan tulisan dengan animasi
              AnimatedOpacity(
                opacity: showLogo ? 1.0 : 0.0,
                duration: Duration(milliseconds: 1000),
                child: AnimatedScale(
                  scale: showLogo ? 1.0 : 0.5,
                  duration: Duration(milliseconds: 1000),
                  curve: Curves.easeOutBack,
                  child: Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: Image.asset(
                          'assets/images/app_icon.png',
                          width: 120,
                          height: 120,
                        ),
                      ),
                      SizedBox(height: 16),
                      Text(
                        'UBULLA',
                        style: TextStyle(
                          fontFamily: 'Cormorant_Garamond',
                          fontSize: 32,
                          color: textColor,
                        ),
                      ),
                      Text(
                        'Hotel and Resort',
                        style: TextStyle(
                          fontFamily: 'Cormorant_Garamond',
                          fontSize: 14,
                          color: textColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 40),
              // Loading animation
              AnimatedOpacity(
                opacity: showLoading ? 1.0 : 0.0,
                duration: Duration(milliseconds: 500),
                child: SizedBox(
                  width: 30,
                  height: 30,
                  child: CircularProgressIndicator(
                    color: Color(0xFF10B981), //kode warna Emerald Green
                    strokeWidth: 3,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
