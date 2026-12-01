import 'dart:io';
import 'entity.dart';
import 'product.dart';
import 'supplier.dart';
import 'warehouse.dart';
import 'inventory_system.dart';

void productMenu(InventorySystem system) {
  print('\n1 Add  2 Display  3 Search  4 Update  5 Delete  0 Back');
  switch (readInt('Choice')) {
    case 1:
      run(() {
        final tags = readText('Tags (comma separated)')
            .split(',')
            .map((t) => t.trim())
            .where((t) => t.isNotEmpty)
            .toSet();
        system.addProduct(Product(Entity.nextId(), readText('Name'), readDouble('Price'),
            readText('Category'), readInt('Supplier id (0 = none)'), tags));
        print('Added.');
      });
    case 2:
      if (system.products.isEmpty) {
        print('No products.');
      } else {
        for (var product in system.products.values) {
          print(product.describe());
        }
      }
    case 3:
      final result = system.search(readText('Search'));
      if (result.isEmpty) {
        print('Nothing found.');
      } else {
        for (var product in result) {
          print(product.describe());
        }
      }
    case 4:
      run(() {
        final product = system.products[readInt('Product id')];
        if (product == null) return print('Not found.');
        product.price = readDouble('New price');
        product.category = readText('New category');
        print('Updated.');
      });
    case 5:
      print(system.deleteProduct(readInt('Product id')) ? 'Deleted.' : 'Not found.');
    case 0:
      return;
    default:
      print('Unknown option.');
  }
}

void supplierMenu(InventorySystem system) {
  print('\n1 Add  2 Display  3 Search  4 Update  5 Delete  0 Back');
  switch (readInt('Choice')) {
    case 1:
      run(() {
        system.addSupplier(Supplier(Entity.nextId(), readText('Name'),
            readText('Phone (digits)'), readText('Email')));
        print('Added.');
      });
    case 2:
      if (system.suppliers.isEmpty) {
        print('No suppliers.');
      } else {
        for (var supplier in system.suppliers.values) {
          print(supplier.describe());
        }
      }
    case 3:
      final text = readText('Name contains').toLowerCase();
      final result = system.suppliers.values.where((x) => x.name.toLowerCase().contains(text));
      if (result.isEmpty) {
        print('Nothing found');
      } else {
        for (var supplier in system.suppliers.values) {
          print(supplier.describe());
        }
      }
    case 4:
      run(() {
        final supplier = system.suppliers[readInt('Supplier id')];
        if (supplier == null) return print('Not found.');
        supplier.phone = readText('New phone');
        supplier.email = readText('New email');
        print('Updated.');
      });
    case 5:
      run(() => print(system.deleteSupplier(readInt('Supplier id')) ? 'Deleted.' : 'Not found.'));
    case 0:
      return;
    default:
      print('Unknown option.');
  }
}

void warehouseMenu(InventorySystem system) {
  print('\n1 Add  2 Display  3 Search  4 Update  5 Delete  0 Back');
  switch (readInt('Choice')) {
    case 1:
      run(() {
        system.addWarehouse(Warehouse(Entity.nextId(), readText('Name'), readText('Code'),
            readText('Location'), readInt('Capacity', min: 1)));
        print('Added.');
      });
    case 2:
      if (system.warehouses.isEmpty) {
        print('No warehouse.');
      } else {
        for (var warehouse in system.suppliers.values) {
          print(warehouse.describe());
        }
      }

    case 3:
      final text = readText('Name/location contains').toLowerCase();
      final result = system.warehouses.values.where((w) =>
      w.name.toLowerCase().contains(text) || w.location.toLowerCase().contains(text));
      if (result.isEmpty) {
        print('Nothing found.');
      } else {
        for (var warehouse in system.suppliers.values) {
          print(warehouse.describe());
        }
      }
    case 4:
      run(() {
        final w = system.warehouses[readText('Code').toUpperCase()];
        if (w == null) return print('Not found.');
        w.location = readText('New location');
        w.capacity = readInt('New capacity', min: 1);
        print('Updated.');
      });
    case 5:
      run(() => print(system.deleteWarehouse(readText('Code')) ? 'Deleted.' : 'Not found.'));
    case 0:
      return;
    default:
      print('Unknown option.');
  }
}

void stockMenu(InventorySystem system) {
  print('\n1 Receive  2 Remove  3 Transfer  4 Add category group  0 Back');
  switch (readInt('Choice')) {
    case 1:
      run(() {
        system.receive(readText('Warehouse code'), readInt('Product id'), readInt('Quantity'));
        print('Done.');
      });
    case 2:
      run(() {
        system.remove(readText('Warehouse code'), readInt('Product id'), readInt('Quantity'));
        print('Done.');
      });
    case 3:
      run(() {
        system.transfer(readText('From warehouse code'), readText('To warehouse code'),
            readInt('Product id'), readInt('Quantity'));
        print('Done.');
      });
    case 4:
      run(() {
        system.addGroup(readText('Categories (comma separated)')
            .split(',')
            .map((c) => c.trim())
            .where((c) => c.isNotEmpty)
            .toSet());
        print('Groups: ${system.productCategoryGroups}');
      });
    case 0:
      return;
    default:
      print('Unknown option.');
  }
}

void reportMenu(InventorySystem system) {
  print('\n1 Total value  2 Low stock  3 Stock by warehouse  4 Movements 5 Category groups 0 Back');
  switch (readInt('Choice')) {
    case 1:
      print('Total value: ${system.totalValue()}');
    case 2:
      final lowStockProducts = system.lowStock();
      if (lowStockProducts.isEmpty) {
        print('No low-stock items.');
      } else {
        for (var product in lowStockProducts) {
          print('${product.name}: ${system.totalquantity(product.id)} left');
        }
      }
    case 3:
      system.warehouses.isEmpty ? print('No warehouses.') : system.showStock();
    case 4:
      if (system.movementLog.isEmpty) {
        print('No movements yet.');
      } else {
        for (var line in system.movementLog) {
          print(line);
        }
        print('Grouped history: ${system.stockMovementHistory}');
      }
    case 5:
      system.productCategoryGroups.isEmpty ?
      print('No category groups.') :
      print('Groups: ${system.productCategoryGroups}');

    case 0:
      return;
    default:
      print('Unknown option.');
  }
}
String readText(String label) {
  while (true) {
    stdout.write('$label: ');
    final input = stdin.readLineSync();
    if (input == null) exit(0);
    if (input.trim().isNotEmpty) return input.trim();
    print('Cannot be empty.');
  }
}

int readInt(String label, {int min = 0}) {
  while (true) {
    final number = int.tryParse(readText(label));
    if (number != null && number >= min) return number;
    print('Enter a whole number >= $min.');
  }
}

double readDouble(String label) {
  while (true) {
    final number = double.tryParse(readText(label));
    if (number != null && number >= 0) return number;
    print('Enter a number >= 0.');
  }
}

void run(void Function() action) {
  try {
    action();
  } on ArgumentError catch (e) {
    print('Invalid input: ${e.message}');
  } on StateError catch (e) {
    print('Error: ${e.message}');
  }
}