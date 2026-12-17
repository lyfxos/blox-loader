# RealKid Hub - Keyless Loader (cracked by Khang)

Keyless loader cho RealKid Hub (Blox Fruits). Nhập key bất kỳ vào ô là vào được hub.

## Cách dùng

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/lyfxos/blox-loader/main/loader.lua"))()
```

Mirror (nếu raw bị chặn):

```lua
loadstring(game:HttpGet("https://cdn.jsdelivr.net/gh/lyfxos/blox-loader@main/loader.lua"))()
```

## Tính năng

- Không cần key thật - ô key nhận bất kỳ nội dung nào, tự điền và tự bấm kiểm tra.
- Popup "CRACKED BY KHANG" + `discord.gg/VGbMGQbhUf` mỗi lần chạy.
- Banner hướng dẫn 2 ngôn ngữ (Việt / Anh) khi bảng nhập key hiện lên.
- Tự tải hub từ mirror GitHub (jsDelivr -> raw -> CDN gốc).
- Tương thích executor: fallback `hookfunc`, `PlayerGui` khi `CoreGui` bị chặn, fallback `getconnections`, key dự phòng khi thiếu `crypt.hash`.

## Executor hỗ trợ

Real, Solara, Delta, Xeno, Wave, Arceus... (executor có `hookfunction`/`hookfunc` và `loadstring`).

## Liên hệ

Discord: https://discord.gg/VGbMGQbhUf
