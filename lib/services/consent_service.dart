import 'dart:async';

import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'analytics_service.dart';

abstract class ConsentService {
  Future<bool> gatherConsent();
  Future<bool> isPrivacyOptionsRequired();
  Future<void> showPrivacyOptionsForm();
}

/// Google User Messaging Platform (UMP) consent wrapper for EEA/UK/Switzerland.
class GoogleUmpConsentService implements ConsentService {
  GoogleUmpConsentService(this._analytics);

  final AnalyticsService _analytics;

  @override
  Future<bool> gatherConsent() async {
    final completer = Completer<bool>();
    final params = ConsentRequestParameters();

    ConsentInformation.instance.requestConsentInfoUpdate(
      params,
      () async {
        final status = await ConsentInformation.instance.getConsentStatus();
        if (status == ConsentStatus.required) {
          await _analytics.logConsentShown();
        }
        ConsentForm.loadAndShowConsentFormIfRequired((FormError? error) async {
          final canRequest = await ConsentInformation.instance.canRequestAds();
          final updatedStatus =
              await ConsentInformation.instance.getConsentStatus();
          if (error == null &&
              (updatedStatus == ConsentStatus.obtained ||
                  updatedStatus == ConsentStatus.notRequired)) {
            await _analytics.logConsentGranted(
              consentMode: canRequest ? 'ump_ready' : 'restricted',
            );
          }
          if (!completer.isCompleted) {
            completer.complete(canRequest);
          }
        });
      },
      (FormError error) async {
        // Offline or network error: fall back cleanly without blocking puzzle play.
        final canRequest = await ConsentInformation.instance.canRequestAds();
        if (!completer.isCompleted) {
          completer.complete(canRequest);
        }
      },
    );

    return completer.future.timeout(
      const Duration(seconds: 6),
      onTimeout: () async => ConsentInformation.instance.canRequestAds(),
    );
  }

  @override
  Future<bool> isPrivacyOptionsRequired() async {
    final status =
        await ConsentInformation.instance.getPrivacyOptionsRequirementStatus();
    return status == PrivacyOptionsRequirementStatus.required;
  }

  @override
  Future<void> showPrivacyOptionsForm() async {
    final completer = Completer<void>();
    ConsentForm.showPrivacyOptionsForm((FormError? error) {
      if (!completer.isCompleted) {
        completer.complete();
      }
    });
    return completer.future;
  }
}
