# 嘉兴南湖雷迪森酒店 · PMS 使用说明

[从 GitHub 安装](#从-github-安装) · [前台页面](http://127.0.0.1:8082/) · [中文接口文档](http://127.0.0.1:8082/docs) · [服务状态](http://127.0.0.1:8082/health) · [团队联调](#团队联调) · [预测与预警](#预测与预警) · [更新与协作](#更新与协作) · [部署与自启](#部署与自启) · [演示与验收](#演示与验收)

南湖赛题 3 · 分工 B。酒店位于浙江省嘉兴市南湖区亚太路 906 号 1 幢。系统管理预订和房态，自动派单，提醒周边活动，预测 13 种耗材的三天用量。

**仅使用虚构资料。** 本地数据库未加密，含 30 间演示客房。尚未接入酒店 PMS、真实机器人、支付或身份核验设备。仅限本机或受控局域网使用。

## 快速开始

| 你要做什么 | 操作 |
|---|---|
| 连接队友的服务 | 用服务电脑的局域网地址打开 `/` 或 `/docs`。页首链接只适用于本机默认配置 |
| 在新电脑上运行 | 接受 GitHub 仓库邀请，按[安装步骤](#从-github-安装)克隆并启动 |
| 本机演示 | 在 `src/hotel_b` 双击 [Start Hotel B](start.desktop) 或运行 `./manage.sh start` |
| 接入自己的接单程序 | 运行 `./manage.sh stop receiver`，再运行 `./manage.sh start server`，避免本地接收端抢单 |

在 `src/hotel_b` 运行管理命令，需用户级 systemd。Ubuntu 启动器同时管理服务和接收端。双击启动或重启会打开浏览器。命令行启动后访问终端显示的网址，勿直接打开 HTML 文件。

- **登录**　点击「前台登录」。密码保存在服务电脑的 `src/hotel_b/runtime/frontdesk-password.txt`，首次启动时生成。连续输错 5 次后等 60 秒再试。
- **重启**　双击 [Restart Hotel B](restart.desktop) 或运行 `./manage.sh restart`。只重启业务服务用 `./manage.sh restart server`。
- **停止**　双击 [Stop Hotel B](stop.desktop) 或运行 `./manage.sh stop`。关闭网页不会停服。用 `./manage.sh status` 查状态。

## 前台操作

点击订单行后在左侧操作。查看完整资料请点右侧「详情」，修改请点「编辑订单」。可按房号、房型、订单号或姓氏搜索，点击表头排序。

| 操作 | 结果与限制 |
|---|---|
| 新增预订 | 选择房型和时间，填写住客和房费，点击「确认预订」。至少一晚，默认 14:00 入住、12:00 离店。先占房型名额，房号显示「待分房」 |
| 分配房间 / 重新分房 | 可提前选房。只列出整个预订时段可用的同房型客房。改期会复核原房号 |
| 取消分房 | 释放房号，保留预订。换房型前先取消分房 |
| 取消预订 | 确认后释放房号和房型名额，撤销相关接待任务 |
| 办理入住 | 入住日当天起、预计离店时刻前可办。未分房时选房并确认，已分房时直接按原房号入住 |
| 续住一天 | 离店日期延后一天，时刻不变。房号冲突或房型已满时无法续住 |
| 办理退房 | 记录实际离店时间，释放房间，派发整备提醒 |

已入住订单锁定贵宾身份、房型、房号、时段、预订渠道和房价。已退房、已取消的订单只读。支付状态仅作登记。

### 房态管理

[实时房态](http://127.0.0.1:8082/#rooms)按楼层显示「空闲、已预留、在住」。点击房号查看安排。「房态日历」每次显示 7 天，可选日期或翻周。待分房订单按房型单列。

- **提前分房**按计划时段判断。前一单明天 12:00 退房，后一单明天 12:00 即可接续。未来安排不改变当前房态。
- **立即入住**从当前时刻查到预计离店时刻。上一位住客必须已退房。逾期未退的房间也不能提前分配。

### 周边活动

在「系统设置」调整查询时间、提醒时间、范围和类别。默认每天 07:30 联网查询，08:00 提醒。范围为今天起 7 天、酒店周边 20 公里，可调为 1–30 天、1–100 公里。时间均按北京时间。

- 服务运行时自动查询，错过时间会补查。「周边活动」可立即查询、查看来源、添加或修改场次。手工校正的记录不会被自动覆盖。
- 有匹配场次时，只在一个已登录的前台页面弹窗。正在办理业务时，关闭操作窗口后再提醒。每天一次，可推迟 15 分钟。距离未知、已取消或超出范围的场次不提醒。
- 来源为[豆瓣同城](https://www.douban.com/location/jiaxing/events/future-all)、[黑练赛事](https://heilianapp.com/tags/475732)和[秀动](https://www.showstart.com/venue/16480757)。查询失败保留旧记录。距离按坐标估算，场次以原文为准。活动本身不增加耗材预测量。

## 团队联调

默认地址为 `http://127.0.0.1:8082`。[接口文档](http://127.0.0.1:8082/docs)列出 29 个接口的参数、响应、示例和错误码。宽屏可搜索，窄屏用下拉列表。14 个支持在线试调并收录于 [/openapi.json](http://127.0.0.1:8082/openapi.json)，15 个前台接口仅供查阅。

`GET` 查询，`POST` 提交，`PUT` 修改。发送 JSON 时设置 `Content-Type: application/json`。试调 `POST` 会更改当前业务数据。

### 接口速查

| 权限 | 方法和路径 | 用途 |
|---|---|---|
| 公开 | `GET /health` | 服务和数据库状态，正常返回 `status=ok` |
| 公开 | `GET /api/sandbox` | 同时获取订单、房态、入住统计、任务和耗材预测 |
| 公开 | `GET /api/orders/{order_id}` | 查单笔订单。姓名只保留可识别的姓，如 `张**`，无法识别时显示 `***` |
| 公开 | `GET /api/rooms` | 实时房态。`available` 空闲、`reserved` 已预留、`occupied` 在住 |
| 公开 | `GET /api/rooms/calendar` | 可传 `start=YYYY-MM-DD`。`stays` 为各房间安排，`unassigned` 为待分房预订 |
| 公开 | `GET /api/occupancy` | 入住率、续住、退房和未来三天预订数 |
| 公开 | `GET /api/tasks` | 查派单和接单记录 |
| 公开 | `POST /api/tasks/claim` | 领取任务 |
| 公开 | `POST /api/tasks/{task_id}/ack` | 提交接单回执 |
| 公开 | `GET /api/forecast` | 三天工作量 `days` 和各耗材需求 `items` |
| 公开 | `GET /api/replenishment` | 明日需求、补货量、预警等级和预计缺货日 |
| 前台 | `POST /api/sandbox/events` | 提交入住、续住、退房等业务事件 |
| 前台 | `POST /api/sandbox/stock` | 用 `{"item":"water","stock":10}` 把矿泉水库存设为 10 瓶 |
| 前台 | `POST /api/sandbox/reset` | `{"confirm":true}` 重建演示数据，**会清空业务变更** |

**订单顺序**　网页默认按预订时间从新到旧显示。`GET /api/sandbox` 的 `orders` 不保证顺序。取最新订单请按 `booked_at` 降序排列，同姓住客用 `order_id` 区分。

### 前台登录与调用

在同一浏览器、同一服务地址登录后即可试调。脚本需保存登录响应 `Set-Cookie` 中的 `hotel_b_staff`，后续请求通过 `Cookie` 回传。会话有效期固定为 30 分钟，退出或服务重启后失效。

Python 示例只用标准库。输入密码后打印会话到期时间和营业日，随后退出登录。跨机调用请替换 `base`。

```python
import json
from getpass import getpass
from urllib.request import HTTPCookieProcessor, Request, build_opener

base = "http://127.0.0.1:8082/api/staff"
client = build_opener(HTTPCookieProcessor())
headers = {"Content-Type": "application/json"}
body = json.dumps({"password": getpass()}).encode()

with client.open(Request(base + "/login", body, headers), timeout=5) as response:
    print(json.load(response)["expires_at"])
try:
    with client.open(base + "/activities", timeout=5) as response:
        print(json.load(response)["today"])
finally:
    client.open(Request(base + "/logout", b"{}", headers), timeout=5).close()
```

下表除登录、查询会话和退出外，均需有效会话。

| 方法和路径 | 用途 |
|---|---|
| `POST /api/staff/login` | 提交 `password` 登录 |
| `GET /api/staff/session` | 查看登录状态 `authenticated` 和到期时间 `expires_at` |
| `POST /api/staff/logout` | 退出当前会话 |
| `GET /api/staff/orders/{order_id}` | 查看完整住客资料、房费和支付记录 |
| `POST /api/staff/orders` | 按房型新增预订，不传房号。房价按分填写，398 元填 `39800` |
| `PUT /api/staff/orders/{order_id}` | 提交完整表单，不传房号。锁定字段保持原值 |
| `GET /api/staff/availability` | 传 `check_in_date`、`check_in_time`、`check_out_date`、`check_out_time` 查询余量。改预订时可用 `exclude_id` 排除本单 |
| `GET /api/staff/orders/{order_id}/rooms` | 查可选房号。`mode=assign` 提前分房，`mode=check_in` 立即入住 |
| `PUT /api/staff/orders/{order_id}/room` | 分房、改房或取消分房 |
| `GET /api/staff/activities` | 读取本地活动、来源状态和系统设置 |
| `POST /api/staff/activities/refresh` | 立即联网查询。逐项检查 `sources` 的 `status` |
| `POST /api/staff/activities/manual` | 补录活动 |
| `PUT /api/staff/activities/{id}` | 修改活动。取消时传 `cancelled=true` |
| `POST /api/staff/activities/reminder` | `action` 取 `show`、`later` 或 `dismiss`。只有返回 `show=true` 才弹窗 |
| `PUT /api/staff/settings` | 修改活动概览中的 `settings`，提交完整设置对象 |

### 分房和入住

订单状态为 `R` 已预订、`I` 已入住、`O` 已退房、`C` 已取消。程序按英文编码判断，页面用 `status_label` 显示状态、`room_type_label` 显示房型。

分房后仍为 `R`。以 `PUT /api/staff/orders/ORD-001/room` 为例，两项都必填。房号用四位字符串，保留前导零。

| 操作 | 请求体 |
|---|---|
| 首次分房 | `{"room_no":"0801","previous_room_no":null}` |
| 更换房号 | `{"room_no":"1005","previous_room_no":"0801"}` |
| 取消分房 | `{"room_no":null,"previous_room_no":"1005"}` |

**入住事件**发往 `POST /api/sandbox/events`。`start_check_in` 和 `check_in` 都要求订单为 `R`，且已到入住日、未到预计离店时刻。下列每行是一笔独立请求，新操作请生成新的 UUID。

| 场景 | 请求体示例 |
|---|---|
| 开始登记，派发接待任务，不改变订单状态 | `{"type":"start_check_in","order_id":"ORD-001","event_id":"91f0bc51-8d6e-4095-8651-d2ada0a3263e"}` |
| 未分房，先用 `mode=check_in` 查房，再选房入住 | `{"type":"check_in","order_id":"ORD-001","room_no":"0801","event_id":"76f98166-9471-45f8-bf6b-ee1c1ae7c590"}` |
| 已分房，按原房号入住 | `{"type":"check_in","order_id":"ORD-001","previous_room_no":"0801","event_id":"22a21063-24d3-40ce-af3d-bc0ffe87769e"}` |

两种 `check_in` 选其一。已分房时不传 `room_no`。传 `previous_room_no` 才会核对原房号，若已变更则返回 `409 assignment_changed`。省略时使用当前分配的房号。

- `extend` 续住、`check_out` 退房要求 `I`，`cancel` 取消预订要求 `R`。只传 `type`、`order_id` 和 `event_id`。
- `reserve` 快速新增一晚预订。传 `type`、`event_id`、`room_type` 和 `day_offset`（1 至 3 天）。多晚预订用 `POST /api/staff/orders`。

### 重试和错误处理

`POST /api/sandbox/events` 成功时返回 `order_id` 和 `duplicate`。**超时重试请保留原编号和内容**，换编号可能重复续住或新增预订。

| 情况 | 结果 |
|---|---|
| 首次执行成功 | `duplicate=false` |
| 事件已成功，原编号、原内容重试 | `duplicate=true`，不重复执行，重启后仍有效 |
| 复用已成功的编号，改了请求内容 | `409 event_conflict` |
| 新编号再次提交 `start_check_in` | 重新检查状态和时间。仍符合条件且已有接待任务时返回 `duplicate=true`，不重复派单 |
| 订单状态不符 / 不在办理时段 | `409 invalid_status` / `409 not_due_today` |

失败时查看响应中的 `detail`。`400` 核对重置确认，`401` 检查密码或重新登录，`403` 核对协议、主机和端口，`404` 核对编号，`409` 刷新业务状态，`422` 检查字段，`429` 等 60 秒再登录。

### 任务领取与回执

预订和分房不派单。开始登记时派单，确认入住时若尚未派单则补发。关闭选房窗口后订单仍为已预订。退房时撤销未确认的接待任务。

| 触发 | 任务 `kind` | 接收方 `target` |
|---|---|---|
| 贵宾登记 | `vip_welcome` 迎宾准备 | `reception` 机器人接待 |
| 普通住客登记 | `guide_check_in` 入住引导 | `reception` 机器人接待 |
| 退房 | `prepare_room` 客房整备，附房号 | `housekeeping` 客房部 |

1. 手动试调前先停本地接收端。向 `POST /api/tasks/claim` 提交 `{"target":"reception"}`。提交 `{}` 可领取任一类。返回 `{"task":null}` 时稍后再查。
2. 用返回的 `task.task_id` 替换路径中的 `{task_id}`，**15 秒内**向 `POST /api/tasks/{task_id}/ack` 提交 `{"claim_token":"<token>","success":true}`。令牌取自同一次领取的 `task.claim_token`。
3. 超时未回执可重新领取，旧令牌失效。同一令牌可重试相同的回执。`success=false` 表示接单失败，不自动重派。执行前检查任务是否已撤销。

**已接单只表示收到任务。** 服务是否完成由执行方反馈。

## 预测与预警

在「耗材预测」点击库存数字，输入新的**库存总量**。订单变化后，系统重算从明天起三天的用量和次日补货量，不自动扣库存。

| 计算项 | 规则 |
|---|---|
| 基础量 | 各房型的整备间数 × 整备配额，加上续住间数 × 续住配额 |
| 历史系数 | 营业日前 7 天实际消耗总量 ÷ 理论总量。记录不足 7 天或理论总量为 0 时取 1 |
| 预测需求 | 基础量 × 历史系数 × 当日系数，向上取整 |
| 次日补货 | 明日需求 + 安全库存 − 当前库存，最低为 0 |
| 预计缺货日 | 假设不补货，按天扣减预测需求，取首次余量小于 0 的日期 |

- **整备**　未分房预订按房型计入。同日同房先退后住只算一次。房号未定时按房型和时刻配对，已分配不同房号则分开计算。
- **历史**　每种耗材首次加入系统或恢复演示数据时生成前 7 天样本。跨日不自动续写。若没有新记录，从下一个营业日起历史系数回到 1。升级只补新增耗材，已有库存和历史保留。
- **当日系数**　周末和放假日默认 1.15，重叠只算一次。工作日及调休上班日为 1。可在「系统设置」中调整或关闭。[本地日历](calendar.zh.json)已收录 [2026 年](https://www.beijing.gov.cn/zhengce/zhengcefagui/202511/t20251104_4258873.html)和 [2027 年](https://chinajob.mohrss.gov.cn/h5/c/2026-11-09/635850.shtml)安排。未收录年份仅按星期判断。
- **预警**　明日不够用为「紧急」。明日够用但三天后低于安全库存为「关注」，其余为「正常」。

下表按每间房的**整备量／每日续住量**列出。配额和库存为演示估算。儿童用品只计家庭房整备，咖啡和茶包也计续住。

| 耗材 | 编码 `item` | 单位 | 大床房、双床房 | 家庭房 | 套房 | 初始库存 | 安全库存 |
|---|---|---|---:|---:|---:|---:|---:|
| 矿泉水 | `water` | 瓶 | 2／1 | 3／2 | 4／2 | 20 | 20 |
| 牙具 | `dental` | 套 | 2／0 | 3／0 | 4／0 | 36 | 10 |
| 拖鞋 | `slippers` | 双 | 2／0 | 3／0 | 4／0 | 120 | 10 |
| 洗发水 | `shampoo` | 份 | 1／1 | 2／1 | 2／1 | 15 | 5 |
| 沐浴露 | `wash` | 份 | 1／1 | 2／1 | 2／1 | 110 | 5 |
| 卷纸 | `paper` | 卷 | 1／1 | 2／1 | 2／1 | 50 | 10 |
| 梳子 | `comb` | 把 | 1／0 | 1／0 | 2／0 | 20 | 5 |
| 浴帽 | `shower_cap` | 顶 | 1／0 | 1／0 | 2／0 | 12 | 4 |
| 剃须套装 | `shaving_kit` | 套 | 1／0 | 1／0 | 1／0 | 35 | 5 |
| 儿童牙具 | `child_dental` | 套 | 0／0 | 1／0 | 0／0 | 4 | 2 |
| 儿童拖鞋 | `child_slippers` | 双 | 0／0 | 1／0 | 0／0 | 10 | 2 |
| 咖啡 | `coffee` | 包 | 2／1 | 2／1 | 4／2 | 30 | 10 |
| 茶包 | `tea` | 包 | 2／1 | 2／1 | 4／2 | 75 | 10 |

## 部署与自启

### 从 GitHub 安装

[Rayy0527/Hotel-PMS](https://github.com/Rayy0527/Hotel-PMS) 是私有仓库。先接受邀请，用获授权的 GitHub 账号登录 Git 客户端。需要 Git 和 Python 3.10 及以上版本。

在工作目录执行一次。远端仓库名为 `Hotel-PMS`，本地目录必须保留 Python 包名 `hotel_b`。已有项目请直接[更新](#更新与协作)。

```bash
git clone https://github.com/Rayy0527/Hotel-PMS.git src/hotel_b
cd src/hotel_b
```

**Ubuntu** 在仓库目录安装并启动。只提供业务接口时，把最后一行改为 `./manage.sh start server`。

```bash
python3 -m venv .venv
.venv/bin/python -m pip install -r requirements.txt
chmod +x manage.sh start.desktop stop.desktop restart.desktop
./manage.sh start
```

没有用户级 systemd 时，在 `src` 目录用 `hotel_b/.venv/bin/python -m hotel_b` 启动服务。需要本地接单时另开终端，在同一目录运行 `hotel_b/.venv/bin/python -m hotel_b.receiver`。按 `Ctrl+C` 停止。

**Windows** 在仓库目录用 PowerShell 安装，返回上一级目录启动。

```powershell
py -3 -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
Set-Location ..
.\hotel_b\.venv\Scripts\python.exe -m hotel_b
```

Windows 自启可在任务计划程序设置开机触发。程序填上述解释器绝对路径，起始目录填 `src` 绝对路径，参数填 `-m hotel_b`。接收端另建任务，参数填 `-m hotel_b.receiver`。按需启用未登录运行、失败重启，取消运行时限。Windows 和机器人部署须在目标设备验证。

首次启动后打开[前台](http://127.0.0.1:8082/)。每台电脑独立生成密码和数据库。要保留进度，先停原服务，再将 `runtime/hotel.sqlite3` 单独迁移到新设备。要共用数据，所有人访问同一台服务电脑。

### 更新与协作

**更新部署**　在仓库目录确认当前分支为 `main`，先保存本地改动，再拉取更新。Ubuntu 演示环境运行以下命令。

```bash
git status --short --branch
git pull --ff-only
.venv/bin/python -m pip install -r requirements.txt
./manage.sh restart
```

接入队友程序时只重启 `./manage.sh restart server`。Windows 拉取后用原虚拟环境重新安装依赖并重启进程。更新代码不会覆盖 `runtime/` 中的密码、数据库和备份。

**提交改动**　从最新 `main` 新建分支。以下以修改 `forecast.py` 为例。

```bash
git switch main
git pull --ff-only
git switch -c feature/supply-forecast
```

修改并验证后，只暂存本次涉及的文件。提交信息用英文，首字母大写，以英文句号结尾。

```bash
git add -- forecast.py
git diff --cached
git commit -m "Improve supply demand forecasting."
git push -u origin feature/supply-forecast
```

打开 [Pull Requests](https://github.com/Rayy0527/Hotel-PMS/pulls)，点击「New pull request」。目标分支选 `main`，来源选自己的分支。写明改动和验证结果，提交给仓库负责人审核合并。

**提交前核对**　`config.ini` 受 Git 跟踪，勿提交本机专用地址。不要上传 `.venv/`、`runtime/`、数据库、密码或真实住客资料。

### 修改 IP 和端口

编辑 [config.ini](config.ini) 后重启相应进程。默认 `127.0.0.1:8082` 仅本机可用。局域网联调时，服务端的 `server` 和接收端的 `receiver` 都填服务电脑的局域网 IP 和端口。

```ini
[server]
host = 192.168.1.100
port = 9000

[receiver]
host = 192.168.1.100
port = 9000
```

示例页面为 `http://192.168.1.100:9000/`，文档为 `http://192.168.1.100:9000/docs`。`host` 不含协议、端口或路径，端口范围 1–65535。`0.0.0.0` 和 `::` 仅用于服务端监听。HTTP 未加密，勿暴露到公网。

### Ubuntu 开机自启

在最终安装位置的 `src/hotel_b` 下，用普通用户执行。

| 操作 | 命令 |
|---|---|
| 立即启动业务服务并设为自启 | `./manage.sh enable server` |
| 本地演示需要自动接单时 | `./manage.sh enable receiver` |
| 联调前停用接收端自启 | `./manage.sh disable receiver` |
| 停止业务服务并取消自启 | `./manage.sh disable server` |
| 查看状态与日志 | `./manage.sh status`、`journalctl --user -u hotel-b-server.service -n 50` |

启用后确认服务为 `enabled`、`active`，且 `loginctl show-user "$(id -un)" -p Linger` 返回 `Linger=yes`。启用未登录自启可能需要管理员授权。自启不打开浏览器，进程异常退出约 3 秒后重启。

移动目录或换账号前先停服务并取消对应自启，迁移后重新启用。取消自启会保留账户的 `Linger` 设置。仅在其他服务不依赖它且原先未启用时，才用 `loginctl disable-linger "$(id -un)"` 关闭。

接入酒店 PMS 时，需在 [pms.py](pms.py) 对接酒店只读接口，处理认证、字段映射、姓名保护及入住和退房事件。修改 IP 只改变服务地址。

## 演示与验收

营业日按北京时间零点切换，跨日保留订单和任务。每个场景均以当天初始数据为起点，订单号和日期请按实际数据替换。**「系统维护 → 恢复演示数据」会清空订单变更、任务、回执和库存调整，保留活动、提醒及设置。联调共用的数据库请勿随意重置。**

| 场景 | 操作与预期 |
|---|---|
| B01–B02 公开订单 | 查 `ORD-001`，显示 `张**`、大床房、已预订、房号为空。尚无迎宾任务 |
| B03–B04 接待 | 启动接收端。为 `ORD-001` 办理入住，关闭选房再打开，只派一次迎宾任务。选 0801 并确认后变为已入住 |
| B05 退房 | 为 `ORD-005` 退房，0805 释放并生成整备提醒 |
| B06–B07 离线重试 | 停接收端，为 `ORD-002` 开始登记。只重启业务服务，重新登录并重发原请求，任务仍只有一条。启动接收端后可见回执 |
| B08–B09 预测与补货 | 明日系数为 1 时，新增明晚一间大床房住一晚。矿泉水由 41 瓶增至 43 瓶。库存改为 10 瓶，显示紧急并建议补 53 瓶 |
| B10 历史不足 | 历史不足 7 天且当日系数为 1 时，`factor=1`，预测量等于基础量 |
| B11 隐私 | 未登录查完整订单应返回 401。公开订单、任务、错误响应和日志不显示完整姓名、电话、证件或支付资料 |
| 分房与冲突 | 将 0805 提前分给明天入住的 `ORD-030`。原住客预计 12:00 退房，新预订 14:00 开始。当前仍在住，取消分房保留预订。两名前台同时分配同一时段的同一房间，只有一笔成功 |
| 活动提醒 | 补录距酒店 5 公里的明日赛事。检查筛选和提醒，取消后不再提醒。断网查询时保留原有场次 |
