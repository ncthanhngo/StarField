---
title: "Làng Gành: bản đồ ven biển, game, cốt truyện và chơi nhiều người"
status: draft
created: 2026-12-09
sources: story/Lang-Ganh_Cot-truyen-va-Dong-thoi-gian.md, story/Lang-Ganh_Nhiem-vu-chinh.md
---

# Làng Gành: plan tổng

## Mục tiêu
Dựng **Làng Gành** (làng chài dưới gành đá, 3 năm, 42 nhiệm vụ chính, 7 công trình chung, Cá Ông) trên engine hiện có, theo phong cách bản đồ đang làm cho trang trại:
- ảnh bố cục `kind` + `height`;
- mặt đất vẽ bằng code: bờ đất cam, đá chìm dưới nước, vách đá tròn, gờ đậm nhạt;
- cây và trang trí LimeZu;
- grade nóng lạnh.

Thêm **chơi nhiều người online**:
- Mỗi người có nông trại riêng.
- Sang thăm nhau.
- Làm nhiệm vụ chung.

## Tài liệu con
| File | Nội dung |
|---|---|
| [map-plan.md](map-plan.md) | Các vùng, kích thước, bố cục từng vùng, công cụ vẽ, thay đổi nhìn thấy được trên bản đồ |
| [game-story-plan.md](game-story-plan.md) | Hệ thống game, ánh xạ từ code hiện có sang Làng Gành, NPC, nhiệm vụ, nhịp, bản thử Xuân Năm 1 |
| [multiplayer-plan.md](multiplayer-plan.md) | Mô hình chơi nhiều người, kiến trúc mạng, khung truyện cho co-op, luật thời gian, chống phá |

## Quyết định đề xuất (cần người dùng chốt, xem "Câu hỏi mở")
1. **Làng Gành thay xóm Trăng Non làm cốt truyện chính.**
   - Tái dùng hệ thống: trồng trọt, câu cá, mỏ, sổ công đức, chương, tim, lễ hội, chợ phiên, máy chế biến.
   - Nội dung Trăng Non (NPC, lễ hội, đình, 2 năm) chuyển vào nhánh `legacy` hoặc bỏ.
   - Không giữ song song hai cốt truyện, vì chi phí bảo trì gấp đôi.
2. **Mỗi người chơi có một thế giới Làng Gành riêng** (nông trại, NPC, cốt truyện cá nhân), lưu trên máy và đồng bộ lên mây.
   - **Thăm nhau:** vào thế giới của chủ nhà theo thời gian thực. Chủ nhà làm host, tối đa 4 người.
   - **Nhiệm vụ chung:** theo nhóm "Về Làng" (2–8 người), không đồng bộ (góp đồ dồn về máy chủ). Không bao giờ chặn mạch truyện cá nhân (trụ cột 5: không trừng phạt).
3. **Mạng qua Backend:**
   - WebSocket tới một máy chủ chuyển tiếp (relay) cùng API REST cho tài khoản, lưu mây, nhóm, nhiệm vụ chung.
   - Giữ được bản Web, không dùng Thread.
4. **Làm theo thứ tự:**
   1. tách trạng thái người chơi khỏi trạng thái thế giới;
   2. công cụ bản đồ ven biển;
   3. bản thử Xuân Năm 1, chơi một người;
   4. mạng;
   5. phần còn lại của 3 năm.

   Mạng làm sau khi vòng lặp Xuân Năm 1 đã vui (đúng gợi ý mục 12.6 của tài liệu cốt truyện), nhưng cấu trúc dữ liệu chuẩn bị cho mạng từ phase 1.

## Quyết định đã chốt (người dùng, 2026-12-09)
1. Làng Gành thay xóm Trăng Non, làm trên nhánh riêng tới khi bản thử Xuân xong.
2. Không giới hạn số người sang thăm một nông trại. Nhóm "Về Làng" để mặc định 8, chỉnh sau.
3. Máy chủ: Nakama (tự host được; tài khoản, bạn bè, nhóm, lưu trữ, relay realtime, leaderboard; client Godot chạy Web).
4. Quyền khách: ba mức "chỉ xem" / "giúp việc" (mặc định) / "như nhà mình", chủ nhà chọn.
5. Mỏ có chiến đấu (giữ hệ thống quái, trùm hiện tại).
6. Đồng hồ giữ 7 giây thật cho 10 phút trong game.
7. Bảng nhiệm vụ phím Q + phần thưởng riêng từng việc: làm ngay trên game hiện tại (đã xong: action `quests`, `ProgressionDB` mỗi việc có `reward`, `Progress.task_rewarded`).

