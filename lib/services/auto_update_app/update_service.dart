import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

Future<Result<Release>> hasUpdate(String version) async {
  final client = http.Client();
  try {
    final response = await client.get(
      Uri.parse('https://api.github.com/repos/Pychka/TKTTS_Schedule/releases/latest'),
      headers: {'User-Agent': 'TKTTS_Schedule'},
    );

    final json = GitHub.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );

    if (json.tagName == version) return Result(success: false);

    final apk = json.assets.cast<Asset?>().firstWhere(
          (a) => a?.contentType == 'application/vnd.android.package-archive',
          orElse: () => null,
        );

    if (apk == null) return Result(success: false);

    return Result(
      success: true,
      body: Release(
        downloadUrl: apk.browserDownloadUrl,
        version: json.tagName
      )
    );
  } on SocketException catch (_) {
    return Result<Release>(success: false);
  } on HttpException catch (_) {
    return Result<Release>(success: false);
  } catch (e) {
    return Result<Release>(success: false);
  } finally {
    client.close();
  }
}

Future<File> _targetFile() async {
  final Directory dir;
  if (Platform.isAndroid) {
    dir = (await getExternalStorageDirectory()) ??
          await getApplicationDocumentsDirectory();
  } else if (Platform.isWindows) {
    dir = await getDownloadsDirectory() ??
          await getApplicationDocumentsDirectory();
  } else {
    dir = await getApplicationDocumentsDirectory();
  }
  return File('${dir.path}/TKTTS_Schedule.apk');
}

Future<Result<String>> upload(BuildContext context,Release release) async {
  final progress = ValueNotifier<double>(0);
  final nav = Navigator.of(context, rootNavigator: true);

  final dialogFuture = showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => AlertDialog(
      title: const Text('Загрузка обновления'),
      content: ValueListenableBuilder<double>(
        valueListenable: progress,
        builder: (_, value, __) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LinearProgressIndicator(value: value > 0 ? value : null),
            const SizedBox(height: 12),
            Text('${(value * 100).toStringAsFixed(0)}%'),
          ],
        ),
      ),
    ),
  );

  final client = http.Client();
  IOSink? sink;

  try {
    final request = http.Request('GET', Uri.parse(release.downloadUrl))
      ..headers['User-Agent'] = 'TKTTS_Schedule';
    final streamed = await client.send(request);

    if (streamed.statusCode != 200) {
      return Result<String>(
        success: false,
        body: 'HTTP ${streamed.statusCode}',
      );
    }

    final file = await _targetFile();
    
    sink = file.openWrite(mode: FileMode.writeOnly);

    final total = streamed.contentLength ?? 0;
    var received = 0;

    await for (final chunk in streamed.stream) {
      sink.add(chunk);
      received += chunk.length;
      if (total > 0) {
        progress.value = received / total;
      }
    }
    await sink.flush();

    if (nav.canPop()) nav.pop();
    await dialogFuture;

    if (Platform.isAndroid) {
      if (await ensureInstallPermission()) {
        final result = await OpenFilex.open(
          file.path,
          type: 'application/vnd.android.package-archive',
        );
        if (result.type != ResultType.done) {
           return Result<String>(success: false, body: 'Ошибка установки: ${result.message}');
        }
      } else {
        return Result<String>(success: false, body: 'Нет разрешения на установку');
      }
    } else if (Platform.isWindows) {
      await Process.start(file.path, [], mode: ProcessStartMode.detached);
    }

    return Result<String>(
      success: true,
      body: 'Обновление ${release.version} скачано и запущено!',
    );
  } on http.ClientException catch (e) {
    return Result<String>(success: false, body: 'Сеть: ${e.message}');
  } on SocketException catch (e) {
    return Result<String>(success: false, body: 'Сеть: ${e.message}');
  } catch (e) {
    return Result<String>(success: false, body: 'Ошибка: $e');
  } finally {
    await sink?.close();
    client.close();

    if (nav.canPop()) nav.pop();
    await dialogFuture;

    progress.dispose();
  }
}

Future<bool> ensureInstallPermission() async {
  if (await Permission.requestInstallPackages.status.isGranted) {
    return true;
  }

  final requested = await Permission.requestInstallPackages.request();
  if (requested.isGranted) return true;

  await openAppSettings();
  return false;
}

class Release{
  final String downloadUrl;
  final String version;

  Release({
    required this.downloadUrl,
    required this.version
  });
}

class Result<T>{
  final T? body;
  final bool success;

  Result({
    required this.success,
    this.body
  });
}

class GitHub {
  final String tagName;
  final List<Asset> assets;

  GitHub({required this.tagName, required this.assets});

  factory GitHub.fromJson(Map<String, dynamic> json) => GitHub(
        tagName: json['tag_name'] as String? ?? '',
        assets: (json['assets'] as List<dynamic>? ?? const [])
            .map((e) => Asset.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class Asset {
  final String contentType;
  final String browserDownloadUrl;

  Asset({required this.contentType, required this.browserDownloadUrl});

  factory Asset.fromJson(Map<String, dynamic> json) => Asset(
        contentType: json['content_type'] as String? ?? '',
        browserDownloadUrl: json['browser_download_url'] as String? ?? '',
      );
}