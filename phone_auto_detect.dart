import 'package:flutter/foundation.dart';
import 'package:flutter_sim_data/sim_data.dart';
import 'package:permission_handler/permission_handler.dart';

/// Best-effort read of the SIM card's registered phone number (Android only).
///
/// Requests the phone permission (READ_PHONE_STATE / READ_PHONE_NUMBERS), then
/// reads the SIM cards and returns the first number that passes [validator].
///
/// [validator] should normalize/validate a raw phone number string and return
/// a clean, formatted number if valid, or `null` if it isn't. This makes the
/// function reusable for any country's phone number format — just pass in
/// your own validation logic.
///
/// Returns null — and never throws — in every unhappy path: not Android, the
/// permission was denied, there's no SIM, the platform simply doesn't expose
/// the number (common on modern Android and many carriers), or the number
/// doesn't pass [validator]. Callers treat null as "just leave the field empty".
Future<String?> tryGetSimPhoneNumber({
  required String? Function(String? rawNumber) validator,
}) async {
  // Only Android exposes this; don't prompt anywhere else.
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return null;

  try {
    final status = await Permission.phone.request();
    if (!status.isGranted) return null;

    final cards = await SimData().getSimData();
    for (final card in cards) {
      final normalized = validator(card.phoneNumber);
      if (normalized != null) return normalized;
    }
    return null;
  } catch (e) {
    debugPrint('tryGetSimPhoneNumber failed: $e');
    return null;
  }
}

/// Example validator for Uzbek phone numbers (+998 XX XXX XX XX).
/// Pass your own validator for other countries.
String? formatUzbekPhoneNumber(String? raw) {
  if (raw == null) return null;
  final digits = raw.replaceAll(RegExp(r'[^\d]'), '');

  String? nineDigits;
  if (digits.length == 12 && digits.startsWith('998')) {
    nineDigits = digits.substring(3);
  } else if (digits.length == 9) {
    nineDigits = digits;
  }

  if (nineDigits == null || nineDigits.length != 9) return null;
  return '+998$nineDigits';
}
