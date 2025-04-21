import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/view/consent/sms.service.dart';

/// Created by Balaji Malathi on 4/20/2025 at 10:48.
class HomeViewModel extends BaseModel with BaseViewModel {
  @override
  void setContext(BuildContext context) => this.context = context;

  //region Variable Initialization

  //endregion
  @override
  Future<void> init() async {
    // _service.hasConsent("type");
  }

  Future dumpFiles() async {
    setState(ViewState.busy);
    await SMSService.instance.dumpAllSmsToFile();
    setState(ViewState.idle);
  }


}
