# Stardew thay Văn phòng Pixel trong ERP EVSELab

Trạng thái: phase 1–5 xong trên máy dev (2026-12-14); phase 6 (ks0) chờ chủ hệ thống · Tạo: 2026-12-14

## Kết quả mong muốn
- Trang `/campus` của ERP (thẻ "Văn phòng Pixel" ở trang chủ vẫn dẫn tới đây) mở game Stardew (bản Web của Godot) toàn khung.
- Tầng văn phòng có ghế (scene `CAMPUS_ENTRY_SCENE`: ai đã chấm công hôm nay, ngồi ghế nào) được giữ nguyên, mở bằng một nút/tab trên cùng trang.
- Mỗi tài khoản ERP là một người chơi: tự đăng nhập vào game bằng phiên ERP (không gõ mật khẩu), có nông trại và bản lưu riêng trên máy chủ, sang thăm nông trại đồng nghiệp và góp nhiệm vụ chung (các tính năng Nakama đã có trong game).

## Ràng buộc
- Danh tính lấy từ cookie httpOnly `token` của ERP; trình duyệt không được tự chọn tài khoản game.
- Chỉ org chủ (`isHostOrg`) vào được, như `/campus` hiện nay.
- Không xóa backend campus (ghế, chấm công, Volt, SSE): tầng văn phòng vẫn dùng chúng.
- Game giữ chơi được offline (máy chủ Nakama hỏng thì vẫn vào được, chỉ mất đồng bộ).
- Bản Web xuất **không dùng thread**, để khỏi cần header COOP/COEP trên toàn ERP.

## Không làm
- Một thế giới chung realtime cho cả lab (đã chọn mô hình nông trại riêng + thăm nhau).
- Chuyển các khu khác của campus (khám phá, nhà riêng, tiệm tóc, vườn, biển, ví Volt) sang game mới: các khu đó ẩn khỏi giao diện, dữ liệu để nguyên.

## Kiến trúc
```
Trình duyệt (/campus, cookie token)
 ├─ tab "Nông trại": <iframe src="/farm/index.html">  (Godot Web, cùng origin)
 │     └─ fetch /api/farm/session  ──► Next route: đọc cookie → Backend /auth/me → gọi RPC Nakama
 │                                    `erp_session` bằng http_key (máy chủ-máy chủ) → trả phiên Nakama
 │     └─ REST/WS tới /nakama/ (nginx proxy → Nakama :7350)
 └─ tab "Văn phòng": CampusOffice hiện có (chỉ tầng văn phòng, bỏ đi sang khu khác)
```
- RPC `erp_session` (module Lua mới, chỉ gọi được bằng http_key): `authenticate_custom("erp:<userId>")`, đặt tên hiển thị theo ERP, kết bạn hai chiều với mọi thành viên lab, vào nhóm "EVSELab", sinh token phiên.
- Hook `before AuthenticateCustom/Device` chặn đăng nhập trực tiếp từ client trên máy chủ ERP, nên không ai mạo danh `erp:<id>` bằng server key công khai.

## Các phase
| # | Việc | Repo | Phụ thuộc |
|---|---|---|---|
| 1 | Xuất Web: cài export template 4.7.2, `export_presets.cfg` (Web, không thread, PCK), chạy thử local, đo dung lượng và thời gian tải | stardew | — |
| 2 | Game nhận phiên từ trang chứa: trên Web gọi `/api/farm/session`, dùng phiên trả về thay cho đăng nhập thiết bị; cấu hình máy chủ lấy từ trang (`/nakama/`), không cần `net.cfg` | stardew | 1 |
| 3 | Máy chủ Nakama cho ERP: module `erp_session` + hook chặn, compose trong `deploy/`, khóa bí mật qua env, nginx `location /nakama/` (HTTP + WebSocket) | stardew `server/`, ERP `deploy/` | — |
| 4 | Next: route `/api/farm/session`, phục vụ `public/farm/` (Cache-Control đúng cho `.wasm`/`.pck`), trang `/campus` có hai tab (Nông trại mặc định, Văn phòng = CampusOffice chỉ tầng văn phòng) | ERP Frontend | 2, 3 |
| 5 | Kiểm thử: test Godot (net_test, visit_test, village_net_test), test Next cho route + trang campus, chạy thật hai tài khoản thăm nhau trên local | cả hai | 1–4 |
| 6 | Lên máy chủ thật: [phase-06-deploy-ks0.md](phase-06-deploy-ks0.md) | ks0 | 1–5 |

## Tiêu chí nghiệm thu
- Đăng nhập ERP bằng hai tài khoản ở hai trình duyệt: mỗi người vào `/campus` thấy game, có nông trại riêng; ngủ qua đêm rồi tải lại trang thì bản lưu còn (từ máy chủ).
- Người A mở cửa, người B thấy A trong danh sách bạn và sang thăm được.
- Tab Văn phòng hiển thị tầng có ghế, người đã chấm công hiện đúng như trước; SSE vẫn chạy.
- Gọi `authenticate/custom` thẳng vào Nakama bằng server key bị từ chối.
- Test hiện có của cả hai repo vẫn PASS.

## Rủi ro
- Dung lượng: asset ~140 MB, bản Web có thể nặng hàng chục MB → tải lần đầu lâu; cần nén (gzip/brotli ở nginx) và cache.
- Asset LimeZu (mua, không nằm trong git) sẽ nằm trong bản Web phát cho người trong lab: cần chắc giấy phép cho phép dùng trong game phát hành nội bộ.
- Repo ERP đang có thay đổi chưa commit của phiên khác (submodule Backend/Frontend): làm trong worktree riêng, không đụng các thay đổi đó.
- Máy chủ thật: thêm một dịch vụ Nakama + Postgres vào hạ tầng ERP (bộ nhớ, sao lưu).

## Quyết định
- Nakama chạy thành một container trong compose của ERP, lưu vào database riêng (`nakama`) trên Postgres sẵn có của ERP.
- Giấy phép LimeZu cho phép phát hành nội bộ dạng web (người dùng xác nhận 2026-12-14).
