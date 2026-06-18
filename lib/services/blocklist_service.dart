import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';

class BlocklistService extends ChangeNotifier {
  final Set<String> _rules = {};
  final Set<String> _customDomains = {};
  bool _isUpdating = false;
  DateTime? _lastUpdated;

  bool _easyListEnabled = true;
  bool _easyPrivacyEnabled = false;
  bool _noCoinEnabled = false;
  bool _youtubeAdsEnabled = true;

  Set<String> get rules => Set.unmodifiable(_rules);
  bool get isUpdating => _isUpdating;
  DateTime? get lastUpdated => _lastUpdated;
  int get blockedCount => _rules.length + _customDomains.length;

  bool get easyListEnabled => _easyListEnabled;
  bool get easyPrivacyEnabled => _easyPrivacyEnabled;
  bool get noCoinEnabled => _noCoinEnabled;
  bool get youtubeAdsEnabled => _youtubeAdsEnabled;

  BlocklistService() {
    _loadDefaults();
  }

  void _loadDefaults() {
    _rules.addAll(_youtubeAdDomains);
    _rules.addAll(_commonAdDomains);
  }

  void setEasyListEnabled(bool v) {
    _easyListEnabled = v;
    _updateRules();
    notifyListeners();
  }

  void setEasyPrivacyEnabled(bool v) {
    _easyPrivacyEnabled = v;
    _updateRules();
    notifyListeners();
  }

  void setNoCoinEnabled(bool v) {
    _noCoinEnabled = v;
    _updateRules();
    notifyListeners();
  }

  void setYoutubeAdsEnabled(bool v) {
    _youtubeAdsEnabled = v;
    _updateRules();
    notifyListeners();
  }

  void _updateRules() {
    _rules.clear();
    if (_youtubeAdsEnabled) _rules.addAll(_youtubeAdDomains);
    _rules.addAll(_commonAdDomains);
    if (_easyListEnabled) _rules.addAll(_easyListDomains);
    if (_easyPrivacyEnabled) _rules.addAll(_easyPrivacyDomains);
    if (_noCoinEnabled) _rules.addAll(_noCoinDomains);
    _rules.addAll(_customDomains);
  }

  void addCustomDomain(String domain) {
    final d = domain.trim().toLowerCase();
    if (d.isNotEmpty) {
      _customDomains.add(d);
      _rules.add(d);
      notifyListeners();
    }
  }

  void removeCustomDomain(String domain) {
    _customDomains.remove(domain);
    _rules.remove(domain);
    notifyListeners();
  }

  Future<void> updateLists() async {
    _isUpdating = true;
    notifyListeners();

    try {
      if (_easyListEnabled) {
        final rules = await _fetchList(
          'https://easylist.to/easylist/easylist.txt',
        );
        _rules.addAll(rules);
      }

      if (_youtubeAdsEnabled) {
        _rules.addAll(_youtubeAdDomains);
      }
    } catch (e) {
      debugPrint('Failed to update blocklists: $e');
    }

    _isUpdating = false;
    _lastUpdated = DateTime.now();
    notifyListeners();
  }

  Future<List<String>> _fetchList(String url) async {
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        return response.body
            .split('\n')
            .where((line) => line.startsWith('||') && line.contains('^'))
            .map((line) {
          final domain = line
              .replaceAll('||', '')
              .replaceAll('^', '')
              .trim();
          return domain;
        }).where((d) => d.isNotEmpty).toList();
      }
    } catch (_) {}
    return [];
  }

  static const _youtubeAdDomains = [
    'googlevideo.com',
    'ytimg.com',
    'doubleclick.net',
    'googleadservices.com',
    'googlesyndication.com',
    'google-analytics.com',
    'googletagmanager.com',
    'googleapis.com',
    'gstatic.com',
    'youtube.com',
    'youtu.be',
    'ads.youtube.com',
    'adservice.google.com',
    'pagead2.googlesyndication.com',
    'googleads.g.doubleclick.net',
    'pubads.g.doubleclick.net',
    'securepubads.g.doubleclick.net',
    'tpc.googlesyndication.com',
    'ad.doubleclick.net',
    'adclick.g.doubleclick.net',
  ];

  static const _commonAdDomains = [
    'adserver.com',
    'adserver.net',
    'adsrvr.org',
    'adnxs.com',
    'rubiconproject.com',
    'criteo.com',
    'criteo.net',
    'casalemedia.com',
    'openx.net',
    'pubmatic.com',
    'contextweb.com',
    'moatads.com',
    'adsafeprotected.com',
    'scorecardresearch.com',
    'quantserve.com',
    'exelator.com',
    'bluekai.com',
    'demdex.net',
    'adsrvr.org',
    'adform.net',
    'adition.com',
    'adzerk.net',
    'bidswitch.net',
    'lijit.com',
    'sovrn.com',
    'spotx.tv',
    'spotxchange.com',
    'taboola.com',
    'outbrain.com',
    'outbrainimg.com',
    'amazon-adsystem.com',
    'advertising.com',
    'atwola.com',
    'inmobi.com',
    'millennialmedia.com',
    'mopub.com',
    'chartbeat.net',
    'chartbeat.com',
    'comscore.com',
    'parsely.com',
    'sharethis.com',
    'addthis.com',
    'addtoany.com',
    'disqus.com',
    'facebook.com',
    'fbcdn.net',
    'twitter.com',
    'twimg.com',
    'pinterest.com',
    'linkedin.com',
    'instagram.com',
    'cdninstagram.com',
  ];

  static const _easyListDomains = [
    'adserver.com',
    'adserver.net',
    'adsrvr.org',
    'adnxs.com',
    'rubiconproject.com',
  ];

  static const _easyPrivacyDomains = [
    'google-analytics.com',
    'googletagmanager.com',
    'scorecardresearch.com',
    'quantserve.com',
    'comscore.com',
    'chartbeat.com',
    'chartbeat.net',
  ];

  static const _noCoinDomains = [
    'coinhive.com',
    'coin-hive.com',
    'crypto-loot.com',
    'coinlab.biz',
    'coinblind.com',
    'coinnebula.com',
  ];
}
