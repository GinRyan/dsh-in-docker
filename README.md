# Deepseek Harness · Windows 极简模式

> 🚀 在 Windows 上，用一条命令把 [DeepSeek Agent Harness (`@deepseek-ai/dsh`)](https://github.com/deepseek-ai/dsh) 跑起来。

这是 **Deepseek Harness（DSH）** —— DeepSeek 官方的 AI 编码智能体框架。本仓库提供一份 Docker 化的一键部署方案，让你在 Windows 上绕过复杂的 Node 环境配置、代理拦截、端口冲突等坑，直接进入 **极简模式**：拉镜像、起容器、开浏览器，三步完成。

## ✨ 极简模式亮点

- **Windows 友好**：无需手动安装 Node.js / npm / git，一切依赖装进容器
- **国内网络加速**：apt（清华 TUNA）与 npm（npmmirror）均已配置国内镜像源
- **一键持久化**：工作目录与 DSH 配置（`DSH_HOME`）挂载到宿主机，容器重启不丢数据
- **安全默认**：web 服务只映射到 Windows 本地回环（`127.0.0.1`），不暴露到局域网
- **开箱即用**：`docker-compose up` 一条命令启动

## 📦 架构

```
Windows 宿主机
    │  浏览器访问 http://localhost:3080
    ▼
3080 ──► 容器内 socat(3081) ──► 127.0.0.1:3080(dsh web)
```

- `dsh web` 默认只监听 `127.0.0.1:3080`，容器内用 `socat` 做端口转发，避免同端口冲突（EADDRINUSE）
- 数据落盘：本地 `./dsh-workspace`（agent 工作区）、`/root/.dsh-home`（配置与凭据）

## 🚀 快速开始

### 前提

- Windows 10/11，且已安装 [Docker Desktop](https://www.docker.com/products/docker-desktop/)
- 一个 [DeepSeek API Key](https://platform.deepseek.com/)（本地网关/代理场景可改用自定义 `BASE_URL`）

### 1. 启动

```bash
git clone https://github.com/<your-repo>/dsh-in-docker.git
cd dsh-in-docker
docker-compose up -d --build
```

### 2. 打开

浏览器访问：<http://localhost:3080>

第一次进入时，在 web 界面填入你的 `DEEPSEEK_API_KEY` 即可开始对话 / 编码任务。

### 3. 停止

```bash
docker-compose down
```

## 🔧 配置说明

| 配置项 | 说明 |
| --- | --- |
| `DEEPSEEK_API_KEY` | 在 `docker-compose.yml` 中取消注释并填入，或运行时在界面配置 |
| `DEEPSEEK_BASE_URL` | 走本地网关/代理时放开，指向 `http://host.docker.internal:8000/v1` |
| `./dsh-workspace` | 挂载为容器内 `/root`，agent 生成的所有文件都落在这里 |
| `DSH_HOME` | dsh 配置、profiles、凭据目录，随 /root 挂载而持久化 |

> 通过环境变量注入 API Key 的示例（未使用会提示错误而非静默注入空值）：
> ```yaml
> environment:
>   - DEEPSEEK_API_KEY=${DEEPSEEK_API_KEY}
> ```

## 🛠 进阶

- **更换镜像源**：`Dockerfile` 开头可替换 TUNA 为阿里云 / 中科大 / 网易源
- **离线/内网部署**：构建缓存由 BuildKit cache mount 复用，重复构建不再重复下载 apt/npm 包
- **无 BuildKit**：老 Docker 引擎删掉 `# syntax=` 行与两个 `--mount=` 参数即可

## 📄 文件结构

```
dsh-in-docker/
├── Dockerfile          # 依赖安装 + 镜像源加速 + socat 端口转发
├── docker-compose.yml  # 端口/挂载/环境变量编排
└── dsh-workspace/      # （首次启动后生成）agent 工作目录
```

## 🤝 贡献

欢迎提 issue / PR，改进 Windows 上的 DSH 体验。