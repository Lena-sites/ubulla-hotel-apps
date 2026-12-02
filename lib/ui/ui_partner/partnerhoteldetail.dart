import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:hotelapps/models/hotels.dart';
import 'package:hotelapps/models/hotelrooms.dart';
import 'package:hotelapps/services/partnerhotel_service.dart';

class PartnerHotelDetailPage extends StatefulWidget {
  final Hotels hotel;

  const PartnerHotelDetailPage({
    super.key,
    required this.hotel,
  });

  @override
  State<PartnerHotelDetailPage> createState() => _PartnerHotelDetailPageState();
}

class _PartnerHotelDetailPageState extends State<PartnerHotelDetailPage> {
  final PartnerHotelService _service = PartnerHotelService();

  static const Color primaryColor = Color(0xFF10B981);

  List<Map<String, dynamic>> hotelGallery = [];
  bool isLoadingGallery = true;

  late String hotelName;
  late String hotelAddress;
  late String hotelCity;
  late String hotelCountry;
  late double hotelLatitude;
  late double hotelLongitude;
  late int hotelStars;
  late String hotelDescription;
  late String hotelImageUrl;
  late List<String> hotelFacilities;
  late List<HotelRooms> hotelRooms;

  bool isUploadingImage = false;
  bool isAddingGalleryPhotos = false;

  final List<String> availableFacilities = [
    'Swimming Pool',
    'WiFi',
    'Restaurant',
    'Parking',
    'Meeting Room',
    'Fitness Center',
  ];

  // Mengisi data hotel dari halaman sebelumnya dan memuat galeri saat halaman dibuka
  @override
  void initState() {
    super.initState();

    hotelName = widget.hotel.name;
    hotelAddress = widget.hotel.address;
    hotelCity = widget.hotel.city;
    hotelCountry = widget.hotel.country;
    hotelLatitude = widget.hotel.latitude;
    hotelLongitude = widget.hotel.longitude;
    hotelStars = widget.hotel.hotelStars ?? 3;
    hotelDescription = widget.hotel.details;
    hotelImageUrl = widget.hotel.imageUrl;
    hotelFacilities = List<String>.from(widget.hotel.facilities);
    hotelRooms = List<HotelRooms>.from(widget.hotel.rooms);
    loadHotelGallery();
  }

