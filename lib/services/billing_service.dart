import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../config/app_config.dart';

enum BillingActionResult {
  started,
  storeUnavailable,
  productNotConfigured,
  error,
}

abstract class BillingService {
  String get displayPrice;
  bool get isStoreAvailable;
  Future<void> initialize({
    required void Function(bool restored) onEntitlementGranted,
    required void Function(String message) onStatusMessage,
  });
  Future<BillingActionResult> buyRemoveAds();
  Future<BillingActionResult> restorePurchases();
  void dispose();
}

class PlayBillingService implements BillingService {
  PlayBillingService(this._config);

  final AppConfig _config;
  final InAppPurchase _iap = InAppPurchase.instance;

  StreamSubscription<List<PurchaseDetails>>? _subscription;
  ProductDetails? _productDetails;
  bool _available = false;

  void Function(bool restored)? _onEntitlementGranted;
  void Function(String message)? _onStatusMessage;

  @override
  String get displayPrice =>
      _productDetails?.price ?? _config.removeAdsFallbackPrice;

  @override
  bool get isStoreAvailable => _available;

  @override
  Future<void> initialize({
    required void Function(bool restored) onEntitlementGranted,
    required void Function(String message) onStatusMessage,
  }) async {
    _onEntitlementGranted = onEntitlementGranted;
    _onStatusMessage = onStatusMessage;

    try {
      _available = await _iap.isAvailable();
    } catch (_) {
      _available = false;
    }

    _subscription = _iap.purchaseStream.listen(
      _handlePurchaseUpdates,
      onError: (Object error) {
        _onStatusMessage?.call('Billing error: $error');
      },
    );

    if (!_available) return;

    try {
      final response =
          await _iap.queryProductDetails({_config.removeAdsProductId});
      if (response.productDetails.isNotEmpty) {
        _productDetails = response.productDetails.first;
      }
      // Automatically verify past purchases on startup (PRD M12).
      await _iap.restorePurchases();
    } catch (e) {
      debugPrint('Play Billing initialization query skipped: $e');
    }
  }

  Future<void> _handlePurchaseUpdates(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      if (purchase.productID != _config.removeAdsProductId) continue;

      switch (purchase.status) {
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          if (purchase.pendingCompletePurchase) {
            await _iap.completePurchase(purchase);
          }
          _onEntitlementGranted?.call(
            purchase.status == PurchaseStatus.restored,
          );
        case PurchaseStatus.error:
          _onStatusMessage?.call(
            purchase.error?.message ?? 'Purchase could not be completed.',
          );
        case PurchaseStatus.canceled:
          _onStatusMessage?.call('Purchase canceled.');
        case PurchaseStatus.pending:
          _onStatusMessage?.call('Purchase pending confirmation...');
      }
    }
  }

  @override
  Future<BillingActionResult> buyRemoveAds() async {
    if (!_available) return BillingActionResult.storeUnavailable;
    if (_productDetails == null) {
      try {
        final response =
            await _iap.queryProductDetails({_config.removeAdsProductId});
        if (response.productDetails.isNotEmpty) {
          _productDetails = response.productDetails.first;
        }
      } catch (_) {}
    }
    final product = _productDetails;
    if (product == null) return BillingActionResult.productNotConfigured;

    try {
      final param = PurchaseParam(productDetails: product);
      final ok = await _iap.buyNonConsumable(purchaseParam: param);
      return ok ? BillingActionResult.started : BillingActionResult.error;
    } catch (_) {
      return BillingActionResult.error;
    }
  }

  @override
  Future<BillingActionResult> restorePurchases() async {
    if (!_available) return BillingActionResult.storeUnavailable;
    try {
      await _iap.restorePurchases();
      return BillingActionResult.started;
    } catch (_) {
      return BillingActionResult.error;
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
  }
}
