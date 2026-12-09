# Thiết kế: tám mùa, tám chương

Tài liệu đi kèm [plan.md](plan.md). Đây là đề xuất, số liệu là bản đầu và sẽ chỉnh khi chơi thử.

## 1. Xương sống: chuỗi chương "Tám mùa ở Xóm Trăng Non"

Mỗi chương mở vào **sáng ngày 1 của mùa**, bằng một lá thư, với điều kiện chương trước đã xong. Mỗi chương có 3–5 việc. Xong chương thì có quà và mở thêm thứ mới.

Nếu xong chương sớm, phần còn lại của mùa dành cho mục tiêu phụ.
Nếu chưa xong khi hết mùa, chương vẫn mở tiếp; chương sau chỉ đợi tới đầu mùa kế tiếp.

| Mùa | Chương | Việc chính | Mở khóa khi xong |
|---|---|---|---|
| Xuân năm 1 | **1. Khai hoang** | Dọn đường vào hang. Thu hoạch 15 nông sản. Mở sổ công đức. Làm quen 8 dân làng | Ông Ba giao bảng đơn hàng ở đình |
| Hạ năm 1 | **2. Mùa nước** | Xong Gian Sông Nước hoặc Gian Ruộng Vườn. Câu 15 loài cá. Dự Vu Lan | Anh Bảy nhận xây **chuồng lớn** |
| Thu năm 1 | **3. Lửa lò rèn** | Xuống tầng 50, hạ Thuồng Luồng Băng. Có một công cụ bậc sắt. Nuôi con bò hoặc dê đầu tiên | **Máy chế biến** (chum mắm, vò rượu nếp) |
| Đông năm 1 | **4. Đêm dài** | Xong cả 5 gian và khánh thành đình. Làm ra 10 món chế biến. Dự Tiễn Ông Táo | Cảnh Tết năm 2. Mở **Chợ phiên** từ Xuân năm 2 |
| Xuân năm 2 | **5. Chợ phiên** | Bán ở chợ 4 phiên. Đón dân làng mới (Thầy Lục, thầy thuốc nam). Trồng 3 cây ăn quả | **Nhà truyền thống** mở cửa nhận cổ vật |
| Hạ năm 2 | **6. Vườn trái** | Thu hoạch quả đầu tiên. Đặt 2 tổ ong. Góp 15 cổ vật. Hạ Hỏa Xà (tầng 75) | Nâng cấp nhà lần 2: **hầm ủ** |
| Thu năm 2 | **7. Đường lên chùa** | Sửa đường lên Chùa Núi: 200 gỗ, 150 đá, 20 tinh kim. Đón 2 dân làng mới. Ủ một món hảo hạng | Vùng **Chùa Núi**: câu cá suối núi, đồ hái lượm núi, bàn thờ đổi đồ |
| Đông năm 2 | **8. Hội làng lớn** | Hạ Hồ Tinh Chín Đuôi. Có 10 tim với 5 người. Đóng góp cho Hội làng (đủ một mâm sản vật từ cả 4 mùa) | **Bình bầu nông hộ tiêu biểu** vào Đông 28. Cảnh **Tết năm 3** vào sáng Xuân 1 |

Vì sao không ai xong trước năm 2: chương 8 mở sớm nhất vào Đông 1 năm 2. Bình bầu cố định vào Đông 28. Phần lớn việc của chương 5–8 cũng cần thời gian thật: cây ăn quả mất 28 ngày, ủ hảo hạng mất 28 ngày, dân làng mới chỉ đến từ năm 2.

## 2. Nội dung bổ sung

### A. Chuồng lớn và vật nuôi (phase 3)

- **Chuồng lớn** do Anh Bảy xây, mở từ chương 2: 6.000G + 300 gỗ + 100 đá, xây trong 3 ngày. Đặt ở bãi cỏ phía Đông, cần một marker mới trong `farm_kind.png`.
- **Vật nuôi:** bò 1.500G cho sữa mỗi ngày, dê 2.000G cho sữa dê cách ngày. Con vật nhỏ cần 10 ngày mới cho sữa. Vuốt ve mỗi ngày thì tình cảm tăng, và tình cảm làm sữa ra chất lượng cao hơn.
- **Nâng cấp chuồng gà:** 4 lên 8 ổ, 4.000G + 150 gỗ. Có thêm **vịt** (800G, trứng vịt). Từ năm 2, thỉnh thoảng có **lông vịt**.
- **Vì sao kéo dài:** một chuồng đầy cần khoảng 12.000G tiền giống. Sữa chất lượng vàng cần khoảng một mùa chăm.

### B. Máy chế biến và hầm ủ (phase 4)

