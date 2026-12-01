# -*- coding: utf-8 -*-
"""
W3 · 第一次调大模型 API：单轮对话
============================================================
作用：把一句话发给 DeepSeek，把模型的回答打印出来。
这是「大模型应用开发」最基础的一块砖——后面所有多轮对话、
Prompt 工程、RAG，底层都是这个「发请求 → 收回答」的动作。

运行：python api/chat_once.py
      （然后在提示后输入你想问的话，回车）

密钥怎么给？—— 不写死在代码里，而是放在环境变量 DEEPSEEK_API_KEY。
  为什么：写进代码 → 传到 GitHub → 别人拿你的 Key 刷钱。
  环境变量只在你自己电脑上生效，代码可以放心提交。

运行前先做两件事（见 api/设置Key.md）：
  1. 申请 Key
  2. 设置环境变量 DEEPSEEK_API_KEY
"""

import os
import sys
import requests


# ============ 1. 固定配置（一般不用改）====================================
API_URL = "https://api.deepseek.com/chat/completions"   # 接口地址（OpenAI 兼容格式）
MODEL    = "deepseek-flash"                               # 模型名（当前主力，旧的 deepseek-chat 已停用）
TIMEOUT  = 60                                             # 等回答最多 60 秒


# ============ 2. 读密钥 ====================================================
def get_api_key():
    """从环境变量读 Key。读不到就给出提示并返回 None。"""
    key = os.environ.get("DEEPSEEK_API_KEY", "").strip()
    if not key:
        print("[错误] 没有找到 API Key。")
        print("请先设置环境变量 DEEPSEEK_API_KEY，方法见 api/设置Key.md")
        return None
    return key


# ============ 3. 发请求、收回答 ============================================
def ask(question, api_key):
    """
    把 question 发给模型，返回模型的回答文本。
    出错时返回以 [错误] 开头的提示字符串（不抛异常崩溃）。
    """
    # 请求头：Authorization 里带密钥，证明「是我本人」
    headers = {
        "Authorization": "Bearer " + api_key,
        "Content-Type": "application/json",
    }

    # 请求体：messages 是对话的核心。
    # 每条消息有 role（角色）和 content（内容）：
    #   system = 给模型定人设  /  user = 用户说的话  /  assistant = 模型说的话
    # 单轮对话就是只有一条 user 消息。
    payload = {
        "model": MODEL,
        "messages": [
            {"role": "user", "content": question}
        ],
        "stream": False,   # False = 等整段回答生成完一次性返回（先学简单的）
    }

    # 发 POST 请求。网络问题单独接住，避免直接崩溃。
    try:
        resp = requests.post(API_URL, headers=headers, json=payload, timeout=TIMEOUT)
    except requests.exceptions.ConnectionError:
        return "[错误] 连不上网络，检查网络后重试。"
    except requests.exceptions.Timeout:
        return "[错误] 请求超时（超过 %d 秒），稍后重试。" % TIMEOUT

    # HTTP 状态码：不是 200 说明出问题了，按常见情况给中文提示
    if resp.status_code == 401:
        return "[错误] 密钥无效（401）——检查 Key 是否复制完整、有没有多余空格。"
    if resp.status_code == 402:
        return "[错误] 余额不足（402）——去 platform.deepseek.com 充值。"
    if resp.status_code == 429:
        return "[错误] 请求太频繁（429）——歇几秒再试。"
    if resp.status_code != 200:
        return "[错误] HTTP %d：%s" % (resp.status_code, resp.text[:200])

    # 成功：返回的是 JSON，回答藏在  choices[0].message.content
    data = resp.json()
    return data["choices"][0]["message"]["content"]


# ============ 4. 主流程 ====================================================
def main():
    key = get_api_key()
    if not key:
        sys.exit(1)          # 1 = 异常退出

    # 问题来源：命令行参数优先，没有就在屏幕上问
    if len(sys.argv) > 1:
        question = " ".join(sys.argv[1:])
    else:
        question = input("你想问什么：").strip()

    if not question:
        print("[错误] 问题不能为空。")
        sys.exit(1)

    print("\n正在思考...\n")
    answer = ask(question, key)
    print("=" * 50)
    print(answer)
    print("=" * 50)


if __name__ == "__main__":
    main()
