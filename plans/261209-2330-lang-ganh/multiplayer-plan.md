# Làng Gành: plan chơi nhiều người

Yêu cầu: chơi nhiều người online; **ai cũng có nông trại riêng**; **qua thăm nhau**; **làm nhiệm vụ chung**.

## 1. Mô hình chọn
| Phương án | Mô tả | Được | Mất |
|---|---|---|---|
| A. Một thế giới chung (Stardew co-op) | Một host, mọi người ở chung làng, mỗi người một nhà | Đơn giản, quen | Không có "nông trại riêng" thật; truyện cá nhân (ông ngoại, mẹ) chỉ đúng cho một người |
| B. Máy chủ giữ mọi thế giới (MMO nhẹ) | Server chạy mô phỏng mọi nông trại | Thăm được cả khi chủ offline; chống gian lận | Đắt; viết lại toàn bộ game thành server-authoritative; khó giữ bản Web nhẹ |
| **C. Thế giới riêng + thăm thời gian thực + nhiệm vụ chung không đồng bộ** (đề xuất) | Mỗi người một thế giới Làng Gành chạy trên máy mình (lưu mây). Thăm: chủ làm host, khách vào qua relay. Nhiệm vụ chung: góp đồ dồn về máy chủ, không cần online cùng lúc | Giữ truyện cá nhân; server mỏng; chơi một mình đầy đủ | Thăm cần chủ đang online; host có thể gian lận (chấp nhận: game hợp tác, không xếp hạng có giá trị) |

Đề xuất **C**. Thăm khi chủ offline để hậu truyện: có thể làm "xem nông trại" chỉ đọc từ bản lưu mây.

## 2. Tách trạng thái (phase 1, làm trước mọi nội dung mới)
| Phần | Chủ sở hữu | Gồm | Lưu |
|---|---|---|---|
| `PlayerState` | từng người | Túi đồ, tiền, thể lực, máu, kỹ năng, nghề, ngoại hình, trang bị, tim với NPC của thế giới **mình** | Save của người đó |
| `WorldState` | chủ thế giới | Ô đất, cây trồng, cỏ, tài nguyên, đồ đặt, chuồng, vật nuôi, rương, công trình chung, cờ truyện, nhiệm vụ, đàn dơi, rạn, ngày giờ | Save của chủ |
| `GroupState` | máy chủ | Nhóm "Về Làng", nhiệm vụ chung, đóng góp, hộp quà gửi nhau, bảng xếp hạng thi câu | Máy chủ |

- Mọi thay đổi `WorldState` đi qua **lệnh** (`WorldCommand`: `till`, `water`, `plant`, `harvest`, `hit_resource`, `place`, `pick_up`, `open_chest`, `donate`…).
  - Chơi một mình: lệnh áp trực tiếp.
  - Có khách: khách gửi lệnh lên host; host kiểm tra quyền, áp, rồi phát kết quả.
- Ràng buộc có sẵn trong `CLAUDE.md` vẫn đúng: trạng thái đổi ngay, hiệu ứng chỉ là trình bày. Khách chạy hiệu ứng khi nhận kết quả.
- Autoload `GameState` giữ vai "người chơi đang điều khiển trên máy này", trỏ tới `PlayerState` của mình. Có khách thì host giữ thêm bản sao `PlayerState` rút gọn của khách (vị trí, công cụ đang cầm, ngoại hình) để vẽ.

## 3. Khung truyện cho co-op (không phá truyện cá nhân)
- Chương trình **"Về Làng"** của xã gửi nhiều người trẻ về các làng chài dọc bờ biển. Bạn bè là những người cùng chương trình, ở các "làng bên". Khi sang thăm, HUD ghi "Làng Gành của <tên>".
- **Cảnh truyện chỉ chạy cho chủ nhà.** Khi có khách:
  - cảnh lớn (minh oan, Ông Về, mẹ về) chờ khách về rồi mới phát, hoặc phát mà khách đứng xem như người làng;
  - NPC nói với khách bằng câu chào chung, không mở sự kiện tim của chủ.
