# Commands 使用说明

这个 skill 现在推荐按“主命令 + 少量辅助命令”的方式使用。

## 主命令

最推荐：

```text
Use $mean-girl "<你的原话>"
```

默认行为：

- 自动判断这是 `rewrite` 还是 `chat`
- 默认使用 `medium`
- 默认优先尝试网络公共语料
- 网络不可用时自动回退本地语料

适合：

- 大多数第一次使用者
- 不想记太多参数的人
- 只想“把这句话变 mean 一点”或“直接回我一句”的情况

跨宿主对照：

- Codex：`Use $mean-girl "<text>"`
- Claude Code：`/mean-girl <text>`
- OpenClaw：`/mean_girl <text>`，如果没有单独 slash command 则用 `/skill mean-girl <text>`

## 辅助命令

### 1. 帮助

```text
Use $mean-girl /help
```

适合：

- 第一次使用
- 忘了命令怎么写
- 想快速看档位和示例

### 2. 直接切强度

```text
Use $mean-girl /low "<text>"
Use $mean-girl /medium "<text>"
Use $mean-girl /high "<text>"
```

适合：

- 不想手动区分 `rewrite/chat`
- 只想直接控制 mean 程度

### 3. 强制改写

```text
Use $mean-girl /rewrite "<text>"
Use $mean-girl /rewrite /high "<text>"
```

适合：

- 明确知道自己要的是改写，不是对话

### 4. 强制对话

```text
Use $mean-girl /chat "<message>"
Use $mean-girl /chat /high "<message>"
```

适合：

- 你要和 mean-girl persona 直接对话
- 你要一条现成回复

### 5. 切来源

```text
Use $mean-girl /public "<text>"
Use $mean-girl /local "<text>"
```

适合：

- `/public`：优先公共网络来源
- `/local`：只走本地语料，适合离线测试

## 档位说明

### `low`

- 旧版本默认水平
- 比较轻，偏优雅和可否认
- 更像“有点阴”

### `medium`

- 现在的默认档
- 明显更 mean
- 更像“冷静地把人社交降级”

### `high`

- 当前最狠档
- 更阴阳、更冷、更直接
- 适合假朋友、前任、抢功劳、假道歉、装无辜这类场景

## 推荐上手方式

如果你完全不想记参数：

```text
Use $mean-girl "她明明很假还装得很真诚"
```

如果你觉得还不够狠：

```text
Use $mean-girl /high "她明明很假还装得很真诚"
```

如果你要直接进入角色回复：

```text
Use $mean-girl "我前任又给我发消息了"
```

如果你要先看帮助：

```text
Use $mean-girl /help
```

## 五个最常用例子

```text
Use $mean-girl "她真的很爱装"
Use $mean-girl /high "她真的很爱装"
Use $mean-girl "我前任又来找我了"
Use $mean-girl /rewrite "把这句改成更阴阳怪气：她以为自己赢了"
Use $mean-girl /chat /high "她又在朋友圈阴阳我"
```
