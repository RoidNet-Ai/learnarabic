import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../state/app_state.dart';

/// RevenueCat public SDK keys are passed at build time, for example
/// `--dart-define=RC_ANDROID_KEY=goog_xxx --dart-define=RC_IOS_KEY=appl_xxx`.
/// Without a key for the current platform billing stays off: nothing is
/// gated and no paywall is shown, so a build without keys never locks users.
/// With a key, gating applies from the first frame and survives a failed
/// RevenueCat initialization (see BillingState.gating).
/// A screenshot capture build opens the whole app, so the store images show the
/// real lessons, question banks and answered states instead of rows with a lock
/// on them. Only the capture workflow passes this define; a release build never
/// sets it, so shipped users are gated exactly as before.
const bool captureUnlocked =
    !kReleaseMode && bool.fromEnvironment('SHOTS_UNLOCKED');

class BillingConfig {
  BillingConfig._();

  /// This app's own RevenueCat public keys (read from the project on
  /// 2026-12-17). A public key is made to ship inside the app: it can only
  /// read this project's offerings, never the account. A build can still
  /// override them with `--dart-define`, and an empty define falls back here
  /// instead of blanking the key.
  static const String _androidDefine = String.fromEnvironment('RC_ANDROID_KEY');
  static const String _iosDefine = String.fromEnvironment('RC_IOS_KEY');
  static const String _androidBuiltIn = 'goog_ERTjTKOleeJDWKmwZeeivULfALx';
  static const String _iosBuiltIn = 'appl_GhBqeVAsPHZayyZSxPcbEtYDvaR';

  static const String androidKey = _androidDefine == ''
      ? _androidBuiltIn
      : _androidDefine;
  static const String iosKey = _iosDefine == '' ? _iosBuiltIn : _iosDefine;

  /// Entitlement identifier configured in RevenueCat.
  static const String entitlement = 'pro';

  /// Offering identifier of the one-time welcome offer (optional).
  static const String welcomeOffering = 'welcome';

  static String get apiKey {
    if (kIsWeb) return '';
    return defaultTargetPlatform == TargetPlatform.iOS ? iosKey : androidKey;
  }

  /// Store product ids follow com.roidnet.learnarabic.`<product>`. Matching is done
  /// with "contains" because Google appends the base plan to subscription ids.
  static const String monthly = 'pro_monthly';
  static const String yearly = 'pro_yearly';
  static const String yearlyDiscount = 'pro_yrdisc';
  static const String lifetime = 'pro_lifetime';
  static const String lifetimeDiscount = 'pro_lifetime_discount';
}

class BillingState {
  const BillingState({
    this.configured = false,
    this.grandfathered = false,
    this.pro = false,
    this.current,
    this.welcome,
    this.loading = false,
    this.error,
  });

  final bool configured;

  /// True for a device that already had this app before the store key shipped.
  /// Those readers keep the access they have today: the free tier only starts
  /// to bite for fresh installs, because taking lessons away from people who
  /// were happily using the app is not a fix, it is a bait and switch.
  final bool grandfathered;
  final bool pro;
  final Offering? current;
  final Offering? welcome;
  final bool loading;
  final String? error;

  /// True when free-tier limits and paywalls apply. A release build carries
  /// a RevenueCat key, so gating holds even if RevenueCat initialization
  /// fails or has not finished: free lessons stay open and paid lessons stay
  /// locked instead of the whole course unlocking. A build with no key at
  /// all (local/dev) never gates.
  bool get gating =>
      !captureUnlocked &&
      BillingConfig.apiKey.isNotEmpty &&
      !grandfathered &&
      !pro;

