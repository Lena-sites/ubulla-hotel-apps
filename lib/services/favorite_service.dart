import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:hotelapps/models/hotels.dart';

class FavoriteService {
  final supabase = Supabase.instance.client;

  //mengambil daftar hotel favorit milik user
  Future<List<Hotels>> getFavorites() async {
    final user = supabase.auth.currentUser!;

    //Mengambil data hotel yang berelasi dengan favorites menggunakan inner join
    final response = await supabase.from('favorites').select(
      'hotels!inner(*, hotel_rooms(*, hotel_prices(*)), hotel_categories(category_name))',
    ).eq('user_id', user.id)
        .eq('hotels.status', 'Active');

    return response.map<Hotels>((favorite) {
      return Hotels.fromJson(favorite['hotels']);
    }).toList();
  }

  //menambahkan hotel ke favorite
  Future<void> addFavorite(int hotelId) async{
    final user = supabase.auth.currentUser!;

    await supabase.from('favorites').insert({
      'user_id': user.id,
      'hotel_id': hotelId,
    });
  }

  //Menghapus hotel dari Favorite
  Future<void> removeFavorite(int hotelId) async{
    final user = supabase.auth.currentUser!;

    await supabase.from('favorites').delete().eq('user_id', user.id).eq('hotel_id', hotelId);
  }
}