# RealKid Hub - Keyless Bypass Loader (cracked by Khang)

Loader cho RealKid Hub v5 (Blox Fruits). Patch đúng một điểm mạng `H[26]` trong
bảng auth của hub; giữ nguyên `H[49]` / `H[48]` / `H[25]` / `H[47]`. Không cần
root key, không nhúng key hợp lệ nào.

## Cách dùng

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/lyfxos/blox-loader/main/loader.lua"))()
```

Mirror (nếu raw bị chặn):

```lua
loadstring(game:HttpGet("https://cdn.jsdelivr.net/gh/lyfxos/blox-loader@main/loader.lua"))()
```

- **Lần chạy đầu (chưa có key đã lưu):** popup hiện, hub load nền, panel key hiện.
  Nhập bất cứ gì rồi bấm `KIỂM TRA` (hoặc để watcher tự bấm sau khi bạn gõ;
  watcher chỉ auto-click khi ô đã có chữ, tối đa 3 lần). Hub mở khi verify thành công.
- **Các lần sau (đã có key đã lưu):** loader đọc `RealKidSaveKey.txt`, seed
  `getgenv().Key`, prefill ô key và tự submit; hub mở thẳng, không cần gõ lại.
- **Đổi server / teleport:** loader đăng ký `queue_on_teleport` (một lần) để seed
  lại key đã gõ và tự chạy lại loader trên server mới.

## Cơ chế (đúng với code đang ship)

- Vá duy nhất `H[26]` (network runner) theo call-shape `(fn, timeout, cb)`:
  wrapper chỉ can thiệp khi `fn` là function, `timeout` là number, `cb` là function;
  lúc đó gọi `realH26(stubFn, timeout, cb, ...)` với `stubFn` trả về
  `true, "AUTHORIZED", payload`. Nhờ vậy H[26] thật tự trả tuple mà H[49] đọc
  (`true, true, "AUTHORIZED", payload`) và tự chạy callback theo đúng protocol.
  `H[49]` / `H[48]` / `H[25]` / `H[47]` và mọi slot khác không bị chạm.
- Guard upvalue: chỉ wrap khi `H[26]` là closure **35 upvalue** (đúng build live).
  Nếu không khớp count thì để nguyên, không vá bừa.
- Token v5 mint cục bộ từ key người dùng gõ (`mintV5Token`): field 10 =
  `sha256(typed key)`, field 11 = `AUTHORIZED`, field 12/13 = now/exp (ms),
  layout pipe 14 field + block chữ ký 256 byte. Không gọi worker, không mạng,
  không nhúng key hợp lệ.
- Lưu key đúng nghĩa: `getgenv().Key` + `RealKidSaveKey.txt` chỉ giữ **đúng key
  người dùng đã gõ**. Trước khi gõ thì rỗng; loader không tự bịa key. Khi hub mở,
  loader re-seed key ở +1.5s / +4.5s rồi mỗi 2s (10 lần) để chống blob ghi đè.
- Teleport snippet chỉ mang key đã gõ (quoted an toàn); nếu chưa gõ gì thì snippet
  chỉ reload loader, không seed key.
- Không `hookfunction` / `hookmetamethod` vào network. Click submit dùng
  `getconnections` + gọi `Function()` trực tiếp (tránh `firesignal` no-op trên Real).

## Giao diện

- Popup "CRACKED BY KHANG" (460x148, dark-glass, K badge, pill `KEYLESS`, countdown
  14s, sheen sweep) + link Discord copy/join.
- Panel key: skin dark-glass (gradient rim cyan→violet→pink, nút gradient),
  placeholder `"Nhập bất cứ gì..."`, hint song ngữ
  `"Nhập bất cứ gì để đăng nhập / Type anything in the box to log in"`,
  panel tự nới 320 → 396 để chứa hint.
- Ảnh menu: đổi logo Topbar + nút nổi (FAB, asset gốc `96220014754961`) sang
  wallpaper anime đen-trắng nhúng sẵn (`RealKidMenuImage.jpg` qua `getcustomasset`).
  Override trước khi chạy: `getgenv().RealKidMenuImage = "rbxassetid://<id>"` (hoặc
  path/URL). Nếu executor không có `writefile`/`getcustomasset` thì giữ ảnh gốc.

## Yêu cầu executor

Cần `getgenv`, `loadstring`, `game:HttpGet`, `getconnections`,
`debug.getupvalues`/`getupvalues`. Dùng khi có: `queue_on_teleport`, `writefile`,
`getcustomasset`, `setclipboard`/`toclipboard`. Đã kiểm trên Real; tương thích mục
tiêu: Wave, Delta, Solara, Xeno...

## Liên hệ

Discord: https://discord.gg/f6cDFTp3Mu
