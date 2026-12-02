import 'dart:io';
import 'dart:typed_data';
import 'package:pasteboard/pasteboard.dart';
import 'package:flutter/material.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';


Future<void> shareScheduleAsImage(
  BuildContext context,
  Widget scheduleContent, {
  double width = 420,
}) async {
  final controller = ScreenshotController();

  final Uint8List imageBytes = await controller.captureFromLongWidget(
    InheritedTheme.captureAll(
      context,
      Material(
        color: Colors.white,
        child: SizedBox(
          width: width,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: scheduleContent,
          ),
        ),
      ),
    ),
    delay: const Duration(milliseconds: 50),
    context: context,
    pixelRatio: 3.0,
  );

  if (Platform.isWindows) {
    await Pasteboard.writeImage(imageBytes);

    if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Фото скопировано'),
          duration: Duration(seconds: 3),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
    else {
    final tempFile = File(
      '${Directory.systemTemp.path}${Platform.pathSeparator}schedule_${DateTime.now().millisecondsSinceEpoch}.png',
    );
    await tempFile.writeAsBytes(imageBytes, flush: true);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(tempFile.path, mimeType: 'image/png')],
      ),
    );
  }
}