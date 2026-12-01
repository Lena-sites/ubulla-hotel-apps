import 'package:flutter/material.dart';
import 'package:hotelapps/ui/screens/home.dart';
import 'package:hotelapps/ui/screens/search.dart';
import 'package:hotelapps/ui/screens/booking.dart';
import 'package:hotelapps/ui/screens/profile.dart';

class BottomNavigation extends StatelessWidget{
  final int currentIndex;

  const BottomNavigation({
    super.key,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context){
    //dark atau light mode
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BottomNavigationBar(
      currentIndex: currentIndex,
      type: BottomNavigationBarType.fixed,
      backgroundColor: Theme.of(context).cardColor,
      selectedItemColor: const Color(0xFF10B981),
      unselectedItemColor: isDark ? Colors.white60 : Colors.grey,
      onTap: (index) {
        if (index == 0) {
          navigateToPage(context, const HomePage());
        } else if (index == 1) {
          navigateToPage(context, const SearchPage());
        } else if (index == 2) {
          navigateToPage(context, const BookingPage());
        } else if (index == 3) {
          navigateToPage(context, const ProfilePage());
        }
      },
      items: [
        BottomNavigationBarItem(
          icon: AnimatedScale(
            scale: currentIndex == 0 ? 1.2 : 1.0,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutBack,
            child: const Icon(Icons.home_outlined),
          ),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: AnimatedScale(
            scale: currentIndex == 1 ? 1.2 : 1.0,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutBack,
            child: const Icon(Icons.search),
          ),
          label: 'Search',
        ),
        BottomNavigationBarItem(
          icon: AnimatedScale(
            scale: currentIndex == 2 ? 1.2 : 1.0,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutBack,
            child: const Icon(Icons.receipt_long_outlined),
          ),
          label: 'Booking',
        ),
        BottomNavigationBarItem(
          icon: AnimatedScale(
            scale: currentIndex == 3 ? 1.2 : 1.0,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutBack,
            child: const Icon(Icons.person),
          ),
          label: 'Profile',
        ),
      ],
    );
  }


  //fungsi navigasi animasi
  void navigateToPage(BuildContext context, Widget page) {
    Navigator.push(
      context,
      //kita mengatur sendiri bagaimana halaman baru muncul
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => page,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final slideAnimation = Tween<Offset>(
            begin: const Offset(0.15, 0),
            end: Offset.zero,
          ).animate(
            CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOut,
            ),
          );

          //Membuat animasi fade
          //menggabungkan dua animasi
          return FadeTransition( //membuat halaman perlahan terlihat
            opacity: animation,
            //membuat halaman bergerak dari kanan ke posisi normal
            child: SlideTransition(
              position: slideAnimation,
              child: child,
            ),
          );
        },
        //Mengatur durasi
        transitionDuration: const Duration(milliseconds: 300), //0,3 detik
      ),
    );
  }
}