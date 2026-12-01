abstract class Entity {
  static int _counter = 0;
  static int nextId() => _counter+=1;

  final int _id;
  String _name;

  Entity(this._id, String name) : _name = checkName(name);

  static String checkName(String n) {
    if (n.trim().isEmpty){
      throw ArgumentError('Invalid, Name cannot be empty.');
    } else{
      return n.trim();
    }
  }
  int get id => _id;
  String get name => _name;
  set name(String v) => _name = checkName(v);

  String describe();

}