- Khách **không** nhận cờ truyện, ký ức hay tiến độ nhiệm vụ chính trong thế giới của chủ. Khách nhận:
  - kinh nghiệm kỹ năng;
  - đồ tự kiếm (theo mức quyền);
  - tim với NPC của thế giới chủ (tính cho chủ thế giới đó, không mang về nhà).
- **Nhiệm vụ chung** gắn vào truyện như hậu truyện EP01 "Làng bên" làm sớm hơn:
  - **Tuần lễ liên làng:** nhiệm vụ tuần, ví dụ cả nhóm góp 300 cá cho Lễ Cầu Ngư liên làng, góp 500 đá làm rạn liên làng, thả 100 đèn hoa đăng.
  - **Công trình liên làng:** đài báo bão, trạm cứu hộ biển, ghe cứu hộ. Thưởng là đồ trang trí và tiện ích **nhỏ** cho mọi thành viên (ví dụ: báo bão sớm 1 ngày).
  - **Thi câu liên làng** (Hội Thi Câu Cá Thu 10): mỗi người câu trong thế giới mình, máy chủ cộng tổng trọng lượng, xếp hạng nhóm.
  - **Quà gửi nhau** qua hộp thư (giới hạn số món mỗi ngày).
- **Luật vàng:** nhiệm vụ chung **không bao giờ** là cổng của mạch chính hay Điểm Làng. Chơi một mình offline vẫn đạt kết thúc "Bén rễ".

## 4. Luật thời gian khi thăm
- Mỗi thế giới có đồng hồ riêng. **Khách theo đồng hồ của chủ** trong lúc ở đó. Thế giới của khách **dừng** khi khách đi vắng.
- Khi về, giờ ở nhà khách cộng thêm thời gian đã ở bên chủ (theo giờ trong game). Thời gian vẫn có giá, không thể dùng chuyến thăm để "ngưng" ngày.
- Chủ đi ngủ: khách nhận thông báo, có 1 phút thật để về. Hết giờ thì tự về nhà, đứng trước cửa. Không mất đồ.
- Thể lực khách tiêu như ở nhà. Ngất ở nhà chủ thì tỉnh ở nhà mình sáng hôm sau, theo luật ngất thường.
- Mất kết nối: khách giữ mọi thứ đã nhận (đã lưu theo lệnh), về nhà mình ở giờ cuối cùng đồng bộ.

## 5. Quyền của khách
Chủ chọn trong menu một trong ba mức:

| Mức | Khách được |
|---|---|
| Chỉ xem | Đi lại, nói chuyện, câu cá (cá về khách) |
| Giúp việc (mặc định) | Thêm tưới, nhổ cỏ, cho vật nuôi ăn, đập đá và chặt cây ngoài vùng ruộng. Đồ thu từ đất và vật nuôi của chủ về **rương chung của chủ**; đồ từ tài nguyên tự nhiên về khách |
| Như nhà mình | Thêm thu hoạch, gieo, mở rương, đặt đồ |

Mỏ: khách vào mỏ của chủ cùng chủ. Mỗi người tầng riêng hoặc cùng tầng; quặng chia theo người đập.

## 6. Kiến trúc mạng
```
 Client A (chủ, host thế giới A) ──WebSocket──┐
 Client B (khách)               ──WebSocket──┤  Relay (phòng theo mã thế giới)
                                             │
 Mọi client ──HTTPS──► API: tài khoản, lưu mây, bạn bè, nhóm, nhiệm vụ chung, hộp quà
```
- Mọi truy cập mạng đi qua autoload `Backend`. Không dùng Thread; bản Web dùng WebSocket được. Đúng ràng buộc của `CLAUDE.md`.
- Dùng `MultiplayerAPI` của Godot với `WebSocketMultiplayerPeer` qua relay. Host là peer 1. Gói tin là lệnh và kết quả (mục 2); vị trí người chơi gửi 10 lần/giây kèm nội suy.
- **Dịch vụ:** Nakama (đã chốt) (mã nguồn mở, tự host được) vì có sẵn tài khoản, bạn bè, nhóm, lưu trữ, relay realtime, leaderboard. Thay thế: Supabase (lưu, auth, realtime) cùng một relay tự viết.
- **Lưu mây:**
  - Save hiện là JSON (`Backend.save_data`), nên đẩy lên mây nguyên file kèm số phiên bản.
  - Xung đột (chơi hai máy) thì chọn bản mới hơn và giữ bản cũ 7 ngày.
  - Vẫn lưu `user://` để chơi offline.
