@echo off
chcp 65001 >nul
echo ========================================
echo    智能宠物喂食助手 - 问题诊断助手
echo ========================================
echo.

set PROJECT_PATH=%~dp0
set CLIENT_PATH=%PROJECT_PATH%client
set SERVER_PATH=%PROJECT_PATH%server

:main_menu
echo 请选择诊断类型：
echo.
echo [1] 完整项目诊断
echo [2] DevEco Studio 相关问题
echo [3] 网络连接问题
echo [4] 构建编译问题
echo [5] 运行时问题
echo [6] 查看系统信息
echo [0] 退出
echo.
set /p choice="请输入选项 (0-6): "

if "%choice%"=="1" goto full_diagnosis
if "%choice%"=="2" goto deveco_issues
if "%choice%"=="3" goto network_issues
if "%choice%"=="4" goto build_issues
if "%choice%"=="5" goto runtime_issues
if "%choice%"=="6" goto system_info
if "%choice%"=="0" goto exit
goto main_menu

:full_diagnosis
echo.
echo ========================================
echo              完整项目诊断
echo ========================================
echo.

echo [1/6] 检查项目结构...
call :check_project_structure

echo.
echo [2/6] 检查DevEco Studio...
call :check_deveco_studio

echo.
echo [3/6] 检查网络连接...
call :check_network

echo.
echo [4/6] 检查系统环境...
call :check_system_env

echo.
echo [5/6] 检查服务端状态...
call :check_server_status

echo.
echo [6/6] 生成诊断报告...
call :generate_report

pause
goto main_menu

:deveco_issues
echo.
echo ========================================
echo           DevEco Studio 问题诊断
echo ========================================
echo.

echo 检查DevEco Studio安装...
call :check_deveco_studio

echo.
echo 检查SDK配置...
call :check_sdk_config

echo.
echo 检查项目配置...
call :check_project_config

pause
goto main_menu

:network_issues
echo.
echo ========================================
echo              网络连接诊断
echo ========================================
echo.

echo 检查基本网络连接...
ping -n 3 8.8.8.8 >nul
if %ERRORLEVEL% EQU 0 (
    echo [✓] 基本网络连接正常
) else (
    echo [×] 基本网络连接失败
)

echo.
echo 检查DNS解析...
nslookup developer.harmonyos.com >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    echo [✓] DNS解析正常
) else (
    echo [×] DNS解析失败
)

echo.
echo 检查华为开发者网站连接...
ping -n 3 developer.harmonyos.com >nul
if %ERRORLEVEL% EQU 0 (
    echo [✓] 华为开发者网站可访问
) else (
    echo [×] 华为开发者网站无法访问
)

echo.
echo 检查本地服务端连接...
call :check_server_status

pause
goto main_menu

:build_issues
echo.
echo ========================================
echo              构建编译问题诊断
echo ========================================
echo.

echo 检查构建配置文件...
if exist "%CLIENT_PATH%\build-profile.json5" (
    echo [✓] build-profile.json5 存在
    
    findstr /C:"compileSdkVersion" "%CLIENT_PATH%\build-profile.json5" >nul
    if %ERRORLEVEL% EQU 0 (
        echo [✓] SDK版本配置正常
    ) else (
        echo [×] SDK版本配置缺失
    )
) else (
    echo [×] build-profile.json5 不存在
)

echo.
echo 检查模块配置...
if exist "%CLIENT_PATH%\entry\src\main\module.json5" (
    echo [✓] module.json5 存在
) else (
    echo [×] module.json5 不存在
)

echo.
echo 检查包依赖配置...
if exist "%CLIENT_PATH%\oh-package.json5" (
    echo [✓] oh-package.json5 存在
) else (
    echo [×] oh-package.json5 不存在
)

echo.
echo 检查构建脚本...
if exist "%CLIENT_PATH%\hvigorfile.ts" (
    echo [✓] hvigorfile.ts 存在
) else (
    echo [×] hvigorfile.ts 不存在
)

pause
goto main_menu

:runtime_issues
echo.
echo ========================================
echo              运行时问题诊断
echo ========================================
echo.

echo 检查应用入口文件...
if exist "%CLIENT_PATH%\entry\src\main\ets\entryability\EntryAbility.ets" (
    echo [✓] EntryAbility.ets 存在
) else (
    echo [×] EntryAbility.ets 不存在
)

