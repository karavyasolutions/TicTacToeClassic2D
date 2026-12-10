import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// AdMob ad unit IDs.
///
/// These are Google's official TEST IDs: they always show "Test Ad" and are
/// safe to click. Before publishing, replace them with the IDs from your own
/// AdMob account (and the App ID in android/app/src/main/AndroidManifest.xml).
/// Never click your own real ads: AdMob can suspend the account.
class AdIds {
  static const String banner = 'ca-app-pub-3940256099942544/6300978111';

  /// Full-screen VIDEO interstitial (usually 15-30 s, skippable after ~5 s).
  /// In your AdMob account create an "Interstitial" ad unit and allow only
  /// "Video" ad types to get video-only ads.
  static const String interstitial = 'ca-app-pub-3940256099942544/8691691433';
}

/// Loads and shows ads. Does nothing until [init] is called, so widget tests
/// and unsupported platforms run without the ads SDK.
class AdService {
  AdService._();
  static final AdService instance = AdService._();

  bool _initialized = false;
  final Completer<bool> _ready = Completer<bool>();
  InterstitialAd? _interstitial;
  bool _interstitialLoading = false;

  bool get isEnabled => _initialized;

  /// Completes with true once ads can be requested (false if unavailable).
  /// Never completes when [init] was not called (e.g. in widget tests).
  Future<bool> get ready => _ready.future;

  Future<void> init() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      _ready.complete(false);
      return;
    }
    try {
      // The app is aimed at children: request child-safe, G-rated ads only.
      await MobileAds.instance.updateRequestConfiguration(
        RequestConfiguration(
          ageRestrictedTreatment: AgeRestrictedTreatment.child,
          maxAdContentRating: MaxAdContentRating.g,
        ),
      );
      await MobileAds.instance.initialize();
      _initialized = true;
      _ready.complete(true);
      _loadInterstitial();
    } catch (e) {
      debugPrint('Ads disabled: $e');
      if (!_ready.isCompleted) _ready.complete(false);
    }
  }

  void _loadInterstitial() {
    if (!_initialized || _interstitialLoading || _interstitial != null) return;
    _interstitialLoading = true;
    InterstitialAd.load(
      adUnitId: AdIds.interstitial,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialLoading = false;
          _interstitial = ad;
        },
        onAdFailedToLoad: (error) {
          debugPrint('Interstitial failed to load: $error');
          _interstitialLoading = false;
          _interstitial = null;
        },
      ),
    );
  }

  /// Shows the full-screen video ad if one has finished loading.
  /// Completes when the ad is closed (or immediately if none is shown).
  Future<void> maybeShowInterstitial() {
    final ad = _interstitial;
    if (ad == null) {
      // The last load failed (no fill / network): try again for next time.
      _loadInterstitial();
      return Future.value();
    }

    final done = Completer<void>();
    _interstitial = null;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _loadInterstitial();
        if (!done.isCompleted) done.complete();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _loadInterstitial();
        if (!done.isCompleted) done.complete();
      },
    );
    ad.show();
    return done.future;
  }
}

/// A standard 320x50 banner. Takes no space until an ad has loaded.
class BannerAdWidget extends StatefulWidget {
  const BannerAdWidget({super.key});

  @override
  State<BannerAdWidget> createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends State<BannerAdWidget> {
  BannerAd? _banner;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    AdService.instance.ready.then((ok) {
      if (ok && mounted) _load();
    });
  }

  void _load() {
    _banner = BannerAd(
      adUnitId: AdIds.banner,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('Banner failed to load: $error');
          ad.dispose();
          _banner = null;
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    _banner?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final banner = _banner;
    if (banner == null || !_loaded) return const SizedBox.shrink();
    return SafeArea(
      top: false,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: banner.size.width.toDouble(),
            height: banner.size.height.toDouble(),
            child: AdWidget(ad: banner),
          ),
        ],
      ),
    );
  }
}