  BillingState copyWith({
    bool? configured,
    bool? grandfathered,
    bool? pro,
    Offering? current,
    Offering? welcome,
    bool? loading,
    String? error,
    bool clearError = false,
  }) => BillingState(
    configured: configured ?? this.configured,
    grandfathered: grandfathered ?? this.grandfathered,
    pro: pro ?? this.pro,
    current: current ?? this.current,
    welcome: welcome ?? this.welcome,
    loading: loading ?? this.loading,
    error: clearError ? null : (error ?? this.error),
  );
}

class BillingNotifier extends Notifier<BillingState> {
  static const _proKey = 'pro_cached';

  @override
  BillingState build() {
    final prefs = ref.watch(prefsProvider);
    Future.microtask(_init);
    return BillingState(
      pro: prefs.getBool(_proKey) ?? false,
      grandfathered: _wasAlreadyInstalled(prefs),
    );
  }

  /// A device that already ran this app has written something to its own
  /// storage; a fresh install has nothing stored until the app writes it on
  /// first launch. The check is the stored state itself, not a version flag,
  /// so it cannot be wrong about a reader who was here yesterday.
  static bool _wasAlreadyInstalled(SharedPreferences prefs) =>
      prefs.getKeys().isNotEmpty;

  Future<void> _init() async {
    final key = BillingConfig.apiKey;
    if (key.isEmpty) return;
    try {
      await Purchases.configure(PurchasesConfiguration(key));
      // The provider can be gone by the time the store answers: this future is
      // started from build() and nothing awaits it. Touching state after that
      // throws UnmountedRefException, which is how the review locale test went
      // red - the exception, not a string, was what failed it.
      if (!ref.mounted) return;
      state = state.copyWith(configured: true);
      Purchases.addCustomerInfoUpdateListener(_apply);
      final info = await Purchases.getCustomerInfo();
      if (!ref.mounted) return;
      _apply(info);
      await refreshOfferings();
    } catch (_) {
      if (ref.mounted) state = state.copyWith(error: 'init');
    }
  }

  /// One RevenueCat entitlement covers subscriptions and lifetime.
  void _apply(CustomerInfo info) {
    // Also reached from the store's own listener, which outlives a disposed
    // provider in tests and on a hot restart.
    if (!ref.mounted) return;
    final pro = info.entitlements.active.containsKey(BillingConfig.entitlement);
    ref.read(prefsProvider).setBool(_proKey, pro);
    state = state.copyWith(pro: pro);
  }

  Future<void> refreshOfferings() async {
    if (!state.configured) return;
    state = state.copyWith(loading: true, clearError: true);
    try {
      final offerings = await Purchases.getOfferings();
      if (!ref.mounted) return;
      state = state.copyWith(
        current: offerings.current,
        welcome: offerings.all[BillingConfig.welcomeOffering],
        loading: false,
      );
    } catch (_) {
      if (ref.mounted) {
        state = state.copyWith(loading: false, error: 'offerings');
      }
    }
  }

  /// Returns true when the purchase unlocked pro.
  Future<bool> buy(Package package) async {
    state = state.copyWith(loading: true, clearError: true);
    try {
      final result = await Purchases.purchase(PurchaseParams.package(package));
      _apply(result.customerInfo);
      state = state.copyWith(loading: false);
      return state.pro;
    } on PlatformException catch (e) {
      final code = PurchasesErrorHelper.getErrorCode(e);
      state = state.copyWith(
        loading: false,
        error: code == PurchasesErrorCode.purchaseCancelledError
            ? null
            : 'purchase',
      );
      return false;
    } catch (_) {
      state = state.copyWith(loading: false, error: 'purchase');
      return false;
    }
  }

  Future<bool> restore() async {
    if (!state.configured) return false;
    state = state.copyWith(loading: true, clearError: true);
    try {
      _apply(await Purchases.restorePurchases());
      state = state.copyWith(loading: false);
      return state.pro;
    } catch (_) {
      state = state.copyWith(loading: false, error: 'restore');
      return false;
    }
  }
}

final billingProvider = NotifierProvider<BillingNotifier, BillingState>(
  BillingNotifier.new,
);
