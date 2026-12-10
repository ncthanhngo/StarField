---
phase: 9
title: "Lưu, test, cân bằng và tài liệu"
status: completed
effort: 5h
depends_on: [1, 2, 3, 4, 5, 6, 7, 8]
---

# Phase 9: Lưu, test, cân bằng và tài liệu

## Lưu và tương thích bản lưu cũ

Trạng thái mới, tất cả đọc bằng `.get` có giá trị mặc định:

- `Progress`: `bosses_beaten`, `mine_chests`, `stats.hearts_used`, `rest_springs_used` (theo ngày).
- `GameState`: `equipment`, `buffs`, `tool_power` có thể lên 5.

Mỏ không lưu vị trí trong tầng. Mỗi sáng hoặc khi rời mỏ thì về sảnh tầng 1, như hiện tại.

Bản lưu cũ:
- `mine_depth` = 20 giữ nguyên, nên mở được 4 điểm dừng.
- `found["nanh_chan_tinh"]` > 0 thì đánh dấu đã hạ trùm tầng 25.

## Test (`tests/gameplay_test.gd`)

Sửa các test cũ:
- trùm ở tầng 20 thành tầng 25;
- thang máy chỉ tới 20 thành tới 100;
- `monster_count` theo công thức mới.

Thêm:
1. `MineGenerator`: 100 tầng × 3 ngày đều liên thông, đủ ô sàn, có entry. Cùng ngày cùng tầng thì cùng bản đồ.
2. Bảng độ khó ở phase 1 (tầng 5, 24, 49, 74, 99).
3. Thang máy: điểm dừng theo `mine_depth`, bảng vừa màn hình, đi đúng tầng.
4. Tầng nghỉ có thang máy, rương và mạch nước.
5. Từng AI quái, đạn và phòng thủ.
6. Bốn trùm: thang chỉ hiện sau khi trùm chết, phần thưởng một lần.
7. Tim đá, trang bị, vũ khí và buff.
8. Quặng tinh kim, `min_power`, nâng cấp bậc 5.
9. Lưu rồi tải giữ đủ trạng thái mới. Bản lưu cũ (dựng tay một dictionary thiếu khóa mới) tải không lỗi.

## Cân bằng

Chơi thử bằng một kịch bản test hoặc một bản lưu thử ở 4 mốc, mỗi mốc với đồ dự kiến:

| Mốc | Đồ dự kiến | Mục tiêu |
|---|---|---|
| Tầng 20–25 | kiếm vàng hoặc búa gỗ lim, áo vảy đồng, 150 máu | hạ Chằn Tinh trong khoảng 60 giây, dùng 1–2 món |
| Tầng 45–50 | búa đá băng, giáp vảy băng chưa có (giáp 4), 180 máu | hạ Thuồng Luồng với 3–4 món |
| Tầng 70–75 | dao găm hỏa ngọc hoặc búa nham, giáp 7, 210 máu | hạ Hỏa Xà với 4–5 món |
| Tầng 95–100 | kiếm tinh kim, giáp 10–14, 250 máu, buff | hạ Hồ Tinh trong 90–150 giây |

Ghi kết quả và các hệ số đã chỉnh trong `MineDB` vào báo cáo `plans/reports/`.

## Tài liệu

- `docs/gameplay.md`: viết lại mục "Mỏ nhiều tầng" (100 tầng, 4 vùng, tầng nghỉ, thang máy, quái, trùm), thêm mục "Trang bị" (vũ khí, giáp, nhẫn, tim đá) và mục món ăn và buff. Cập nhật thành tựu và bảng Lò Rèn.
- `CLAUDE.md`: `MineDB`, `MineGenerator`, `MineFloor`, `mine_bosses.gd`, trang Trang bị, `GameState.hurt_by` và `buffs`.

## Kiểm tra cuối

- `$GODOT --headless --path . --quit-after 300` sạch lỗi. Test in `RESULT: PASS`.
- Chụp màn hình: một tầng mỗi vùng, bảng thang máy, trang Trang bị, HUD có buff, thanh máu trùm.
- So với tiêu chí chấp nhận trong `plan.md`.
