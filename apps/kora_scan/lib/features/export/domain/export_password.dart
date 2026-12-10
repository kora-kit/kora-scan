import 'dart:convert';

const maxPasswordBytes = 127;

enum PasswordProblem { empty, tooLong, mismatch }

PasswordProblem? passwordProblem(String password, String repeated) {
  if (password.isEmpty) return PasswordProblem.empty;
  if (utf8.encode(password).length > maxPasswordBytes) {
    return PasswordProblem.tooLong;
  }
  return password == repeated ? null : PasswordProblem.mismatch;
}
