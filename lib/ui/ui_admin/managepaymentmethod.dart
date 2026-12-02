import 'package:flutter/material.dart';
import 'package:hotelapps/services/paymentmethodmanagement_service.dart';

class ManagePaymentMethodPage extends StatefulWidget {
  const ManagePaymentMethodPage({super.key});

  @override
  State<ManagePaymentMethodPage> createState() => _ManagePaymentMethodPageState();
}

class _ManagePaymentMethodPageState extends State<ManagePaymentMethodPage> {
  final PaymentMethodManagementService _service = PaymentMethodManagementService();

  List<Map<String, dynamic>> paymentMethods = [];
  bool isLoading = true;

  // Mengambil data metode pembayaran ketika halaman pertama kali dibuka
  @override
  void initState() {
    super.initState();
    _loadPaymentMethods();
  }

  // Mengambil seluruh metode pembayaran dari database
  Future<void> _loadPaymentMethods() async {
    try {
      final data = await _service.getPaymentMethods();

      if (!mounted) return;

      setState(() {
        paymentMethods = data;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load payment methods: $e')),
      );
    }
  }

  // Menampilkan dialog untuk menambahkan metode pembayaran baru
  Future<void> _showAddPaymentMethodDialog() async {
    final controller = TextEditingController();

    final methodName = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Add Payment Method'),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(
              labelText: 'Payment Method Name',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, controller.text.trim());
              },
              child: Text('Add'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (methodName == null || methodName.isEmpty) return;

    try {
      await _service.addPaymentMethod(methodName);
      await _loadPaymentMethods();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Payment method added successfully!'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to add payment method: $e')),
      );
    }
  }

  // Menghapus metode pembayaran setelah admin memberikan konfirmasi
  Future<void> _deletePaymentMethod(int id, String methodName) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Delete Payment Method'),
          content: Text(
            'Are you sure you want to delete "$methodName"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    try {
      await _service.deletePaymentMethod(id);
      await _loadPaymentMethods();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Payment method deleted successfully!'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Cannot delete this payment method because it is already used in transactions. You can deactivate it instead.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Manage Payment Method'),
        // Tombol untuk menambahkan metode pembayaran
        actions: [
          IconButton(
            icon: Icon(Icons.add),
            tooltip: 'Add Payment Method',
            onPressed: _showAddPaymentMethodDialog,
          ),
        ],
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : paymentMethods.isEmpty
          ? Center(child: Text('No payment methods found.'))
          : ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: paymentMethods.length,
        itemBuilder: (context, index) {
          final method = paymentMethods[index];
          final methodName = method['method_name'];
          final isActive = method['is_active'] == true;
          final isCard = methodName == 'Credit/Debit Card';

          return Card(
            margin: EdgeInsets.only(bottom: 12),
            child: ListTile(
              title: Text(
                methodName,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                isActive ? 'Active' : 'Non-active',
                style: TextStyle(color: isActive ? Colors.green : Colors.red),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Tombol untuk mengubah nama metode pembayaran
                  IconButton(
                    icon: Icon(Icons.edit_outlined),
                    onPressed: () async {
                      final controller = TextEditingController(text: methodName);

                      final newName = await showDialog<String>(
                        context: context,
                        builder: (dialogContext) {
                          return AlertDialog(
                            title: Text('Edit Payment Method'),
                            content: TextField(
                              controller: controller,
                              decoration: InputDecoration(
                                labelText: 'Payment Method Name',
                                border: OutlineInputBorder(),
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(dialogContext),
                                child: Text('Cancel'),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.pop(dialogContext, controller.text.trim());
                                },
                                child: Text('Save'),
                              ),
                            ],
                          );
                        },
                      );

                      controller.dispose();

                      if (newName == null || newName.isEmpty) return;

                      try {
                        await _service.updatePaymentMethod(
                          method['id'],
                          newName,
                        );

                        await _loadPaymentMethods();

                        if (!mounted) return;

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Payment method updated successfully!'),
                          ),
                        );
                      } catch (e) {
                        if (!mounted) return;

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Failed to update payment method: $e')),
                        );
                      }
                    },
                  ),
                  // Metode Credit/Debit Card tidak dapat dihapus atau dinonaktifkan
                  if (!isCard)
                    IconButton(
                      icon: Icon(Icons.delete_outline, color: Colors.red),
                      tooltip: 'Delete Payment Method',
                      onPressed: () {
                        _deletePaymentMethod(
                          method['id'],
                          methodName,
                        );
                      },
                    ),
                  // Switch untuk mengaktifkan atau menonaktifkan metode pembayaran
                  if (!isCard)
                    Switch(
                      value: isActive,
                      onChanged: (value) async {
                        try {
                          await _service.updatePaymentMethodStatus(
                            method['id'],
                            value,
                          );
                          await _loadPaymentMethods();
                        } catch (e) {
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Failed to update status: $e'),
                            ),
                          );
                        }
                      },
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}