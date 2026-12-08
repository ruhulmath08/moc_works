import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:moc_mobile/data/data_source/app_preferences.dart';
import 'package:moc_mobile/domain/repositories/auth_repository.dart';

class ClearAppDataUseCase {
  const ClearAppDataUseCase({
    required this.authRepository,
    required this.appPreferences,
    required this.secureStorage,
  });

  final AuthRepository authRepository;
  final AppPreferences appPreferences;
  final FlutterSecureStorage secureStorage;

  Future<void> call() async {
    final savedEmail = appPreferences.readEmail();

    await authRepository.clearSession();
    await secureStorage.deleteAll();
    await appPreferences.clearAll();

    // Keep email so the login field can be prefilled after logout.
    if (savedEmail != null && savedEmail.isNotEmpty) {
      await appPreferences.saveEmail(savedEmail);
    }
  }
}
