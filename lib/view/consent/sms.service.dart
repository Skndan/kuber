import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kuber/product/service/notification.service.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:toastification/toastification.dart';

/// Created by Balaji Malathi on 4/20/2025 at 13:07.
class SMSService {
  static final SMSService instance = SMSService._init();

  // final Telephony _telephony = Telephony.instance;
  static const platform = MethodChannel('com.kuber.native/native');

  SMSService._init();

  Future<void> init() async {}

  Future<void> _requestPermissions() async {
    await [Permission.sms, Permission.storage].request();
  }

  Future<void> dumpAllSmsToFile() async {
    // var dd = await platform.invokeMethod('dumpAllSmsToFile');
    // print(dd);
    //
    // if(dd == "written") {
    //   toastification.show(
    //     style: ToastificationStyle.simple,
    //     title: Text(' ✅ Exported'),
    //     autoCloseDuration: const Duration(seconds: 5),
    //   );
    // } else {
    //   toastification.show(
    //     style: ToastificationStyle.simple,
    //     title: Text(' ❌ Export Failed'),
    //     autoCloseDuration: const Duration(seconds: 5),
    //   );
    // }
  }

  Future<void> startSmsListener() async {
    const smsStream = EventChannel("com.kuber.native/stream");
    smsStream.receiveBroadcastStream().listen((event) {
      final data = Map<String, dynamic>.from(event);
      print("SMS from ${data['sender']}: ${data['message']}");
      // Handle SMS in Flutter

      NotificationService.instance.showActionNotification(title: data['sender'], body: data['message']);
    });
  }


}
