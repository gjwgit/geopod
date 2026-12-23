/// The primary [MaterialApp] widget.
///
// Time-stamp: <Monday 2026-06-15 07:33:53 +1000 Graham Williams>
///
/// Copyright (C) 2025, Software Innovation Institute, ANU.
///
/// Licensed under the GNU General Public License, Version 3 (the "License").
///
/// License: https://opensource.org/license/gpl-3-0.
//
// This program is free software: you can redistribute it and/or modify it under
// the terms of the GNU General Public License as published by the Free Software
// Foundation, either version 3 of the License, or (at your option) any later
// version.
//
// This program is distributed in the hope that it will be useful, but WITHOUT
// ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
// FOR A PARTICULAR PURPOSE.  See the GNU General Public License for more
// details.
//
// You should have received a copy of the GNU General Public License along with
// this program.  If not, see <https://opensource.org/license/gpl-3-0>.
///
/// Authors: Graham Williams, Miduo

library;

import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;

import 'package:material_ui/material_ui.dart';
import 'package:solidpod/solidpod.dart'
    show isUserLoggedIn, registerLogoutCacheCallback;
import 'package:solidui/solidui.dart';

import 'package:geopod/app_scaffold.dart';
import 'package:geopod/constants/app.dart';
import 'package:geopod/services/map_settings_service.dart';
import 'package:geopod/services/media/media_pod_service.dart';
import 'package:geopod/services/places_service.dart';
import 'package:geopod/services/pod_login_record.dart';

/// The root application widget.
///
/// Uses SolidLogin from solidui for authentication UI.

class App extends StatelessWidget {
  const App({super.key, this.skipLogin = true});

  /// Whether to go straight into the app at start-up, rather than show the
  /// login page. A saved session that can be restored goes straight in
  /// either way. See [PodLoginRecord].

  final bool skipLogin;

  @override
  Widget build(BuildContext context) {
    // Register global callback for clearing caches during logout
    // This is called once at app startup to ensure caches are cleared
    // BEFORE any blocking network operations during logout.
    registerLogoutCacheCallback(() async {
      await PlacesService.clearCache();

      // Note: MapSettings are user preferences, not user data,
      // so we don't clear them during logout.
    });

    // Wrap appScaffold to ensure preload happens on navigation.
    final appWithPreload = _AppScaffoldWrapper(child: appScaffold);

    // 20261223 gjw Never logged in to a Pod, GeoPod goes straight into the
    // app. Once a Pod has been used, a session that cannot be restored stops
    // at the login page instead, whose close button still goes into the app
    // without a Pod.

    final loginWidget = SolidLogin(
      skipLogin: skipLogin,
      image: const AssetImage('assets/images/app_image.png'),
      logo: const AssetImage('assets/images/app_icon.png'),
      title: appTitle.replaceAll(' - ', '\n'),
      customFolderPathList: const [
        'audio',
        'video',
        'encrypted_data',
        'places',
      ],
      clientId: 'https://gjwgit.github.io/geopod/client-profile.jsonld',
      // On web the redirect must be same-origin as where the app is served,
      // otherwise redirect.html's BroadcastChannel cannot hand the auth
      // response back and login hangs on the spinner. solidpod's
      // pickRedirectUri simply takes the first https:// entry (it does not
      // match on origin), so we derive the web entry from Uri.base.origin:
      // the deployed https host in production, and http://localhost:4400
      // under `flutter run -d chrome --web-port=4400`.
      redirectUris: kIsWeb
          ? ['${Uri.base.origin}/redirect.html']
          : const [
              'com.togaware.geopod://redirect',
              'http://localhost:4400/redirect.html',
            ],
      // SolidWriteFailureListener raises a modal dialog for any Pod write that
      // failed with nobody awaiting it, so a silently dropped save is
      // reported. Mounted once here, inside the MaterialApp.
      child: SolidWriteFailureListener(child: appWithPreload),
    );

    return SolidThemeApp(
      debugShowCheckedModeBanner: false,
      title: appTitle,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
      ),
      home: _StartupPreloader(child: loginWidget),
    );
  }
}

/// Preloads data on app startup for instant map page access.
/// All platforms use this for initial data preloading.

class _StartupPreloader extends StatefulWidget {
  const _StartupPreloader({required this.child});

  final Widget child;

  @override
  State<_StartupPreloader> createState() => _StartupPreloaderState();
}

class _StartupPreloaderState extends State<_StartupPreloader> {
  @override
  void initState() {
    super.initState();

    // Preload map settings on app startup (both guests and logged-in users)
    // Places data is now loaded on-demand by the map page.

    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(preloadMapSettings());
    });
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}

/// Wrapper that triggers preload when navigated to (for Continue button).
/// This ensures data is preloaded even when user navigates via Continue button
/// after the initial app startup preload.

class _AppScaffoldWrapper extends StatefulWidget {
  const _AppScaffoldWrapper({required this.child});

  final Widget child;

  @override
  State<_AppScaffoldWrapper> createState() => _AppScaffoldWrapperState();
}

class _AppScaffoldWrapperState extends State<_AppScaffoldWrapper> {
  @override
  void initState() {
    super.initState();

    // Trigger preload when this widget is mounted (after login)
    // Only preload local settings, network data will be loaded by pages themselves.

    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(preloadMapSettings());

      // Bootstrap missing index files on first login so that audio/video
      // pages don't produce spurious 404 responses before any media exists.

      unawaited(MediaPodService.ensureIndexFiles());

      // 20261223 gjw This wrapper appears afresh after every login, so it is
      // where a login is noticed and recorded. From then on, start-up shows
      // the login page whenever the saved session cannot be restored.

      unawaited(_recordLogin());
    });
  }

  /// Record a Pod login, should there be one. A login state that cannot be
  /// found out records nothing.

  Future<void> _recordLogin() async {
    try {
      if (await isUserLoggedIn()) await PodLoginRecord.note();
    } on Object catch (e) {
      debugPrint('[App] login state unknown: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
