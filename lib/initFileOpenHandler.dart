import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tktts_schedule/session_info.dart';
import 'package:tktts_schedule/ui_models/base_model.dart';

const _fileChannel = MethodChannel('tktts_schedule/file_open');

Future<void> initFileOpenHandler(List<String> args, GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey) async {
  if (Platform.isWindows && args.isNotEmpty) {
    final file = File(args.first);
    if (await file.exists() && file.path.toLowerCase().endsWith('.tktts')) {
      final bytes = await file.readAsBytes();
      await _importBytes(bytes, scaffoldMessengerKey);
    }
  }

  if (Platform.isAndroid) {
    final Uint8List? initialBytes = await _fileChannel.invokeMethod('getInitialFile');
    if (initialBytes != null) {
      await _importBytes(initialBytes, scaffoldMessengerKey);
    }

    _fileChannel.setMethodCallHandler((call) async {
      if (call.method == 'onFileOpened' && call.arguments is Uint8List) {
        await _importBytes(call.arguments as Uint8List, scaffoldMessengerKey);
      }
    });
  }
}

Future<void> _importBytes(Uint8List bytes, GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey) async {
  final importedModel = await BaseModel.loadEncryptedBytes(
    bytes
  );
  await SessionInfo.instance.scheduleService.update(importedModel);
  WidgetsBinding.instance.addPostFrameCallback((_) {
    scaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Text('Импортировано (${importedModel.scheduleObject.name})'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  });
}
