import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/app_config.dart';
import '../models/auto_fill_result.dart';

class FunctionsService {
  FunctionsService() {
    if (useEmulator) {
      FirebaseFunctions.instance.useFunctionsEmulator(emulatorHost, 5001);
    }
  }

  Future<AutoFillResult?> callAutoFill({
    required String photoBase64,
    required String locale,
  }) async {
    final callable =
        FirebaseFunctions.instance.httpsCallable('llmAutoFill');
    try {
      final result = await callable
          .call<Map<String, dynamic>>({'photoBase64': photoBase64, 'locale': locale})
          .timeout(const Duration(seconds: 30));
      return AutoFillResult.fromJson(result.data);
    } on FirebaseFunctionsException {
      rethrow;
    } catch (_) {
      return null;
    }
  }

  Future<void> callSetUserRole({
    required String targetUid,
    required String role,
  }) async {
    final callable =
        FirebaseFunctions.instance.httpsCallable('setUserRole');
    await callable.call<Map<String, dynamic>>({
      'targetUid': targetUid,
      'role': role,
    });
  }
}

final functionsServiceProvider = Provider<FunctionsService>(
  (_) => FunctionsService(),
);
