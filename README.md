# RealKid Hub - Keyless Bypass Loader (cracked by Khang)

Loader bypass key system thuc su cho RealKid Hub v5 (Blox Fruits): khong dung
key free, nhap bat ky key nao vao panel cung vao duoc hub.

## Cach dung

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/lyfxos/blox-loader/main/loader.lua"))()
```

Mirror (neu raw bi chan):

```lua
loadstring(game:HttpGet("https://cdn.jsdelivr.net/gh/lyfxos/blox-loader@main/loader.lua"))()
```

Lan dau: nhap bat ky key nao vao panel roi bam KIEM TRA -> vao hub.
Cac lan execute sau: hub mo thang, khong hien panel.

## Tinh nang

- Bypass truc tiep ham xac thuc trong bo nho (`TrauHubKeySystem` -> auth state closure), khong phu thuoc key free hay server key.
- Luu dang nhap: sau lan vao hub dau tien, key silent duoc ghi vao `getgenv().Key` + `RealKidSaveKey.txt` (va ghi de lai trong luc hub on dinh) nen execute lai khong con panel.
- Chuyen server / teleport: dang ky `queue_on_teleport` de tu dong seed key va chay lai loader tren server moi; neu panel van hien thi thi watcher tu patch va tu dong submit key qua callback Lua that (khong dung `firesignal` vi la no-op tren Real).
- Khong dung `hookfunction` / `hookmetamethod` vao network.
- Tu dong tra ve trang thai `AUTHORIZED` kem `precheck` va `unlock` cho bat ky key nao ban nhap.
- Popup "CRACKED BY KHANG" (460×148, dark-glass card, gradient rim, K badge, countdown bar, sheen sweep) + `discord.gg/VGbMGQbhUf` moi lan chay.
- Anh menu: doi logo Topbar + nut noi (FAB) cua RealKid Hub sang wallpaper anime den trang (JPEG nhung san trong loader -> ghi `RealKidMenuImage.jpg` -> `getcustomasset`). Override truoc khi chay bang `getgenv().RealKidMenuImage = "rbxassetid://<id>"` neu muon anh khac.
- Panel key: skin lai panel theo phong cach dark-glass (gradient rim cyan->violet->pink, nut gradient), doi placeholder thanh "Nhập bất cứ gì...", them the huong dan song ngu dep mat "Nhập bất cứ gì để đăng nhập / Type anything in the box to log in" (panel tu noi 320->396 de chua the).
- Loader phu (Hop, KaiTunV4, kaitunlevi, kaitundungeon, anhdomixi) cung co popup + hint popup + bypass panel tuong tu.
- Tuong thich executor ho tro `getgenv`, `loadstring`, `game:HttpGet`, `getconnections`, `debug.getupvalues`, `queue_on_teleport`, `writefile`, `getcustomasset`: Real, Wave, Delta, Solara, Xeno...

## Lien he

Discord: https://discord.gg/VGbMGQbhUf
## Universal sibling shim (keyless)

`lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/lyfxos/blox-loader/main/universal.lua"))()
`

Mirror: `https://cdn.jsdelivr.net/gh/lyfxos/blox-loader@main/universal.lua`

One shim for the whole RealKid family (BloxFruits, Egg, Hop, kaitunv4, kaitunlevi, kaitundungeon, anhdomixi).
Runs main by default; switch with `getgenv().__rk21.run("hop")` or chain `__rk21_auto = {"main","kaitundungeon"}`.
Precheck is picked per scriptId, so dungeon/kaitun/hop get their own gate payload. `__rk21.off()` restores every hook.
## Loaders - main and sub are split

**Main loader** - BloxFruits only, config screen, then run:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/lyfxos/blox-loader/main/main.lua"))()
```

**Sub loader** - pick a sibling (Kaitun Dungeon, KaiTun V4, Kaitun Leviathan, Kaitun Max, RealKid Hop, Egg, Halloween, Anh Do Mixi):

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/lyfxos/blox-loader/main/sub.lua"))()
```

Builds with loader config open a config screen (toggles, dropdowns, numbers, string lists, no key field - keyless) and `LƯU & CHẠY` writes them into `getgenv()` then runs that build keyless. Main (BloxFruits) and builds without loader config (Kaitun Max, RealKid Hop, Egg, Halloween, Anh Do Mixi) launch straight. Both loaders share `cfg.lua` (config screen) and `universal.lua` (keyless shim). Mirrors: `cdn.jsdelivr.net/gh/lyfxos/blox-loader@main/...` (may lag the cache), `raw.githack.com/lyfxos/blox-loader/main/...`.