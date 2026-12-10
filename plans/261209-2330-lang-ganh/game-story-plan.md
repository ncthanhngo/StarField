# Làng Gành: plan game và cốt truyện

Nguồn: `story/Lang-Ganh_Cot-truyen-va-Dong-thoi-gian.md` (cốt truyện, lịch, NPC, kết thúc) và `story/Lang-Ganh_Nhiem-vu-chinh.md` (MQ00–MQ41, TR1–TR5, cân bằng 40–60 giờ). Plan này không viết lại truyện; nó chỉ ra **làm thế nào** trên code hiện có và **thứ tự** làm.

## 1. Ánh xạ hệ thống hiện có sang Làng Gành
| Làng Gành cần | Code hiện có | Việc phải làm |
|---|---|---|
| Nhiệm vụ chính MQxx có bước, cổng, thưởng, "lỡ thì" | Chương + việc ở `progression_db.gd`, `Progress._check_chapter`, trang `quest_page.gd` | Đổi chương thành **nhiệm vụ có bước** (`steps` với `check`: `deliver`, `flag`, `stat_gte`, `visit`, `talk`, `event_done`), thêm `fallback` |
| Nhiệm vụ theo dõi TR1–TR5 | Thành tựu, `stat_value` | Nhiệm vụ không có bước, chỉ có tiến độ tính từ cờ và chỉ số |
| **Bảng nhiệm vụ phím Q** (yêu cầu mới) | Trang Nhiệm vụ trong menu E | Xem mục 2 |
| 7 công trình chung | Sổ công đức trùng tu đình (`bundle_db.gd`, `Progress.donate`, `bundle_panel.gd`, lễ khánh thành) | Thêm tiền + **cổng tim NPC** vào mỗi công trình; mỗi công trình là một marker có biến thể trên bản đồ |
| Mỏ 120 tầng, 3 khu, tầng mốc 10/40/80/120 | Mỏ 100 tầng (`mine_db.gd`, `mine_generator.gd`, trùm, thang máy, rương tầng nghỉ) | Đổi số khu và tầng; trùm thành tầng mốc truyện (rương thợ mỏ); thêm vật cản đèn/bơm/hốc |
| Câu cá: 6 vùng, khoảng 50 loài, 6 huyền thoại, Hội Thi Câu Cá | `ItemDB.FISH` (vùng/mùa/thời tiết/giờ), cần câu `RODS`, mini-game | Thêm loài biển, vùng `rocks`/`estuary`/`pier`/`reef`/`island`/`whale_cave`; cá huyền thoại có điều kiện cờ |
| Đàn dơi cấp 0–5 | Tổ ong (`orchard.gd`), cây ăn quả | Hệ thống mới `bat_colony`: cấp tăng theo mùa theo điều kiện; không bao giờ giảm |
| Rạn nhân tạo cấp 1–5 | — | Hệ thống mới `reef`: thả đá + sắt mỗi mùa → +1 cấp |
| Ghe riêng, Hòn Nghê | Đò, thuyền ra đảo (`farm_scenery.gd`) | Ghe theo cấp; điều kiện vào vùng |
| NPC, lịch trình, tim, quà, sự kiện tim | `town_db.gd`, `villager.gd`, `social.gd`, `HEART_EVENTS` | 12 NPC mới; sự kiện 2/4/6/8/10 tim; kết đôi, vòng ngọc trai, đám cưới |
| Lễ hội | `TownDB` + `festival_games.gd` | Lịch 13 lễ mới; tái dùng trò: thả hoa đăng, thả cá chép, đố đèn; trò mới: thả diều, hát bả trạo (nhịp), thi câu |
| Thời tiết, biến cố | `GameTime.weather_for` (tất định) | Thêm gió cát, sương mù, áp thấp, bão, nắng nóng như sự kiện theo ngày cố định |
| Cuộc gọi của mẹ | Thư (`mail_db.gd`) | Kiểu "cuộc gọi": hộp thoại tối, dời nếu ngủ trước 20:00 |
| Điểm Làng, 3 kết thúc | Bình bầu cuối Đông (`ProgressionDB.AWARD_*`, `play_award`) | Công thức 100 điểm, họp hội đồng Đông 20 Năm 3 |
| Chợ phiên, đơn hàng, máy chế biến, nâng cấp nhà, chuồng | Đã có | Giữ, đổi tên và đồ theo biển |
| Mở đầu MQ00 (căn hộ Hà Nội) | Màn tạo nhân vật | Một vùng nhỏ "căn hộ" trước Xuân 1; tạo nhân vật trên laptop |

