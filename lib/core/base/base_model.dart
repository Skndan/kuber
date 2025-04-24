import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:kuber/core/base/base_view.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/core/enums/connectivity.dart';
import 'package:kuber/core/enums/view_state.dart';
import 'package:kuber/core/navigation/router_service.dart';

import '../network/connectivity.service.dart' show ConnectivityService;

export 'package:kuber/core/enums/view_state.dart';

/// [BaseModel] extends with ViewModel in the [BaseView]
///
class BaseModel extends ChangeNotifier {
  ViewState _state = ViewState.idle;

  ViewState get state => _state;

  /// [ViewState] is handling the State of the Page
  ///
  /// [ViewState.idle] is the default state of the page
  ///
  /// Before calling the the API or async function in order to display content on the
  /// page, use setState to define the state of the page, example,
  /// ```dart
  /// setState(ViewState.busy);
  /// await Future();
  /// setState(ViewState.idle);
  /// ```
  ///
  void setState(ViewState viewState) {
    _state = viewState;
    notifyListeners();
  }

  NetworkStatus _connectivityStatus = NetworkStatus.offline;

  NetworkStatus get network => _connectivityStatus;

  late final StreamSubscription<NetworkStatus> _subscription;

  BaseModel() {
    // Subscribe to the connectivity Changed Steam
    _initConnectivityListener();
  }

  void _initConnectivityListener() {
    _subscription = ConnectivityService().statusStream.listen((status) {
      setNetwork(status);
    });
    // Optional: initialize with current status
    ConnectivityService().getCurrentStatus().then(setNetwork);
  }

  void setNetwork(NetworkStatus status) {
    _connectivityStatus = status;

    final context = RouterService.instance.navigatorKey.currentContext;
    if (context != null) {
      if (status == NetworkStatus.offline) {
        const snackBar = SnackBar(
          content: Text('You are offline'),
          backgroundColor: Colors.red,
          duration: Duration(days: 365),
        );
        ScaffoldMessenger.of(context).showSnackBar(snackBar);
      } else {
        ScaffoldMessenger.of(context).clearSnackBars();
      }
    }

    notifyListeners();
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

/// [BaseViewModel] is a mixin class to reuse the variables and functions on ViewModel to extend the
/// [BuildContext], [LocalManager] and [RouterService], so we do not need to
/// initialize to use, it will be auto initialized when they are invoked in the ViewModel
abstract mixin class BaseViewModel {
  /// [BuildContext] is used to identify the context of the page, it will be utilized in the ViewModel
  /// to handle the [Navigator] or [BottomSheet] or [Dialog]
  ///
  late BuildContext context;

  LocalManager localManager = LocalManager.instance;

  RouterService routerService = RouterService.instance;

  /// Function used to initialize the [BuildContext] for the ViewModel
  ///
  void setContext(BuildContext context);

  /// [init] will be called first when the ViewModel is declared
  ///
  void init() {}

  final formKey = GlobalKey<FormBuilderState>();
}
