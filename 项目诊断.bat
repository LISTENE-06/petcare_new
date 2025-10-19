@echo off
chcp 65001 >nul
echo ========================================
echo    智能宠物喂食助手 - 项目诊断工具
echo ========================================
echo.

set PROJECT_PATH=%~dp0
set CLIENT_PATH=%PROJECT_PATH%client
set SERVER_PATH=%PROJECT_PATH%server
set ERROR_COUNT=0
set WARNING_COUNT=0

echo 开始项目诊断...
echo 项目根目录: %PROJECT_PATH%
echo.

:: 检查基本项目结构
echo [1] 检查项目结构...
if not exist "%CLIENT_PATH%" (
    echo [错误] 缺少客户端目录: client\
    set /a ERROR_COUNT+=1
) else (
    echo [✓] 客户端目录存在
)

if not exist "%SERVER_PATH%" (
    echo [警告] 缺少服务端目录: server\
    set /a WARNING_COUNT+=1
) else (
    echo [✓] 服务端目录存在
)

:: 检查客户端关键文件
echo.
echo [2] 检查客户端关键文件...

if not exist "%CLIENT_PATH%\build-profile.json5" (
    echo [错误] 缺少构建配置文件: build-profile.json5
    set /a ERROR_COUNT+=1
) else (
    echo [✓] 构建配置文件存在
)

if not exist "%CLIENT_PATH%\hvigorfile.ts" (
    echo [错误] 缺少构建脚本: hvigorfile.ts
    set /a ERROR_COUNT+=1
) else (
    echo [✓] 构建脚本存在
)

if not exist "%CLIENT_PATH%\oh-package.json5" (
    echo [错误] 缺少包配置文件: oh-package.json5
    set /a ERROR_COUNT+=1
) else (
    echo [✓] 包配置文件存在
)

:: 检查应用模块
if not exist "%CLIENT_PATH%\entry" (
    echo [错误] 缺少应用入口模块: entry\
    set /a ERROR_COUNT+=1
) else (
    echo [✓] 应用入口模块存在
    
    if not exist "%CLIENT_PATH%\entry\src\main\ets\entryability\EntryAbility.ets" (
        echo [错误] 缺少应用入口文件: EntryAbility.ets
        set /a ERROR_COUNT+=1
    ) else (
        echo [✓] 应用入口文件存在
    )
    
    if not exist "%CLIENT_PATH%\entry\src\main\ets\pages\Index.ets" (
        echo [错误] 缺少主页面文件: Index.ets
        set /a ERROR_COUNT+=1
    ) else (
        echo [✓] 主页面文件存在
    )
)

:: 检查资源文件
echo.
echo [3] 检查资源文件...

if not exist "%CLIENT_PATH%\entry\src\main\resources" (
    echo [警告] 缺少资源目录: resources\
    set /a WARNING_COUNT+=1
) else (
    echo [✓] 资源目录存在
    
    if not exist "%CLIENT_PATH%\entry\src\main\resources\base\element\string.json" (
        echo [警告] 缺少字符串资源文件
        set /a WARNING_COUNT+=1
    ) else (
        echo [✓] 字符串资源文件存在
    )
)

:: 检查配置文件内容
echo.
echo [4] 检查配置文件内容...

if exist "%CLIENT_PATH%\build-profile.json5" (
    findstr /C:"\"compileSdkVersion\"" "%CLIENT_PATH%\build-profile.json5" >nul
    if %ERRORLEVEL% EQU 0 (
        echo [✓] 构建配置包含SDK版本
    ) else (
        echo [警告] 构建配置可能缺少SDK版本设置
        set /a WARNING_COUNT+=1
    )
    
    findstr /C:"\"compatibleSdkVersion\"" "%CLIENT_PATH%\build-profile.json5" >nul
    if %ERRORLEVEL% EQU 0 (
        echo [✓] 构建配置包含兼容SDK版本
    ) else (
        echo [警告] 构建配置可能缺少兼容SDK版本设置
        set /a WARNING_COUNT+=1
    )
)

:: 检查模块配置
if exist "%CLIENT_PATH%\entry\src\main\module.json5" (
    echo [✓] 模块配置文件存在
    
    findstr /C:"\"bundleName\"" "%CLIENT_PATH%\entry\src\main\module.json5" >nul
    if %ERRORLEVEL% EQU 0 (
        echo [✓] 模块配置包含应用包名
    ) else (
        echo [错误] 模块配置缺少应用包名
        set /a ERROR_COUNT+=1
    )
) else (
    echo [错误] 缺少模块配置文件: module.json5
    set /a ERROR_COUNT+=1
)

:: 检查权限配置
echo.
echo [5] 检查权限配置...

if exist "%CLIENT_PATH%\entry\src\main\module.json5" (
    findstr /C:"ohos.permission.INTERNET" "%CLIENT_PATH%\entry\src\main\module.json5" >nul
    if %ERRORLEVEL% EQU 0 (
        echo [✓] 已配置网络权限
    ) else (
        echo [警告] 可能缺少网络权限配置
        set /a WARNING_COUNT+=1
    )
)

:: 检查服务端配置（如果存在）
if exist "%SERVER_PATH%" (
    echo.
    echo [6] 检查服务端配置...
    
    if exist "%SERVER_PATH%\requirements.txt" (
        echo [✓] Python依赖文件存在
    ) else (
        echo [警告] 缺少Python依赖文件
        set /a WARNING_COUNT+=1
    )
    
    if exist "%SERVER_PATH%\app\main.py" (
        echo [✓] 服务端主文件存在
    ) else (
        echo [警告] 缺少服务端主文件
        set /a WARNING_COUNT+=1
    )
)

:: 生成诊断报告
echo.
echo ========================================
echo              诊断报告
echo ========================================

if %ERROR_COUNT% EQU 0 (
    if %WARNING_COUNT% EQU 0 (
        echo [✓] 项目配置完美！可以直接导入DevEco Studio
        echo.
        echo 建议操作：
        echo 1. 双击运行 "开启DevEco_Studio.bat"
        echo 2. 等待DevEco Studio启动并自动打开项目
        echo 3. 等待项目索引完成
        echo 4. 开始开发！
    ) else (
        echo [!] 项目基本正常，但有 %WARNING_COUNT% 个警告
        echo 可以导入DevEco Studio，但建议先处理警告项
    )
) else (
    echo [×] 发现 %ERROR_COUNT% 个错误，%WARNING_COUNT% 个警告
    echo 请先修复错误后再导入DevEco Studio
    echo.
    echo 常见解决方案：
    echo 1. 确保在正确的项目根目录运行
    echo 2. 检查项目文件是否完整
    echo 3. 参考 "DevEco_Studio导入指南.md" 进行手动配置
)

echo.
echo 如需更多帮助，请查看：
echo - DevEco_Studio导入指南.md
echo - PROJECT_SUMMARY.md
echo - CLIENT_SETUP.md

echo.
pause