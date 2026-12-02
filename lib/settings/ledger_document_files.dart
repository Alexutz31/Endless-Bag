import 'package:flutter/services.dart';

const maxLedgerDocumentBytes = 25 * 1024 * 1024;

abstract final class LedgerDocumentFiles {
  static const _channel = MethodChannel('endless_bag/backup_files');

  static Future<bool> saveBackup(Uint8List bytes) => _save('save', bytes);

  static Future<bool> saveCsv(Uint8List bytes) => _save('saveCsv', bytes);

  static Future<bool> _save(String method, Uint8List bytes) async =>
      await _channel.invokeMethod<bool>(method, {'bytes': bytes}) == true;

  static Future<Uint8List?> openBackup() =>
      _channel.invokeMethod<Uint8List>('open');
}
