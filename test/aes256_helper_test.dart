import 'dart:convert';
import 'package:encrypt_utils/encrypt_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Aes256Helper', () {
    const passphrase = 'mySecretPassphrase';
    const plainText = 'Ini adalah teks rahasia!';

    test('encrypt then decrypt returns original text', () {
      final encrypted = Aes256Helper.encrypt(
        text: plainText,
        passphrase: passphrase,
        useBase64: false,
      );
      // encrypted is a string representation of a list, convert to json string
      final jsonString = encrypted;
      final decrypted = Aes256Helper.decrypt(
        encrypted: jsonString,
        passphrase: passphrase,
      );
      expect(decrypted, plainText);
    });

    test('decrypt throws error if prefix is not Salted__', () {
      // Buat data dengan prefix salah
      final wrongPrefix =
          utf8.encode('Invalid_') +
          List<int>.filled(8, 1) +
          utf8.encode('data');
      final jsonString = jsonEncode(wrongPrefix);
      expect(
        () =>
            Aes256Helper.decrypt(encrypted: jsonString, passphrase: passphrase),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('encrypt with useBase64 true produces valid base64', () {
      final encrypted = Aes256Helper.encrypt(
        text: plainText,
        passphrase: passphrase,
        useBase64: true,
      );
      expect(() => base64.decode(encrypted), returnsNormally);
    });

    test('decrypt returns null or throws if input is not valid json', () {
      expect(
        () => Aes256Helper.decrypt(
          encrypted: 'not a json',
          passphrase: passphrase,
        ),
        throwsA(isA<FormatException>()),
      );
    });

    test('encrypt with base64 then decrypt returns original text', () {
      final encryptedBase64 = Aes256Helper.encrypt(
        text: plainText,
        passphrase: passphrase,
        useBase64: true,
      );

      // To decrypt, we must first decode the base64 string and then encode it as a JSON array string
      final decodedBytes = base64.decode(encryptedBase64);
      final jsonString = jsonEncode(decodedBytes);

      final decrypted = Aes256Helper.decrypt(
        encrypted: jsonString,
        passphrase: passphrase,
      );
      expect(decrypted, plainText);
    });

    test('encrypt with default useBase64 then decrypt returns original text', () {
      // Encrypt with useBase64: true (default)
      final encryptedBase64 = Aes256Helper.encrypt(
        text: plainText,
        passphrase: passphrase,
      );

      // To decrypt, we must first decode the base64 string and then encode it as a JSON array string
      final decodedBytes = base64.decode(encryptedBase64);
      final jsonString = jsonEncode(decodedBytes);

      final decrypted = Aes256Helper.decrypt(
        encrypted: jsonString,
        passphrase: passphrase,
      );
      expect(decrypted, plainText);
    });
  });
}