## Phase
Mỗi phase có tiêu chí verify. Không phase nào được làm vỡ ba bộ test hiện có. Test nào gắn với nội dung Trăng Non thì viết lại theo Làng Gành, không xóa trống.

| # | Phase | Làm gì | Verify |
|---|---|---|---|
| 0 | Chốt quyết định | Trả lời câu hỏi mở; đặt tên nhánh; chốt danh sách vùng và NPC cho bản thử | Có văn bản quyết định trong file này |
| 1 | Tách trạng thái | `GameState` chia `PlayerState` (túi, thể lực, kỹ năng, ngoại hình, tiền) và `WorldState` (ô đất, cây, tài nguyên, công trình, NPC, cờ truyện). Save chia hai phần. Mọi thay đổi thế giới đi qua một lớp lệnh (`WorldCommand`) để sau này gửi qua mạng | Ba bộ test PASS; save cũ chuyển đổi được; test mới: một lệnh áp hai lần cho cùng kết quả |
| 2 | Công cụ bản đồ ven biển | `FarmLayout` thành `ZoneLayout` dùng cho mọi vùng; `farm_terrain_art.gd` thành bộ vẽ chung; loại ô mới (đất cát đỏ, cát ướt, đá gành, vũng đá, biển có sóng, rạn); bảng màu biển trong `art_palette.gd` | Ảnh chụp từng vùng; test: mọi vùng đi được từ lối vào, không ô kẹt |
| 3 | Bản thử Xuân Năm 1 | Nông trại trên đồi, làng + bến, bãi đá phía Bắc, hang dơi cấp 0, mỏ tầng 1–20; MQ00–MQ07; 8 NPC; lễ Ra Khơi, Rằm Tháng Giêng, Hội Diều; công trình 1 (phi lao) | Test cốt truyện Xuân; playtest 3,5–4,5 giờ (mục 11.7 tài liệu nhiệm vụ) |
| 4 | Mạng nền | Tài khoản, lưu mây, danh sách bạn, nhóm "Về Làng" (REST qua `Backend`) | Hai máy cùng tài khoản thấy cùng save; test giả lập server |
| 5 | Thăm nhau | Host/khách qua relay WebSocket; đồng bộ người chơi, ô đất, tài nguyên, đồ rơi; quyền khách | Hai cửa sổ: khách tưới cây của chủ, chủ thấy ngay; mất mạng thì khách về nhà an toàn |
| 6 | Nhiệm vụ chung | Bảng tin "Mạng lưới Về Làng": nhiệm vụ tuần, công trình liên làng, quà gửi nhau, thi câu liên làng | Ba người góp đồ khác giờ, mốc thưởng mở đúng; một người chơi offline vẫn xong mạch chính |
| 7 | Năm 1 đầy đủ | Hạ, Thu, Đông Năm 1: MQ08–MQ18, Bãi Nam, cửa lạch, mỏ đến tầng 60, đàn dơi, công trình 2–3 | Test tiến trình Năm 1; mốc giờ 16 giờ |
| 8 | Năm 2 | Ghe riêng, Hòn Nghê, rạn nhân tạo, bão, cá voi con, mẹ về, mỏ 81–120, Hang Ông, minh oan | Test tiến trình Năm 2 |
| 9 | Năm 3 + kết | Lăng Ông, đề xuất Biển Vàng, Ông Về, hội đồng làng, Điểm Làng, hậu truyện mở | Test ba kết thúc; playtest tổng 48–58 giờ |

Phase 4–6 có thể chạy song song với 7–9 nếu có hai người làm, vì phase 1 đã tách ranh giới.

