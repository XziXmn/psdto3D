# PSDTO3D 工作区

> **最新正式发布包 (2026-12-09)**：`_work/psdto3D_26.1.3_绿色免狗版_2026.12.09.zip`
>
> | 项目 | 值 |
> |---|---|
> | 版本 | `psdto3D 26.1.3 (2026.12.09)` |
> | 大小 | `17,060,673` 字节（`16.27 MB`，99 个文件） |
> | MD5 | `27B0ECCF861BCE291E37203CEF38FD2D` |
> | SHA256 | `D7F119A0E79860E54A86CE5786D009AAFE9A2D58AD44392E130FD47E113775F3` |
> | 三 DLL 校验和 | `0x7A82A46F`（`ok3d1.dll` + `ok3d4.dll` + `zu6.dll`） |
> | 状态 | 全流程实测通过（TIFF / 多层完整 PSD / 动态 GIF 全闭环） |
>
> 解压后顶层目录为 `psdto3D_26.1.3\`（纯 ASCII 短路径），双击 `psdto3d101.exe` 即用。

## 26.1.3 相对 10.1 的实质变化

1. **标题栏带版本号**：窗口标题显示 `psdto3D 26.1.3 (2026.12.09) - 文件名`，同时修复文件名前导数字被吞、多开时窗口错绑到别的实例。
2. **保存与 `Ctrl+S` 回落源目录**：新建工程或导入 PSD 后，保存框、另存为框与各导出框的默认目录均自动还原源文件真实目录，不再误落 `C:\ok3dtemp\`。超长路径、中文路径、以及 GBK 第二字节为 `0x5C` 的汉字（`淺`、`籠`、`塡`、`乗` 等）走哈希别名并在保存后正确回填。打开已有 `.tw3d2` 后按 `Ctrl+S` 直接覆盖原工程自身。
3. **程序根目录零残留**：运行时临时文件统一迁到 `%TEMP%\psdto3d_rt\` 并按进程号隔离，进程退出自动清理；不再产生 `_dongle_dev.bin`、`_gxwj_conv.tw3d2`、`_psdfix.tw3d2`。
4. **启动/退出双触发清缓存**：每次启动（主窗体就绪前）和退出都清空所有固定盘/内存盘根目录与程序目录下的 `ok3dtemp`、`3d360temp` 内容，保留目录本身。多开时自动跳过，`psdto3d_green.ini` 里 `auto_clean_cache=0` 可关闭。
5. **内置 `清理缓存.bat`**：手动一键彻底删除全盘根目录及程序目录下的缓存**文件夹本体**，附带 `%TEMP%\psdto3d_rt`。带运行中进程拦截，支持 `/y` 静默。
6. **字体与提示汉化补齐**：导出 PSD 失败时的错误提示改为中文弹窗，不再出现空白或英文。

底层仍沿用 `cmykdrop/dongle_emu.c` 的仿真架构：TIFF 全链路 Inline Hook 防除零、私有 `.gjs` 头解析、导出 `.tif` 还原标准 `II*\0` 头并修正宽高互换、多层 PSD 严格对齐屏蔽残留切片、无状态加密狗事务仿真。

## 目录结构

| 路径 | 说明 |
|---|---|
| `_work/psdto3D_26.1.3/` | 当前绿色运行目录（99 文件 / `sample`、`工具` 两个子目录） |
| `_work/psdto3D_26.1.3_绿色免狗版_2026.12.09.zip` | 当前正式发布包 |
| `cmykdrop/` | 核心仿真模块：`dongle_emu.c`、`cmyktiff2_emu.def`、`dongle_table.h`、`replay_table.h`、`cmyktiff2_emu.dll` |
| `docs/` | 核心设计规格（`任务.md`、`逆向_整体原理.md`、`原理_柱镜光栅立体印刷.md`、`工程文件格式.md`、`重写方案.md`、`重写规格_PSDTO3D复刻.md`） |
| `docs/反编译/` | 各模块反编译笔记 |
| `docs/归档日志/` | 历史交接、复盘、门禁地图与进度日志（只查证据，不当前提） |
| `docs/证据截图/` | 复查截图与实机采集证据 |
| `docs/examples/`、`docs/schema/` | 工程 JSON 示例与 schema |
| `tools/` | 26 个常用工具：工程转换、PSD/TIFF 校验、绿色版构建与验证 |
| `test/` | 测试工程素材（本地，不入库） |
| `dongle/`、`usbipd/`、`usbkey_drv/` | 加密狗硬件通信与驱动工具（本地，不入库） |
| `归档/` | 历史实验、旧交付、旧版本压缩包与一次性脚本（本地，不入库） |

## 构建核心仿真模块

只需要 `cmykdrop/` 下的四个文件就能独立编出 `cmyktiff2.dll`，无外部依赖：

```powershell
i686-w64-mingw32-gcc.exe -O2 -Wall -shared -static-libgcc `
  -o cmykdrop/cmyktiff2_emu.dll `
  cmykdrop/dongle_emu.c cmykdrop/cmyktiff2_emu.def `
  -luser32 -lkernel32
```

