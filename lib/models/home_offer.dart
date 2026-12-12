import 'product.dart';

class HomeOffer {
  final int id;
  final String name;
  final String size;
  final String image;
  final double price;
  final double oldPrice;

  const HomeOffer({
    required this.id,
    required this.name,
    required this.size,
    required this.image,
    required this.price,
    required this.oldPrice,
  });

  /// The same offer as a Product, so it can go into the cart (CartService)
  /// like any API product. The image is an asset path (see ProductImage).
  Product toProduct() {
    return Product(
      id: id,
      title: name,
      description: '',
      category: 'offers',
      price: price,
      discountPercentage: (1 - price / oldPrice) * 100,
      rating: 0,
      stock: 10,
      brand: size,
      thumbnail: image,
      images: [image],
    );
  }
}

const List<HomeOffer> todayOffers = [
  HomeOffer(
    id: 1001,
    name: 'مكرونة قواقع',
    size: '400 جم',
    image: 'assets/images/products/pasta.png',
    price: 15,
    oldPrice: 22,
  ),
  HomeOffer(
    id: 1002,
    name: 'خبز توست هارفست',
    size: '400 جم',
    image: 'assets/images/products/bread_type4.png',
    price: 10,
    oldPrice: 19,
  ),
  HomeOffer(
    id: 1003,
    name: 'أرز بسمتي',
    size: '1 كجم',
    image: 'assets/images/products/rice.png',
    price: 24,
    oldPrice: 30,
  ),
  HomeOffer(
    id: 1004,
    name: 'فراولة طازجة',
    size: '250 جم',
    image: 'assets/images/products/strawberry.png',
    price: 12,
    oldPrice: 16,
  ),
];
