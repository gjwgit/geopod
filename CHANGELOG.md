# Geo Pod Change Log

Noted below are the high level changes for the app.  Each update
includes a short user-oriented description, version number, date, and
developer.

See the [Install
Guide](https://gjwgit.github.io/geopod/INSTALL.html) for
installation instructions on any platform.

Contributions are welcome. Visit
[github](https://github.com/gjwgit/geopod) to submit an issue or, even
better, fork the repository yourself, update the code, and submit a
Pull Request. Coding documentation is
[available](https://solidcommunity.au/docs/geopod/).

We make this project available for free so if you appreciate the app
then please show some ❤️ and tap on the star at
[GitHub](https://github.com/gjwgit/geopod) to support our work.

## 1.1 Migrate to using Copier for Templates

+ Pod login record now kept by solidui 2.3 [1.1.5 20261224 gjw]
+ Login page at start up only once a Pod has been used [1.1.4 20261223 gjw]
+ Move to material_ui, solidui 2.1.3, flutter_markdown_plus [1.1.3 20261223 gjw]
+ Note at start up when a previous Pod login has expired [1.1.2 20261223 gjw]
+ Drop saveFile options deprecated in file_picker 13.3 [1.1.1 20261101 gjw]
+ Move to copier [1.1.0 20261101 gjw]

## 1.0 Updated key management

+ British spelling of colour and grey [1.0.30 20261012 gjw]
+ macOS file access, British spellings [1.0.29 20261012 gjw]
+ Default to the Esri topographic map [1.0.28 20261012 gjw]
+ Bump solidui 1.5.5 and solidpod 1.1.1 [1.0.27 20261012 gjw]
+ safeSetState as a mixin, so no lint is suppressed [1.0.26 20260914 gjw]
+ Await the encrypted place save inside its try [1.0.25 20260914 gjw]
+ Update to solidpod 1.0.22 and solidui 1.0.41 [1.0.24 20260914 gjw]
+ Remember the window size between sessions [1.0.23 20260913 gjw]
+ Fix places added from Locations being saved unencrypted [1.0.22 20260808 gjw]
+ Prompt to save unsaved place on window close [1.0.21 20260808 gjw]
+ Refactor loc lint [1.0.20 20260712 gjw]
+ Updated oidc for chrome/web support [1.0.19 20260712 tonypioneer]
+ Update android support [1.0.18 20260704 gjw]
+ Update solidui/solidpod dependencies [1.0.17 20260703 gjw]
+ Add SEARCH, DATE, TAGS [1.0.16 20260702 gjw]
+ Update ABOUT [1.0.15 20260623 gjw]
+ Fix markdown rendering of tooltips [1.0.14 20260620 gjw]
+ Tooltips for location markers [1.0.13 20260620 gjw]
+ Include a title for ech location [1.0.12 20260620 gjw]
+ All locations will be encrypted [1.0.11 20260620 gjw]
+ Add ability to add new locations manually [0.1.10 20260620 gjw]
+ Add a BACKUP feature [1.0.9 20260616 gjw]
+ Remove NEWS feature - gdelt no longer accessible [1.0.8 20260615 gjw]
+ Remove FILES menu - not required [1.0.7 20260615 gjw]
+ Ensure all locations and media is encrypted [1.0.6 20260615 gjw]
+ All settings saved locally on devince, not in pod [1.0.5 20260615 gjw]
+ Fix audio/video on Linux [1.0.4 20260615 gjw]
+ SAVE initially inactive. Use emacs_text_field [1.0.3 20260615 gjw]
+ Refactor Pod I/O to use solidpod API [1.0.2 20260615 gjw]
+ Use solidpod API rather than DPoP + raw HTTP [1.0.1 20260615 gjw]
+ Use solid_auth 1.0.0 for improved key management [1.0.0 20260615 gjw]

## 0.1 Sharing

+ Improve video placement [0.1.2 20260424 gjw]
+ Update building of installers [0.1.1 20260402 gjw]
+ Video/audio and smoother animation [0.1.0 20260331 miduo]

## 0.0 First beta release

+ Add EDIT to point of interest popup [0.0.16 20260302 miduo]
+ Move to latest solidpod dev from anusii [0.0.15 20260203 gjw]
+ Move to latest solidui dev from anusii [0.0.14 20260130 miduo]
+ Update sample point colour on SETTINGS change [0.0.13 20260130 miduo]
+ Fine tune weather [0.0.12 20260129 miduo]
+ Add weather feature [0.0.11 20260129 miduo]
+ Fix encrypted file saving [0.0.10 20260123 miduo]
+ Cleanup [0.0.9 20260122 miduo]
+ Add LOCATE ME button [0.0.8 20260121 miduo]
+ Re-enginer to split large file into function-based files [0.0.7 20260110 miduo]
+ FILES begins in app data folder [0.0.6 20251218 gjw]
+ Add zoom +/- buttons [0.0.5 20251210 miduo]
+ Read and write places of interest from Pods and files [0.0.4 20251208 miduo]
+ Automate macos+ios config and unsigned build [0.0.3 20251207 jesscmoore]
+ Add solid login and solid scaffold [0.0.2 20251121 gjw]
+ Initialise the app [0.0.1 20251119 gjw]