| Máy | Công thức chế tạo | Đầu vào → đầu ra | Thời gian | Ghi chú |
|---|---|---|---|---|
| Chum mắm | 30 gỗ, 20 đá, 1 quặng sắt | 3 cá → nước mắm | 7 ngày | Giá ×2,5 tổng giá cá |
| Vò rượu nếp | 20 gỗ, 1 quặng đồng, 1 thạch anh | trái cây hoặc bắp → rượu | 5 ngày | Ủ thêm trong hầm thì lên bậc chất lượng |
| Nồi nấu đường | 40 đá, 10 than | 3 mía → đường thốt nốt | 2 ngày | Dùng trong món ăn và quà |
| Lò sấy | 30 gỗ, 30 đá, 5 than | cá, trái cây hoặc nấm → đồ sấy | 1 ngày | Món ăn đi đường hồi nhiều thể lực |
| Máy làm phô mai, bơ | 50 gỗ, 2 quặng vàng | sữa → phô mai | 3 ngày | Mở cùng chuồng lớn |

- **Hầm ủ** (nâng cấp nhà lần 2) nhận rượu nếp và phô mai. Mỗi 14 ngày lên một bậc chất lượng: thường → bạc → vàng → **hảo hạng** (sao đỏ, giá ×2).
- Hảo hạng chỉ có qua hầm, nên sớm nhất là Thu năm 2.

### C. Cây ăn quả và tổ ong (phase 5)

- Cây non bán ở Tạp Hóa từ chương 5, giá 2.000–4.000G. Mỗi cây cần 28 ngày để lớn và phải có 3×3 ô trống quanh gốc. Cây lớn thì ra quả mỗi ngày trong mùa của nó. Mỗi năm thêm một tuổi, quả tốt hơn một bậc (tối đa vàng).

| Cây | Mùa ra quả | Giá quả |
|---|---|---|
| Vải | Hạ | 90 |
| Nhãn | Hạ | 80 |
| Xoài | Hạ | 120 |
| Bưởi | Thu | 110 |
| Hồng | Thu | 100 |
| Quất | Đông | 60 (cũng là quà Tết) |

- **Tổ ong:** công thức 40 gỗ + 8 nhựa cây + 1 than. Cứ 4 ngày cho mật. Đặt gần hoa thì mật đắt hơn. Mùa Đông không có mật.
- **Vì sao kéo dài:** trồng sớm nhất là Xuân năm 2, nên đủ 6 loại quả muộn nhất là Đông năm 2. Quả chất lượng vàng cần cây 2 tuổi, tức sau năm 2. Đây là mục tiêu tùy chọn cho người chơi tiếp sau khi kết.

### D. Nhà truyền thống làng (phase 6)

- Mở ở chương 5. Đây là gian phụ cạnh đình, có tủ trưng bày.
- **40 cổ vật**, mỗi món một câu chuyện ngắn. Ví dụ: mảnh trống đồng, tiền đồng cổ, ấn gỗ, bình gốm men lam, tượng gỗ, lưỡi cày cũ, mũi tên đồng.
- **Nguồn:**
  - đào "ô đất xáo" ở trang trại, rừng và cồn bằng cuốc;
  - rương ở mỏ;
  - câu được rác cổ;
  - quà của dân làng mới.
- Mỗi mốc 10, 20, 30, 40 món có quà:
  - 10 món: công thức máy;
  - 20 món: nhẫn may mắn;
  - 30 món: tượng đặt trang trí;
  - 40 món: danh hiệu và 10.000G.
- Khoáng sản và cá đã có trong Bộ sưu tập. Nhà truyền thống chỉ nhận cổ vật, để không trùng với Bộ sưu tập.

### E. Chợ phiên và bảng đơn hàng (phase 7)

- **Bảng đơn hàng ở đình** (từ chương 1): mỗi thứ Hai có 3 đơn mới, ví dụ "Cô Lan cần 5 cà chua bạc trong 4 ngày". Xong đơn thì được tiền và tình bạn. Đây là nội dung lặp vô hạn, dùng làm mục tiêu phụ.
- **Chợ phiên Chủ nhật** (từ Xuân năm 2) ở quảng trường, 8:00–14:00:
  - người chơi có sạp, bày tối đa 6 món;
  - dân làng tới mua, giá ×1,2 nếu đúng thứ họ thích;
  - có 2 thương lái lạ, mỗi tuần bán một món hiếm như hạt giống trái mùa, cây non hay cổ vật.
- Từ năm 2, **lễ hội có biến thể**: trò chơi giữ nguyên nhưng giải khác và câu đố đèn khác. Thêm vào `TownDB` dạng `[năm 1, năm 2+]`.

### F. Dân làng mới năm 2 (phase 8)

