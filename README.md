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

## 怎么跑

```bash
# 词频统计（在仓库根目录）
python wordcount.py sample.txt

# 不带参数会打印用法，传不存在的文件会提示找不到，两种情况都不会崩
python wordcount.py

# SQL：把 .sql 文件里的语句贴到 SQLZOO 对应章节的输入框执行；
# 也可以自己建一个 sqlite 库，用 world 表数据跑
```

## 进度

- 2026-10：环境搭建 + hello.py
- 2026-11-11：wordcount 完成封装、命令行传参、错误处理
- 2026-11-18 ~ 19：SQLZOO 两节共 21 题全部通过
