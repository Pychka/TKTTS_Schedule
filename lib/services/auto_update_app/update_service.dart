import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:tktts_schedule/services/auto_update_app/asset.dart';
import 'package:tktts_schedule/services/auto_update_app/github_release.dart';
import 'package:tktts_schedule/services/auto_update_app/release.dart';

Future<Result<Release>> hasUpdate(String version) async {
  final client = http.Client();
  try {
    final response = await client.get(
      Uri.parse('https://api.github.com/repos/Pychka/TKTTS_Schedule/releases/latest'),
      headers: {'User-Agent': 'TKTTS_Schedule'},
    );

    final json = GitHubRelease.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
    if (isActualOrHighest(version, json.tagName.substring(1))) return Result(success: false);

    final file = json.assets.cast<Asset?>().firstWhere(
          (a) => a?.contentType == (Platform.isAndroid ? 'application/vnd.android.package-archive' : Platform.isWindows ? 'application/x-compressed' : null),
          orElse: () => null,
        );
    
    if (file == null) return Result(success: false);

    return Result(
      success: true,
      body: Release(
        downloadUrl: file.browserDownloadUrl,
        version: json.tagName
      )
    );
  } on SocketException catch (e) {
    debugPrint(e.message);
    return Result<Release>(success: false);
  } on HttpException catch (e) {
    debugPrint(e.message);
    return Result<Release>(success: false);
  } catch (e, o) {
    debugPrint(e.toString());
    debugPrintStack(stackTrace: o);
    return Result<Release>(success: false);
  } finally {
    client.close();
  }
}

bool isActualOrHighest(String a, String b){
  List<int> aLst = a.split('.').map((x) => int.parse(x)).toList();
  List<int> bLst = b.split('.').map((x) => int.parse(x)).toList();
  if(aLst.length != bLst.length) return false;
  return aLst[0] >= bLst[0] && aLst[1] >= bLst[1] && aLst[2] >= bLst[2] ;
}

Future<File> _targetFile() async {
  final String path;
  if (Platform.isAndroid) {
    path = p.join(((await getExternalStorageDirectory()) ??
          await getApplicationDocumentsDirectory()).path, 'TKTTS_Schedule.apk');
  } else if (Platform.isWindows) {
    path = p.join((await getDownloadsDirectory() ??
          await getApplicationDocumentsDirectory()).path, 'TKTTS_Schedule.rar');
  } else {
    path = p.join((await getApplicationDocumentsDirectory()).path, 'TKTTS_Schedule.rar');
  }
  return File(path.toString());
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
      debugPrint(file.path);
      await Process.start(
        'explorer.exe',
        [file.path],
        mode: ProcessStartMode.detached,
      );
      exit(0);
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