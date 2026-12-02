import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:cryptography/cryptography.dart';

class CryptoService {
  static const _magic = [ 0x54, 0x4B, 0x54, 0x54, 0x53, 0x20, 0x53, 0x63, 0x68, 0x65, 0x64, 0x75, 0x6C, 0x65 ];
  static const _saltLen = 16;
  static const _nonceLen = 12;
  static const _macLen = 16;
  static const _sigLen = 64;
  static const _iterations = 150_000;
  static const _password = 'Very_strong_password';

  static const _signPepper = [
    0x74, 0x6B, 0x74, 0x74, 0x73, 0x5F, 0x73, 0x69,
    0x67, 0x6E, 0x5F, 0x32, 0x30, 0x32, 0x36, 0x21,
  ];

  final _aes = AesGcm.with256bits();
  final _ed25519 = Ed25519();
  final _sha256 = Sha256();
  final _pbkdf2 = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: _iterations,
    bits: 256,
  );

  Future<SecretKey> _deriveAesKey(List<int> salt) =>
      _pbkdf2.deriveKey(
        secretKey: SecretKey(utf8.encode(_password)),
        nonce: salt,
      );

  Future<SimpleKeyPair> _deriveSigningKeyPair() async {
    final hash = await _sha256.hash([..._signPepper, ...utf8.encode(_password)]);
    return _ed25519.newKeyPairFromSeed(hash.bytes);
  }

  Future<Uint8List> encrypt(String plaintext) async {
    final salt = _randomBytes(_saltLen);
    final aesKey = await _deriveAesKey(salt);

    final box = await _aes.encrypt(
      utf8.encode(plaintext),
      secretKey: aesKey,
      aad: _magic,
    );
    final payload = (BytesBuilder()
          ..add(_magic)
          ..add(salt)
          ..add(box.nonce)
          ..add(box.mac.bytes)
          ..add(box.cipherText))
        .toBytes();

    final keyPair = await _deriveSigningKeyPair();
    final signature = await _ed25519.sign(payload, keyPair: keyPair);

    return (BytesBuilder()
          ..add(payload)
          ..add(signature.bytes))
        .toBytes();
  }

  Future<String> decrypt(Uint8List data) async {
    final minLength = _magic.length + _saltLen + _nonceLen + _macLen + _sigLen;
    if (data.length < minLength) {
      throw const FormatException('File is too small');
    }

    for (var i = 0; i < _magic.length; i++) {
      if (data[i] != _magic[i]) {
        throw const FormatException('Invalid file format');
      }
    }

    final sigOffset = data.length - _sigLen;
    final payload = data.sublist(0, sigOffset);
    final signatureBytes = data.sublist(sigOffset);

    final keyPair = await _deriveSigningKeyPair();
    final publicKey = await keyPair.extractPublicKey();
    final isSignatureValid = await _ed25519.verify(
      payload,
      signature: Signature(signatureBytes, publicKey: publicKey),
    );

    if (!isSignatureValid) {
      throw const FormatException('Invalid signature: file was modified or corrupted');
    }

    var o = _magic.length;
    final salt = payload.sublist(o, o + _saltLen);
    o += _saltLen;
    final nonce = payload.sublist(o, o + _nonceLen);
    o += _nonceLen;
    final mac = payload.sublist(o, o + _macLen);
    o += _macLen;
    final cipherText = payload.sublist(o);

    final aesKey = await _deriveAesKey(salt);
    final clear = await _aes.decrypt(
      SecretBox(cipherText, nonce: nonce, mac: Mac(mac)),
      secretKey: aesKey,
      aad: _magic,
    );

    return utf8.decode(clear);
  }

  Uint8List _randomBytes(int n) {
    final r = Random.secure();
    return Uint8List.fromList(List.generate(n, (_) => r.nextInt(256)));
  }
}