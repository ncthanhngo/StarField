---
phase: 7
title: "Thành tựu theo cấp kỹ năng và tài liệu phần nghề"
status: completed
effort: 1.5h
depends_on: [1, 2, 3, 4, 5, 6]
---

# Phase 7: Thành tựu cấp kỹ năng

## Mục tiêu

Mỗi nghề có thành tựu ở cấp 3, 5 và 10, giống cách Stardew ghi mốc. Tài liệu gameplay ghi đúng mọi thay đổi của phase 1–6.

## Thành tựu (`scripts/data/skill_db.gd`)

Thêm 12 thành tựu. Thống kê dùng `Progress.level(skill)` (thêm kiểu `"skill": "fishing", "goal": 5` vào cấu trúc thành tựu nếu chưa có).

| Nghề | Cấp 3 | Cấp 5 | Cấp 10 |
|---|---|---|---|
| Câu cá | Tay câu mới | Tay câu lành nghề | Ngư ông |
| Trồng trọt | Nhà nông tập sự | Nhà nông chăm chỉ | Lão nông tri điền |
| Lâm nghiệp | Người đi rừng | Thợ rừng | Chúa sơn lâm |
| Khai khoáng | Thợ đá | Thợ mỏ lão luyện | Vua hầm mỏ |

Giữ thành tựu cũ "một kỹ năng cấp 10". Tổng số thành tựu từ 18 thành 30.

## Tài liệu

- `docs/gameplay.md`: cập nhật Câu cá (độ khó theo cấp, kéo hoàn hảo, chất lượng, bảng 43 loài theo vùng/mùa/thời tiết/giờ), Trồng trọt (chất lượng, 20 cây), Đồ hái lượm (vùng, chất lượng, 16 món), Mỏ (đá quý), Kỹ năng (nghề Nhà thực vật mới), Thành tựu (30).
- `CLAUDE.md`: ghi chú ô túi đồ có `q` và hàm `ItemDB.sell_price`.

## Kiểm tra cuối phần nghề

- `$GODOT --headless --path . --quit-after 300` không lỗi.
- Test gameplay in `RESULT: PASS`.
- Test: đạt cấp 5 Câu cá thì mở thành tựu cấp 3 và cấp 5.
