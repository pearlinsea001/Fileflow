# FileFlow — Android file manager

This repository contains the complete app source and a Codemagic workflow. You only need to upload the **contents of this folder** to a new GitHub repository, then connect that repository to Codemagic.

## Build the APK with Codemagic

1. Create a new, empty GitHub repository.
2. Upload all files and folders from this project so `pubspec.yaml` and `codemagic.yaml` are in the repository root.
3. In Codemagic, add the GitHub repository and select the `android-fileflow` workflow from `codemagic.yaml`.
4. Start the build. Download the APK from the build's Artifacts section when it succeeds.

The workflow generates the standard Android/Gradle wrapper scaffold automatically, runs `flutter analyze` and the tests, then builds a release APK. No local Flutter installation or manual Android scaffolding is needed for this cloud-build route.

## Current features

- Browse shared internal storage (requires Android All files access).
- Navigate folders and return to parent folders.
- Create folders and empty text files.
- Rename and delete files/folders.
- List/grid view toggle.
- Search/filter names in the current folder.
- File properties and recursive folder-size calculation.
- Hidden-file visibility preference.
- Dark mode and folder-first sorting preferences.

## Android storage limitations

This build requests `MANAGE_EXTERNAL_STORAGE` (Android's All files access) for direct file-manager functionality. Android will ask the user to grant access in Settings. Android and device manufacturers may still restrict protected locations such as `Android/data` and `Android/obb`.

Google Play heavily restricts All files access. This permission is intended here for personal testing/sideloading; Play Store publication requires meeting Google's policy for an eligible core use case and completing its declaration/review.

## Current scope

This is a functional starter file manager, not yet a full-featured replacement for the system Files app. Copy/move controls, recycle bin, archive extraction, media/PDF viewers, transfer queue, duplicate finder, and Storage Access Framework provider navigation are not included yet.
