import 'package:flutter/material.dart';

class PriceFilterPopup extends StatefulWidget {
  final String? selectedPrice;
  final Function(String?) onApply;

  const PriceFilterPopup({
    super.key,
    required this.selectedPrice,
    required this.onApply,
  });

  @override
  State<PriceFilterPopup> createState() => _PriceFilterPopupState();
}

class _PriceFilterPopupState extends State<PriceFilterPopup> {
  // Daftar kategori rentang harga per malam
  static const categories = [
    '< Rp 500.000',
    'Rp 500.000 - 1.500.000',
    '> Rp 1.500.000',
  ];

  String? selected;

  @override
  void initState() {
    super.initState();
    // Mengatur pilihan awal berdasarkan filter harga yang sudah dipilih sebelumnya
    selected = widget.selectedPrice;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final textColor = Theme.of(context).colorScheme.onSurface;

    return Card(
      color: Theme.of(context).cardColor,
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Container(
        width: 260,
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Harga / malam',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: textColor,
              ),
            ),
            Divider(),
            // Menampilkan pilihan rentang harga menggunakan Radio
            RadioGroup<String>(
              groupValue: selected,
              onChanged: (v) => setState(() => selected = v),
              child: Column(
                children: [
                  for (final c in categories)
                    RadioListTile<String>(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      activeColor: Color(0xFF10B981),
                      title: Text(
                        c,
                        style: TextStyle(
                          fontSize: 13,
                          color: textColor,
                        ),
                      ),
                      value: c,
                    ),
                ],
              ),
            ),
            Divider(),
            // Tombol untuk menghapus pilihan atau menerapkan filter harga
            Row(
              children: [
                TextButton(
                  onPressed: () => setState(() => selected = null),
                  child: Text(
                    'Reset',
                    style: TextStyle(
                      color: Colors.grey,
                    ),
                  ),
                ),
                Spacer(),
                ElevatedButton(
                  onPressed: () => widget.onApply(selected),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF10B981),
                    foregroundColor: Colors.white,
                  ),
                  child: Text('Apply'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
