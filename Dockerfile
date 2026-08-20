# syntax=docker/dockerfile:1.4   # 启用 BuildKit cache mount；如果用的是老引擎，去掉这行和下面两个 --mount= 即可
FROM node:22-bookworm-slim

# 1) apt 换开源镜像站加速（默认清华 TUNA）
#    可替换：mirrors.aliyun.com / mirrors.ustc.edu.cn / mirrors.163.com（三个都镜像了 debian-security）
RUN sed -i 's|deb.debian.org|mirrors.tuna.tsinghua.edu.cn|g; s|security.debian.org|mirrors.tuna.tsinghua.edu.cn|g' \
      /etc/apt/sources.list.d/debian.sources \
    || sed -i 's|deb.debian.org|mirrors.tuna.tsinghua.edu.cn|g; s|security.debian.org|mirrors.tuna.tsinghua.edu.cn|g' /etc/apt/sources.list

# 2) 安装 socat/git 走镜像源；cache mount 让 apt 缓存跨构建复用，重复构建不再重新下载
RUN --mount=type=cache,target=/var/cache/apt \
    --mount=type=cache,target=/var/lib/apt \
    apt-get update \
    && apt-get install -y --no-install-recommends socat git

# 3) npm 也换 npmmirror 镜像（国内装 @deepseek-ai/dsh 会快很多；不需要可删这一行）
RUN npm config set registry https://registry.npmmirror.com \
    && npm install -g @deepseek-ai/dsh

ENV DSH_HOME=/workspace/.dsh-home
WORKDIR /workspace
# socat 监听 0.0.0.0:3081（不能抢 3080：dsh 只在 127.0.0.1:3080 上监听，同端口会 EADDRINUSE）
EXPOSE 3081
CMD ["sh", "-c", "socat TCP-LISTEN:3081,fork,reuseaddr TCP:127.0.0.1:3080 & exec dsh web"]