## Trạng thái (2026-12-10)
| Phase | Trạng thái | Đã làm | Còn lại |
|---|---|---|---|
| 1 | Xong | `scripts/world_command.gd` (cuốc/tưới/gieo/cắt cỏ/thu hoạch qua một cửa, signal `Farm.world_command`); save v3 chia `player`/`world` (`SaveGame.split/join`, đọc save v2) | Chưa đưa đồ đặt, vật nuôi, tài nguyên qua `WorldCommand` (làm khi làm phase 5) |
| 2 | Xong | `FarmLayout` có loại ô ven biển + `load_zone`; `farm_terrain_art.gd` vẽ mọi vùng; `LayoutZone`; vùng mẫu Bãi Đá Phía Bắc (lối Tây của làng) | Thủy triều (trình bày) |
| 3 | Xong (chờ playtest) | Nông trại trên đồi; đổi Trăng Non → Làng Gành; ký ức gia đình; hang dơi + Bé Na; cuộc gọi của mẹ. 2026-12-10: lễ Ra Khơi (Xuân 6, trò nhặt cá, mồi tôm Ra Khơi ở tiệm cá), Rằm Tháng Giêng (Xuân 15, thả hoa đăng, `TownDB.LEGEND` ba đoạn theo năm), Hội Diều (Xuân 24, trò đón gió, giải diều giấy); gió cát (`ProjectDB.sand_wind`, Xuân/Hạ ngày 4·11·18·25, cây ngoài ruộng không lớn đêm đó) + công trình 1 hàng phi lao (`ProjectDB`, `Progress.projects`, `scenes/world/windbreak.gd`: hạt phi lao qua thư Ông Lực Xuân 10, biển trên bãi cát, cần 30 cây con + 2.000G + Ông Lực 2 tim, hàng cây hiện ra, +40 ô cát thành đất trồng); Lan Anh có mặt từ chương 1; Hải (NPC mới, tới Xuân 12, ở bến ghe, đủ cảnh tim 3/6/8/9/10); đổi tên Bến Ghe / Hòn Nghê / Lăng Ông; khu đầu của mỏ thành Đá Ong (màu đá ong, ánh vàng ấm) | Playtest 3,5–4,5 giờ. Khu Đá Ong vẫn là tầng 1–25 của mỏ 100 tầng (đổi sang 120 tầng / 3 khu ở phase 7–8). MQ00 (căn hộ Hà Nội) xong 2026-12-14; bảng nhiệm vụ theo MQ chưa làm; chương 1 vẫn dùng việc kiểu cũ |
| 4 | Xong (máy chủ chạy trên máy mình) | `scripts/net/nakama_client.gd`, `Backend.login/push_save/pull_save/friends/groups`, `tests/net_test.gd`. 2026-12-10: lưu mây trong luồng game (`Backend.sync_down` trước màn tiêu đề, `sync_up` sau mỗi lần lưu đêm; chỉ chạy khi có `user://net.cfg`) | Máy chủ thật cho người chơi |
| 5 | Xong phía client | Autoload `Visit`: mở cửa (mã = phòng relay, cửa công khai cho bạn bè qua `Backend.publish_door`/`friend_doors`), khách nhận thế giới của chủ (gói `WORLD` chia nhỏ ≤ 2.800 ký tự, nén gzip), lệnh của khách gửi chủ kiểm quyền rồi trả trạng thái ô (`OP_CELL`), tài nguyên vỡ, đồ đặt và rương, vị trí 10 lần/giây (5 khi đông), đồng hồ theo chủ, chủ ngủ thì khách về sau 1 phút, mất mạng thì về ngay; ba mức quyền; khóa cửa, mời về; trang Bạn bè; `NakamaRelay` (WebSocket realtime Nakama) và `LocalRelay`; `tests/visit_test.gd` | Relay đã chạy qua Nakama thật (`nakama_live_test`); còn thử hai cửa sổ game bằng tay. Vật nuôi của chủ (cho ăn ở mức Giúp việc) chưa đồng bộ: khách chưa tương tác với vật nuôi. Quái trong mỏ không đồng bộ (mỗi người thấy quái của mình), đá trong mỏ cùng tầng thì có |
| 6 | Xong | Module Nakama `server/modules/ve_lang.lua` (bảng nhóm, góp có giới hạn 100/lần và 300/ngày, nhận mốc một lần, quà giữa bạn bè 5/ngày, thi câu cộng cân nặng theo nhóm); `server/docker-compose.yml` chạy Nakama + Postgres trên máy mình; `NetworkDB` (4 nhiệm vụ tuần xoay vòng, 3 công trình liên làng: đài báo bão, trạm cứu hộ, ghe cứu hộ, mỗi cái một tiện ích nhỏ), `VillageNet`; bảng "Mạng lưới Về Làng" ở đình, nhóm và quà ở trang Bạn bè, "Nhiệm vụ chung" trong bảng Q; `tests/village_net_test.gd` (máy chủ giả), `tests/nakama_live_test.gd` (máy chủ thật, cả relay sang thăm) | Máy chủ chạy thật cho người chơi (khóa riêng, HTTPS; xem `docs/server.md`) |
| 7 | Xong | Chương 2–4 theo MQ08–MQ18, việc phụ ("side") không chặn chương, việc "to" trao tận tay NPC; công trình 2 chợ cá (đồ theo loại `kinds`: rau ba mùa + 6 loại cá, gom từ Xuân 20) mở chợ phiên Chủ nhật, công trình 3 điểm trường (gỗ, bộ bàn ghế, 8 khoáng) + tủ trưng bày (`showcase`); đàn dơi `Progress.colony` (`ColonyDB`: hộp dơi, cây ăn trái, mỗi mùa một cấp, phân dơi bón cây `TYPE_FERTILIZER`, thanh long ra quả từ cấp 2, cấp 5 có khe xuống tầng 40); Hải khảo sát hang Hạ 8; đèn đất 2 mở tầng 41+; gác mái dột Thu 12 (tấm ảnh), chuyện Ông Lực (4 tim, buổi tối), xương Cá Ông Đông 20, Lễ Cầu Ngư Hạ 16, tất niên Đông 28 (`StoryDB`); Bãi Nam (lối Đông bến ghe) và cửa lạch (lối Đông Bãi Đá) mở từ Hạ 1, 11 loài cá mới (huyền thoại Cá Chình Bông); `Progress.playtime` đếm giờ chơi thật; `tests/year1_test.gd` | Mỏ vẫn 100 tầng (120 tầng / 3 khu ở phase 8); Lăng Ông mở từ đầu; MQ16 nộp thỏi sắt từ lò nung (2026-12-14); chưa có thuốc sâu; nhịp đo bằng công thức (18,3 giờ ở đồng hồ 7 giây/10 phút, đi ngủ 20:00) |
| 8 | Xong | Chương 5–8 theo MQ19–MQ33 (`ProgressionDB`), cảnh và mốc ngày ở `StoryDB`, móc truyện ở `scenes/world/year2_story.gd` (`Farm.story`), trạng thái `Progress.story`; Tết năm 2 (lì xì Bé Na, mẹ gọi); công trình 4 xưởng ghe → hạ thủy, đặt tên ghe, thuyền nhà chỉ ra Hòn Nghê khi có ghe; xác ghe cũ; Đạt và Ông Lực (ba lựa chọn, cờ `option_coop_mine`) → máy bơm mở tầng 81+; mỏ 120 tầng (khu Lò Ngập 101–120); công trình 5 rạn nhân tạo (biển ở Bãi Nam, mỗi mùa thả đá + sắt thì lên cấp, rạn tăng cá quý ven biển); bếp chung của Tùng; cá heo ở Cầu Ngư; bão Thu 1–3 (chằng mái bằng dây thừng, kéo ghe, đêm Thu 3 giúp 3 nhà, mái không chằng thì mất nửa cây ngoài ruộng); công trình 6 cầu tàu (6 người từ 2 tim; cá bán +10%); cá voi con ở Bãi Nam; mẹ về Trung Thu (hoặc gọi điện); hộp sắt trong hang dơi; bản vẽ ở rương tầng 120 → Hang Ông (vùng mới, huyền thoại Cá Mặt Trăng); họp đình minh oan; `tests/year2_story_test.gd` | Lò nung + thỏi, MQ19 bánh tét / xông đất xong 2026-12-14; đêm bão không có mưa to riêng (dùng mưa thường); minigame dội nước cá voi là cầm bình tưới bấm vào; cần playtest Năm 2 |
| 9 | Xong | 12 chương (Thu và Đông năm 3 tách thành chương 11 "Nén hương cho ông" và 12 "Bén rễ"), MQ34–MQ41; móc truyện `scenes/world/year3_story.gd` (`Farm.story3`), cảnh kết `main._finale`; công trình 7 Lăng Ông (gỗ lim, 4 loại đá quý, 3 loài cá hiếm); họp Biển Vàng Xuân 20 (nghe Đạt, Hải, Ông Lực; A/B/C, B cần Đạt 6 tim + mỏ nhỏ tự quản; lỡ họp thì A); san hô non (rạn cấp 3); lễ vật Cầu Ngư + Ông Về (rạn 3, Lăng Ông, cá voi con; không đủ thì "năm sau"); mẹ về Trung Thu năm 3 (Ông Lực 10 tim thì mẹ ở lại); hội đồng Đông 20 với Điểm Làng (`Progress.village_score`, 100 điểm) và ba kết thúc Bén rễ / Đâm chồi / Gieo hạt (Gieo hạt họp lại mỗi Đông 20 sau); tất niên năm 3 → cảnh kết theo mức + credits, thành tựu "Bén rễ"; hậu truyện EP04 (đủ mọi loài cá: sáng sương mù ở bến); `tests/year3_story_test.gd` (ba kết thúc, nhịp ba năm 54,9 giờ) | Playtest tổng 48–58 giờ chưa làm (mới đo bằng công thức). Hội Chợ Huyện dùng điểm bình bầu nông hộ. EP01–EP03, Lăng Ông sau trùng tu + tranh Khuê, hệ quả A/B/C, MQ37 (bả trạo, đèn lồng, người đứng cạnh) xong 2026-12-14 (`plans/261214-1456-hoan-thien-cot-truyen/plan.md`) |

