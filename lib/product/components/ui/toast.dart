import 'package:flutter/material.dart';
import 'package:toastification/toastification.dart';

void showToast(String message) {
  toastification.show(
    style: ToastificationStyle.simple,
    title: Text(message),
    autoCloseDuration: const Duration(seconds: 3),
  );
}
