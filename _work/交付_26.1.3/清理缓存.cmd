@echo off
chcp 936 >nul
setlocal enabledelayedexpansion
echo 正在清理 PSDTO3D 渲染临时缓存目录（各本地磁盘的 ok3dtemp 与 3d360temp）...
echo 注意：本版起软件每次启动与退出也会自动清理；此脚本用于手动强制清理。
set /p ans=确认清理吗？(Y/N):
if /i not "%ans%"=="Y" goto :eof

for %%D in (C D E F G H I J K L M N O P Q R S T U V W X Y Z) do (
    if exist "%%D:\" (
        for %%N in (ok3dtemp 3d360temp) do (
            if exist "%%D:\%%N" (
                echo   - 清理 %%D:\%%N
                del /f /s /q "%%D:\%%N\*.*" >nul 2>&1
                for /d %%d in ("%%D:\%%N\*") do rd /s /q "%%d" >nul 2>&1
            )
        )
    )
)

del /q "%~dp0_dongle.log" >nul 2>&1
echo [OK] 临时缓存与切片文件已成功清理完成！
pause
