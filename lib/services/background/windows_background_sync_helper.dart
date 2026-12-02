import 'dart:io';

class WindowsBackgroundSyncHelper {
  static const String _taskName = 'TkttsScheduleSync';

  static Future<void> syncTaskSchedule(int intervalMinutes) async {
    if (!Platform.isWindows) return;

    if (intervalMinutes <= 0) {
      await removeTask();
      return;
    }

    final validMinutes = intervalMinutes.clamp(1, 1439);
    final exePath = Platform.resolvedExecutable;

    final currentInfo = await _getExistingTaskInfo();
    if (currentInfo != null &&
        currentInfo.intervalMinutes == validMinutes &&
        currentInfo.exePath.toLowerCase() == exePath.toLowerCase()) {
      return;
    }

    await Process.run('schtasks', [
      '/Create',
      '/TN', _taskName,
      '/TR', '"$exePath" --background-sync',
      '/SC', 'MINUTE',
      '/MO', '$validMinutes',
      '/F',
    ]);
  }

  static Future<void> removeTask() async {
    if (!Platform.isWindows) return;
    await Process.run('schtasks', ['/Delete', '/TN', _taskName, '/F']);
  }

  static Future<_TaskInfo?> _getExistingTaskInfo() async {
    final result = await Process.run('schtasks', [
      '/Query',
      '/TN', _taskName,
      '/XML',
    ]);

    if (result.exitCode != 0) return null;

    final xml = result.stdout.toString();

    final intervalMatch = RegExp(r'<Interval>PT(?:(\d+)H)?(?:(\d+)M)?</Interval>').firstMatch(xml);
    int? parsedMinutes;
    if (intervalMatch != null) {
      final hours = int.tryParse(intervalMatch.group(1) ?? '0') ?? 0;
      final mins = int.tryParse(intervalMatch.group(2) ?? '0') ?? 0;
      parsedMinutes = hours * 60 + mins;
    }

    final commandMatch = RegExp(r'<Command>"?([^"<]+)"?</Command>').firstMatch(xml);
    final parsedExePath = commandMatch?.group(1)?.trim() ?? '';

    if (parsedMinutes == null) return null;
    return _TaskInfo(intervalMinutes: parsedMinutes, exePath: parsedExePath);
  }
}

class _TaskInfo {
  final int intervalMinutes;
  final String exePath;

  _TaskInfo({required this.intervalMinutes, required this.exePath});
}
