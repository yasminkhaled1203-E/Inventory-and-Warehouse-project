import 'entity.dart';
import 'trackable.dart';
import 'supplier.dart';
class Product extends Entity implements Trackable {
  static int lowStockLimit = 5;
  double _price;
  String _category;
  int _supplierID;
  final Set<String> _tags;
  final List<String> _events = [];

  Product(super.id , super.name, double price, String category, int supplierID,
      Set<String> tags)
      : _price = checkPrice(price),
        _category = checkCategory(category),
        _supplierID = supplierID,
        _tags = tags;


  Product.info(String name, double price)
      : this(Entity.nextId(), name, price, 'General', 0, <String>{});

  static double checkPrice(double productprice) {
    if (productprice < 0) {
      throw ArgumentError('Invalid,Price cannot be negative.');
    }
    return productprice;
  }

  static String checkCategory(String productcategory) {
    if (productcategory.trim().isEmpty) {
      throw ArgumentError('Category cannot be empty.');
    }
    return productcategory.trim();
  }
  double get price => _price;
  set price(double p) => _price = checkPrice(p);
  String get category => _category;
  set category(String c) => _category = checkCategory(c);
  int get supplierID => _supplierID;
  set supplierID(int id) => _supplierID = id;
  Set<String> get tags => _tags;

  @override
  void logEvent(String event) => _events.add(event);
  @override
  List<String> getEvents() => _events;

  @override
  String describe() =>
      'Product #$id | $name | price: $_price | category: $_category | '
          'supplier: $_supplierID | tags: $_tags | events: ${_events.length}';
}