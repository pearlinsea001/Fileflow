#!/usr/bin/env bash
set -euo pipefail

# Rebuild the standard Android platform scaffold during CI so the repository
# can stay small and users do not need to generate Gradle wrapper files.
backup_dir="$(mktemp -d)"
trap 'rm -rf "$backup_dir"' EXIT

mkdir -p "$backup_dir/kotlin/com/example/fileflow"
cp android/app/src/main/AndroidManifest.xml "$backup_dir/AndroidManifest.xml"
cp android/app/src/main/kotlin/com/example/fileflow/MainActivity.kt "$backup_dir/kotlin/com/example/fileflow/MainActivity.kt"

rm -rf android
flutter create --platforms=android --org com.example --project-name fileflow .

# Flutter's generated smoke test targets the template class MyApp and can
# conflict with this app (FileFlowApp). Keep the project's own tests instead.
rm -f test/widget_test.dart

cp "$backup_dir/AndroidManifest.xml" android/app/src/main/AndroidManifest.xml
mkdir -p android/app/src/main/kotlin/com/example/fileflow
cp "$backup_dir/kotlin/com/example/fileflow/MainActivity.kt" android/app/src/main/kotlin/com/example/fileflow/MainActivity.kt
