import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/command/command.dart';
import 'package:kuber/features/onboarding/domain/consent_repository.dart';

class ConsentViewModel extends BaseModel {
  ConsentViewModel({required ConsentRepository consent}) {
    save = bindCommand(
      Command1((granted) => guard(() => consent.setAnalyticsConsent(granted))),
    );
  }

  late final Command1<void, bool> save;
}
