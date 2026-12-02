class PaymentMethods {
  //atribut
  final int id;
  final String methodName;
  final String? imageUrl;
  final bool isActive;

  //constructor
  PaymentMethods({
    required this.id,
    required this.methodName,
    this.imageUrl,
    required this.isActive,
  });

  //membuat objek PaymentMethods dari data JSON
  factory PaymentMethods.fromJson(Map<String, dynamic> json) {
    return PaymentMethods(
      id: (json['id'] as num).toInt(),
      methodName: json['method_name'] ?? '',
      imageUrl: json['image_url'],
      isActive: json['is_active'] ?? true,
    );
  }
}