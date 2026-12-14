# 嘉兴南湖雷迪森酒店 · Hotel-PMS

南湖赛题 3 · 分工 B。管理预订和房态，按入住、退房事件自动派单，提醒周边活动，预测 13 种耗材的未来三天用量并给出补货建议。

[操作手册](docs/usage.md) · [安装与部署](docs/deployment.md) · [HTTP 接口](docs/api.md) · [开发与协作](docs/development.md)

**仅限本机或受控局域网。** 本地演示库含 30 间客房，未加密，请只用虚构资料。尚未接入酒店 PMS、真实机器人、支付或身份核验设备。

## 快速启动

在 Ubuntu 桌面使用 Git、Python 3.10 及以上版本和用户级 systemd。私有仓库需先接受邀请并登录 Git 客户端。

```bash
git clone https://github.com/Rayy0527/Hotel-PMS.git
cd Hotel-PMS
python3 -m venv .venv
.venv/bin/python -m pip install -r requirements.txt
./scripts/manage.sh start
```

打开[前台页面](http://127.0.0.1:8082/)、[中文接口文档](http://127.0.0.1:8082/docs)或[服务状态](http://127.0.0.1:8082/health)。前台密码在服务电脑的 `runtime/frontdesk-password.txt`，首次启动时生成。

- **本机演示**　以上命令同时启动业务服务和自动接收端。停止用 `./scripts/manage.sh stop`。
- **团队联调**　接入队友程序前用 `./scripts/manage.sh stop receiver` 停止本地接收端，避免抢单。多台设备共用数据时，访问同一台[局域网服务](docs/deployment.md#修改-ip-和端口)。
- **已有项目**　先看[版本更新](docs/deployment.md#版本更新)。旧版需在拉取代码前停用旧脚本管理的服务。
- **提交修改**　从最新 `main` 创建分支，验证后[提交 PR](docs/development.md#提交修改)。

## 项目结构

后端使用 Python、FastAPI、Uvicorn 和 SQLite。前端使用原生 HTML、CSS 和 JavaScript。

```text
Hotel-PMS/
├── config/           # 服务和接收端的地址、端口
├── docs/             # 操作、部署、接口和协作说明
├── scripts/          # 启停脚本及桌面启动器
├── src/hotel_b/      # Python 源码
│   ├── data/         # 节假日、活动来源和姓名样本
│   └── static/       # 页面、样式、脚本、中文文案及图片
├── .gitignore
├── README.md
└── requirements.txt
```

本机的 `.venv/` 和 `runtime/` 位于仓库根目录，不随 Git 上传。
