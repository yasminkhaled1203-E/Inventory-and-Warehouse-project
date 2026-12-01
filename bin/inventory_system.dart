import 'product.dart';
import 'supplier.dart';
import 'warehouse.dart';
class InventorySystem {
  final Map<int, Product> products = {};
  final Map<int, Supplier> suppliers = {};
  final Map<String, Warehouse> warehouses = {};
  final List<List<int>> stockMovementHistory = [];
  final Map<String, Map<int, int>> warehouseStock = {};
  final Set<Set<String>> productCategoryGroups = {};

  final Map<String, int> _historyIndex = {};
  final List<String> movementLog = [];

  void addProduct(Product newProduct) {
    if (newProduct.supplierID < 0) {
      throw ArgumentError('Invalid,Supplier ID cannot be negative or equal to zero.');
    }
    if (newProduct.supplierID != 0 && !suppliers.containsKey(newProduct.supplierID)) {
      throw StateError('Supplier ${newProduct.supplierID} does not exist.');
    }
    products[newProduct.id] = newProduct;
  }
  bool deleteProduct(int id) {
    if (id < 0) {
      throw ArgumentError('Invalid,product ID cannot be negative or equal to zero.');
    }
    if(!products.containsKey(id)){return false;}
    if (totalquantity(id) > 0) {
      throw StateError('Product still has stock. Remove it first.');
    }
      products.remove(id);
      for(var i in warehouseStock.values){
        i.remove(id);
      }
    _historyIndex.forEach((key, index) {
      if (key.startsWith('$id-')) {
        stockMovementHistory[index].clear();
      }
    });
    movementLog.removeWhere((line) => line.contains('product $id |'));
      return true;
  }

  void addSupplier(Supplier newSupplier) => suppliers[newSupplier.id] = newSupplier;

  bool deleteSupplier(int id) {
    if (id < 0) {
      throw ArgumentError('Invalid,Supplier ID cannot be negative.');
    }
    if (!suppliers.containsKey(id)) {
      return false;
    }
    for (var product in products.values) {
      if (product.supplierID == id ) {
        if(totalquantity(product.id) != 0){
        throw StateError('Cannot delete: a product from this supplier still has stock.');
        }
        product.supplierID = 0;
      }
    }
    suppliers.remove(id);
    return true;
  }
  void addWarehouse(Warehouse newWarehouse) {
    if (warehouses.containsKey(newWarehouse.code)) {
      throw StateError('Code already used.');
    }
    warehouses[newWarehouse.code] = newWarehouse;
    warehouseStock[newWarehouse.code] = {};
  }

