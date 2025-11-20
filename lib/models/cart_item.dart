import 'product.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({
    required this.product,
    this.quantity = 1,
  });

  double get totalPrice => product.price * quantity;
  
  String get formattedTotal => '${totalPrice.toStringAsFixed(2)} €';

  Map<String, dynamic> toJson() {
    return {
      'product': {
        'id': product.id,
        'title': product.title,
        'price': product.price,
        'image': product.image,
      },
      'quantity': quantity,
    };
  }

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      product: Product(
        id: json['product']['id'],
        title: json['product']['title'],
        price: json['product']['price'],
        description: '',
        category: '',
        image: json['product']['image'],
        rating: Rating(rate: 0, count: 0),
      ),
      quantity: json['quantity'],
    );
  }
}