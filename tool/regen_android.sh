#!/usr/bin/env bash
# Regenerates android/ Gradle scaffolding with the CURRENT Flutter SDK's templates
# (so AGP / Gradle / Kotlin versions always match), then restores our own sources.
set -euo pipefail

KEEP="$(mktemp -d)"
cp android/app/src/main/AndroidManifest.xml "$KEEP/AndroidManifest.xml"
cp -r android/app/src/main/kotlin "$KEEP/kotlin"
cp -r android/app/src/main/res "$KEEP/res"
cp pubspec.yaml "$KEEP/pubspec.yaml"
cp -r lib "$KEEP/lib"
[ -d test ] && cp -r test "$KEEP/test" || true

rm -rf android
flutter create --platforms=android --org com.shifat --project-name walton_tv_remote .

# restore app code (flutter create may touch these)
cp "$KEEP/pubspec.yaml" pubspec.yaml
rm -rf lib && cp -r "$KEEP/lib" lib
if [ -d "$KEEP/test" ]; then rm -rf test && cp -r "$KEEP/test" test; fi

# restore our native sources + resources
rm -rf android/app/src/main/kotlin android/app/src/main/res android/app/src/main/AndroidManifest.xml
cp -r "$KEEP/kotlin" android/app/src/main/kotlin
cp -r "$KEEP/res" android/app/src/main/res
cp "$KEEP/AndroidManifest.xml" android/app/src/main/AndroidManifest.xml

# modern AGP rejects package= in the manifest (namespace lives in gradle)
perl -0pi -e 's/\s+package="[^"]*"//' android/app/src/main/AndroidManifest.xml

# keep our original application id / namespace
for f in android/app/build.gradle android/app/build.gradle.kts; do
  [ -f "$f" ] || continue
  sed -i 's/com\.shifat\.walton_tv_remote/com.shifat.waltontvremote/g' "$f"
done

echo "== android scaffold regenerated =="
grep -n "namespace\|applicationId\|minSdk" android/app/build.gradle* || true
ls android/app/src/main/kotlin/com/shifat/*
