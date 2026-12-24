<h1><a name="project"></a><img src="./docs/assets/project-cover.svg" width="100%" alt="Mago 创意工作台 · 短视频脚本、分镜与提示词"></h1>

**创作者选好方向后，AI 应该一路写到分镜吗？** 如果只是找灵感，快速模式可以直接出初稿。如果要交给拍摄团队，精细模式会在创意、简报、脚本和分镜四处停下来，给创作者改方向的机会。

[30 秒手写分镜](docs/creator-example.md) · [确认后怎样继续](#确认后怎样继续) · [平台实拍](#产品实拍) · [本地演示](#本地演示) · [完整部署](#快速开始)

## 确认后怎样继续

我是 Mago 联合创始人王泽栋。在这套开源工作台里，我参与实现了[人工确认后的流程续跑](https://github.com/cangyuyi/Mago-AIGC-Platform/commit/5a2f5463b1defa666fb64e97b66c5740ce7fd19f)。这里的交付物是脚本、分镜和提示词包，实际拍摄或视频生成由下游完成。

以口红测评为例，「在两种光线下看色差」和「记录一天的持妆效果」需要完全不同的素材。若创作者只拍了室内和窗边两段，简报阶段就该去掉持妆承诺。到脚本阶段，再核对两段之间有没有补涂。

**一次确认应该推进到下一处需要人判断的地方。** 早期实现把暂停当成结束，创作者回复后流程要从头启动。现在服务端保存当前进度，选定创意后直接走到简报复核。[回归测试](services/agent/tests/test_hitl_resume.py)用模拟输出检查暂停、继续与导出，也检查快速模式能否全程不中断。

多次确认会占用创作者时间。是否值得，要看[交接对照方案](docs/creator-example.md)里的首次交接通过率、退回镜头和中途放弃情况。

## 本地演示

准备 Node.js 20+、Make、Bash，以及 Corepack 或 pnpm 9.15.0。首次启动需要联网安装前端依赖。已有源码可直接在仓库根目录运行 `make demo`。首次使用先克隆仓库。

```bash
git clone https://github.com/cangyuyi/Mago-AIGC-Platform.git
cd Mago-AIGC-Platform
make demo
```

1. **输入选题**　打开[本地登录页](http://127.0.0.1:3000/login)（自定义端口以终端提示为准），选择「演示登录」，新建项目，输入「口红测评，第一视角，30 秒」。
2. **核对脚本**　选定方向后，在简报和脚本确认卡上检查拍摄条件与口播，点击「确认并继续」。
3. **交接分镜**　在分镜页生成提示词包，导出 Markdown 或 CSV。拍摄与视频生成在下游完成。

演示使用浏览器样例和本地存储，无需模型密钥、数据库或 Python。端口冲突时可用 `PORT=3100 make demo`，按 Ctrl+C 停止。真实服务端流程见[完整部署](#快速开始)。

更多内容　[平台实拍](#产品实拍) · [架构](#架构一览)

**部署提示**　需要保存待复核任务时，建议使用 PostgreSQL。可选的 Redis 检查点仍有依赖告警，详见[依赖说明](docs/dependencies.md#复核任务的持久化)。

<a name="-产品实拍"></a>

## 产品实拍

以下截图来自 [Mago 线上平台](https://mago.fridai.top/)（需登录），展示创意交付后的制作环境。免账号体验请用[本地演示](#本地演示)。本仓库负责上游脚本、分镜和提示词，浏览器演示的界面与线上平台有区别。

<table>
  <tr>
    <td width="50%"><img src="./screenshots/01-mago-chat-model-select.png" alt="多模型对话与 Agent 模式" /></td>
    <td width="50%"><img src="./screenshots/03-mago-canvas-workflow.png" alt="画布工作流编排" /></td>
  </tr>
  <tr>
    <td align="center"><sub>多模型对话 · Agent 模式选择</sub></td>
    <td align="center"><sub>可拖拽的画布工作流</sub></td>
  </tr>
  <tr>
    <td width="50%"><img src="./screenshots/04-mago-ecommerce-workstation.png" alt="AI 电商工作台" /></td>
    <td width="50%"><img src="./screenshots/02-mago-image-generation.png" alt="文生图 / 图生图" /></td>
  </tr>
  <tr>
    <td align="center"><sub>电商场景工作台（换装/套图/详情页/爆款复刻）</sub></td>
    <td align="center"><sub>图片生成与参数调优</sub></td>
  </tr>
  <tr>
    <td width="50%"><img src="./screenshots/05-mago-asset-library.png" alt="素材库" /></td>
    <td width="50%"><img src="./screenshots/06-mago-task-history.png" alt="任务历史" /></td>
  </tr>
  <tr>
    <td align="center"><sub>统一素材库</sub></td>
    <td align="center"><sub>任务历史与结果追溯</sub></td>
  </tr>
</table>

<a name="-核心价值"></a>

## 核心价值

从创意方向到按镜头导出，工作台分为六个环节。

1. **热点情报**：参考抖音、小红书、B 站和快手的热点线索，筛选备选主题
2. **灵感发散**：AI 生成 10 个差异化创意方向，评估创意可行性
3. **脚本创作**：8 个 Agent 协作（创意总监→钩子专家→编剧→分镜师→评审→合规→节奏优化→裁判），生成可供复核的短视频脚本
4. **角色&风格**：自定义角色人设+视觉风格，统一品牌调性
5. **提示词引擎**：为 12 个 AIGC 模型生成提示词（Midjourney/SDXL/DALL-E 3/Sora/Runway/Pika/可灵/即梦/Vidu/CogVideoX/海螺/通义万相）
6. **提示词包导出**：每个镜头的正向/负向提示词 + 可直接照抄的参数（宽高比、时长、seed、`--ar`/`--no` 语法），支持按镜头复制或整包导出 Markdown / CSV / JSON / 纯文本，使用前需按目标平台核对参数与权限

---

<a name="-架构一览"></a>

## 架构一览

```mermaid
flowchart TB
    U["创作者<br/>浏览器"] --> N["Nginx 反向代理<br/>:8080"]
    N -->|"/"| W["Next.js 工作台<br/>apps/web :3000"]
    N -->|"/api/"| G["Go API 网关<br/>Gin + GORM + JWT :8080"]
    N -->|"/api/agent/"| A["Python Agent 服务<br/>FastAPI + LangGraph :8000"]

    G --> PG[("PostgreSQL 16")]
    G --> RD[("Redis 7")]
    A --> PG
    A --> RD
    A --> MV[("Milvus 向量库")]
    A --> S3[("MinIO 对象存储")]
    A -.->|长任务| Q["ARQ Worker<br/>热点抓取 / 视频分析"]

    A --> LLM["LiteLLM 网关<br/>OpenAI / Anthropic / DeepSeek ..."]
    A --> OBS["可观测<br/>OTel + Langfuse"]
    G --> OBS
    OBS --> GRAF["Grafana / Prometheus / Loki / Tempo"]
```

三端分离：前端只与网关和 Agent 通信；网关负责认证与业务 CRUD；Agent 负责编排与推理。
长耗时任务（热点抓取、视频分析）通过 Redis/ARQ 交给独立的 `agent-worker`，不阻塞 API 请求。

---

<a name="-技术栈"></a>

## 技术栈

| 层 | 选型 |
|:---|:---|
| **前端** | Next.js 15.5.28 (App Router) + React 18 + TypeScript + TailwindCSS + shadcn/ui + React Flow + framer-motion + TanStack Query |
| **API网关** | Go 1.27 + Gin + GORM + JWT |
| **Agent服务** | Python 3.11 + FastAPI + LangGraph + LiteLLM（支持200+LLM） |
| **数据层** | PostgreSQL 16 + Redis 7 + Milvus向量库 + MinIO对象存储 |
| **可观测** | OpenTelemetry + Langfuse(LLM可观测) + Grafana + Prometheus + Loki + Tempo |
| **容器化** | Docker Compose（开发/小规模生产）；Kubernetes 迁移说明见部署文档 |

---

<a name="-快速开始"></a>

## 快速开始

### 前置要求

先试交互可直接使用[本地演示](#本地演示)。完整服务按组件准备以下依赖。

- **前端**　Node.js 20+，配合 Corepack 或 pnpm 9.15.0。
- **Agent 服务**　Python 3.11+，也可以让 uv 自动准备解释器。
- **API 网关**　Go 1.27+。
- **数据库与团队账号**　Docker Desktop 4.20+，完整栈请分配至少 8GB 内存。
- **参考视频**　下载或分析时需要近期版本的 FFmpeg。
- **模型接口**　可选 OpenAI、Anthropic 或 DeepSeek。没有密钥时，内置模板引擎仍能输出脚本与提示词包。

先体检，缺什么会逐条告诉你怎么补：

```bash
make doctor
```

### 四种启动方式

- **浏览器演示**　运行 `make demo`，用前端依赖体验脚本、分镜、提示词包与导出。数据保存在浏览器本地。
- **轻量栈**　先运行 `make docker-min` 和 `docker compose -f docker-compose.min.yml run --rm migrate`，再分别运行 `make dev-api`、`make dev-agent` 和 `make dev-web`。容器只启动 Postgres、Redis 和 MinIO，省约 4GB 内存，暂不支持热点趋势 RAG。
- **完整栈**　给 Docker 分配至少 8GB 内存后运行 `make docker-up`，打开 [公共入口](http://localhost:8080)，使用团队账号、数据持久化、热点抓取、向量检索和可观测面板。
- **完整栈与本地热重载**　准备 Docker、Go 和前端依赖。用 `bash scripts/setup.sh` 启动基础设施、安装三端依赖并执行迁移，然后分别运行 `make dev-web`、`make dev-api` 和 `make dev-agent`。

<a name="1-克隆初始化"></a>

### 1. 克隆与初始化
```bash
# 在仓库根目录执行，首次下载见上方「本地演示」

# 复制环境变量配置（已存在则不会覆盖）
make setup-env
# 编辑 .env，填入你的 OPENAI_API_KEY（没有 Key 也可以先试内置模板引擎）
```

### 2. 启动基础设施
```bash
# 启动数据库/缓存/对象存储/向量库/可观测栈
docker compose up -d postgres redis minio etcd milvus \
  otel-collector prometheus loki tempo grafana
# Langfuse 不再随 Compose 单容器启动；如需 LLM trace，请使用 Langfuse Cloud
# 或按官方多容器部署单独部署，并在 .env 中设置 LANGFUSE_ENABLED/HOST/KEY。

# 等待服务健康检查通过（约30秒）
docker compose ps
```

### 3. 安装依赖
```bash
# 安装前端依赖
./scripts/pnpm.sh install

# 安装Go依赖
cd services/api-gateway && go mod download && cd ../..

# 安装Python依赖
cd services/agent && uv sync && cd ../..
```

### 4. 启动应用服务
使用一键启动脚本：
```bash
chmod +x 🚀启动Mago.command
./🚀启动Mago.command
```

或分别启动四个终端：
```bash
# 终端1：Python Agent API服务 (端口8000)
cd services/agent && source .venv/bin/activate && uvicorn src.main:app --port 8000 --reload

# 终端2：Agent Worker（执行视频分析/热点抓取长任务）
cd services/agent && source .venv/bin/activate && arq src.worker.WorkerSettings

# 终端3：Go API网关（直连宿主机端口 8080）
cd services/api-gateway && go run ./cmd/server

# 终端4：Next.js前端（端口 3000）
cd apps/web && ../../scripts/pnpm.sh dev
```

### 离线演示模式
如果暂时没有 PostgreSQL/Redis/MinIO 或 LLM Key，可以仅启动前端并在 `apps/web/.env.local` 中设置：

```bash
NEXT_PUBLIC_DEMO_MODE=true
```

演示模式使用浏览器本地数据，覆盖登录、Dashboard、项目、选题、热点、爆款拆解、角色、知识库、提示词和 Agent 流式创作流程；不会伪装真实生产数据。接入完整后端时请改回 `false`，真实 API 错误会直接显示在页面上。

演示脚本只对当前前端进程启用演示模式，不会修改已有的环境配置。切回完整服务时，请用独立浏览器会话或先退出演示账号。

### 安全与数据源说明

- 生产环境请设置长度至少 32 个字符的随机 `JWT_SECRET`；`docker-compose.prod.yml` 会在未设置时拒绝启动。
- 生产 Compose 默认启用 Agent JWT 校验（`AGENT_AUTH_ENABLED=true`），Agent 只通过 Nginx 内部网络访问。
- 热点爬虫默认不返回样例数据；如需离线演示，显式设置 `CRAWL_USE_SAMPLE_DATA=true`，页面中的数据会标记为样例来源。抖音 Cookie 请通过 `DOUYIN_COOKIE` 注入，不要写入代码。

### 5. 开始使用
如果使用上面的四终端方式，直接打开前端 `http://localhost:3000`；如果使用 Docker Compose 启动 `web`、`api-gateway`、`agent` 和 `nginx`，统一通过 Nginx 公共入口 `http://localhost:8080` 访问。Compose 中的 Go API 和 Agent 只在容器网络内使用 `api-gateway:8080` 与 `agent:8000`，不会直接发布到宿主机。

开发环境的服务入口如下。

- **主应用（手动启动前端）**　http://localhost:3000 · 注册新账号
- **开发 Compose 公共入口（Nginx）**　http://localhost:8080 · 通过 Nginx 访问前端和 `/api/`
- **Grafana 监控**　http://localhost:3001 · admin / mago_grafana
- **Langfuse LLM 观测**　外部 Langfuse Cloud / 自行部署地址 · 需在 `.env` 配置后启用
- **MinIO 控制台**　http://localhost:9001 · mago / mago_secret123
- **Prometheus**　http://localhost:9090
- **Agent API 文档（手动启动 Agent 时）**　http://localhost:8000/docs · 仅开发调试；Compose 默认不对外暴露 Agent 端口

---

<a name="-项目结构"></a>

## 项目结构

```
Mago-AIGC-Platform/
├── apps/
│   └── web/                    # Next.js前端
│       └── src/app/            # 所有页面（登录/Dashboard/热点/脚本/角色/风格/提示词等）
├── services/
│   ├── api-gateway/            # Go API网关（认证/项目/CRUD）
│   │   ├── internal/           # handler/middleware/service/repository/model
│   │   └── migrations/         # 数据库迁移（含性能索引）
│   └── agent/                  # Python Agent服务（LangGraph编排）
│       └── src/
│           ├── agents/         # 所有Agent实现
│           │   ├── trend_analyzer/    # 热点分析
│           │   ├── topic_recommender/ # 选题推荐
│           │   ├── ideation/          # 创意发散
│           │   ├── script/            # 8个脚本创作Agent
│           │   ├── character/         # 角色设计
│           │   ├── style/             # 风格设计
│           │   └── prompt/            # 提示词生成
│           ├── core/            # LangGraph总流程图（21个节点端到端串联，含4个人工确认门）
│           ├── knowledge/       # 预置知识库（100钩子/32叙事结构/20CTA等共198条）
│           ├── observability/   # Langfuse + OpenTelemetry集成
│           ├── llm/             # LLM统一网关（LiteLLM接入200+模型）
│           └── crawlers/        # 多平台热点爬虫
├── packages/
│   ├── shared-types/           # 手写共享类型（当前未被前端 import，见其 README）
│   └── shared-protos/          # OpenAPI 契约（预留目录，规划见其 README）
├── deploy/
│   ├── nginx/                  # Nginx开发/生产配置
│   └── observability/          # OTel/Prometheus/Grafana/Loki/Tempo配置
├── scripts/
│   ├── backup/                 # 数据库备份/恢复脚本
│   ├── doctor.sh               # 只读环境体检（make doctor）
│   ├── demo.sh                 # 无 Docker 启动 Agent + 前端（make demo）
│   ├── pnpm.sh                 # 固定 pnpm 版本的包装脚本
│   └── seed-db.sh              # Demo数据初始化
├── docs/                       # 文档（部署/排错/安全/架构）
├── docker-compose.yml          # 完整栈（含可观测栈与 Milvus）
├── docker-compose.min.yml      # 轻量栈：只有 Postgres + Redis + MinIO
└── docker-compose.prod.yml     # 生产 overlay
```

---

<a name="-工作流模式"></a>

## 工作流模式

以下时间为原文档估算，实际耗时取决于模型和人工复核。

- **快速模式（quick）**　约 3 分钟，自动选择方案，适合初稿。
- **精细模式（detailed）**　约 10 分钟或更长，可在创意、简报、脚本和分镜四处确认与修改。
- **完整流程（full）**　从热点到提示词，可自定义角色风格。快速约 5 分钟，精细约 15 分钟。

---

<a name="-agent架构"></a>

## Agent架构

采用LangGraph状态机编排，共21个节点（含4个 `interrupt()` 人工确认门）：

```
START → 路由意图
  ↓
[热点研究→选题推荐]  (可选，用户问"有什么热点/没灵感"时触发)
  ↓
创意发散 → 🔍人工选创意（精细模式暂停）
  ↓
创意简报 → 🔍人工确认简报
  ↓
[角色设计?] → 风格设定  (角色可选，需要人设时启用)
  ↓
钩子设计 → 脚本撰写
  ↓
质量评估 → ❌不通过回环修改（最多2次）
  ↓
合规检查 → 节奏优化
  ↓
分镜生成 → 分镜质检 → 🔍人工确认分镜
  ↓
提示词生成 → 提示词QA → ❌失败重试1次
  ↓
导出打包 → END
```

支持断点续跑：关闭浏览器重新打开可以继续之前的任务。

### 真·流式输出

Agent 接口使用 `graph.astream(stream_mode=["updates","custom"])` 驱动工作流，不是等整张图跑完再一次性返回：

- **节点级增量**：每个节点产出的瞬间即通过 SSE 推送对应事件（`node` / `ideas` / `brief` / `script` / `storyboard` / `prompt` …），前端可实时显示进展。
- **Token 级流式**：节点通过 `get_stream_writer()` 推送 `chunk`，脚本等长文本边生成边显示，无需等待完整 JSON。
- **对客户端友好**：`meta→thinking→…→done` 事件协议不变，新增的 `node`/`chunk` 事件向后兼容，老客户端忽略即可。
- **续跑语义安全**：整个流程仍由 `interrupt()` + `Command(resume=...)` 驱动，流式与人工确认门可以同时工作；断点存储在可插拔 checkpointer 中（Postgres/Redis → SQLite → 进程内 MemorySaver，按配置降级）。

---

<a name="-可观测性"></a>

## 可观测性

接入完整企业级可观测体系：
- **LLM调用追踪**：Langfuse查看每次LLM调用的输入/输出/token/成本/延迟
- **全链路Trace**：OpenTelemetry串联前端→Nginx→Go→Python→LLM→数据库
- **指标监控**：Prometheus采集QPS/延迟/错误率/Token消耗/成本
- **日志聚合**：Loki统一收集所有服务日志
- **Grafana看板**：预置全局总览/API/Agent/LLM/数据库/业务6个看板
- **分级告警**：P0（电话）/P1（15分钟）/P2（1小时）/P3（工作日）

---

<a name="-安全措施"></a>

## 安全措施

- JWT认证 + 权限校验
- 分层限流（防暴力破解/防刷）
- 安全响应头 + CORS精细化配置
- 请求大小限制
- SQL注入防护（GORM参数化）
- 敏感信息全部走环境变量，无硬编码密钥
- Panic全局捕获，避免服务崩溃

---

<a name="-文档"></a>

## 文档

- [贡献指南](CONTRIBUTING.md) - 环境、make 目标、代码规范、如何加模型/加 Agent
- [更新日志](CHANGELOG.md) - 每个版本改了什么
- [安全策略](SECURITY.md) - 漏洞私密报告、已落地防护、已知限制、上线检查清单
- [开源发布清单](docs/opensource-release.md) - 当前可发布性结论与阻塞项
- [部署文档](docs/deployment.md) - 开发/生产部署、备份恢复、Kubernetes迁移说明
- [故障排查](docs/troubleshooting.md) - 常见问题解决
- [安全说明](docs/security.md) - 安全配置说明
- [架构文档](docs/architecture.md) - 系统架构说明
- [API设计](docs/api-design.md) - API接口规范
- [执行计划](docs/05-agent-platform-execution-plan.md) - 完整产品&技术规划

---

<a name="-代码统计"></a>

<a name="代码统计"></a>
<a name="-下一步"></a>
<a name="下一步"></a>

## 交付前检查

用同一份[口红测评简报](docs/creator-example.md)走完流程，可以从三个地方核对导出结果。

1. **时长**　四个镜头从第 0 秒接到第 30 秒，逐段检查时间码有无空档或重叠。
2. **连续性**　室内与窗边使用同一支口红、同一块试色区域。换光源时保留原有涂层，避免把补涂造成的变化算作色差。
3. **交接**　导出 Markdown 或 CSV，核对镜头编号、口播和画面提示词。视频制作需在下游工具完成，当前版本不自动推送至 Mago，详见[开源发布清单](docs/opensource-release.md)。

---

## License

本项目基于 [MIT 许可证](./LICENSE) 开源，可自由使用、修改与商用。

需要说明的是：MIT **只覆盖本仓库内的代码与文档**。[Mago 线上服务](https://mago.fridai.top/)的运行实例、用户数据、计费通道与品牌标识不在本仓库中，因此也不在授权范围内；
「Mago」名称与标识为商标性资产，MIT 不授予商标使用权。详见 [NOTICE](./NOTICE)。

> 若你计划把本项目用于你自己的商业产品，只需保留版权声明与许可证全文即可，
> 并使用你自己的产品名称与标识。

---

[作品集](https://github.com/cangyuyi) · [返回顶部](#project) · [CI](https://github.com/cangyuyi/Mago-AIGC-Platform/actions/workflows/ci.yml) · [依赖检查](https://github.com/cangyuyi/Mago-AIGC-Platform/actions/workflows/security.yml)