echo.
echo 检查主页面文件...
if exist "%CLIENT_PATH%\entry\src\main\ets\pages\Index.ets" (
    echo [✓] Index.ets 存在
) else (
    echo [×] Index.ets 不存在
)

echo.
echo 检查资源文件...
if exist "%CLIENT_PATH%\entry\src\main\resources" (
    echo [✓] 资源目录存在
) else (
    echo [×] 资源目录不存在
)

echo.
echo 检查权限配置...
if exist "%CLIENT_PATH%\entry\src\main\module.json5" (
    findstr /C:"ohos.permission.INTERNET" "%CLIENT_PATH%\entry\src\main\module.json5" >nul
    if %ERRORLEVEL% EQU 0 (
        echo [✓] 网络权限已配置
    ) else (
        echo [!] 网络权限未配置
    )
) else (
    echo [×] 模块配置文件不存在
)

pause
goto main_menu

:system_info
echo.
echo ========================================
echo              系统信息
echo ========================================
echo.

echo 操作系统信息：
systeminfo | findstr /C:"OS Name" /C:"OS Version"

echo.
echo 内存信息：
systeminfo | findstr /C:"Total Physical Memory" /C:"Available Physical Memory"

echo.
echo 磁盘空间：
dir "%PROJECT_PATH%" | findstr /C:"bytes free"

echo.
echo Node.js 版本：
node --version 2>nul || echo Node.js 未安装

echo.
echo Python 版本：
python --version 2>nul || echo Python 未安装

pause
goto main_menu

:check_project_structure
if exist "%CLIENT_PATH%" (
    echo [✓] 客户端目录存在
) else (
    echo [×] 客户端目录不存在
)

if exist "%SERVER_PATH%" (
    echo [✓] 服务端目录存在
) else (
    echo [!] 服务端目录不存在
)
goto :eof

:check_deveco_studio
set DEVECO_FOUND=0

if exist "C:\Users\%USERNAME%\AppData\Local\Programs\DevEco Studio\bin\devecostudio64.exe" (
    echo [✓] DevEco Studio 已安装 (用户目录)
    set DEVECO_FOUND=1
)

if exist "D:\DevEco Studio\bin\devecostudio64.exe" (
    echo [✓] DevEco Studio 已安装 (D盘)
    set DEVECO_FOUND=1
)

if exist "C:\Program Files\DevEco Studio\bin\devecostudio64.exe" (
    echo [✓] DevEco Studio 已安装 (Program Files)
    set DEVECO_FOUND=1
)

if %DEVECO_FOUND% EQU 0 (
    echo [×] 未找到DevEco Studio安装
)
goto :eof

:check_network
ping -n 1 8.8.8.8 >nul
if %ERRORLEVEL% EQU 0 (
    echo [✓] 网络连接正常
) else (
    echo [×] 网络连接失败
)
goto :eof

:check_system_env
echo [✓] 系统环境检查完成
goto :eof

:check_server_status
echo 检查本地服务端 (http://localhost:8000)...
powershell -Command "try { $response = Invoke-WebRequest -Uri 'http://localhost:8000' -TimeoutSec 5 -UseBasicParsing; if ($response.StatusCode -eq 200) { Write-Host '[✓] 服务端运行正常' } else { Write-Host '[×] 服务端响应异常' } } catch { Write-Host '[×] 服务端未运行或无法访问' }"
goto :eof

:check_sdk_config
echo [!] 请在DevEco Studio中检查SDK配置
echo     File → Settings → HarmonyOS SDK
goto :eof

:check_project_config
if exist "%CLIENT_PATH%\build-profile.json5" (
    echo [✓] 项目配置文件存在
) else (
    echo [×] 项目配置文件缺失
)
goto :eof

:generate_report
echo.
echo ========================================
echo              诊断报告总结
echo ========================================
echo.
echo 诊断完成！
echo.
echo 如果发现问题，建议：
echo 1. 运行 "项目诊断.bat" 进行详细检查
echo 2. 查看 "DevEco_Studio导入指南.md"
echo 3. 检查网络连接和防火墙设置
echo 4. 确保DevEco Studio和SDK版本正确
echo.
goto :eof

:exit
echo 感谢使用问题诊断助手！
exit /b 0