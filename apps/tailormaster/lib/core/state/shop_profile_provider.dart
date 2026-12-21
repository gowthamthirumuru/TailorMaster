import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_settings_provider.dart';
import 'auth_session_provider.dart';

/// Boutique / tailor business profile persisted per `tailorId` so multiple
/// tailor accounts on a shared tablet or SaaS device never overwrite each other.
@immutable
class TailorShopProfile {
  const TailorShopProfile({
    this.tailorId,
    this.shopName = '',
    this.ownerName = '',
    this.phone = '',
    this.whatsapp = '',
    this.addressLine = '',
    this.city = '',
    this.stateName = '',
    this.pincode = '',
    this.gstNumber = '',
    this.receiptTagline = '',
    this.currencySymbol = '₹',
    this.isCompleted = false,
  });

  final String? tailorId;
  final String shopName;
  final String ownerName;
  final String phone;
  final String whatsapp;
  final String addressLine;
  final String city;
  final String stateName;
  final String pincode;
  final String gstNumber;
  final String receiptTagline;
  final String currencySymbol;
  final bool isCompleted;

  bool get hasBranding => shopName.trim().isNotEmpty;

  String get displayAddress {
    final parts = [
      addressLine.trim(),
      city.trim(),
      stateName.trim(),
      pincode.trim(),
    ].where((s) => s.isNotEmpty).toList();
    return parts.join(', ');
  }

  Map<String, dynamic> toJson() => {
    'tailorId': tailorId,
    'shopName': shopName,
    'ownerName': ownerName,
    'phone': phone,
    'whatsapp': whatsapp,
    'addressLine': addressLine,
    'city': city,
    'stateName': stateName,
    'pincode': pincode,
    'gstNumber': gstNumber,
    'receiptTagline': receiptTagline,
    'currencySymbol': currencySymbol,
    'isCompleted': isCompleted,
  };

  factory TailorShopProfile.fromJson(Map<String, dynamic> json) =>
      TailorShopProfile(
        tailorId: json['tailorId'] as String?,
        shopName: (json['shopName'] as String?) ?? '',
        ownerName: (json['ownerName'] as String?) ?? '',
        phone: (json['phone'] as String?) ?? '',
        whatsapp: (json['whatsapp'] as String?) ?? '',
        addressLine: (json['addressLine'] as String?) ?? '',
        city: (json['city'] as String?) ?? '',
        stateName: (json['stateName'] as String?) ?? '',
        pincode: (json['pincode'] as String?) ?? '',
        gstNumber: (json['gstNumber'] as String?) ?? '',
        receiptTagline: (json['receiptTagline'] as String?) ?? '',
        currencySymbol: (json['currencySymbol'] as String?) ?? '₹',
        isCompleted: (json['isCompleted'] as bool?) ?? false,
      );

  TailorShopProfile copyWith({
    String? tailorId,
    String? shopName,
    String? ownerName,
    String? phone,
    String? whatsapp,
    String? addressLine,
    String? city,
    String? stateName,
    String? pincode,
    String? gstNumber,
    String? receiptTagline,
    String? currencySymbol,
    bool? isCompleted,
  }) => TailorShopProfile(
    tailorId: tailorId ?? this.tailorId,
    shopName: shopName ?? this.shopName,
    ownerName: ownerName ?? this.ownerName,
    phone: phone ?? this.phone,
    whatsapp: whatsapp ?? this.whatsapp,
    addressLine: addressLine ?? this.addressLine,
    city: city ?? this.city,
    stateName: stateName ?? this.stateName,
    pincode: pincode ?? this.pincode,
    gstNumber: gstNumber ?? this.gstNumber,
    receiptTagline: receiptTagline ?? this.receiptTagline,
    currencySymbol: currencySymbol ?? this.currencySymbol,
    isCompleted: isCompleted ?? this.isCompleted,
  );
}

class ShopProfileNotifier extends Notifier<TailorShopProfile> {
  SharedPreferences? get _prefs => ref.read(sharedPreferencesProvider);

  String _storageKey(String? tailorId) =>
      tailorId == null || tailorId.isEmpty
      ? 'tm_shop_profile_default'
      : 'tm_shop_profile_$tailorId';

  @override
  TailorShopProfile build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final auth = ref.watch(authSessionProvider);
    if (prefs == null || !auth.isAuthenticated) {
      return const TailorShopProfile();
    }
    final raw = prefs.getString(_storageKey(auth.tailorId));
    if (raw == null || raw.isEmpty) {
      return TailorShopProfile(
        tailorId: auth.tailorId,
        phone: auth.identifier != null && !auth.identifier!.contains('@')
            ? auth.identifier!
            : '',
      );
    }
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return TailorShopProfile.fromJson(map);
    } catch (_) {
      return TailorShopProfile(tailorId: auth.tailorId);
    }
  }

  Future<void> saveProfile(TailorShopProfile profile) async {
    final auth = ref.read(authSessionProvider);
    final finalized = profile.copyWith(
      tailorId: auth.tailorId,
      isCompleted: true,
    );
    state = finalized;
    await _prefs?.setString(
      _storageKey(auth.tailorId),
      jsonEncode(finalized.toJson()),
    );
  }
}

final shopProfileProvider =
    NotifierProvider<ShopProfileNotifier, TailorShopProfile>(
      ShopProfileNotifier.new,
    );