## 2. Bảng nhiệm vụ (phím Q) và phần thưởng riêng
Yêu cầu người dùng: **bấm Q hiện bảng nhiệm vụ; xong mỗi nhiệm vụ có phần thưởng riêng.**

- **Phím:** action mới `quests` gán Q trong Project Settings, theo quy ước dùng action, không đọc phím trực tiếp. Q mở thẳng trang Nhiệm vụ; bấm Q hoặc Esc lần nữa thì đóng. Chặn khi `GameState.ui_open`.
- **Bố cục bảng:** khung cố định như menu E (không đổi cỡ khi đổi mục).
  - Cột trái chia ba nhóm:
    1. **Nhiệm vụ chính** đang mở (MQ);
    2. **Theo dõi** (TR1–TR5, kèm thanh tiến độ, ví dụ "Ký ức gia đình 3/7");
    3. **Nhiệm vụ phụ** (đơn hàng bảng tin, nhiệm vụ chung của nhóm khi online).
  - Cột phải là chi tiết nhiệm vụ đang chọn:
    - người giao (chân dung);
    - từng bước với dấu ✓ hoặc số đếm ("Câu cá 2/3");
    - cổng đang chặn ("Cần Ông Lực 2 tim");
    - **phần thưởng hiện trước** bằng icon và số lượng;
    - nút "Theo dõi": ghim bước kế tiếp lên góc HUD.
- **Phần thưởng riêng từng nhiệm vụ:** mỗi nhiệm vụ trong dữ liệu có trường `rewards`. Các loại thưởng:
  - vật phẩm (kèm chất lượng);
  - tiền;
  - công thức;
  - mở khóa (vùng, cửa hàng, máy);
  - tim NPC;
  - cờ truyện;
  - đồ trang trí "kỷ niệm".

  Khi xong:
  - hiện popup "Hoàn thành: <tên>" liệt kê đúng phần thưởng;
  - đồ vào túi, không vừa thì rơi xuống đất (`farm.drops.give`) như quy ước hiện tại;
  - nhiệm vụ chuyển sang mục "Đã xong" (xem lại được).

  Thưởng nhận **một lần**, ghi trong save.
- **Có thể làm ngay trên game hiện tại** (trước khi có Làng Gành): phím Q mở trang Nhiệm vụ hiện có; mỗi việc của chương (`ProgressionDB`) thêm `rewards` riêng, hiện trong trang và trao khi xong. Bản Làng Gành sau đó chỉ thay dữ liệu.
- **Test:**
  - Q mở và đóng bảng; Q không mở khi đang câu cá hoặc trong menu khác.
  - Xong một việc thì nhận đúng phần thưởng, đúng một lần; save và load lại không nhận lại.
  - Túi đầy thì đồ thưởng rơi xuống đất.

## 3. NPC
| Đợt | NPC | Ghi chú |
|---|---|---|
| Bản thử Xuân | Bà Thào, Ông Lực, Cô Mai, Tùng, Lan Anh, Ông Từ Kha, Bé Na, Hải | Đủ cho MQ01–MQ07. Bé Na, Hạnh có sẵn tên trong game hiện tại nhưng viết lại vai |
| Năm 1 | Đạt, Khuê, Hạnh, Ông Quyền | Theo dòng thời gian |
| Chỉ qua vật | Ông Bảy Thiếc | Mũ, sổ tay, ảnh, thư, bản vẽ |
| Gọi điện, về làng | Mẹ (Liên) | Cuộc gọi; vùng "căn hộ" ở MQ00; về làng ở Trung Thu |

- Ông Lực là nút cổ chai của mạch chính (5 cổng tim). Ông thích đồ dễ có từ cả 4 hoạt động (thỏi kim loại, cá nướng, rượu ngâm, phân dơi): ghi sẵn trong `love`/`like`.
- Sprite dùng bộ LimeZu Character Generator (như người chơi) thay vì sheet nông dân đổi màu, để 12 NPC khác nhau rõ.

