import 'package:flutter/services.dart';
import 'package:rxdart/rxdart.dart';

/// Created by Balaji Malathi on 4/20/2025 at 13:07.
class SMSService {
  static final SMSService instance = SMSService._init();

  // final Telephony _telephony = Telephony.instance;
  static const platformStream = 'com.kuber.native/stream';

  SMSService._init();

  Future<void> init() async {}

  Future<void> startSmsListener() async {
    const smsStream = EventChannel(platformStream);
    smsStream
        .receiveBroadcastStream()
        .map((event) => Map<String, dynamic>.from(event))
        // Debounce by 500ms
        .debounceTime(const Duration(milliseconds: 500))
        // Distinct until message content changes
        .distinct(
          (prev, next) =>
              prev['sender'] == next['sender'] &&
              prev['message'] == next['message'],
        )
        .listen((data) {
          // Handle SMS in Flutter
          // print(
          //   "SMS from ${data['sender']}: ${data['message']} on ${data["timestamp"]}",
          // );
        });
  }
}
