import 'app.dart';
import 'config/app_environment.dart';

SunvineApp bootstrap() {
  const configuredEnvironment = String.fromEnvironment('APP_ENV');
  final environment = AppEnvironment.parse(configuredEnvironment);
  return SunvineApp(environment: environment);
}