## 4. Dữ liệu
- Giữ quy ước hiện có: **dữ liệu viết bằng `const` trong các file `scripts/data/*_db.gd`**, có test kiểm tra tính toàn vẹn. Tài liệu gợi ý JSON; đề xuất không dùng để thống nhất với code hiện tại. Nếu cần mod/DLC thì thêm bộ nạp JSON sau.
- File mới:
  - `quest_db.gd` (MQ, TR, EP, theo schema mục 10 tài liệu nhiệm vụ);
  - `event_db.gd` (sự kiện theo ngày, schema mục 11 tài liệu cốt truyện);
  - `project_db.gd` (7 công trình);
  - `bat_db.gd`;
  - `reef_db.gd`;
  - `call_db.gd` (cuộc gọi của mẹ).
- Mọi sự kiện cốt truyện **phải có** `fallback`. Có test kiểm tra không sự kiện nào thiếu (trụ cột 5).
- Chỉ số hệ thống (`mine_depth`, `bat_colony_level`, `reef_level`, `boat_level`) do một chỗ quản lý (`Progress`) và phát signal khi đổi.
- Trạng thái nhiệm vụ nằm trong `WorldState` của người chơi đó (multiplayer-plan.md mục 2), không trong trạng thái chung.

## 5. Nhịp và cân bằng
- Ngày 6:00 → 2:00. Tốc độ đồng hồ chốt ở phase 0 (6 hay 7 giây cho 10 phút).
- Đường tiến độ chuẩn: bảng 11.4 tài liệu nhiệm vụ.
- Mỗi phase nội dung có test tiến trình kiểu `progression_test.gd`: chạy giả lập người chơi bình thường qua các mùa, kiểm mốc (tầng mỏ, công trình, tim) đạt trước hạn.
- Ghi log playtest (mục 11.7) bằng `Backend` vào `user://playtest/`.
- Kinh tế: giá công trình 10–20% thu nhập mùa. Viết test kinh tế: thu nhập mô phỏng mùa Xuân đạt 6.000–8.000.

## 6. Bản thử Xuân Năm 1 (phase 3), chi tiết
| Việc | Nội dung | Verify |
|---|---|---|
| MQ00 | Căn hộ, bưu thiếp, laptop tạo nhân vật, cảnh xe khách | Chơi trong 3–5 phút |
| MQ01 | Bà Thào dẫn lên đồi, dọn 10 ô, gieo 15 hạt cải, tưới, ngủ; cuộc gọi tối ngày 1 | Test: các bước tự đánh dấu, thưởng 500 |
| MQ02 | Gặp 6 người; Ông Lực tặng cần tre, hỏi "Cháu là con nhà ai?" | Test: đủ 6 người thì có cần tre (thay thư Ông Năm hiện tại) |
| MQ03 | Câu 3 cá ở bãi đá, bán 1 cho Tùng, nấu 1 món cá | Test: thưởng công thức cá kho tiêu + 10 mồi |
| MQ04 | Mở mỏ Xuân 5, 15 quặng đồng, lò nung ở nhà, thang máy tầng 5 | Test |
| MQ05 | Hang ma với Bé Na, đếm 4 con dơi (minigame ngắn) | Test: hang dơi cấp 0 mở |
| MQ06 | Gió cát (Xuân 4), công trình 1: vườn ươm 30 cây phi lao, 2.000, Ông Lực 2 tim | Test: hàng phi lao hiện trên bản đồ; hết gió cát; +40 ô đất |
| MQ07 | Mũ thợ mỏ tầng 10, Ông Lực "Của ông Bảy đấy" | Test: TR1 1/7 |
| Lễ hội | Ra Khơi (6), Rằm Tháng Giêng (15, truyền thuyết đoạn 1), Hội Diều (24) | Test lịch |
| Mỏ | Khu Đá Ong tầng 1–20 | Test sinh tầng như mỏ hiện tại |
| Cá | 8–10 loài bãi đá | Test `roll_fish` theo vùng |

## 7. Những thứ cố ý chưa làm
- Hậu truyện EP01–EP04: chỉ để chỗ trong `quest_db.gd`.
- Kết đôi và đám cưới: sau Năm 1 (cần cầu tàu mới).
- Bản dịch.