| Người | Đến | Ở đâu | Vai trò |
|---|---|---|---|
| Thầy Lục (thầy thuốc nam) | Xuân năm 2 | Căn nhà trống ở đường 3 | Bán thuốc từ đồ hái lượm. Giao việc tìm thảo dược hiếm |
| Chị Thoa (thợ gốm) | Thu năm 2 | Lò gốm ven sông | Mua đất sét. Đổi cổ vật trùng lấy đồ gốm trang trí |
| Sư Tịnh | Thu năm 2 | Chùa Núi | Bàn thờ đổi đồ. Kể chuyện cổ tích về các trùm mỏ |

- Ba người mới chỉ có thể đạt 10 tim từ Đông năm 2 trở đi, vì quà giới hạn 2 lần/tuần.
- Thêm **sự kiện 8 tim và 10 tim** cho cả 11 người. Sự kiện 10 tim của dân làng cũ chỉ mở từ năm 2 (gắn với chương 5–8).

### G. Nâng cấp nhà (phase 9)

| Bậc | Giá | Mở khi | Thêm gì |
|---|---|---|---|
| 1 | 10.000G + 300 gỗ | Chương 2 | **Bếp**: nấu món ăn ở bếp thay vì menu chế tạo. Có công thức mới học từ thư và từ tim |
| 2 | 30.000G + 150 gỗ lim | Chương 6 | **Hầm ủ** và gian thờ (thắp nhang mỗi ngày được buff nhỏ) |
| 3 | 60.000G | Chương 8 | Nhà ngói ba gian (đổi sprite), thêm phòng, chỗ treo danh hiệu |

### H. Kết: Bình bầu và Tết năm 3 (phase 10)

- **Đông 28 năm 2**, Ông Ba và các cụ trong làng bình bầu nông hộ tiêu biểu. Chấm điểm theo:
  - tổng tiền đã kiếm;
  - cấp kỹ năng;
  - số người 8 tim trở lên;
  - các bộ sưu tập;
  - công trình đã xây;
  - các chương đã xong.
- Có 4 mức bằng khen: 1–4 bông lúa. Bằng khen treo trong nhà.
- Chưa đạt 4 bông thì năm sau được bình bầu lại vào cùng ngày.
- **Sáng Xuân 1 năm 3:** cảnh Tết năm 3, cả làng tới chúc Tết ở trang trại. Thư cảm ơn. Thành tựu "Hai năm bên sông".
- Sau đó game chơi tiếp, sổ tay ghi "Đã xong cốt truyện".

## 3. Thay đổi cân bằng nội dung có sẵn (phase 2)

| Chỗ | Hiện nay | Đề xuất | Lý do |
|---|---|---|---|
| Quà tặng | mỗi người 1 món/ngày | Thêm giới hạn 2 món/tuần, sinh nhật không tính | Tình bạn trải ra khoảng 1,5 năm thay vì 1 mùa |
| Sự kiện tim | 3, 6, 9 | Thêm 8 và 10. Sự kiện 10 tim chỉ mở từ năm 2 | Có thứ để chờ ở năm 2 |
| Quỹ Làng | 2.500 / 5.000 / 10.000G | Giữ nguyên | Vẫn là mục tiêu tiền của năm 1 |
| Thành tựu | 38, đa số xong ở năm 1 | Thêm khoảng 15 thành tựu năm 2: cây ăn quả, hảo hạng, cổ vật, chợ, chương 8, "Hai năm bên sông" | Có mốc để đuổi theo |
| Thư | 8 lá trong tuần đầu | Thêm thư đầu mỗi mùa (chương), thư sinh nhật, thư từ dân làng mới | Lịch có nhịp |
| Mỏ | xong tầng 100 trong năm 1 | Giữ nguyên. Chương 8 yêu cầu hạ Hồ Tinh, nên ai chậm vẫn có lý do xuống mỏ ở năm 2 | Không làm mỏ vô hạn |

## 4. Bản đồ nhịp: mỗi mùa có gì mới

```
Năm 1  Xuân  ── trang trại, làng, đình, hang, rừng, bến đò ──── (đã có)
       Hạ    ── bảng đơn hàng; cồn và thác thành nơi câu chính
       Thu   ── chuồng lớn, bò và dê; chum mắm, vò rượu
       Đông  ── đình khánh thành; cảnh Tết
Năm 2  Xuân  ── chợ phiên Chủ nhật; Thầy Lục; cây ăn quả; nhà truyền thống
       Hạ    ── quả đầu tiên; tổ ong; hầm ủ
       Thu   ── đường lên Chùa Núi (vùng mới); Chị Thoa, Sư Tịnh; đồ hảo hạng
       Đông  ── Hội làng lớn; bình bầu Đông 28 → Tết năm 3
```

Mục tiêu phụ có lúc nào cũng được, không khóa lịch: bảng đơn hàng, Bộ sưu tập cá và khoáng sản, mỏ, kỹ năng, tình bạn, nâng cấp công cụ.