- **Chống phá:** host quyết định mọi thứ trong thế giới của mình. Khách chỉ gửi lệnh, bị kiểm tra quyền. Giới hạn tốc độ lệnh. Máy chủ chặn nội dung nhiệm vụ chung vượt ngưỡng hợp lý (ví dụ góp 1 triệu cá trong một phút).
- **Asset LimeZu:** không bao giờ đi qua mạng; chỉ gửi id.

## 7. Giao diện
- **Menu Bạn bè** (trang mới trong menu E):
  - danh sách bạn kèm trạng thái (online, đang ở nhà, đang thăm ai);
  - nút "Sang thăm", "Mời sang";
  - mã thế giới để mời người chưa là bạn.
- **Bảng nhiệm vụ Q** có nhóm "Nhiệm vụ chung" hiện tiến độ nhóm và phần đóng góp của từng người, kèm phần thưởng riêng (game-story-plan.md mục 2).
- **Bảng tin "Mạng lưới Về Làng"** ở đình: góp đồ cho nhiệm vụ chung, xem bảng thi câu.
- **Trên bản đồ:** tên người chơi trên đầu nhân vật khác; ping vị trí; biểu cảm nhanh (vẫy tay, cười) thay cho chat tự do ở bản đầu (an toàn hơn cho người nhỏ tuổi). Chat có lọc thêm sau.

## 8. Test
- **Không mạng:** lệnh `WorldCommand` áp đúng; áp lại bản ghi lệnh cho ra cùng thế giới.
- **Giả lập hai peer trong một tiến trình:** khách gửi `water`, host áp, khách nhận; khách không đủ quyền thì bị từ chối.
- **Thời gian:** khách thăm 3 giờ trong game thì về nhà muộn đúng 3 giờ; chủ đi ngủ thì khách về.
- **Nhiệm vụ chung:** ba người góp khác lúc, mốc thưởng mở đúng; mỗi người nhận thưởng một lần.
- **Truyện:** có khách thì cảnh truyện của chủ không đặt cờ cho khách. Chạy lại `progression_test` khi bật chế độ có khách giả.

## 9. Thứ tự làm (phase 4–6 trong plan.md)
1. `Backend`: tài khoản và lưu mây (giữ API `save_data`/`load_data`, thêm đồng bộ).
2. Bạn bè, nhóm, hộp quà (không realtime).
3. Relay và thăm nhau: đi lại, nói chuyện, câu cá (mức "Chỉ xem").
4. Mức quyền "Giúp việc" và "Như nhà mình"; mỏ cùng nhau.
5. Nhiệm vụ chung và thi câu liên làng.

**Trạng thái (2026-12-09):** phase 4 phía client xong: `scripts/net/nakama_client.gd` (REST qua HTTPRequest, transport thay được), `Backend` thêm `online`, `login`, `push_save`/`pull_save` (bản mới hơn thắng, bản cũ giữ `<slot>.bak.json` 7 ngày), `friends`/`add_friend`, `group_create`/`group_join`/`my_groups`; test `tests/net_test.gd`. Chưa làm: dựng server Nakama, nối UI (menu Bạn bè), gọi `pull_save`/`push_save` từ luồng lưu game, hộp quà, relay realtime.

## 10. Không giới hạn số khách (đã chốt)
- Host chỉ gửi trạng thái **vùng đang có người** (vùng của từng khách), không gửi cả thế giới.
- Vị trí người chơi gửi theo vùng; khách ở vùng khác không nhận gói của nhau.
- Khi đông (trên khoảng 8 người một vùng), giảm tần suất gửi vị trí từ 10 xuống 5 lần/giây, gộp lệnh theo khung hình.
- Chủ nhà có nút khóa cửa (không nhận thêm khách) và đuổi khách, phòng khi máy host yếu.
