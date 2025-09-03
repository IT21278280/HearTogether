@echo off
echo Setting up HearTogether Admin Panel with Sample Data...
echo.

cd functions

echo Installing dependencies...
call npm install

echo.
echo Setting up admin user...
node setup_admin.js

echo.
echo Generating sample data...
node generate_sample_data.js

echo.
echo Deploying Firebase rules...
cd ..
call firebase deploy --only firestore:rules

echo.
echo Setup completed! You can now run the admin panel.
pause
