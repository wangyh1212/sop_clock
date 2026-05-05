@echo off
echo ========================================
echo 极简自律打卡App - 启动脚本
echo ========================================
cd /d "%~dp0"
echo.
echo 正在启动Flutter开发服务器...
echo 请在浏览器中访问: http://localhost:8080
echo.
flutter run -d chrome
