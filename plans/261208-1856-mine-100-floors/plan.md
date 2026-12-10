---
title: "Mỏ 100 tầng: bản đồ sinh ngẫu nhiên, 4 vùng, trùm mỗi vùng và tiến bộ chiến đấu"
description: "Mở rộng mỏ từ 20 lên 100 tầng với hang sinh ngẫu nhiên theo 4 vùng, độ khó tăng theo độ sâu, thang máy mỗi 5 tầng, trùm ở tầng 25/50/75/100, và các cách để người chơi mạnh lên: máu tối đa, vũ khí, giáp và nhẫn, món ăn hồi máu và buff."
status: completed
priority: P1
effort: 46h
branch: main
tags: [feature, gameplay, combat, map]
blockedBy: []
blocks: []
created: 2026-12-08
---

# Mỏ 100 tầng

## Kết quả mong muốn

Mỏ trở thành mục tiêu chơi dài hơi kiểu Stardew Valley:

- Mỏ có **100 tầng**, chia thành 4 vùng có cảnh, quặng và quái riêng.
- Mỗi lần xuống, mỗi tầng là một **hang sinh ngẫu nhiên** có hình dạng khác nhau.
- **Thang máy ghi nhớ mỗi 5 tầng** đã xuống tới (20 điểm dừng). Bảng chọn tầng vừa màn hình.
- Càng xuống sâu thì **quặng càng nhiều và quý hơn**, đá càng cứng, quái càng khó chơi.
- Mỗi vùng kết thúc bằng một **trùm**, ở tầng 25, 50, 75 và 100.
- Người chơi mạnh lên bằng:
  - máu tối đa tăng;
  - nhiều vũ khí hơn;
  - giáp và nhẫn;
  - món ăn hồi máu và buff.

Nhịp chơi dự kiến khi chơi bình thường: tới tầng 25 vào khoảng giữa mùa Xuân năm 1, tầng 50 vào mùa Hạ, tầng 75 vào mùa Thu, tầng 100 vào mùa Đông hoặc đầu năm 2. Không khóa theo lịch. Người chơi bị chặn tự nhiên vì quái và đá vùng sau cần đồ tốt hơn.

## Quyết định đã chốt (người dùng chọn ngày 2026-12-08)

- **Độ khó tăng theo độ sâu.** Không tăng theo số ngày đã chơi, không khóa vùng theo lịch.
- **Bản đồ sinh ngẫu nhiên, 4 vùng:**
  - Hang Đất (1–25)
  - Hang Băng (26–50)
  - Hang Lửa (51–75)
  - Hang Cổ (76–100)
- **Người chơi tiến bộ bằng:**
  - máu tối đa;
  - vũ khí;
  - giáp và nhẫn;
  - đồ ăn hồi máu và buff.
- **Càng sâu quặng càng nhiều, quái càng khó** (người dùng ghi thêm).
- **Trùm cuối mỗi vùng:** tầng 25, 50, 75, 100. Chằn Tinh chuyển từ tầng 20 xuống tầng 25.

## Phạm vi không làm

- Không làm mỏ đầu lâu (Skull Cavern), không làm tầng vô hạn.
- Không làm hệ thống nấu ăn riêng có bếp. Món ăn mới nằm trong tab Chế tạo, mục "Món ăn".
- Không làm vũ khí bắn xa mới. Cung vàng giữ như hiện tại.
- Không đổi phòng hang tầng 1 (`cave_interior.gd`). Tầng 1 vẫn là sảnh mỏ có thang máy và lối ra trang trại.

## Các phase

| # | Phase | Trạng thái | Effort | Phụ thuộc |
|---|---|---|---|---|
| 1 | [Dữ liệu mỏ và đường cong độ khó](phase-01-mine-data-and-difficulty.md) | pending | 4h | – |
| 2 | [Hang sinh ngẫu nhiên theo vùng](phase-02-procedural-floors.md) | pending | 9h | 1 |
| 3 | [Thang máy 20 điểm dừng và các tầng nghỉ](phase-03-lift-and-rest-floors.md) | pending | 3h | 2 |
| 4 | [Quái theo vùng và độ sâu](phase-04-monsters-by-region.md) | pending | 6h | 1, 2 |
| 5 | [Bốn trùm](phase-05-bosses.md) | pending | 6h | 4 |
| 6 | [Máu tối đa, vũ khí, giáp và nhẫn](phase-06-player-gear.md) | pending | 7h | 1 |
| 7 | [Món ăn hồi máu và buff](phase-07-food-and-buffs.md) | pending | 3h | 6 |
| 8 | [Quặng tinh kim, đá cứng và phần thưởng](phase-08-ores-and-rewards.md) | pending | 3h | 1, 6 |
| 9 | [Lưu, test, cân bằng và tài liệu](phase-09-save-tests-balance-docs.md) | pending | 5h | 1–8 |

Phase 4, 6 và 8 có thể làm song song sau phase 1 vì đụng file khác nhau. Riêng `world_db.gd` và `item_db.gd` cần làm lần lượt.

## Kiến trúc tóm tắt

```
Sảnh mỏ (cave_interior, tầng 1) ──thang/thang máy──▶ MineFloor (zone "mine", tầng 2–100)
                                                    │
  MineDB (dữ liệu: vùng, đường cong, quặng, quái) ──┤
  MineGenerator (seed = ngày × tầng) → lưới ô ──────┤→ TileMapLayer tường/sàn theo vùng
                                                    ├→ ResourceField.cave_cells = ô sàn trống
                                                    ├→ MineMonsters.spawn(tầng) + trùm
                                                    └→ thang xuống / thang máy / rương
  GameState: health, max_health (+ tim đá), defense (giáp), buffs, equipment
```

## Tiêu chí chấp nhận

- Có thể xuống tới tầng 100. Mỗi tầng 2–100 có hình hang khác nhau trong cùng ngày và luôn đi được từ chỗ vào tới thang hoặc trùm (đã kiểm tra bằng flood fill trong test).
- Thang máy hiện mọi tầng chia hết cho 5 đã tới. Bảng chọn vừa màn hình 640×360. Bản lưu cũ có `mine_depth` = 20 vẫn mở các điểm dừng 5, 10, 15, 20.
- Ở tầng 5, 25, 50, 75 và 100, chỉ số quái, máu của đá và tỉ lệ quặng đúng bảng ở phase 1.
- Tầng 25/50/75/100 có trùm. Thang xuống chỉ hiện khi trùm chết. Lần hạ đầu tiên nhận phần thưởng một lần.
- Máu tối đa tăng theo cấp Khai khoáng và theo tim đá. Giáp giảm sát thương. Hai nhẫn có tác dụng. Buff món ăn hết hạn đúng giờ trong game.
- Toàn bộ trạng thái mới (độ sâu, tim đá đã nhận, đồ đang mặc, trùm đã hạ, buff) được lưu và tải lại.
- `$GODOT --headless --path . --quit-after 300` không lỗi. `tests/gameplay_test.gd` in `RESULT: PASS`.

## Rủi ro chính

- Sinh hang ngẫu nhiên có thể tạo tầng kẹt. Cách giảm rủi ro: flood fill bắt buộc và sinh lại khi không đạt, cộng test chạy 100 tầng × vài seed.
- 100 tầng mà mỗi tầng chỉ là đập đá thì dễ nhàm. Cách giảm rủi ro: tầng nghỉ, rương, đặc trưng mỗi vùng (băng trơn, vũng lửa) và trùm.
- `ResourceField.cave_cells` và `MineMonsters` đang gắn với phòng hang cố định. Phase 2 phải tách chúng ra để dùng ô của tầng hiện tại.
