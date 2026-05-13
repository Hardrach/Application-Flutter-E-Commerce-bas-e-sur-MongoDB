class Product {
  final String id;
  final String title;
  final String description;
  final double price;
  final int? totalSales;
  final int? totalQuantity;
  final double? totalRevenue;
  final double rating;
  final int reviewCount;
  final String? country;

  Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    this.totalSales,
    this.totalQuantity,
    this.totalRevenue,
    this.rating = 4.5, // Default mock rating
    this.reviewCount = 0,
    this.country,
  });

  // Method to get the local image asset path based on product name
  String get localImagePath {
    String normalizedTitle = title.toUpperCase().trim();
    return _localImageMap[normalizedTitle] ?? 'assets/images/producttest.jpg';
  }

  // Check if the product has a local image
  bool get hasLocalImage {
    String normalizedTitle = title.toUpperCase().trim();
    return _localImageMap.containsKey(normalizedTitle);
  }

  // Local image mapping
  static const Map<String, String> _localImageMap = {
    'DOTCOM POSTAGE': 'assets/images/dotcom_postage.jpg',
    'REGENCY CAKESTAND 3 TIER': 'assets/images/regency_cakestand.jpg',
    'WHITE HANGING HEART T-LIGHT HOLDER':
        'assets/images/heart_tlight_holder.jpg',
    'PARTY BUNTING': 'assets/images/party_bunting.jpg',
    'JUMBO BAG RED RETROSPOT': 'assets/images/jumbo_bag_red.jpg',
    'RABBIT NIGHT LIGHT': 'assets/images/rabbit_night_light.jpg',
    'PAPER CHAIN KIT 50\'S CHRISTMAS':
        'assets/images/paper_chain_christmas.jpg',
    'ASSORTED COLOUR BIRD ORNAMENT': 'assets/images/bird_ornament.jpg',
    'CHILLI LIGHTS': 'assets/images/chilli_lights.jpg',
    'SPOTTY BUNTING': 'assets/images/spotty_bunting.jpg',
    'BLACK RECORD COVER FRAME': 'assets/images/record_cover_frame.jpg',
    'PICNIC BASKET WICKER 60 PIECES': 'assets/images/picnic_basket.jpg',
    'SET OF 3 CAKE TINS PANTRY DESIGN': 'assets/images/cake_tins_pantry.jpg',
    'JAM MAKING SET WITH JARS': 'assets/images/jam_making_set.jpg',
    'LUNCH BAG RED RETROSPOT': 'assets/images/lunch_bag_red.jpg',
  };
}
