import 'entity.dart';
class Supplier extends Entity {
  String _phonenumber;
  String _email;

  Supplier(super.id, super.name, String phonenumber, String email)
      : _phonenumber = checkPhone(phonenumber),
        _email = checkEmail(email);

  static String checkPhone(String phoneNumber) {
    if (!RegExp(r'^\d{11}$').hasMatch(phoneNumber)) {
      throw ArgumentError("Phone number must be 11 digits.");
    }
    return phoneNumber;
  }
  static String checkEmail(String email) {
    if (!email.contains('@') || !email.toLowerCase().endsWith(".com")) {
      throw ArgumentError("Email is not valid.");
    }
    return email;
  }

  String get phone => _phonenumber;
  set phone(String phonenumber) => _phonenumber = checkPhone(phonenumber);
  String get email => _email;
  set email(String email) => _email = checkEmail(email);

  @override
  String describe() => 'Supplier #$id | $name | $_phonenumber | $_email';
}
