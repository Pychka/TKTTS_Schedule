import 'dart:io';

import 'package:flutter/services.dart';

Map<dynamic, dynamic>? getScreenRadii(){
    if (!Platform.isAndroid) return null;

    const channel = MethodChannel('tktts_schedule/file_open');
    Map<dynamic, dynamic>? radii;
    channel.invokeMethod('getBottomRadius')
      .then(
        (result) => radii = result
      );
    return radii;
}