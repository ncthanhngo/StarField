---
title: "Vẽ lại trang trại 64×44, nhiều cây đá, bỏ rào, khởi đầu kiểu Stardew"
status: completed
created: 2026-12-09
---

# Vẽ lại trang trại

## Kết quả mong muốn
- Trang trại nhỏ hơn (64×44 ô, trước 96×56), sinh động, phủ cây lấy gỗ, đá, cành khô, gốc, cỏ dại như lúc mới nhận đất ở Stardew. Không còn rào vườn: cuốc được ở mọi ô cỏ trống, người chơi tự chọn chỗ trồng.
- Khởi đầu: cuốc, bình tưới, rìu, cuốc chim, liềm, 15 hạt củ cải. Cần câu đến theo thư Ông Năm ngày 5.
- Túi 12 ô. Ba lô 24 ô bán ở Tạp Hóa (2.000G). Gian quỹ đình nâng lên 36 ô như cũ.
- Túi đầy: đồ rơi từ cây, đá, ô đất xáo, quái, thu hoạch nằm lại trên đất, tự nhặt khi đi tới gần và túi có chỗ (như Stardew).

## Quyết định (người dùng chọn 2026-12-09)
- Kích thước khoảng 64×44.
- Giữ mọi công trình có chức năng: nhà, hòm bán, hộp thư, giếng, cây đa, cửa hàng hạt, nhà kính, chuồng gà, bãi chuồng lớn, nhà Chị Mai, hang mỏ, thuyền ra đảo xa, chòi canh, hải đăng (báo thời tiết), cối xay nước (xay bắp), cối xay gió (tưới). Bỏ hai đảo nhỏ trang trí.
- Không có vườn rào nên cối xay gió tưới các ô đất trong bán kính quanh nó.
- Túi 12 ô, mua nâng cấp. Bản lưu cũ giữ số ô đang có.

## Quyết định bổ sung (người dùng, 2026-12-09 chiều)
- Bản đồ phải có chiều sâu: các công trình đứng ở nhiều độ sâu, trên các bậc đất khác nhau, không dàn một hàng ngang.
- Trên trang trại chỉ còn ba công trình: nhà chính, chuồng gà, chuồng bò. Hình dáng khác nhau, cửa quay hướng khác nhau: nhà cửa hướng Nam, chuồng gà cửa hướng Đông, chuồng bò cửa hướng Tây (vẽ góc nhìn chéo thấy mặt hông).
- Nhà kính nằm trên trang trại dưới dạng đổ nát, đặt thợ mộc sửa lại sau (bản lưu cũ coi như đã sửa).
- Không có hàng xóm: bỏ nhà và nhân vật Chị Mai.
- Bỏ cửa hàng hạt giống trên trang trại (Tạp Hóa trong làng bán hạt). Hải đăng dời ra Hòn Đảo Xa, cối xay nước dời ra bến đò. Bỏ cối xay gió và tháp canh: Gian Ruộng Vườn thưởng mương nước tưới quanh giếng; Gian Rừng Núi tự đánh dấu đồ hái lượm trên trang trại mỗi sáng.

## Phase
1. Đồ rơi trên đất (`scenes/world/ground_items.gd`), dùng ở các chỗ trước đây làm mất đồ khi túi đầy. Lưu đồ nằm trên trang trại.
2. Túi 12 ô + ba lô; đồ khởi đầu; cần câu theo thư.
3. Bố cục 64×44 mới (`assets/maps/farm_kind.png`, `farm_height.png`), `WorldDB.MAP_SIZE`, bỏ rào, mật độ cây đá, cối xay gió tưới theo bán kính, tăng `SaveGame.LAYOUT`.
4. Sinh lại art, test ba bộ, chụp màn hình, cập nhật tài liệu.
5. Bố cục bậc thang có chiều sâu; ba công trình góc nhìn chéo (`tools/farm_building_art.gd`), nhà kính đổ nát + dịch vụ sửa; bỏ Chị Mai; dời hải đăng, cối xay nước; đổi phần thưởng cối xay gió, tháp canh.

## Tiêu chí xong
- Ba bộ test PASS trên bản commit; biên dịch sạch.
- Ảnh chụp: trang trại phủ cây đá, không còn rào, mọi công trình có chức năng vẫn vào được.
- Bản lưu cũ mở được (mặt đất dựng lại theo bố cục mới).
