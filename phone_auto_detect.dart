import 'package:flutter/foundation.dart';
import 'package:flutter_sim_data/sim_data.dart';
import 'package:permission_handler/permission_handler.dart';

import 'phone_validator.dart';

/// Best-effort read of the SIM card's registered phone number (Android only).
///
/// Requests the phone permission (READ_PHONE_STATE / READ_PHONE_NUMBERS), then
/// reads the SIM cards and returns the first number that normalises to a valid
/// Uzbek one via [formatUzbekPhoneNumber].
///
/// Returns null — and never throws — in every unhappy path: not Android, the
/// permission was denied, there's no SIM, the platform simply doesn't expose
/// the number (common on modern Android and many carriers), or the number isn't
/// a valid Uzbek one. Callers treat null as "just leave the field empty".
Future<String?> tryGetSimPhoneNumber() async {
  // Only Android exposes this; don't prompt anywhere else.
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return null;

  try {
    final status = await Permission.phone.request();
    if (!status.isGranted) return null;

    final cards = await SimData().getSimData();
    for (final card in cards) {
      final normalized = formatUzbekPhoneNumber(card.phoneNumber);
      if (normalized != null) return normalized;
    }
    return null;
  } catch (e) {
    debugPrint('tryGetSimPhoneNumber failed: $e');
    return null;
  }
}
