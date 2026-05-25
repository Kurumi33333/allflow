import 'package:motor/motor.dart';

abstract final class AppTaskCardMotion {
  const AppTaskCardMotion._();

  static const Duration entranceDuration = Duration(milliseconds: 420);
  static const Duration transferDuration = Duration(milliseconds: 260);

  static const Motion entrance = Motion.smoothSpring(
    duration: entranceDuration,
  );

  static const Motion transfer = Motion.smoothSpring(
    duration: transferDuration,
  );
}