产物 `cmyktiff2_emu.dll`（308,648 字节）改名为 `cmyktiff2.dll` 后放进程序目录即可替换。编译会有 4 条既有的 `-Wunused-function` 告警（`mod_watch`、`patch_cancel_guard`、`sbp_arm_real`、`fill`），属于保留的实验入口，不影响运行。

## 常用工具

- **工程转换**：`tools/tw3d2.py`、`tools/gxwj2tw3d2.py`、`tools/tw3d2_2gxwj.py`、`tools/project_convert.py`
- **PSD 检查**：`tools/psdinfo.py`、`tools/psdlayers.py`、`tools/psdstruct.py`、`tools/psd_compare.py`
- **TIFF / 切片**：`tools/ug2tiff.py`、`tools/tif2png.py`、`tools/tifpixdiff.py`、`tools/compare_tiff.py`、`tools/vwd_check.py`
- **绿色版构建**：`tools/make_green.py`、`tools/pecheck.py`、`tools/set_laa.py`、`tools/verify_green.py`
- **窗口操作**：`tools/win.py`、`tools/winshot.py`

## 历史作废结论（不要重踩）

| 已做过 | 结果 | 不要 |
|---|---|---|
| 绿色版：授权闸门、asInvoker、4GB、崩溃守卫、中文、`.gxwj` 过滤器 | 已并入现有构建 | 不要重新打这套补丁 |
| 三版本工程互通、sample 路径、分组重编号 | `tools/tw3d2.py` 已解决 | 不要再把「工程不通用」当当前任务 |
| 装载器循环次数改读 `[0x52315C]`（`0x511A03`） | **作废**。`[ebp-0x60]` 不是层数，制造 `List index out of bounds (-1)` | 不要再打 |
| 改 `psdto3d104.inf`、改工程角度做 A/B/C | **作废**。导入后的正确表是 5 个 -5，不是 inf 默认阶梯 | 不要用改参数冒充去狗 |
| 「99 那一代没有狗」 | **作废**。99 是去过狗的同一套软件 | 去狗照 `psdto3d99绿色版\` 的结果做 |
| 先剥分隔符再剥数字判断缓存文件 | **作废**。会吞掉 `3d2` 的 `3` | 必须先剥 `'.'` 与数字段 |
| 靠排除 `GENERIC_WRITE` 判定写操作 | **作废**。Delphi `Reset` 默认 `FileMode=2` 带读写 | 用 `disp == OPEN_EXISTING && (acc & (GENERIC_READ \| FILE_READ_DATA))` |

## 文档

常驻：

- [docs/任务.md](docs/任务.md) — 现行任务单
- [docs/逆向_整体原理.md](docs/逆向_整体原理.md) — 原厂架构与去狗原理总览
- [docs/原理_柱镜光栅立体印刷.md](docs/原理_柱镜光栅立体印刷.md) — 柱镜光栅成像原理
- [docs/工程文件格式.md](docs/工程文件格式.md) — `.tw3d2` / `.gxwj` / `.gjs` 格式
- [docs/重写方案.md](docs/重写方案.md)、[docs/重写规格_PSDTO3D复刻.md](docs/重写规格_PSDTO3D复刻.md) — 后续重写规划

反编译：

- [docs/反编译/](docs/反编译/) — 全部模块的反编译笔记

归档日志（只查证据）：

- [docs/归档日志/](docs/归档日志/) — 历史交接、复盘、门禁地图、进度记录
