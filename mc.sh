#!/bin/bash

SESSION_NAME="mc"
JAVA_CMD="java -Xmx4G -Xms4G -jar youer.jar --nogui"

if ! command -v screen &> /dev/null; then
    echo "[错误] 未检测到 screen，请先安装: sudo apt install screen 或 sudo yum install screen"
    exit 1
fi

start_server() {
    if screen -list | grep -q "$SESSION_NAME"; then
        echo "[提示] 窗口 [$SESSION_NAME] 已在运行！使用 '$0 attach' 进入后台。"
        return
    fi
    echo "[信息] 正在启动 [$SESSION_NAME] 服务端..."
    screen -dmS "$SESSION_NAME" $JAVA_CMD
    echo "[成功] 启动成功！输入 '$0 attach' 进入控制台。"
}

stop_server() {
    if ! screen -list | grep -q "$SESSION_NAME"; then
        echo "[提示] 窗口 [$SESSION_NAME] 未在运行。"
        return
    fi
    echo "[信息] 正在安全停止 [$SESSION_NAME]..."
    screen -S "$SESSION_NAME" -X stuff "stop$(printf '\r')"

    while screen -list | grep -q "$SESSION_NAME"; do
        sleep 2
    done
}

attach_server() {
    if ! screen -list | grep -q "$SESSION_NAME"; then
        echo "[错误] 窗口 [$SESSION_NAME] 未在运行，请先启动。"
        return
    fi
    screen -r "$SESSION_NAME"
}

case "$1" in
    start)   start_server ;;
    stop)    stop_server ;;
    restart) stop_server; sleep 5; start_server ;;
    attach)  attach_server ;;
    *)
        echo "用法: $0 {start|stop|restart|attach}"
        echo "  start   - 后台启动 [$SESSION_NAME] 服务端"
        echo "  stop    - 安全停止 [$SESSION_NAME] 服务端"
        echo "  restart - 重启 [$SESSION_NAME] 服务端"
        echo "  attach  - 进入 [$SESSION_NAME] 后台控制台"
        ;;
esac
