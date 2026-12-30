<img src="assets/icon.svg" width="72" height="72" alt="Luma 图标">

# Luma

**面向 Deepin 的现代日历。**

[English](README.md) | [简体中文](README.zh-CN.md)

Luma 是面向 Deepin 25 和 Treeland（Wayland）的简洁、快速的日历应用。
它使用 Python 和 Qt 6（PyQt6）编写，采用 Deepin 的“变色龙”风格，
能够融入桌面主题、强调色和深色模式。

它支持 CalDAV 服务器（Google、Infomaniak 等）和 ICS 订阅，
可以管理日程与任务，并发送提醒。

## 截图

<p align="center">
  <img src="screenshots/01-today.png" width="49%" alt="今天">
  <img src="screenshots/02-month.png" width="49%" alt="月视图">
  <br>
  <img src="screenshots/03-week.png" width="49%" alt="周视图">
  <img src="screenshots/04-tasks.png" width="49%" alt="任务">
  <br>
  <img src="screenshots/05-settings.png" width="49%" alt="设置">
</p>

## 功能

### 视图

- **今天** — 仪表盘，用四张卡片显示今日日程、今日任务、逾期任务和本周概览。
- **月** — 经典月视图网格，带日程标签。
- **周** 和 **日** — 按小时显示日程，支持拖放。
- **议程** — 以易读列表显示即将到来的日程。
- **任务** — CalDAV 任务（VTODO），按日期分组：逾期、今天、明天、
  未来 7 天、以后、无日期和已完成。

### 日程和任务

- 创建、编辑、复制和删除日程与任务。
- 重复系列（每天、每周、每月、每年、例外和被修改的单次日程）。
- 类别、优先级、提醒、全天日程和多天日程。
- 任务截止日期可带可选时间，通过两个计数器设置。
- 父任务下的子任务。
- 直接在列表或“今天”页面勾选任务。
- 离线修改会在下次同步时发送到服务器。
- 编辑冲突时保留服务器版本，并保存一份本地副本。
- `Ctrl+Z` 恢复最后删除的任务。

### 快速添加

- 输入“Lunch tomorrow 12h”这样的短句，Luma 会创建日程，
  并显示预览和日历选择。
- `Ctrl+Alt+N` 从主窗口打开快速添加。

### 同步

- CalDAV 账户，支持日历和类别。
- 通过 URL 订阅 ICS。
- 同步天数范围（过去和未来）、后台同步和同步间隔。
- 密码保存在系统密钥环（`secret-tool`）中，失败时使用私有文件（`0600`）。
- 每天备份配置和缓存，保留最近三份副本。

### 提醒

- 日程开始前 5、10 或 15 分钟提醒。
- 任务在截止时间提醒。
- 稍后提醒 5、10、15 或 30 分钟。
- 每天早上汇总当天的日程和任务。
- 可分别开启或关闭日程通知和任务通知。
- 点击通知上的“打开”可把 Luma 带到前台，窗口关闭时也会启动 Luma。
- 提醒服务随会话启动。

### 界面

- 六种主题：自动、浅色、深色、Coati、Pro 和 Glass。
  Glass 在 X11（KWin）和 Treeland（DTK）上使用真实背景模糊。
- 跟随系统字体和系统字号。也可以在设置中按像素选择字号。
- 日历缩放设置（文字大小的 100、90、80 或 70%）。
- 侧边栏中的紧凑六周迷你日历。
- 两栏设置页面，包含外观画廊。
- 搜索忽略重音符号。
- 八种语言：英语、法语、西班牙语、德语、日语、葡萄牙语、泰语和中文。
- `luma://` 链接可打开某一天、今天，或推迟提醒。
- 仅运行一个实例：再次启动会把请求发送到已打开的窗口。

### Deepin 任务栏小部件

Luma 为 `dde-shell`（Deepin 25）提供任务栏小部件，显示 Luma 时钟、
月历和即将到来的日程。详情请见
[`dock-plugin/README.md`](dock-plugin/README.md)。

## 安装

### 安装 .deb 包

构建软件包：

```bash
./build_deb.sh
```

安装：

```bash
sudo dpkg -i coati-luma_*.deb
sudo apt install -f
```

依赖的软件包：

- `python3-pyqt6`、`python3-pyqt6.qtsvg`
- `dde-qt6integration`、`qt6-wayland`
- `python3-lxml`、`python3-requests`、`python3-vobject`
- `python3-tz`、`python3-tzlocal`
- `libnotify-bin`、`xdg-utils`

建议安装：`libsecret-tools`（密钥环）和 `desktop-file-utils`。

### 从源码运行

```bash
PYTHONPATH=src python3 src/main.py
```

CalDAV 库（`caldav`、`icalendar`、`dateutil`、`pytz`、
`recurring_ical_events`、`x_wr_timezone`）已包含在 `vendor/` 中，
不需要另外安装这些 Python 包。

## 测试

运行全部检查（语法、单元测试、Qt 样式表和打包规则）：

```bash
./check.sh
```

也可以直接运行单元测试：

```bash
QT_QPA_PLATFORM=offscreen PYTHONPATH=src python3 -m unittest discover -s src/tests -p 'test_*.py'
```

## 项目结构

```
src/          应用源码（Qt 6 / PyQt6）
src/ui/       控件、辅助函数和主题（QSS）
src/modules/  字体、图标、Deepin 集成和其他模块
src/data/     桌面文件和图片
assets/       侧边栏 SVG 图标
po/           翻译源文件
vendor/       内置的 Python 库
dock-plugin/  Deepin 任务栏小部件（dde-shell，QML）
debian/       Debian 打包文件
screenshots/  README 截图
build_deb.sh  构建 .deb 软件包
check.sh      构建前检查
changelog-GITHUB.txt  版本说明
```

## 链接

- 网站：https://coatimundi.app/luma
- 更新日志：[`changelog-GITHUB.txt`](changelog-GITHUB.txt)
- 任务栏小部件：[`dock-plugin/README.md`](dock-plugin/README.md)
