/// Note at start up that a previous Pod login has expired.
///
// Time-stamp: <Wednesday 2026-12-23 12:00:00 +1100 Graham Williams>
///
/// Copyright (C) 2026, Software Innovation Institute, ANU.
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
// FOR A PARTICULAR PURPOSE. See the GNU General Public License for more
// details.
//
// You should have received a copy of the GNU General Public License along with
// this program. If not, see <https://opensource.org/license/gpl-3-0>.
///
/// Authors: Graham Williams

library;

import 'package:material_ui/material_ui.dart';
import 'package:solidpod/solidpod.dart' show getWebId, isUserLoggedIn;

/// Whether this run of the app has already looked, so the note is made at
/// start up only.

bool _checked = false;

/// Tell the user when a WebID is stored but its session is no longer valid.
///
/// A stored WebID is not a session: `getWebId()` reports only that a WebID
/// sits in secure storage, while `isUserLoggedIn()` also requires an
/// unexpired access token. Once the token ages out GeoPod opens on its login
/// screen, though the user was logged in the last time it was used. That is
/// worth explaining, as InnerPod, RadioPod, PhotoPod and RoloPod do, since
/// the remedy is a deliberate act. Someone who never logged in has no WebID
/// and is never asked, and never reaches `isUserLoggedIn()`, which on macOS
/// can prompt for the keychain.

Future<void> noteExpiredSession(BuildContext context) async {
  if (_checked) return;
  _checked = true;

  try {
    final webId = await getWebId();
    if (webId == null || webId.isEmpty || await isUserLoggedIn()) return;
  } on Object catch (e) {
    // An unanswerable question is not worth a dialog the user cannot act on.

    debugPrint('[GeoPod] could not check the Pod session: $e');
    return;
  }

  if (!context.mounted) return;

  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: const Icon(Icons.info_outline),
      title: const Text('Your Pod session has expired'),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: const Text(
          'You were previously logged in to your Pod, but are not logged in '
          'now. Your places, audio and video are kept in your Pod, so GeoPod '
          'cannot show them until you log in again.\n\n'
          'Log in again to reconnect to your Pod.',
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}
