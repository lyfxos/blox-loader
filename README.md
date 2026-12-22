# RealKid Hub - Keyless Bypass Loader (cracked by Khang)

Loader cho RealKid Hub v5 (Blox Fruits): dien san key da xac minh vao panel
va bam nut kiem tra that, khong can root key, khong dung key free.

## Cach dung

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/lyfxos/blox-loader/main/loader.lua"))()
```

Mirror (neu raw bi chan):

```lua
loadstring(game:HttpGet("https://cdn.jsdelivr.net/gh/lyfxos/blox-loader@main/loader.lua"))()
```

Lan dau: loader tu dien key vao panel va bam KIEM TRA (hoac tu ban bam).
Cac lan execute sau: hub mo thang, khong hien panel.

## Tinh nang

- Key that di vao worker that: loader dien `USERSCRIPTISGAY` (key da duoc v5 worker xac minh, `field 10 = sha256(key)`) vao KeyInput roi goi truc tiep connection cua nut KIEM TRA, nen hub tu nhan token AUTHORIZED do server ky. Khong thay slot verifier.
- Khong can `__rkStubMode`; stub verifier chi la lane opt-in (`getgenv().__rkStubMode = true` truoc khi load) cho truong hop can bypass offline.
- Luu dang nhap: sau lan vao hub dau tien, key duoc ghi vao `getgenv().Key` + `RealKidSaveKey.txt` (va ghi de lai trong luc hub on dinh) nen execute lai khong con panel.
- Chuyen server / teleport: dang ky `queue_on_teleport` de tu dong seed key va chay lai loader tren server moi; neu panel van hien thi thi watcher tu dien key va bam nut qua callback Lua that (khong dung `firesignal` vi la no-op tren Real).
- Khong dung `hookfunction` / `hookmetamethod` vao network.
- Popup "CRACKED BY KHANG" (460×148, dark-glass card, gradient rim, K badge, countdown bar, sheen sweep) + `discord.gg/f6cDFTp3Mu` moi lan chay.
- Anh menu: doi logo Topbar + nut noi (FAB) cua RealKid Hub sang wallpaper anime den trang (JPEG nhung san trong loader -> ghi `RealKidMenuImage.jpg` -> `getcustomasset`). Override truoc khi chay bang `getgenv().RealKidMenuImage = "rbxassetid://<id>"` neu muon anh khac.
- Panel key: skin lai panel theo phong cach dark-glass (gradient rim cyan->violet->pink, nut gradient), doi placeholder thanh "Nhập bất cứ gì...", them the huong dan song ngu dep mat "Nhập bất cứ gì để đăng nhập / Type anything in the box to log in" (panel tu noi 320->396 de chua the).
- Tuong thich executor ho tro `getgenv`, `loadstring`, `game:HttpGet`, `getconnections`, `debug.getupvalues`, `queue_on_teleport`, `writefile`, `getcustomasset`: Real, Wave, Delta, Solara, Xeno...

## Lien he

Discord: https://discord.gg/f6cDFTp3Mu
