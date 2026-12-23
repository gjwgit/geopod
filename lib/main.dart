/// Define the main entry point for the app.
///
// Time-stamp: <Monday 2026-06-15 07:40:01 +1000 Graham Williams>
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
/// Authors: Graham Williams

library;

import 'package:material_ui/material_ui.dart';
import 'package:solidpod/solidpod.dart' show KeyManager, setAppDirName;
import 'package:solidui/solidui.dart';
import 'package:video_player_media_kit/video_player_media_kit.dart';
import 'package:window_manager/window_manager.dart';

import 'package:geopod/app.dart';
import 'package:geopod/app_scaffold.dart';
import 'package:geopod/constants/app.dart';
import 'package:geopod/services/places/encrypted_places_service.dart';
import 'package:geopod/services/pod_login_record.dart';
import 'package:geopod/utils/platform_io.dart'
    if (dart.library.html) 'package:geopod/utils/platform_web.dart';

/// Main entry point for the application.

void main() async {
  // We require [async] because we asynchronously [await] the window manager
  // below. Often, `main()` will include just the call [runApp].

  // Optionally we can globally remove [debugPrint] messages.
  //
  // debugPrint = (String? message, {int? wrapWidth}) {
  //   null;
  // };

  // Ensure Flutter bindings are initialised for async operations, in particular
  // to set the Linux desktop window [title].

  WidgetsFlutterBinding.ensureInitialized();

  // CRITICAL (Linux): force LC_NUMERIC to "C" before initialising media_kit.
  // libmpv aborts with "Non-C locale detected" under locales like en_AU.UTF-8
  // because it requires '.' as the decimal separator. Must run before the
  // media_kit init below. No-op on non-Linux/web.
  fixNumericLocale();

  // Initialise media_kit and register it as the video_player platform
  // implementation on Linux/macOS/Windows (fixes UnimplementedError on Linux).
  VideoPlayerMediaKit.ensureInitialized(
    linux: true,
    windows: true,
    macOS: true,
  );

  // CRITICAL: Set app directory name BEFORE any Pod operations
  // This must be called early to prevent double-slash bug in file paths
  // Without this, paths become //data/places.json instead of geopod/data/places.json.
  await setAppDirName('geopod');

  // Initialise encrypted places service to load persistent flags
  // This improves performance by avoiding repeated checks.
  await EncryptedPlacesService.initialize();

  // Configure SolidAuthHandler with app-specific settings
  // This ensures proper login page navigation when guest users want to authenticate.

  SolidAuthHandler.instance.configure(
    SolidAuthConfig(
      appTitle: appTitle,
      appDirectory: 'geopod',
      defaultServerUrl: 'https://pods.solidcommunity.au',
      appImage: const AssetImage('assets/images/app_image.png'),
      appLogo: const AssetImage('assets/images/app_icon.png'),
      loginSuccessWidget: appScaffold,

      // Clear security key on logout to ensure clean state.
      onSecurityKeyReset: () async {
        await KeyManager.clear();
      },
    ),
  );

  if (isDesktop) {
    await windowManager.ensureInitialized();

    // Route the title-bar close button through the solidui close guard instead
    // of quitting immediately, so a place being added or edited with unsaved
    // changes can be saved or discarded rather than silently lost. AddPlaceForm
    // and EditPlaceDialog register resolvers with the guard.

    await SolidWindowCloseGuard.enable();

    // 20260913 gjw Shown through solidui, which opens the window at the size
    // it was last left at and keeps that size up to date as it is resized.
    // The user sets the size, and turns remembering it off, under Settings in
    // the profile menu. Unlike the call it replaces, solidui also shows and
    // focuses the window once it is ready, as the other apps do.

    await SolidWindowSize.show(const WindowOptions(title: appTitle));
  }

  // The runApp() function takes the given Widget and makes it the root of the
  // widget tree.

  // 20261223 gjw Skip the login page only on a device that has never been
  // logged in to a Pod from GeoPod. See PodLoginRecord.

  final skipLogin = !await PodLoginRecord.seen();

  runApp(App(skipLogin: skipLogin));
}
