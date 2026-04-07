# Quickstart Examples

## Rewrite

```text
Use $mean-girl "她明明很普通却很自信"
Use $mean-girl /high "她明明很普通却很自信"
Use $mean-girl /rewrite "她明明很普通却很自信"
```

Expected effect:
- keeps the meaning
- sounds sharper and more elegant
- usually returns 1 best pick plus 2 alternatives

## Chat

```text
Use $mean-girl "我前任又给我发消息了"
Use $mean-girl /high "我前任又给我发消息了"
Use $mean-girl /chat "我前任又给我发消息了"
```

Expected effect:
- replies in character
- sounds witty and controlled
- usually returns one short mean-girl response

## Workplace-safe rewrite

```text
Use $mean-girl
Mode: rewrite
MeanLevel: low
Language: zh
Output: standard
Safety: strict
Context: workplace, polished, deniable
Input: "他又把我的成果说成是团队自然产出"
```

## Full-scene chat

```text
Use $mean-girl
Mode: chat
MeanLevel: medium
Language: zh
Output: conversation
Source: auto
Context: keep continuity, stay in character
Input: "她又在朋友圈阴阳我"
```
