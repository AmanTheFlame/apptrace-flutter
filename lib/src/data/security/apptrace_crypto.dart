import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

/// AES-256-GCM at-rest encryption. Same wire format as Android `AppTraceCrypto`:
/// `ATENC1` magic, 12-byte nonce, ciphertext, 16-byte tag. Plaintext written
/// before encryption was enabled is returned unchanged.
///
/// Key storage: Android uses the Keystore. Flutter has no built-in keystore, so
/// the 256-bit key lives in a `.apptrace_key` file inside the storage directory.
/// This protects against casual file reads but not against a rooted device.
class AppTraceCrypto {
  static const String _magic = 'ATENC1';
  static const String _keyFileName = '.apptrace_key';
  static const int _nonceLength = 12;

  final Directory _directory;
  final AesGcm _algorithm = AesGcm.with256bits();
  SecretKey? _key;

  AppTraceCrypto(this._directory);

  Future<Uint8List> encrypt(List<int> plain) async {
    final key = await _loadKey();
    final nonce = _randomBytes(_nonceLength);
    final box = await _algorithm.encrypt(plain, secretKey: key, nonce: nonce);
    final builder = BytesBuilder(copy: false)
      ..add(utf8.encode(_magic))
      ..add(nonce)
      ..add(box.cipherText)
      ..add(box.mac.bytes);
    return builder.toBytes();
  }

  Future<Uint8List> decrypt(List<int> data) async {
    final magic = utf8.encode(_magic);
    if (data.length < magic.length || !_startsWith(data, magic)) {
      return Uint8List.fromList(data);
    }
    final headerLength = magic.length + _nonceLength;
    final macStart = data.length - _algorithm.macAlgorithm.macLength;
    if (macStart < headerLength) {
      throw const FormatException('Encrypted payload is truncated.');
    }
    final key = await _loadKey();
    final box = SecretBox(
      data.sublist(headerLength, macStart),
      nonce: data.sublist(magic.length, headerLength),
      mac: Mac(data.sublist(macStart)),
    );
    return Uint8List.fromList(await _algorithm.decrypt(box, secretKey: key));
  }

  Future<SecretKey> _loadKey() async {
    final cached = _key;
    if (cached != null) return cached;
    final file = File('${_directory.path}${Platform.pathSeparator}$_keyFileName');
    final List<int> bytes;
    if (await file.exists()) {
      bytes = base64Decode((await file.readAsString()).trim());
    } else {
      await _directory.create(recursive: true);
      bytes = _randomBytes(32);
      await file.writeAsString(base64Encode(bytes), flush: true);
    }
    final key = SecretKey(bytes);
    _key = key;
    return key;
  }

  static bool _startsWith(List<int> data, List<int> prefix) {
    for (var i = 0; i < prefix.length; i++) {
      if (data[i] != prefix[i]) return false;
    }
    return true;
  }

  static Uint8List _randomBytes(int length) {
    final random = Random.secure();
    return Uint8List.fromList(
      List<int>.generate(length, (_) => random.nextInt(256)),
    );
  }
}
