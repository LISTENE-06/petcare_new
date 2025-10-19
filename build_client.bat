@echo off
echo 正在构建HarmonyOS客户端...

cd entry

echo 检查依赖...
if not exist "node_modules" (
    echo 安装依赖...
    npm install
)

echo 构建应用...
hvigorw assembleHap

if %ERRORLEVEL% EQU 0 (
    echo 构建成功！
    echo HAP文件位置: entry\build\default\outputs\default\entry-default-signed.hap
) else (
    echo 构建失败！
    exit /b 1
)

pause