## Rủi ro
| Rủi ro | Giảm thiểu |
|---|---|
| Khối lượng nội dung rất lớn: 12 NPC × 5 sự kiện tim, 42 nhiệm vụ, khoảng 50 loài cá, 120 tầng mỏ | Bản thử Xuân trước; dữ liệu viết bằng bảng (như `progression_db.gd`), không viết cứng trong script |
| Chơi nhiều người làm vỡ giả định một người (autoload `GameState`, `GameTime`) | Phase 1 tách trạng thái trước khi viết thêm nội dung |
| Thời gian ngày trong game khi có khách | Luật thời gian rõ ràng ở multiplayer-plan.md mục 4 |
| Truyện cá nhân (ông ngoại, mẹ) lạ khi có người khác trong làng | Khách là "người làng bên" đến chơi; cảnh truyện chỉ chạy cho chủ nhà (multiplayer-plan.md mục 3) |
| Chi phí máy chủ | Relay mỏng (chỉ chuyển gói); lưu mây là file JSON; nhiệm vụ chung chỉ cộng số |
| Asset LimeZu không được phân phối lại | Máy chủ không chứa asset; client tự có như hiện nay |

## Câu hỏi mở (đã trả lời, xem "Quyết định đã chốt")
1. Làng Gành **thay** xóm Trăng Non, hay làm **game mới** riêng? (Đề xuất: thay, trên nhánh riêng tới khi bản thử Xuân xong.)
2. Chơi nhiều người: tối đa bao nhiêu khách một lúc (đề xuất 3 khách + chủ)? Nhóm "Về Làng" bao nhiêu người (đề xuất 8)?
3. Máy chủ: tự host (Godot headless hoặc Node) hay dịch vụ có sẵn (Nakama, Supabase realtime)? Đề xuất Nakama vì có sẵn tài khoản, bạn bè, nhóm, lưu trữ, relay, chạy được bản Web.
4. Khách có được thu hoạch hay lấy đồ trong rương của chủ không? Đề xuất: chủ chọn một trong ba mức "chỉ xem", "giúp việc" (tưới, nhổ cỏ, cho ăn, đồ thu được về chủ), "như nhà mình".
5. Chiến đấu trong mỏ: giữ nhẹ như mỏ 100 tầng hiện tại, hay thay bằng câu đố và sập đá (câu hỏi mở 12.2 của tài liệu cốt truyện)?
6. Tốc độ đồng hồ: tài liệu chọn 10 phút trong game = 6 giây thật; game hiện là 7 giây. Chốt số nào?
