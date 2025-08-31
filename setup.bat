@echo off
echo Setting up Sequence Timer Flutter App...
echo.

echo 1. Checking Flutter installation...
flutter doctor -v
echo.

echo 2. Getting dependencies...
flutter pub get
echo.

echo 3. Running code analysis...
flutter analyze
echo.

echo 4. Running tests...
flutter test
echo.

echo Setup complete! You can now run the app with:
echo   flutter run
echo.
echo Or build for release with:
echo   flutter build apk --release
echo.
pause
