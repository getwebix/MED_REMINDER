/// Whether [email] looks like an e-mail address: something@something.tld,
/// no spaces. Surrounding spaces are ignored. This only catches typing
/// mistakes; whether the address really exists is for Firebase to say.
bool isValidEmailFormat(String email) {
  final value = email.trim();
  return value.isNotEmpty &&
      RegExp(r'^[\w\.-]+@[\w\.-]+\.\w+$').hasMatch(value);
}
