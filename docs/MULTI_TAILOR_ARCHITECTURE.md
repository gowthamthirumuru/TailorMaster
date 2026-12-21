# TailorMaster — Multi-Tailor Architecture Guide

This document outlines how TailorMaster is structured to serve **many independent tailors and boutiques** cleanly — starting offline-first today and plugging in real cloud auth & sync later with minimal code changes.

## 1. Current Local Tenant Architecture

- **`AuthSession` (`lib/core/state/auth_session_provider.dart`)**
  - Modes: `unauthenticated` → `guest` → `authenticated`.
  - Every signed-in tailor receives a deterministic `tailorId` (UUID stored locally in `tm_known_tailor_accounts` so signing out and back in restores their exact profile).
  - All UI calls `AuthGateway` (`LocalMockAuthGateway` today).

- **`TailorShopProfile` (`lib/core/state/shop_profile_provider.dart`)**
  - Stored per account under `tm_shop_profile_<tailorId>` so multiple tailors sharing a shop tablet never overwrite each other's business details.
  - Guests **completely skip** `/setup-profile` and default to unbranded `TailorMaster` exports.
  - Signed-in tailors see their **Shop Name** on Home and automatically brand **Order Card PDFs** (toggled via Settings → *Show Shop Branding on Exports*).

- **`AppSettings` (`lib/core/state/app_settings_provider.dart`)**
  - Persists immediately on every toggle to `SharedPreferences` under `tm_*` keys so settings remain identical across app restarts and phone reboots.
  - Covers: Measurement Display Format (`in` / `⅛" Tape` / `cm`), Side Seam (`1.5"` / `2.0"`), Hook/Eye Placket (`½"` / `¾"` / `1"`), Default Roll Width (`36"` / `44"` / `60"`), Preferred Output Mode, Keep Screen Awake in Marking Guide, Include Calibration Ruler on PDFs, Show Shop Branding on Exports, and all 7 Studio Themes.

## 2. Plugging In Real Auth Later (1-File Swap)

1. Implement `FirebaseAuthGateway implements AuthGateway` (Phone OTP, Email/Password, Google Sign-In) or `SupabaseAuthGateway`.
2. Override `authGatewayProvider` in `main.dart` / `app.dart`.
3. Map the backend `user.uid` directly to `AuthSession.tailorId`.
4. No changes are required in `AuthLoginScreen`, `ShopProfileSetupScreen`, `SettingsScreen`, or `app_router.dart`.

## 3. Future Multi-Branch / Cloud Sync Schema (Drift v2)

When adding cloud backup or multi-device sync across a boutique chain:
- Add nullable `tailor_id` / `branch_id` columns to `Customers`, `MeasurementProfiles`, and `PatternDrafts` inside `lib/data/db/tables.dart` and bump `schemaVersion` to `2`.
- Scope every query by `authSession.tailorId` while keeping existing offline rows accessible under the primary owner account.
- Optional subscription flags (`planTier`: `free` / `boutique_pro` / `multi_branch`) can live directly inside `AuthSession` or a sibling `entitlementsProvider`.
