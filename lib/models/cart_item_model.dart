class CartItem {
  final String id;
  final String name;
  final String imagePath;
  final double price;
  final String vendorId;
  int quantity;

  CartItem({
    required this.id,
    required this.name,
    required this.imagePath,
    required this.price,
    required this.vendorId,
    this.quantity = 1,
  });
}
