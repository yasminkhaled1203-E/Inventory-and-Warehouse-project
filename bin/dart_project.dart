import 'entity.dart';
import 'product.dart';
import 'supplier.dart';
import 'warehouse.dart';
import 'inventory_system.dart';
import 'menus.dart';
import 'copy.dart';

void main(List<String> arguments) {
  final system = InventorySystem();
  final supplier = Supplier(Entity.nextId(), 'TechCorp', '01234567891', 'tech@corp.com');
  system.addSupplier(supplier);
  system.addWarehouse(Warehouse(Entity.nextId(), 'Main', 'CAI001', 'Cairo', 100));
  system.addWarehouse(Warehouse(Entity.nextId(), 'Branch', 'FAY001', 'Fayoum', 50));
  final product = Product(Entity.nextId(), 'Laptop', 800, 'Electronics', supplier.id,
      {'tech', 'office'});
  system.addProduct(product);
  system.receive('CAI001', product.id, 10);

  while (true) {
    print('\n=== MAIN MENU ===');
    print('1 Products  2 Suppliers  3 Warehouses  4 Stock  5 Reports  6 Copy demo  0 Exit');
    switch (readInt('Choice')) {
      case 1:
        productMenu(system);
      case 2:
        supplierMenu(system);
      case 3:
        warehouseMenu(system);
      case 4:
        stockMenu(system);
      case 5:
        reportMenu(system);
      case 6:
        copyDemo();
      case 0:
        print('Goodbye!');
        return;
      default:
        print('Unknown option.');
    }
  }
}

