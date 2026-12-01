
void _show(Object original, Object shallow, Object deep) {
  print('original: $original');
  print('shallow : $shallow');
  print('deep    : $deep');
}

void copyDemo() {
  print('\n--- List<List<int>> stockMovementHistory ---');
  final List<List<int>> history = [[10, -2], [5]];
  final List<List<int>> shallowHistory = List.of(history);
  final List<List<int>> deepHistory = [];
    for(var i in history){
        deepHistory.add([...i]);
    }
  shallowHistory[0].add(999);
  deepHistory[1].add(555);
  _show(history, shallowHistory, deepHistory);

  print('\n--- Map<String, Map<int,int>> warehouseStock ---');
  final Map<String, Map<int, int>> stock = {'CAI001': {1: 10}, 'FAY001': {1: 4}};
  final Map<String, Map<int, int>> shallowStock = Map.of(stock);
  final Map<String, Map<int, int>> deepStock = {};
  for (var entry in stock.entries) {
    deepStock[entry.key] = {...entry.value};
  }
  shallowStock['CAI001']![1] = 777;
  deepStock['FAY001']![1] = 1;
  _show(stock, shallowStock, deepStock);

  print('\n--- Set<Set<String>> productCategoryGroups ---');
  final Set<Set<String>> groups = {{'Phones', 'Tablets'}, {'Food', 'Drinks'}};
  final Set<Set<String>> shallowGroups = Set.of(groups);
  final Set<Set<String>> deepGroups = {};
  for (var i in groups) {
    deepGroups.add({...i});
  }
  shallowGroups.first.add('Laptops');
  deepGroups.last.remove('Food');
  _show(groups, shallowGroups, deepGroups);
}
