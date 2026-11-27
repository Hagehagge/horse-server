# Render (Web Service / Docker) 用: Unity 2017.4 Linux ヘッドレス専用サーバー
# リポジトリ直下に Linux ビルド一式を Server/ として置く:
#   Server/Server.x86_64, Server/Server_Data/ ...
FROM ubuntu:20.04
ENV DEBIAN_FRONTEND=noninteractive

# Unity 2017.4 の Linux プレイヤーが要求しがちなライブラリ
RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates libgl1 libglu1-mesa libxcursor1 libxrandr2 libxi6 \
      libasound2 libpulse0 libgconf-2-4 \
    && rm -rf /var/lib/apt/lists/*

RUN useradd -m -u 1000 appuser
WORKDIR /app
COPY --chown=appuser:appuser Server/ /app/
RUN chmod +x /app/Server.x86_64
USER appuser

# Render は PORT 環境変数を注入する（未設定時のフォールバックとして 10000 を使用）
ENV PORT=10000
EXPOSE 10000

# -dedicatedserver : Matchmaker を DedicatedMatchmaker にし、StartServer() で起動
# -port            : Render の $PORT に合わせてリッスンポートを指定
CMD ["/bin/sh", "-c", "exec /app/Server.x86_64 -batchmode -nographics -dedicatedserver -port \"${PORT:-10000}\" -logFile -"]
