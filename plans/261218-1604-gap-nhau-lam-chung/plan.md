# Gặp nhau ngoài trại, kết bạn, làm chung, trồng hộ có thưởng

Trạng thái: xong (chưa commit, chưa deploy) · Tạo: 2026-12-18

## Kết quả mong muốn
- Ra khỏi trại (mọi vùng công cộng), người chơi online cùng vùng thấy nhau đi lại, vẫy tay, nói câu chào nhanh; đứng gần nhau thì kết bạn hoặc mời sang nhà.
- Kết bạn thật: bỏ tự kết bạn cả lab trong ERP; lời mời gửi đi, bên kia đồng ý mới thành bạn. Bạn bè đang có giữ nguyên.
- Hai việc chung làm cùng lúc: **kéo lưới rùng** ở Bãi Nam (2–4 người cùng giữ nhịp, càng đông càng nhiều cá, mỗi ngày một lần) và **bảng việc làng hằng ngày** ở đình (chỉ góp được khi có ít nhất 2 người cùng ở làng (vùng có đình); xong thì ai góp cũng có quà).
- Sang nhà nhau: quyền "Giúp việc" thêm gieo hạt (hạt của khách). Cây có bạn tưới hoặc gieo: chủ thu hoạch được nâng 1 bậc chất lượng (tới vàng), người giúp nhận 1 phần nông sản qua hộp thư sáng hôm sau.

## Ràng buộc
- Không mạng thì game chơi một mình đầy đủ; không việc truyện nào cần tới phần này.
- Mọi lời gọi mạng qua `Backend`; relay qua `NetRelay` (Nakama thật, `LocalRelay` cho test).
- Khi đang sang thăm (`Visit.is_guest()`), chỗ gặp công cộng tắt; chủ nhà đang mở cửa vẫn ở chợ (để mời bạn rồi về đón).
- Không lưu giữa ngày (chỉ lưu khi ngủ).

## Ngoài phạm vi
- Chat gõ chữ tự do (chỉ câu chào chọn sẵn).
- Thế giới chung thật (mỗi người vẫn ở làng của mình; chỉ thấy hình người khác).

## Các phase
| # | Việc | File chính |
|---|---|---|
| 1 | Chỗ gặp công cộng: autoload `Plaza`, một phòng relay đặt tên cố định, thấy nhau theo vùng, câu chào, gần nhau thì kết bạn / mời sang | `scripts/autoload/plaza.gd`, `net_relay.gd` (`create(name)`), `remote_player.gd`, `farm.gd` (tương tác) |
| 2 | Kết bạn thật: bỏ tự kết bạn trong `erp_session.lua`, lời mời theo id, trang Bạn bè có lời mời đến + đồng ý, tên hiển thị | `server/modules/erp_session.lua`, `backend.gd`, `nakama_client.gd`, `friends_page.gd` |
| 3 | Kéo lưới rùng ở Bãi Nam (nhịp, chia cá theo số người) | `scripts/keo_luoi.gd`, panel, `plaza.gd` |
| 4 | Bảng việc làng hằng ngày ở đình (RPC máy chủ, cần ≥2 người có mặt) | `server/modules/cung_lam.lua`, `scripts/data/coop_db.gd`, `town_services.gd` |
| 5 | Trồng hộ có thưởng: quyền Giúp việc gieo được, ô đất nhớ người giúp, thưởng khi chủ thu hoạch, RPC chia phần | `visit.gd`, `farm.gd`, `save_game.gd`, `world_command.gd`, `ve_lang.lua` |
| 6 | Test (`plaza_test.gd`, `visit_test`, `village_net_test`), tài liệu `docs/gameplay.md`, `CLAUDE.md` | |

## Tiêu chí xong
- Test mới in `RESULT: PASS`; cả 11 bộ test cũ vẫn PASS.
- Hai người (LocalRelay) cùng vùng thấy nhau, khác vùng không thấy; trong trại không gửi gì.
- Kéo lưới: 1 người không bắt đầu được; 2+ người cùng kéo, mỗi người nhận cá một lần trong ngày.
- Bảng việc: 1 người ở đình không góp được; 2 người góp đủ thì cả hai nhận quà một lần.
- Khách gieo/tưới ô của chủ → chủ thu hoạch được +1 bậc, người giúp nhận phần.
- Máy chủ thật: module Lua mới chạy được trên Nakama cục bộ (`nakama_live_test`, SKIP nếu không có máy chủ).
