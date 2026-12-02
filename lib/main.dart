import 'dart:async'; //menangani proses async ini >> StreamSubscription<AuthState>
import 'package:flutter/material.dart';
import 'package:hotelapps/ui/authentication/resetpassword.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:hotelapps/ui/screens/splashscreen.dart';
import 'package:hotelapps/services/auth_state.dart';
import 'package:hotelapps/services/theme_controller.dart';

//ini navigator milik dart
//memungkinkan kode di luar widget atau tanpa context melakukan navigasi
final navigatorKey = GlobalKey<NavigatorState>();

//menghubungkan Supabase di main.dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://uafdfrdbmnjggltqskmo.supabase.co', //Project URL yg dibuat di Supabase
    publishableKey: 'sb_publishable_fFKlSLFh91hf30MJynqDlQ_fIUa8j-j', //API Key nya
    authOptions: const FlutterAuthClientOptions(
      authFlowType: AuthFlowType.implicit,
    ),
  );
  // mengambil preferensi tema yang tersimpan
  await ThemeController.loadTheme();

  runApp(const MyApp());
}

//MyApp stateful karna perlu mengelola beberapa data yang bisa berubah selama aplikasi berjalan
class MyApp extends StatefulWidget{
  const MyApp ({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp>{

  //validasi session saat approval admin
  //mendengarkan perubahan data pada tabel Supabase (role pengguna dari customer ke partner)
  RealtimeChannel? _profileChannel;

  //untuk mendengarkan perubahan status autentikasi dari Supabase yang terjadi secara terus-menerus
  StreamSubscription<AuthState>? _authSubscription;

  //Atur tema berdasarkan role
  bool _isCustomer = false;

  void _listenToRoleChanges() {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;

    if (user == null) return;

    _profileChannel = supabase.channel('profile-role-${user.id}').onPostgresChanges(
      event: PostgresChangeEvent.update,
      schema: 'public',
      table: 'profiles',
      filter: PostgresChangeFilter(
        type: PostgresChangeFilterType.eq,
        column: 'id',
        value: user.id,
      ),
      //Customer mengubah nama = tdk logout
      //Partner mengubah nama = tdk logout
      //Admin mengubah data profil partner = tdk logout
      //Role customer berubah menjadi partner setelah approval = logout dan login ulang
      callback: (payload) async {
        if (payload.oldRecord['role'] != 'partner' &&
            payload.newRecord['role'] == 'partner' &&
            mounted) {
          await supabase.auth.signOut();

          if (!mounted) return;

          //kamu mengakses Navigator milik MaterialApp melalui sebuah key global
          navigatorKey.currentState?.pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (context) => const SplashScreen(),
            ),
                (route) => false,
          );
        }
      },
    ).subscribe(); //perintah dari Supabase Realtime untuk mulai mengaktifkan subscription (langganan listener)
  }

  //lifecycle method Flutter
  @override
  void initState(){
    super.initState();
    //Mengecek role pengguna
    _updateCurrentRole();

    //Memasang listener perubahan autentikasi
    _authSubscription = Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      if (data.event == AuthChangeEvent.signedIn) {
        _updateCurrentRole();
        _listenToRoleChanges();
      }

      if (data.event == AuthChangeEvent.signedOut) {
        if (_profileChannel != null) {
          Supabase.instance.client.removeChannel(_profileChannel!);
          _profileChannel = null;
        }
        _isCustomer = false;
      }

      if (data.event == AuthChangeEvent.passwordRecovery) {
        isPasswordRecovery = true;
        _goToReset();
      }
    });

    // Pasang listener untuk sesi yang sudah login saat aplikasi dibuka (listener perubahan role)
    _listenToRoleChanges();
    // Mengecek apakah pengguna sedang melakukan password recovery
    if (isPasswordRecovery) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _goToReset());
    }
  }

  void _goToReset(){
    navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const ResetPasswordPage()),(route) =>false,
    );
  }

  //untuk membersihkan subscription Auth dan Realtime ketika MyApp sudah tidak digunakan
  @override
  void dispose() {
    _authSubscription?.cancel();

    if (_profileChannel != null) {
      Supabase.instance.client.removeChannel(_profileChannel!); //Menghentikan subscription autentikasi
      _profileChannel = null;
    }

    super.dispose();
  }

  Future<void> _updateCurrentRole() async {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;

    if (user == null) return;

    //note : eq itu WHERE klo di sql
    //.eq('id', user.id) = WHERE id = user.id (user.id yg lagi login)
    final profile = await supabase
        .from('profiles')
        .select('role')
        .eq('id', user.id)
        .maybeSingle();

    if (!mounted) return;

    setState(() {
      //variabel yang memengaruhi tampilan aplikasi
      _isCustomer = profile?['role'] == 'customer';
    });
  }

  @override
  Widget build(BuildContext context) {
    //otomatis mendengarkan perubahan pada themeNotifier, themeNotifier berubah ketika user mengganti tema
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeController.themeNotifier,
      builder: (context, currentTheme, child) {
        return MaterialApp(
          navigatorKey: navigatorKey,
          debugShowCheckedModeBanner: false,

          //sumber : sesi praktikum di kelas
          // LIGHT MODE
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            scaffoldBackgroundColor: Colors.white,
            colorScheme: ColorScheme.light(
              primary: Colors.black,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black87,
            ),
            appBarTheme: AppBarTheme(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
              elevation: 0,
            ),
            dividerColor: Colors.black12,
          ),

          // DARK MODE
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            scaffoldBackgroundColor: Color(0xFF121212), //Dark Charcoal
            colorScheme: ColorScheme.dark(
              primary: Colors.white,
              onPrimary: Colors.black,
              surface: Color(0xFF1E1E1E), //Charcoal
              onSurface: Colors.white,
            ),
            appBarTheme: AppBarTheme(
              backgroundColor: Color(0xFF1E1E1E),
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            dividerColor: Colors.white12,
          ),

          // tema yang sedang aktif
          //Kalau role Customer atau Admin, tema selalu Light Mode
          themeMode: _isCustomer ? currentTheme : ThemeMode.light,

          //selalu dimulai dari splash screen
          home: const SplashScreen(),
        );
      },
    );
  }
}


//Sumber : https://www.color-hex.com/color/10b981#10b981-color
//beberapa warna ada yang coba custome sendiri, cthnya 0xFF10B981
//FF = tingkat opacity (100% atau tidak transparan)
//10B981 = kode warna hijau