  bool deleteWarehouse(String code) {
    code = code.toUpperCase();
    if (!warehouses.containsKey(code)) {
      return false;
    }
    if (warehouseusedquantity(code) > 0) {
      throw StateError('Warehouse is not empty.');
    }
    warehouseStock.remove(code);
    warehouses.remove(code);
    return true;
  }
  void receive(String warehouse, int productID, int quantity) {
    _check(warehouse.toUpperCase(), productID, quantity);
    if (warehouseusedquantity(warehouse) + quantity > warehouses[warehouse]!.capacity) {
      throw StateError('Not enough space in warehouse $warehouse.');
    }
    final stock = warehouseStock[warehouse]!;
    stock[productID] = (stock[productID] ?? 0) + quantity;
    _record(productID, warehouse, quantity, 'RECEIVE');
  }
  void remove(String warehouse, int productID, int quantity) {
    _check(warehouse.toUpperCase(), productID, quantity);
    final stock = warehouseStock[warehouse]!;
    final storedProductQuanitty = stock[productID] ?? 0;
    if (storedProductQuanitty < quantity) {
      throw StateError('Only $storedProductQuanitty in stock, cannot remove $quantity.');
    }
    stock[productID] = storedProductQuanitty - quantity;
    _record(productID, warehouse, quantity, 'REMOVE');
  }
  void transfer(String sender, String receiver, int productID, int quantity) {
    _check(sender, productID, quantity);
    _check(receiver, productID, quantity);
    if (sender == receiver){
      throw ArgumentError('transfer failed,Warehouses must be different.');
    }
    final storedProductQuanitty = warehouseStock[sender]![productID] ?? 0;
    if (storedProductQuanitty < quantity) {
      throw StateError('Only $storedProductQuanitty in $sender, cannot transfer $quantity.');
    }
    if (warehouseusedquantity(receiver) + quantity > warehouses[receiver]!.capacity) {
      throw StateError('Not enough space in warehouse $receiver.');
    }
    warehouseStock[sender]![productID] = storedProductQuanitty - quantity;
    warehouseStock[receiver]![productID] = (warehouseStock[receiver]![productID] ?? 0) + quantity;
    _record(productID, sender, quantity, 'TRANSFER-OUT');
    _record(productID, receiver, quantity, 'TRANSFER-IN');
  }
  void _record(int productID, String warehouse, int changedquantity, String type) {
    final key = '$productID-$warehouse';
    if (!_historyIndex.containsKey(key)) {
      stockMovementHistory.add(<int>[]);
      _historyIndex[key] = stockMovementHistory.length - 1;
    }
    stockMovementHistory[_historyIndex[key]!].add(changedquantity);
    movementLog.add('$type | product $productID | warehouse $warehouse | $changedquantity');
    products[productID]!.logEvent('$type $changedquantity at $warehouse');
  }
  double totalValue() {
    double total = 0;
    for (var stock in warehouseStock.values) {
      for (var productid in stock.keys) {
        int quantity = stock[productid]!;
        double price = products[productid]!.price;
        total = total + quantity * price;
      }
    }

    return total;
  }
  List<Product> search(String text) {
    final searchText = text.toLowerCase();
    final List<Product> searchResults=[];
    for(var product in products.values){
      if(product.name.toLowerCase().contains(searchText)||
          product.category.toLowerCase().contains(searchText)||
          product.tags.any((t) => t.toLowerCase().contains(searchText))){
        searchResults.add(product);
      }
    }
    return searchResults;
  }
  List<Product> lowStock() {
    List<Product> lowstockproducts = [];

    for (var product in products.values) {
      if (totalquantity(product.id) <= Product.lowStockLimit) {
        lowstockproducts.add(product);
      }
    }
    return lowstockproducts;
  }
  void showStock() {
    warehouseStock.forEach((code, productquantity) {
      print('Warehouse $code (used ${warehouseusedquantity(code)}/${warehouses[code]!.capacity}):');
      if (productquantity.isEmpty) print('  empty');
      productquantity.forEach((productid, quantity) => print('  ${products[productid]?.name}: $quantity'));
    });
  }
  void addGroup(Set<String> newGroup) {
    for (var group in productCategoryGroups) {
      if (group.length == newGroup.length && group.containsAll(newGroup)) {
        throw StateError('Group already exists.');
      }
    }
    productCategoryGroups.add(newGroup);
  }
  int totalquantity(int productID) {
    int productTotalQuantity = 0;

    for (var stock in warehouseStock.values) {
      int quantity = stock[productID] ?? 0;
      productTotalQuantity += quantity;
    }
    return productTotalQuantity;
  }
  int warehouseusedquantity(String warehousecode) {
    final stock = warehouseStock[warehousecode];
    int totalused = 0;
    if (stock == null) {
      return 0;
    }
    for (var quantity in stock.values) {
      totalused += quantity;
    }
    return totalused;
  }
  void _check(String warehouse, int productID, int quantity) {
    if (quantity <= 0) {throw ArgumentError('Quantity must be positive.');}
    if (!warehouses.containsKey(warehouse)) {throw StateError('Warehouse $warehouse not found.');}
    if (!products.containsKey(productID)) {throw StateError('Product $productID not found.');}
  }


}
