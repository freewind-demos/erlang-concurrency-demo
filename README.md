# Erlang 并发演示 Demo

展示 Erlang 的轻量级进程和消息传递机制。

## 源代码

### concurrency_demo.erl

```erlang
-module(concurrency_demo).
-export([start/0, worker/1, supervisor/0]).

start() ->
    io:format("=== Erlang 并发演示 ===~n"),

    %% 启动监督者进程
    SupervisorPid = spawn(?MODULE, supervisor, []),

    %% 启动多个工作者进程
    Worker1 = spawn(?MODULE, worker, [worker1]),
    Worker2 = spawn(?MODULE, worker, [worker2]),
    Worker3 = spawn(?MODULE, worker, [worker3]),

    %% 向工作者发送消息
    Worker1 ! {work, "任务 A"},
    Worker2 ! {work, "任务 B"},
    Worker3 ! {work, "任务 C"},

    timer:sleep(500),

    Worker1 ! stop,
    Worker2 ! stop,
    Worker3 ! stop,

    io:format("=== 演示完成 ===~n"),

    ok.

worker(Name) ->
    receive
        {work, Task} ->
            io:format("~p 收到任务: ~s~n", [Name, Task]),
            worker(Name);
        stop ->
            io:format("~p 停止~n", [Name]),
            ok
    end.

supervisor() ->
    receive
        {register, Pid, Name} ->
            io:format("监督者注册: ~p (~p)~n", [Name, Pid]),
            supervisor();
        {'EXIT', Pid, Reason} ->
            io:format("监督者: 进程 ~p 崩溃，原因是: ~p~n", [Pid, Reason]),
            supervisor()
    end.
```

## 核心概念

### 1. 进程 (Process)
Erlang 的进程是非常轻量级的，每个进程只有几百字节的内存开销：
- `spawn(Module, Function, Args)` - 创建新进程
- 每个进程有独立的内存空间，通过消息传递通信

### 2. 消息传递
使用 `!` 操作符发送消息：
- `Pid ! Message` - 向进程发送消息
- `receive` - 接收消息，带模式匹配

### 3. 尾递归
Erlang 进程通过尾递归保持运行，不会耗尽栈空间：
- `worker(Name) -> receive ... worker(Name) end` 是尾递归

## 运行方法

```bash
erl -compile concurrency_demo
erl -noshell -s concurrency_demo start -s init stop
```

## 预期输出

```
=== Erlang 并发演示 ===
worker1 收到任务: 任务 A
worker2 收到任务: 任务 B
worker3 收到任务: 任务 C
worker1 停止
worker2 停止
worker3 停止
=== 演示完成 ===
```

## 扩展学习

Erlang 的并发模型是其最强大的特性之一：
- **OTP (Open Telecom Platform)** - 提供成熟的服务器框架
- **Supervisor Tree** - 监督树实现容错
- **Link/Monitor** - 进程间监控机制
