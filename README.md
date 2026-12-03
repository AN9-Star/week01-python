# week01-python

Python 与 SQL 的练习仓库。每个文件都是自己一行一行敲出来的，附「这题在考什么」，方便回头复习。

## 目录

| 文件 | 内容 |
|---|---|
| `hello.py` | 环境验证，第一个跑通的程序 |
| `wordcount.py` | 词频统计工具：读文件 → 清洗 → 字典计数 → 排序取前 10。支持命令行传文件名，参数缺失和文件不存在都会给提示 |
| `sample.txt` | wordcount 的测试文本 |
| `sql/01-select-world.sql` | SQLZOO「SELECT from WORLD」：WHERE / LIKE 三种通配 / OR 与 AND / ROUND 正负位数 / LENGTH / LEFT / NOT LIKE |
| `sql/02-aggregate.sql` | SQLZOO「SUM and COUNT」：SUM / COUNT / AVG / DISTINCT / IN / GROUP BY / HAVING |
| `sql/03-join.sql` | SQLZOO「The JOIN operation」全节 12 题：两表/三表/四表连接、OR 双条件连接、JOIN + 筛选，附中文版表结构对照和踩坑清单 |
| `api/chat_once.py` | 单轮对话：调用 DeepSeek API（OpenAI 兼容格式）。Key 从环境变量读取，不写死在代码里；无 Key / Key 错误 / 余额不足 / 网络异常都有中文提示 |
| `api/chat_multi.py` | 多轮对话：用 `messages` 列表累积对话历史，模型能记住前面说过的话；带 system 人设（可改一行换风格），出错自动回滚历史 |
| `api/设置Key.md` | DeepSeek API Key 申请、充值、环境变量设置的完整步骤 |

## 怎么跑

```bash
# 词频统计（在仓库根目录）
python wordcount.py sample.txt

# 不带参数会打印用法，传不存在的文件会提示找不到，两种情况都不会崩
python wordcount.py

# SQL：把 .sql 文件里的语句贴到 SQLZOO 对应章节的输入框执行；
# 也可以自己建一个 sqlite 库，用 world 表数据跑

# 大模型对话（先按 api/设置Key.md 申请 Key 并设置环境变量）
cd api
python chat_once.py    # 单轮：输入一句话，回答一次
python chat_multi.py   # 多轮：连续对话，模型记得上下文；输入 quit 退出
```

## 进度

- 2026-10：环境搭建 + hello.py
- 2026-11-11：wordcount 完成封装、命令行传参、错误处理
- 2026-11-18 ~ 19：SQLZOO 两节共 21 题全部通过
- 2026-11-21：第一个自己写出的 JOIN（goal + team）
- 2026-12-01：调通第一个大模型 API（DeepSeek，单轮）；多轮对话脚本（messages 历史累积）；JOIN 全节 Q4–Q12 完成
- 2026-12-03：仓库收口，README 补全

## 效果截图

词频统计工具运行：

![词频统计](images/1-wordcount.png)

不带参数时给用法提示而不是崩溃（早失败原则）：

![错误处理](images/2-usage.png)

单轮对话：Python 调用 DeepSeek API：

![单轮对话](images/3-chat_once.png)

多轮对话：模型记得前面说过的话：

![多轮记忆](images/4-chat_multi.png)

提交历史：

![提交历史](images/5-commits.png)

## 学到的核心概念

- **函数封装**：把逻辑包进函数，配 `sys.argv` 做成命令行工具
- **错误处理**：早失败原则 —— 参数不对、文件不存在，一开始就提示并退出，不让他跑到一半崩
- **SQL 三大件**：WHERE（筛选行）→ GROUP BY（分组）→ HAVING（筛选组），执行顺序决定你能在哪一步放条件
- **JOIN**：`表A JOIN 表B ON 凭什么对`；一张表里的短码（如 `goal.team`）要连另一张表才能换出全称
- **大模型 API**：本质就是一个 HTTP 请求，把 `messages` 列表发过去；多轮对话 = 把整段历史每次都发一遍
