@echo off
chcp 65001 >nul
echo === توليد مجلدات المنصات ===
call flutter create . --org com.mesto --project-name exam_seating --platforms=android,windows,linux,macos || goto :err
copy /Y signing\upload-keystore.jks android\app\ >nul
copy /Y signing\key.properties android\key.properties >nul
python tools\setup_android_signing.py || goto :err
call flutter pub get || goto :err
call flutter test || goto :err
call flutter build apk --release || goto :err
call flutter build windows --release || goto :err
echo.
echo تم. ملف أندرويد: build\app\outputs\flutter-apk\app-release.apk
echo برنامج ويندوز: build\windows\x64\runner\Release\
pause
exit /b 0
:err
echo حدث خطأ - انسخ الرسالة أعلاه وأرسلها لـ Claude
pause
exit /b 1
