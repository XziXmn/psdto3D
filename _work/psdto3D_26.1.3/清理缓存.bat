@echo off
chcp 936 >nul
setlocal enabledelayedexpansion

set "SILENT=0"
if /i "%~1"=="/y" set "SILENT=1"

echo ======================================================================
echo  PSDTO3D 缓存彻底清理脚本
echo  将彻底删除全部硬盘根目录及程序目录下的 ok3dtemp / 3d360temp 缓存文件夹
echo  同时清理运行时临时目录 (%%TEMP%%\psdto3d_rt) 与日志残留
echo ======================================================================
echo.

tasklist /NH 2>nul | findstr /i /r "^psdto3d ^3d360" >nul 2>&1
if not errorlevel 1 (
    echo [错误] 检测到 PSDTO3D / 3D360 正在运行，请先关闭软件后再清理！
    if "%SILENT%"=="0" pause
    exit /b 1
)

if "%SILENT%"=="0" (
    set "ans="
    set /p "ans=确认彻底删除以上缓存及缓存文件夹吗？(Y/N): "
    if /i not "!ans!"=="Y" (
        echo 已取消清理。
        exit /b 0
    )
)

set /a REMOVED=0
set /a FAILED=0

for %%D in (C D E F G H I J K L M N O P Q R S T U V W X Y Z) do (
    for %%N in (ok3dtemp 3d360temp) do (
        if exist "%%D:\%%N\" (
            echo   [删除] %%D:\%%N
            attrib -r -h -s "%%D:\%%N" >nul 2>&1
            attrib -r -h -s "%%D:\%%N\*" /s /d >nul 2>&1
            rd /s /q "%%D:\%%N" >nul 2>&1
            if exist "%%D:\%%N\" (
                echo   [警告] 删除未完全成功：%%D:\%%N
                set /a FAILED+=1
            ) else (
                set /a REMOVED+=1
            )
        )
    )
)

for %%N in (ok3dtemp 3d360temp) do (
    if exist "%~dp0%%N\" (
        echo   [删除] %~dp0%%N
        attrib -r -h -s "%~dp0%%N" >nul 2>&1
        attrib -r -h -s "%~dp0%%N\*" /s /d >nul 2>&1
        rd /s /q "%~dp0%%N" >nul 2>&1
        if exist "%~dp0%%N\" (
            echo   [警告] 删除未完全成功：%~dp0%%N
            set /a FAILED+=1
        ) else (
            set /a REMOVED+=1
        )
    )
)

if exist "%TEMP%\psdto3d_rt\" (
    echo   [删除] %TEMP%\psdto3d_rt
    attrib -r -h -s "%TEMP%\psdto3d_rt" >nul 2>&1
    attrib -r -h -s "%TEMP%\psdto3d_rt\*" /s /d >nul 2>&1
    rd /s /q "%TEMP%\psdto3d_rt" >nul 2>&1
    if exist "%TEMP%\psdto3d_rt\" (
        echo   [警告] 删除未完全成功：%TEMP%\psdto3d_rt
        set /a FAILED+=1
    ) else (
        set /a REMOVED+=1
    )
)

if exist "%~dp0_dongle.log" (
    del /f /q "%~dp0_dongle.log" >nul 2>&1
)

echo.
if !FAILED! gtr 0 (
    echo [完成] 已删除 !REMOVED! 个缓存文件夹，另有 !FAILED! 个删除失败（可能被占用或权限不足）。
    if "%SILENT%"=="0" pause
    exit /b 2
)

echo [OK] 清理完成，共彻底删除 !REMOVED! 个缓存文件夹！
if "%SILENT%"=="0" pause
exit /b 0
