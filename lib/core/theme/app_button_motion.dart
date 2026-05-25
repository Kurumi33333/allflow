import 'package:motor/motor.dart';

enum AppButtonMotionPreset {
  gentle,
  balanced,
  lively,
}

abstract final class AppButtonMotion {
  const AppButtonMotion._();

  static Motion scale(AppButtonMotionPreset preset) {
    switch (preset) {
      case AppButtonMotionPreset.gentle:
        return MaterialSpringMotion.standardEffectsSlow();
      case AppButtonMotionPreset.balanced:
        return MaterialSpringMotion.standardEffectsDefault();
      case AppButtonMotionPreset.lively:
        return MaterialSpringMotion.expressiveSpatialDefault();
    }
  }
}
