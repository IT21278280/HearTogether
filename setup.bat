@echo off
echo Setting up HearTogether project...

echo.
echo 1. Installing Flutter dependencies for mobile app...
cd apps\heartogether_app
call flutter pub get
if %errorlevel% neq 0 (
    echo Failed to install mobile app dependencies
    pause
    exit /b 1
)

echo.
echo 2. Installing Flutter dependencies for admin app...
cd ..\heartogether_admin
call flutter pub get
if %errorlevel% neq 0 (
    echo Failed to install admin app dependencies
    pause
    exit /b 1
)

echo.
echo 3. Installing Node.js dependencies for Cloud Functions...
cd ..\..\functions
call npm install
if %errorlevel% neq 0 (
    echo Failed to install Cloud Functions dependencies
    pause
    exit /b 1
)

cd ..

echo.
echo ✅ Setup complete!
echo.
echo Next steps:
echo 1. Set up Firebase project: firebase projects:create heartogether-prod
echo 2. Configure FlutterFire for both apps
echo 3. Deploy Firestore rules: firebase deploy --only firestore:rules,storage
echo 4. Run the apps:
echo    - Mobile: cd apps\heartogether_app && flutter run -d chrome
echo    - Admin:  cd apps\heartogether_admin && flutter run -d chrome
echo.
pause
