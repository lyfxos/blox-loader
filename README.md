# RealKid Hub - Keyless Bypass Loader (cracked by Khang)

Loader cho RealKid Hub v5 (Blox Fruits): vá bước mạng H[26] trong bảng auth của
hub, giữ nguyên H[49]/H[48]/H[25]/H[47]. Không cần root key, không key cứng.

## Cach dung

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/lyfxos/blox-loader/main/loader.lua"))()
```

Mirror (neu raw bi chan):

```lua
loadstring(game:HttpGet("https://cdn.jsdelivr.net/gh/lyfxos/blox-loader@main/loader.lua"))()
```

Lan dau: panel hien, nhap bat ky key gi roi bam KIEM TRA (hoac de watcher tu
submit). Cac lan execute sau: hub mo thang, khong hien panel.

## Tinh nang

- Vá duy nhất H[26] (network runner) theo call shape `(fn, timeout, cb)`:
  H[26] that chay voi `fn` duoc thay bang stub tra `true, "AUTHORIZED", payload`,
  nen H[26] that tra ve dung tuple `(true, true, "AUTHORIZED", payload)` ma H[49]
  doc; H[49], H[48], H[25], H[47] va moi slot khac khong bi dung toi. Guard
  upvalue: chi wrap khi H[26] la closure 35-upvalue (stock 29-upvalue duoc giu nguyen).
- Token v5 mint cuc bo: field 10 = sha256(key da nhap), field 11 = AUTHORIZED,
  block chu ky 256 byte; khong goi worker, khong mang, khong key nao duoc nhung.
- Luu dang nhap: `getgenv().Key` + `RealKidSaveKey.txt` giu dung key nguoi dung
  nhap; truoc khi nhap thi rong, loader khong tu bia key.
- Chuyen server / teleport: dang ky `queue_on_teleport` de tu dong seed key va
  chay lai loader tren server moi; panel van hien thi thi watcher tu submit qua
  callback Lua that (khong dung `firesignal` vi la no-op tren Real).
- Khong dung `hookfunction` / `hookmetamethod` vao network.
- Popup "CRACKED BY KHANG" (460x148, dark-glass card, gradient rim, K badge,
  countdown bar, sheen sweep) + `discord.gg/f6cDFTp3Mu` moi lan chay.
- Anh menu: doi logo Topbar + nut noi (FAB) cua RealKid Hub sang wallpaper anime
  den trang (JPEG nhung san trong loader -> ghi `RealKidMenuImage.jpg` ->
  `getcustomasset`). Override truoc khi chay bang
  `getgenv().RealKidMenuImage = "rbxassetid://<id>"` neu muon anh khac.
- Panel key: skin lai panel theo phong cach dark-glass (gradient rim
  cyan->violet->pink, nut gradient), placeholder "Nhap bat cu gi...", the huong
  dan song ngu "Nhap bat cu gi de dang nhap / Type anything in the box to log in"
  (panel tu noi 320->396 de chua the).
- Tuong thich executor ho tro `getgenv`, `loadstring`, `game:HttpGet`,
  `getconnections`, `debug.getupvalues`, `queue_on_teleport`, `writefile`,
  `getcustomasset`: Real, Wave, Delta, Solara, Xeno...

## Lien he

Discord: https://discord.gg/f6cDFTp3Mu
