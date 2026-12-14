# 安装、更新与部署

[项目首页](../README.md) · [版本更新](#版本更新) · [修改 IP 和端口](#修改-ip-和端口) · [Ubuntu 开机自启](#ubuntu-开机自启)

## 首次安装

先接受 [Hotel-PMS](https://github.com/Rayy0527/Hotel-PMS) 私有仓库邀请，用获授权的 GitHub 账号登录 Git 客户端。需要 Git 和 Python 3.10 及以上版本。

```bash
git clone https://github.com/Rayy0527/Hotel-PMS.git
cd Hotel-PMS
```

仓库目录可改名，保留仓库内的 `src/hotel_b/`。以下命令从仓库根目录执行。

### Ubuntu

```bash
python3 -m venv .venv
.venv/bin/python -m pip install -r requirements.txt
./scripts/manage.sh start
```

管理脚本使用用户级 systemd。只需业务服务时，最后一行改为 `./scripts/manage.sh start server`。

### 无用户级 systemd 的 Linux 设备

先执行 Ubuntu 的虚拟环境和依赖安装命令，再切换到仓库内的 `src` 启动服务。

```bash
cd src
../.venv/bin/python -m hotel_b
```

需要本地接单时，在另一个终端进入同一 `src` 目录，执行 `../.venv/bin/python -m hotel_b.receiver`。按 `Ctrl+C` 停止。

### Windows

在仓库根目录打开 PowerShell。

```powershell
py -3 -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
Set-Location src
..\.venv\Scripts\python.exe -m hotel_b
```

接收端在同一 `src` 目录另开终端，运行 `..\.venv\Scripts\python.exe -m hotel_b.receiver`。开机自启用任务计划程序，程序填仓库内 `.venv\Scripts\python.exe` 的绝对路径，起始目录填仓库内 `src` 的绝对路径。参数填 `-m hotel_b`，接收端另建任务填 `-m hotel_b.receiver`。按需启用未登录运行、失败重启，取消运行时限。

Windows 和机器人部署须在目标设备上验证。

## 服务管理

启动后访问[前台](http://127.0.0.1:8082/)或[接口文档](http://127.0.0.1:8082/docs)。直接打开 HTML 文件只能看到访问指引。每个部署独立生成 `runtime/frontdesk-password.txt` 和 `runtime/hotel.sqlite3`。共用数据时，所有人访问同一台服务电脑。

Ubuntu 桌面可双击 `scripts/` 内的启动器。若无法双击，用以下命令。

| 操作 | 启动器 | 命令 |
|---|---|---|
| 启动服务和接收端 | [Start Hotel B](../scripts/start.desktop) | `./scripts/manage.sh start` |
| 重启并读取配置 | [Restart Hotel B](../scripts/restart.desktop) | `./scripts/manage.sh restart` |
| 停止并保留数据 | [Stop Hotel B](../scripts/stop.desktop) | `./scripts/manage.sh stop` |
| 查看运行状态 | — | `./scripts/manage.sh status` |

双击启动或重启会打开浏览器。关闭网页不会停服。命令末尾加 `server` 或 `receiver` 可只管理一个进程。接入队友的接单程序前，运行 `./scripts/manage.sh stop receiver`，已设接收端自启时还要运行 `./scripts/manage.sh disable receiver`。

## 版本更新

在仓库根目录运行 `git status --short --branch`，确认当前为 `main`，先保存本地修改。

**拉取前**　若管理脚本仍在仓库根目录，先停止旧服务。

1. 记下旧 `config.ini` 中的自定义地址。在 Ubuntu 上用 `./manage.sh status` 核对本项目的进程和自启状态。
2. 已启用自启的进程分别用 `./manage.sh disable server` 或 `./manage.sh disable receiver` 停用。再用 `./manage.sh stop` 停止本项目的旧进程。手动启动的进程用 `Ctrl+C` 停止。

**拉取代码**　Ubuntu 使用原虚拟环境更新依赖。

```bash
git pull --ff-only
.venv/bin/python -m pip install -r requirements.txt
```

**拉取后**　保留现有 `.venv/` 和 `runtime/`，在 `config/config.ini` 核对地址。

- Ubuntu 本机演示用 `./scripts/manage.sh restart`。团队联调只重启 `./scripts/manage.sh restart server`。若刚停用旧版自启，请按原配置[重新启用](#ubuntu-开机自启)。
- Windows 用原虚拟环境重装依赖并重启进程。旧版任务计划程序的起始目录改为仓库内的 `src`。

**换机**　在新机重新克隆并安装。如需保留进度，先停止原服务，再单独迁移 `runtime/hotel.sqlite3`。数据库含完整的演示住客资料，请勿上传或公开分享。

## 修改 IP 和端口

编辑 [config/config.ini](../config/config.ini) 后重启相应进程。默认 `127.0.0.1:8082` 仅本机可用。局域网联调时，服务端的 `server` 和接收端的 `receiver` 都填服务电脑的局域网 IP 和端口。

```ini
[server]
host = 192.168.1.100
port = 9000

[receiver]
host = 192.168.1.100
port = 9000
```

示例页面为 `http://192.168.1.100:9000/`，文档为 `http://192.168.1.100:9000/docs`。`host` 不含协议、端口或路径，端口范围 1–65535。`0.0.0.0` 和 `::` 仅用于服务端监听。HTTP 未加密，勿暴露到公网。

## Ubuntu 开机自启

确定最终安装路径后，在仓库根目录用普通用户执行。

| 操作 | 命令 |
|---|---|
| 立即启动业务服务并设为自启 | `./scripts/manage.sh enable server` |
| 本地演示需要自动接单时 | `./scripts/manage.sh enable receiver` |
| 联调前停用接收端自启 | `./scripts/manage.sh disable receiver` |
| 停止业务服务并取消自启 | `./scripts/manage.sh disable server` |
| 查看状态与日志 | `./scripts/manage.sh status`、`journalctl --user -u hotel-b-server.service -n 50` |

启用后确认服务为 `enabled`、`active`，且 `loginctl show-user "$(id -un)" -p Linger` 返回 `Linger=yes`。启用未登录自启可能需要管理员授权。自启不打开浏览器，进程异常退出约 3 秒后重启。

移动目录或换账号前先停服务并取消对应自启，迁移后重新启用。取消自启会保留账户的 `Linger` 设置。仅在其他服务不依赖它且原先未启用时，才用 `loginctl disable-linger "$(id -un)"` 关闭。
