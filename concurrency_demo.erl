%% 并发演示 Demo for Erlang
%% 展示 Erlang 的轻量级进程和消息传递

-module(concurrency_demo).
-export([start/0, worker/1]).

start() ->
    io:format("=== Erlang Concurrency Demo ===~n", []),

    %% 启动多个工作者进程
    Worker1 = spawn(?MODULE, worker, [worker1]),
    Worker2 = spawn(?MODULE, worker, [worker2]),
    Worker3 = spawn(?MODULE, worker, [worker3]),

    %% 向工作者发送消息
    Worker1 ! {work, "Task A"},
    Worker2 ! {work, "Task B"},
    Worker3 ! {work, "Task C"},

    %% 等待一下让消息被处理
    timer:sleep(500),

    %% 发送停止消息
    Worker1 ! stop,
    Worker2 ! stop,
    Worker3 ! stop,

    io:format("=== Demo Complete ===~n", []),

    ok.

%% 工作者进程 - 处理任务
worker(Name) ->
    receive
        {work, Task} ->
            io:format("~p received: ~s~n", [Name, Task]),
            worker(Name);  %% 尾递归，保持进程运行
        stop ->
            io:format("~p stopped~n", [Name]),
            ok
    end.