  //fungsi Add Photos Gallery, mengunggahnya ke Supabase Storage, lalu menyimpan URL-nya ke tabel galeri
  Future<void> addGalleryPhotos() async {
    final List<XFile> images = await ImagePicker().pickMultiImage(
      imageQuality: 80,
    );

    if (images.isEmpty) return;

    setState(() {
      isAddingGalleryPhotos = true;
    });

    try {
      final supabase = Supabase.instance.client;

      for (final image in images) {
        final imageBytes = await image.readAsBytes();

        final fileName = '${DateTime.now().microsecondsSinceEpoch}_${image.name}';

        final storagePath = '${widget.hotel.id}/$fileName';

        await supabase.storage
            .from('hotel-images')
            .uploadBinary(
          storagePath,
          imageBytes,
          fileOptions: FileOptions(
            contentType: image.mimeType ?? 'image/jpeg',
            upsert: false,
          ),
        );

        final imageUrl = supabase.storage
            .from('hotel-images')
            .getPublicUrl(storagePath);

        await _service.addHotelGalleryImage(
          hotelId: widget.hotel.id,
          imageUrl: imageUrl,
        );
      }

      await loadHotelGallery();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gallery photos added successfully!'),
          backgroundColor: primaryColor,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to add gallery photos: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isAddingGalleryPhotos = false;
        });
      }
    }
  }

  //Menghapus foto dari Supabase Storage sekaligus menghapus datanya dari tabel hotel_gallery
  Future<void> deleteGalleryPhoto(Map<String, dynamic> photo) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Delete Photo'),
          content: Text(
            'Are you sure you want to delete this gallery photo?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      final supabase = Supabase.instance.client;
      final imageUrl = photo['image_url'] as String;

      // Mengambil lokasi file dari URL Storage
      final pathSegments = Uri.parse(imageUrl).pathSegments;
      final bucketIndex = pathSegments.indexOf('hotel-images');

      if (bucketIndex == -1 || bucketIndex == pathSegments.length - 1) {
        throw Exception('Invalid gallery image URL');
      }

      final storagePath = pathSegments.sublist(bucketIndex + 1).join('/');

      // Hapus file dari Supabase Storage
      await supabase.storage.from('hotel-images').remove([storagePath]);

      // Hapus record dari tabel hotel_gallery
      await _service.deleteHotelGalleryImage(
        photo['id'] as int,
      );

      await loadHotelGallery();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gallery photo deleted successfully!'),
          backgroundColor: primaryColor,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete gallery photo: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Menyimpan perubahan informasi hotel dan kamar ke Supabase, lalu memperbarui tampilan halaman
  Future<void> saveHotelChanges({
    String? name,
    String? address,
    String? city,
    String? country,
    double? latitude,
    double? longitude,
    int? stars,
    String? description,
    String? imageUrl,
    List<String>? facilities,
    List<HotelRooms>? rooms,
  }) async {
    final newRooms = rooms ?? hotelRooms;

    try {
      await _service.updatePartnerHotel(
        hotelId: widget.hotel.id,
        name: name ?? hotelName,
        address: address ?? hotelAddress,
        city: city ?? hotelCity,
        country: country ?? hotelCountry,
        latitude: latitude ?? hotelLatitude,
        longitude: longitude ?? hotelLongitude,
        hotelStars: stars ?? hotelStars,
        description: description ?? hotelDescription,
        imageUrl: imageUrl ?? hotelImageUrl,
        facilities: facilities ?? hotelFacilities,
        rooms: newRooms.map((room) {
          return {
            'room_type': room.roomType,
            'total_rooms': room.totalRooms,
            'price_per_night': room.pricePerNight,
          };
        }).toList(),
      );

      if (!mounted) return;

      setState(() {
        hotelName = name ?? hotelName;
        hotelAddress = address ?? hotelAddress;
        hotelCity = city ?? hotelCity;
        hotelCountry = country ?? hotelCountry;
        hotelLatitude = latitude ?? hotelLatitude;
        hotelLongitude = longitude ?? hotelLongitude;
        hotelStars = stars ?? hotelStars;
        hotelDescription = description ?? hotelDescription;
        hotelImageUrl = imageUrl ?? hotelImageUrl;
        hotelFacilities = facilities ?? hotelFacilities;
        hotelRooms = newRooms;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Hotel information updated successfully!'),
          backgroundColor: primaryColor,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update hotel: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Menampilkan dialog untuk mengedit teks informasi hotel
  Future<void> editText({
    required String title,
    required String label,
    required String currentValue,
    required Function(String) onSave,
    int maxLines = 1,
  }) async {
    final controller = TextEditingController(text: currentValue);

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: TextField(
            controller: controller,
            maxLines: maxLines,
            decoration: InputDecoration(
              labelText: label,
              border: OutlineInputBorder(),
              alignLabelWithHint: maxLines > 1,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                final value = controller.text.trim();

                if (value.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('This field cannot be empty'),
                    ),
                  );
                  return;
                }

                Navigator.pop(dialogContext);
                onSave(value);
              },
              child: Text('Save'),
            ),
          ],
        );
      },
    );
  }

  // Edit nama hotel
  Future<void> editHotelName() async {
    await editText(
      title: 'Edit Hotel Name',
      label: 'Hotel Name',
      currentValue: hotelName,
      onSave: (value) {
        saveHotelChanges(name: value);
      },
    );
  }

  // Edit alamat
  Future<void> editHotelAddress() async {
    await editText(
      title: 'Edit Hotel Address',
      label: 'Address',
      currentValue: hotelAddress,
      maxLines: 2,
      onSave: (value) {
        saveHotelChanges(address: value);
      },
    );
  }

  // Edit kota
  Future<void> editHotelCity() async {
    await editText(
      title: 'Edit Hotel City',
      label: 'City',
      currentValue: hotelCity,
      onSave: (value) {
        saveHotelChanges(city: value);
      },
    );
  }

  // Edit negara
  Future<void> editHotelCountry() async {
    await editText(
      title: 'Edit Hotel Country',
      label: 'Country',
      currentValue: hotelCountry,
      onSave: (value) {
        saveHotelChanges(country: value);
      },
    );
  }

  // Edit koordinat
  Future<void> editHotelCoordinates() async {
    final latitudeController = TextEditingController(
      text: hotelLatitude.toString(),
    );

    final longitudeController = TextEditingController(
      text: hotelLongitude.toString(),
    );

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Edit Hotel Coordinates'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: latitudeController,
                keyboardType: TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Latitude',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 12),
              TextField(
                controller: longitudeController,
                keyboardType: TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Longitude',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                final latitude = double.tryParse(
                  latitudeController.text.trim(),
                );

                final longitude = double.tryParse(
                  longitudeController.text.trim(),
                );

                if (latitude == null ||
                    longitude == null ||
                    latitude < -90 ||
                    latitude > 90 ||
                    longitude < -180 ||
                    longitude > 180) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please enter valid coordinates'),
                    ),
                  );
                  return;
                }

                Navigator.pop(dialogContext);

                saveHotelChanges(
                  latitude: latitude,
                  longitude: longitude,
                );
              },
              child: Text('Save'),
            ),
          ],
        );
      },
    );
  }

  // Edit jumlah bintang
  Future<void> editHotelStars() async {
    int selectedStars = hotelStars;

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text('Edit Hotel Stars'),
              content: DropdownButtonFormField<int>(
                value: selectedStars,
                decoration: InputDecoration(
                  labelText: 'Hotel Stars',
                  border: OutlineInputBorder(),
                ),

                //untuk membuat pilihan jumlah bintang hotel dari 1 sampai 5 bintang secara otomatis
                items: List.generate(5, (index) {
                  final stars = index + 1;
                  return DropdownMenuItem(
                    value: stars,
                    child: Text('$stars Stars'),
                  );
                }),
                onChanged: (value) {
                  if (value != null) {
                    setDialogState(() {
                      selectedStars = value;
                    });
                  }
                },
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    Navigator.pop(dialogContext);
                    saveHotelChanges(stars: selectedStars);
                  },
                  child: Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Edit deskripsi
  Future<void> editHotelDescription() async {
    await editText(
      title: 'Edit Description',
      label: 'Hotel Description',
      currentValue: hotelDescription,
      maxLines: 5,
      onSave: (value) {
        saveHotelChanges(description: value);
      },
    );
  }

  // Edit fasilitas
  Future<void> editHotelFacilities() async {
    List<String> selectedFacilities = List.from(hotelFacilities);

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text('Edit Hotel Facilities'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: availableFacilities.map((facility) {
                    return CheckboxListTile(
                      title: Text(facility),
                      value: selectedFacilities.contains(facility),
                      contentPadding: EdgeInsets.zero,
                      activeColor: primaryColor,
                      controlAffinity: ListTileControlAffinity.leading,
                      onChanged: (checked) {
                        setDialogState(() {
                          if (checked == true) {
                            selectedFacilities.add(facility);
                          } else {
                            selectedFacilities.remove(facility);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    Navigator.pop(dialogContext);
                    saveHotelChanges(facilities: selectedFacilities);
                  },
                  child: Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Edit jumlah kamar dan harga
  Future<void> editRoom(HotelRooms room) async {
    final quantityController = TextEditingController(
      text: room.totalRooms.toString(),
    );

    final priceController = TextEditingController(
      text: room.pricePerNight.toString(),
    );

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Edit ${room.roomType} Room'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: quantityController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Total Rooms',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 12),
              TextField(
                controller: priceController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Price per Night (IDR)',
                  prefixText: 'Rp ',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                final quantity = int.tryParse(
                  quantityController.text.trim(),
                );

                final price = int.tryParse(
                  priceController.text.trim(),
                );

                if (quantity == null ||
                    price == null ||
                    quantity < 0 ||
                    price < 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please enter valid room quantity and price'),
                    ),
                  );
                  return;
                }

                final updatedRooms = hotelRooms.map((item) {
                  if (item.id == room.id) {
                    return HotelRooms(
                      id: item.id,
                      hotelId: item.hotelId,
                      roomType: item.roomType,
                      totalRooms: quantity,
                      pricePerNight: price,
                      currency: 'IDR',
                    );
                  }

                  return item;
                }).toList();

                Navigator.pop(dialogContext);

                saveHotelChanges(rooms: updatedRooms);
              },
              child: Text('Save'),
            ),
          ],
        );
      },
    );
  }

  // Ganti foto hotel
  Future<void> editHotelImage() async {
    final XFile? image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (image == null) return;

    setState(() {
      isUploadingImage = true;
    });

    try {
      final supabase = Supabase.instance.client;
      final imageBytes = await image.readAsBytes();

      final fileName = '${DateTime.now().millisecondsSinceEpoch}_${image.name}';

      await supabase.storage
          .from('hotel-images')
          .uploadBinary(
        fileName,
        imageBytes,
        fileOptions: FileOptions(
          contentType: image.mimeType ?? 'image/jpeg',
          upsert: false,
        ),
      );

      final imageUrl = supabase.storage.from('hotel-images').getPublicUrl(fileName);

      await _service.updatePartnerHotelImage(
        hotelId: widget.hotel.id,
        imageUrl: imageUrl,
      );

      if (!mounted) return;

      setState(() {
        hotelImageUrl = imageUrl;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Hotel photo updated successfully!'),
          backgroundColor: primaryColor,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to upload hotel image: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isUploadingImage = false;
        });
      }
    }
  }

  Future<void> loadHotelGallery() async {
    try {
      final result = await _service.getHotelGallery(widget.hotel.id);

      if (!mounted) return;

      setState(() {
        hotelGallery = result;
        isLoadingGallery = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoadingGallery = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load gallery: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }


  Future<void> addRoom() async {
    // Simpan ScaffoldMessenger dari halaman utama sebelum dialog dibuka.
    final messenger = ScaffoldMessenger.of(context);

    final existingRoomTypes = hotelRooms.map((room) => room.roomType).toList();

    final availableRoomTypes = ['Standard', 'Deluxe', 'Suite']
        .where((type) => !existingRoomTypes.contains(type))
        .toList();

    if (availableRoomTypes.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('All room types have been added.'),
        ),
      );
      return;
    }

    String selectedRoomType = availableRoomTypes.first;

    final quantityController = TextEditingController();
    final priceController = TextEditingController();

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: Text('Add Room Type'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<String>(
                      value: selectedRoomType,
                      decoration: InputDecoration(
                        labelText: 'Room Type',
                        border: OutlineInputBorder(),
                      ),
                      items: availableRoomTypes.map((type) {
                        return DropdownMenuItem(
                          value: type,
                          child: Text(type),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            selectedRoomType = value;
                          });
                        }
                      },
                    ),
                    SizedBox(height: 14),
                    TextField(
                      controller: quantityController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Total Rooms',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    SizedBox(height: 14),
                    TextField(
                      controller: priceController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Price per Night',
                        prefixText: 'Rp ',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () async {
                    final quantity = int.tryParse(
                      quantityController.text.trim(),
                    );

                    final price = int.tryParse(
                      priceController.text.trim(),
                    );

                    if (quantity == null ||
                        price == null ||
                        quantity < 0 ||
                        price < 0 ||
                        (quantity > 0 && price == 0)) {
                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Enter valid room quantity and price.',
                          ),
                        ),
                      );
                      return;
                    }

                    Navigator.pop(dialogContext);

                    try {
                      await _service.addPartnerHotelRoom(
                        hotelId: widget.hotel.id,
                        roomType: selectedRoomType,
                        totalRooms: quantity,
                        pricePerNight: price,
                      );

                      final updatedRooms = await Supabase
                          .instance.client
                          .from('hotel_rooms')
                          .select('*, hotel_prices(*)')
                          .eq('hotel_id', widget.hotel.id);

                      final newRoomList = updatedRooms
                          .map<HotelRooms>(
                            (room) => HotelRooms.fromJson(room),
                      )
                          .toList();

                      if (!mounted) return;

                      setState(() {
                        hotelRooms = newRoomList;
                      });

                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(
                            '$selectedRoomType room added successfully!',
                          ),
                          backgroundColor: primaryColor,
                        ),
                      );
                    } catch (e) {
                      if (!mounted) return;

                      messenger.showSnackBar(
                        SnackBar(
                          content: Text('Failed to add room: $e'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                  child: Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );

    quantityController.dispose();
    priceController.dispose();
  }

  //Buat tampilan Gallery Photos
  Widget buildHotelGallery() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Gallery Photos',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              ElevatedButton.icon(
                onPressed: isAddingGalleryPhotos
                    ? null
                    : addGalleryPhotos,
                icon: isAddingGalleryPhotos
                    ? const SizedBox(
                  width: 15,
                  height: 15,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : const Icon(Icons.add_photo_alternate_outlined),
                label: Text(
                  isAddingGalleryPhotos ? 'Uploading...' : 'Add Photos',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          if (isLoadingGallery)
            Center(
              child: CircularProgressIndicator(
                color: primaryColor,
              ),
            )
          else if (hotelGallery.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text('No gallery photos available.'),
              ),
            )
          else
            SizedBox(
              height: 135,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: hotelGallery.length,
                separatorBuilder: (context, index) => SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final photo = hotelGallery[index];

                  return SizedBox(
                    width: 165,
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            photo['image_url'],
                            width: 165,
                            height: 135,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: 165,
                                height: 135,
                                color: Colors.grey.shade200,
                                child: Icon(
                                  Icons.broken_image_outlined,
                                  size: 35,
                                  color: Colors.grey,
                                ),
                              );
                            },
                          ),
                        ),

                        Positioned(
                          top: 7,
                          right: 7,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: IconButton(
                              onPressed: () => deleteGalleryPhoto(photo),
                              icon: Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                                size: 20,
                              ),
                              constraints: BoxConstraints(
                                minWidth: 36,
                                minHeight: 36,
                              ),
                              padding: EdgeInsets.zero,
                              tooltip: 'Delete photo',
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

          SizedBox(height: 8),

          Text(
            '${hotelGallery.length} photos',
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // Widget tombol pensil
  Widget editButton(VoidCallback onPressed) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(
        Icons.edit_outlined,
        size: 19,
        color: Colors.grey,
      ),
      tooltip: 'Edit',
    );
  }

  // Widget informasi hotel
  Widget informationTile({
    required IconData icon,
    required String title,
    required String value,
    required VoidCallback onEdit,
  }) {
    return Row(
      children: [
        Icon(icon, color: Colors.grey, size: 22),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 12,
                ),
              ),
              SizedBox(height: 4),
              Text(value, style: TextStyle(fontWeight: FontWeight.w500)),
            ],
          ),
        ),
        editButton(onEdit),
      ],
    );
  }

  // Widget judul section
  Widget sectionTitle(String title, VoidCallback onEdit) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        editButton(onEdit),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F3EC),
      appBar: AppBar(
        title: Text('Hotel Details',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF394438),
          ),
        ),
        backgroundColor: Color(0xFFF5F3EC),
        foregroundColor: Color(0xFF394438),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HOTEL IMAGE
            Stack(
              children: [
                Image.network(
                  hotelImageUrl,
                  width: double.infinity,
                  height: 230,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: double.infinity,
                      height: 230,
                      color: Colors.grey.shade200,
                      child: Icon(
                        Icons.hotel,
                        size: 65,
                        color: Colors.grey,
                      ),
                    );
                  },
                ),
                Positioned(
                  right: 16,
                  bottom: 16,
                  child: ElevatedButton.icon(
                    onPressed: isUploadingImage ? null : editHotelImage,
                    icon: isUploadingImage
                        ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                        : Icon(Icons.edit_outlined, size: 18),
                    label: Text(
                      isUploadingImage ? 'Uploading...' : 'Change Photo',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: primaryColor,
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(18, 18, 18, 0),
              child: buildHotelGallery(),
            ),
            Padding(
              padding: EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // HOTEL NAME
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          hotelName,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      editButton(editHotelName),
                    ],
                  ),

                  SizedBox(height: 8),

                  Row(
                    children: [
                      Icon(
                        Icons.location_on,
                        color: primaryColor,
                        size: 19,
                      ),
                      SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          '$hotelCity, $hotelCountry',
                          style: TextStyle(
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 14),

                  // STARS AND STATUS
                  Row(
                    children: [
                      Icon(
                        Icons.star,
                        color: Colors.amber,
                      ),
                      SizedBox(width: 5),
                      Text(
                        '$hotelStars Star Hotel',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      editButton(editHotelStars),
                      Spacer(),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: widget.hotel.status == 'Active'
                              ? Colors.green.withOpacity(0.1)
                              : Colors.orange.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          widget.hotel.status,
                          style: TextStyle(
                            color: widget.hotel.status == 'Active'
                                ? Colors.green
                                : Colors.orange,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 24),

                  // HOTEL INFORMATION
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hotel Information',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 16),

                        informationTile(
                          icon: Icons.location_on_outlined,
                          title: 'Address',
                          value: hotelAddress,
                          onEdit: editHotelAddress,
                        ),

                        Divider(height: 28),

                        informationTile(
                          icon: Icons.location_city_outlined,
                          title: 'City',
                          value: hotelCity,
                          onEdit: editHotelCity,
                        ),

                        Divider(height: 28),

                        informationTile(
                          icon: Icons.public,
                          title: 'Country',
                          value: hotelCountry,
                          onEdit: editHotelCountry,
                        ),

                        Divider(height: 28),

                        informationTile(
                          icon: Icons.map_outlined,
                          title: 'Coordinates',
                          value: '$hotelLatitude, $hotelLongitude',
                          onEdit: editHotelCoordinates,
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 20),

                  // DESCRIPTION
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        sectionTitle(
                          'About Hotel',
                          editHotelDescription,
                        ),
                        SizedBox(height: 12),
                        Text(
                          hotelDescription.isNotEmpty ? hotelDescription : 'No description available.',
                          style: TextStyle(
                            color: Colors.grey.shade700,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20),
                  // FACILITIES
                  Container(
                    width: double.infinity,
                    padding:  EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        sectionTitle(
                          'Hotel Facilities',
                          editHotelFacilities,
                        ),
                        SizedBox(height: 14),

                        if (hotelFacilities.isEmpty)
                           Text('No facilities added.')
                        else
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: hotelFacilities.map((facility) {
                              return Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 9,
                                ),
                                decoration: BoxDecoration(
                                  color: primaryColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  facility,
                                  style: TextStyle(
                                    color: primaryColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                      ],
                    ),
                  ),
                  SizedBox(height: 24),

                  // ROOM DETAILS
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Room Details & Pricing',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: addRoom,
                        icon: Icon(Icons.add, size: 18),
                        label: Text('Add Room'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),

                  ...hotelRooms.map((room) {
                    final available = room.totalRooms > 0;

                    return Card(
                      color: Colors.white,
                      elevation: 1,
                      margin: EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.bed_outlined,
                                  color: primaryColor,
                                  size: 23,
                                ),
                                SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    room.roomType,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Text(
                                  available ? 'Available' : 'Unavailable',
                                  style: TextStyle(
                                    color: available ? Colors.green : Colors.red,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                                editButton(() => editRoom(room)),
                              ],
                            ),

                            SizedBox(height: 12),

                            Row(
                              mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Total Rooms',
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                Text(
                                  '${room.totalRooms} Rooms',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 8),

                            Row(
                              mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Price per Night',
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                Text(
                                  'Rp ${room.pricePerNight}',
                                  style: TextStyle(
                                    color: primaryColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }),

                  SizedBox(height: 24),

                  // HOTEL CATEGORY
                  Text(
                    'Hotel Category',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),

                  Text(
                    hotelStars == 5 ? 'Recommended' : 'New',
                    style: TextStyle(
                      color: primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}