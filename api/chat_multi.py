# -*- coding: utf-8 -*-
"""
W4 · 多轮对话：让模型记住前面说过的话
============================================================
跟 W3（chat_once.py）的区别：
  W3：每次问一句，模型只看到这一句，问完就忘。
  W4：把整段对话历史一起发给模型，所以它记得你刚才说了什么。

核心就一个东西——messages 列表：
  [
    {"role": "system",    "content": "人设/规则"},   ← 开场定一次
    {"role": "user",      "content": "第一句"},       ← 你
    {"role": "assistant", "content": "第一次回答"},   ← 模型
    {"role": "user",      "content": "第二句"},       ← 你
    ...
  ]
每聊一轮，就把「你这句」和「模型答句」追加进去，下一轮整个发过去。

运行：python api/chat_multi.py
退出：输入 quit（或 q / exit）
"""

import os
import sys
import requests


# ============ 1. 固定配置 ==================================================
API_URL = "https://api.deepseek.com/chat/completions"
MODEL    = "deepseek-flash"
TIMEOUT  = 60

# system 消息 = 给模型定人设和规则。改这一句就能改变它的说话方式。
# 这就是「Prompt 工程」最入门的一环：换个说法，回答风格就变了。
SYSTEM_PROMPT = "你是一个耐心的编程老师，回答简洁，尽量用例子说明。"


# ============ 2. 读密钥（跟 W3 一样）=======================================
def get_api_key():
    key = os.environ.get("DEEPSEEK_API_KEY", "").strip()
    if not key:
        print("[错误] 没有找到 API Key。设置方法见 api/设置Key.md")
        return None
    return key


# ============ 3. 发请求：这次收的是整段 messages ============================
def chat(messages, api_key):
    """把完整对话历史发给模型，返回它的回答文本。"""
    headers = {
        "Authorization": "Bearer " + api_key,
        "Content-Type": "application/json",
    }
    payload = {
        "model": MODEL,
        "messages": messages,   # ← 关键：不再是单条，而是整段历史
        "stream": False,
    }

    try:
        resp = requests.post(API_URL, headers=headers, json=payload, timeout=TIMEOUT)
    except requests.exceptions.ConnectionError:
        return "[错误] 连不上网络。"
    except requests.exceptions.Timeout:
        return "[错误] 请求超时。"

    if resp.status_code == 401:
        return "[错误] 密钥无效（401）。"
    if resp.status_code == 402:
        return "[错误] 余额不足（402）。"
    if resp.status_code == 429:
        return "[错误] 请求太频繁（429）。"
    if resp.status_code != 200:
        return "[错误] HTTP %d：%s" % (resp.status_code, resp.text[:200])

    data = resp.json()
    return data["choices"][0]["message"]["content"]


# ============ 4. 主循环：一轮一轮地聊 ======================================
def main():
    key = get_api_key()
    if not key:
        sys.exit(1)

    # 对话历史从这里开始。第一条是 system（定人设），后面会不断往里加。
    messages = [{"role": "system", "content": SYSTEM_PROMPT}]

    print("=" * 50)
    print("多轮对话已启动。输入 quit 退出。")
    print("试这个：先说「我叫小明」，再问「我叫什么」——看它记不记得。")
    print("=" * 50)

    round_no = 0
    while True:
        user_text = input("\n你：").strip()
        if user_text.lower() in ("quit", "q", "exit"):
            print("再见。")
            break
        if not user_text:
            continue

        # ① 把「你这句」追加进历史
        messages.append({"role": "user", "content": user_text})
        round_no += 1

        print("思考中...")
        answer = chat(messages, key)

        # 出错时把刚加的那条撤掉，避免脏数据留在历史里影响下一轮
        if answer.startswith("[错误]"):
            messages.pop()
            print(answer)
            continue

        # ② 把「模型答句」也追加进历史 —— 这样下一轮它才记得
        messages.append({"role": "assistant", "content": answer})

        print("\n模型：\n" + answer)
        print("-" * 50)


if __name__ == "__main__":
    main()
