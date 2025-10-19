@echo off
chcp 65001 >nul
echo ========================================
echo    智能宠物喂食助手 - DevEco Studio 启动器
echo ========================================
echo.

:: 设置项目路径
set PROJECT_PATH=%~dp0
set CLIENT_PATH=%PROJECT_PATH%client

echo 正在检查项目结构...
if not exist "%CLIENT_PATH%" (
    echo [错误] 未找到客户端项目目录: %CLIENT_PATH%
    echo 请确保在正确的项目根目录运行此脚本
    pause
    exit /b 1
)

echo [✓] 项目目录检查通过
echo.

:: 常见的DevEco Studio安装路径
echo 正在搜索DevEco Studio安装路径...

:: 检查常见安装路径
if exist "C:\Users\%USERNAME%\AppData\Local\Programs\DevEco Studio\bin\devecostudio64.exe" (
    set "DEVECO_STUDIO=C:\Users\%USERNAME%\AppData\Local\Programs\DevEco Studio\bin\devecostudio64.exe"
    goto :found
)

if exist "D:\DevEco Studio\bin\devecostudio64.exe" (
    set "DEVECO_STUDIO=D:\DevEco Studio\bin\devecostudio64.exe"
    goto :found
)

if exist "C:\Program Files\DevEco Studio\bin\devecostudio64.exe" (
    set "DEVECO_STUDIO=C:\Program Files\DevEco Studio\bin\devecostudio64.exe"
    goto :found
)

if exist "E:\DevEco Studio\bin\devecostudio64.exe" (
    set "DEVECO_STUDIO=E:\DevEco Studio\bin\devecostudio64.exe"
    goto :found
)

:: 如果没找到，提示用户手动选择
echo [!] 未能自动找到DevEco Studio安装路径
echo 请手动输入DevEco Studio的完整路径（包含devecostudio64.exe）:
set /p DEVECO_STUDIO="路径: "

if not exist "%DEVECO_STUDIO%" (
    echo [错误] 指定的路径不存在: %DEVECO_STUDIO%
    pause
    exit /b 1
)

:found
echo [✓] 找到DevEco Studio: %DEVECO_STUDIO%
echo.
echo 准备启动DevEco Studio...
echo 项目路径: %CLIENT_PATH%
echo.

:: 启动DevEco Studio并打开项目
echo 正在启动DevEco Studio...
start "" "%DEVECO_STUDIO%" "%CLIENT_PATH%"

if %ERRORLEVEL% EQU 0 (
    echo [✓] DevEco Studio启动成功！
    echo.
    echo 接下来的步骤：
    echo 1. 等待DevEco Studio完全加载
    echo 2. 如果提示导入项目，选择"导入现有项目"
    echo 3. 确认项目路径为: %CLIENT_PATH%
    echo 4. 等待项目索引完成
    echo 5. 检查是否需要安装SDK或依赖
    echo.
    echo 如果遇到问题，请运行 "项目诊断.bat" 进行检查
) else (
    echo [错误] DevEco Studio启动失败
    echo 错误代码: %ERRORLEVEL%
)

echo.
pause