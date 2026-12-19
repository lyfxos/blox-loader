# RealKid Hub - Keyless Loader (cracked by Khang)

Loader không cần key thật cho RealKid Hub v5 (Blox Fruits).

## Cách dùng

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/lyfxos/blox-loader/main/loader.lua"))()
```

Mirror (nếu raw bị chặn):

```lua
loadstring(game:HttpGet("https://cdn.jsdelivr.net/gh/lyfxos/blox-loader@main/loader.lua"))()
```

## Tính năng

- Zero hook: đặt sẵn key dùng được vào `env.Key` + `RealKidSaveKey.txt` rồi chạy chuỗi `main.lua` chính thức của hub (v5 không hợp với hook `loadstring`/`__namecall`).
- Nếu panel nhập key vẫn hiện: tự điền key và bấm kiểm tra qua `firesignal` / `getconnections`.
- Popup "CRACKED BY KHANG" + `discord.gg/VGbMGQbhUf` mỗi lần chạy.
- Tải hub từ raw GitHub, fallback jsDelivr.
- Hợp với executor có `getgenv`, `loadstring`, `game:HttpGet`, `firesignal`/`getconnections`: Real, Solara, Delta, Xeno, Wave, Arceus...

## Liên hệ

Discord: https://discord.gg/VGbMGQbhUf
