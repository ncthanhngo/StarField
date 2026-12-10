# LÀNG VĨNH HY — Cốt truyện & Dòng thời gian sự kiện

> Tên tạm: **Làng Vĩnh Hy** · Thể loại: mô phỏng nông trại / đời sống, làng chài ven biển · Phiên bản tài liệu: v2 (viết lại cho bối cảnh ven biển)
> Hoạt động chính: **trồng trọt · câu cá · đào mỏ · hang dơi**
> Phạm vi: cốt truyện chính, nhân vật, lịch lễ hội, dòng thời gian sự kiện 3 năm, điều kiện kích hoạt, gợi ý cấu trúc dữ liệu cho Godot.

---

## 0. Tóm tắt một đoạn

Người chơi là một người trẻ kiệt sức ở Hà Nội. Trong ngăn kéo của mẹ, người chơi tìm thấy một tấm bưu thiếp cũ in hình **Làng Vĩnh Hy**, một làng chài nằm dưới mỏm đá nhô ra biển. Không nói với mẹ, người chơi đăng ký chương trình **"Về Làng"** của xã và được giao khoán **3 năm** một mảnh nông trại bỏ hoang trên đồi sau làng. Nông trại có một hang dơi, và ngay sát đó là cửa một **mỏ thiếc cũ** đóng cửa từ 30 năm trước. Làng đang chết dần: bãi cát bị xói, rạn san hô chết, cá ít đi, người trẻ bỏ đi. Cả làng thờ **Cá Ông** (cá voi), nhưng 12 năm nay Ông không về vùng biển này nữa. Trong 3 năm, người chơi trồng trọt, câu cá, đào mỏ, chăm đàn dơi và khôi phục các công trình chung. Dần dần người chơi phát hiện nông trại chính là nhà của **ông ngoại**, người cai mỏ từng bị cả làng đổ lỗi cho vụ sập mỏ. Mạch truyện chính đi đến hai đích: **minh oan cho ông ngoại** và **làm cho biển sống lại để Cá Ông quay về**. Cuối năm thứ 3, hội đồng làng họp xét có giao đất lâu dài cho người chơi không. Không có kết thúc xấu.

---

## 1. Trụ cột cốt truyện

| # | Trụ cột | Ý nghĩa | Câu hỏi kiểm tra khi viết sự kiện |
|---|---|---|---|
| 1 | **Đất – biển – mỏ – hang là một hệ sinh thái** | Mỗi hoạt động nuôi hoạt động khác: đá và sắt từ mỏ dựng rạn cá, phân dơi nuôi ruộng, nông trại nuôi làng khi biển mất mùa | Sự kiện này có nối ít nhất hai hoạt động với nhau không? |
| 2 | **Làng thay đổi nhìn thấy được** | Công sức người chơi phải hiện ra trên bản đồ: hàng phi lao, rạn cá, cầu tàu, đàn dơi bay lúc hoàng hôn | Sau sự kiện, đi ngang qua có *thấy* khác không? |
| 3 | **Không có phản diện** | Xung đột đến từ nghèo khó, thiên tai và những lựa chọn sai trong quá khứ | Người đối lập có lý do chính đáng không? |
| 4 | **Hai bí mật gia đình** | Ông ngoại là ai, và vì sao mẹ bỏ làng đi. Hé lộ dần qua đồ vật, chủ yếu tìm thấy **dưới mỏ và trong hang dơi** | Mảnh ký ức này đến từ một vật hay một người cụ thể chứ không phải lời dẫn truyện? |
| 5 | **Không trừng phạt** | Lỡ lễ hội hay sự kiện thì năm sau vẫn còn; không có kết thúc thất bại | Người chơi có thể mất vĩnh viễn thứ gì không? Nếu có thì sửa. |

### 1.1 Khác biệt cố ý so với Stardew Valley

Bộ hoạt động trồng trọt, câu cá, đào mỏ, hang dơi gần như trùng hoàn toàn với Stardew, nên sự khác biệt phải đến từ **câu chuyện, bối cảnh và cách các hoạt động nối với nhau**.

| Stardew Valley | Làng Vĩnh Hy | Lý do |
|---|---|---|
| Thừa kế nông trại của ông, biết ngay từ đầu | Nhận **khoán đất 3 năm**; giữa Năm 1 mới phát hiện đây là nhà ông ngoại (twist) | Biến mô-típ thừa kế thành bí ẩn |
| Mỏ là nơi lấy quặng và chiến đấu | Mỏ là **hiện trường vụ sập 30 năm trước**; các tầng mốc (40, 80, 120) chứa bằng chứng minh oan cho ông ngoại | Đào mỏ cũng là điều tra |
| Hang trên nông trại: chọn **dơi hoặc nấm** | Không có lựa chọn. **Đàn dơi lớn dần** theo cách người chơi làm nông (không thuốc trừ sâu, trồng cây trái); dơi thụ phấn cho thanh long | Một hệ thống sinh thái thay cho một lựa chọn một lần |
| Joja là phe đối lập | Công ty Biển Vàng đề xuất mở lại mỏ và hút cát; mang lại việc làm thật; người chơi định hình cách làm | Không có phản diện |
| Junimo và Community Center | **7 công trình chung** do dân làng tự góp công; đích cuối là **Lăng Ông** và cảnh Cá Ông về | Văn hóa thờ Cá Ông của làng chài Việt |
| Lễ hội kiểu phương Tây | Tết, Lễ Ra Khơi, **Lễ Cầu Ngư**, Đoan Ngọ, Trung Thu, Ông Táo | Bản sắc riêng |

---

## 2. Bối cảnh

### 2.1 Làng Vĩnh Hy
Làng chài khoảng 60 hộ, nằm dưới một **gành đá** nhô ra biển (lấy cảm hứng từ dải ven biển miền Trung). Phía sau làng là đồi đất cát đỏ, phía Nam là bãi cát dài, ngoài khơi có một hòn đảo nhỏ.

| Vùng | Mô tả | Hoạt động | Mở khi nào |
|---|---|---|---|
| **Nông trại trên đồi** | Đất cát đỏ, nhà ngói cũ, giếng. Cát bay từ bãi vào ruộng | Trồng trọt, chăn nuôi | Ngày 1 |
| **Hang dơi** | Trong vách đá ở góc nông trại; mới đầu chỉ còn vài con dơi | Chăm đàn dơi, lấy phân dơi | Ngày 1 (Bé Na dẫn vào ở Xuân 8) |
| **Làng & bến ghe** | Chợ cá, trạm y tế, quán Tùng, lò rèn kiêm xưởng ghe, Lăng Ông | Xã hội, mua bán | Ngày 1 |
| **Mỏ Vĩnh Hy** | Mỏ thiếc cũ trong lòng gành đá, 120 tầng chia 3 khu | Đào mỏ, chiến đấu nhẹ, điều tra | Xuân 5, Năm 1 |
| **Bãi đá phía Bắc & vịnh Vĩnh Hy** | Vũng đá, cửa sông đổ ra biển | Câu cá, nhặt ốc, rong | Xuân Năm 1 (bãi đá), Hạ Năm 1 (vịnh Vĩnh Hy) |
| **Bãi Nam** | Bãi cát dài bị xói, rạn san hô chết ngoài xa | Câu cá biển, nơi dựng rạn nhân tạo | Hạ Năm 1 |
| **Hòn Nghê** | Đảo nhỏ ngoài khơi, rừng nhỏ, bãi đá ngầm | Câu cá biển sâu, hái lượm hiếm | Năm 2, sau khi có ghe riêng |
| **Hang Ông** | Hang biển dưới đáy mỏ (tầng 120), nghe tiếng sóng trên đầu | Cá huyền thoại, cảnh truyện | Đông Năm 2 |

### 2.2 Lịch sử làng (người chơi khám phá dần)
- **~40 năm trước:** Làng Vĩnh Hy trù phú nhờ biển nhiều cá và mỏ thiếc. Ông **Bảy Thiếc** (ông ngoại người chơi) là cai mỏ, nổi tiếng cẩn thận, hay cắm **mốc an toàn** trong lò.
- **30 năm trước:** Chủ mỏ ép thợ đào vượt mốc. Ông Bảy từ chối ký lệnh, nhưng lò vẫn bị đào. Lò sập. Không ai chết nhưng nhiều người bị thương, mỏ đóng cửa, cả làng mất việc. Chủ mỏ bỏ đi và đổ lỗi cho ông Bảy. Ông Bảy không cãi một lời, vì tự trọng và vì không có giấy tờ chứng minh.
- Cùng năm đó, **Liên** (con gái ông Bảy, 19 tuổi) cãi nhau với cha vì ông không chịu tự bảo vệ mình. Gia đình bị cả làng xa lánh, Liên bỏ đi Hà Nội và không bao giờ quay lại.
- **15 năm trước:** Tàu ngoài đến đánh cá bằng lưới vét và mìn, rạn san hô chết. Một công ty hút cát ở Bãi Nam làm bãi xói lở.
- **12 năm trước:** Lần cuối cùng có người thấy Cá Ông ngoài khơi.
- **2 năm trước:** Ông Bảy mất. Nông trại trên đồi bỏ hoang, xã thu hồi và đưa vào chương trình "Về Làng".
- **Hiện tại:** Làng còn chủ yếu người già và trẻ nhỏ. Bà Thào, trưởng thôn, cố kéo người trẻ về.

### 2.3 Truyền thuyết Cá Ông
> *"Ông cứu người trên biển. Người giữ biển cho con cháu Ông. Biển còn cá thì Ông còn về."*

- Làng Vĩnh Hy có **Lăng Ông** thờ bộ xương một con cá voi dạt vào bờ cách đây hơn 40 năm. Ông Từ Kha giữ lăng.
- Truyền thuyết được kể làm 3 đoạn, mỗi năm một đoạn vào Rằm Tháng Giêng (xem dòng thời gian).
- **Sự thật (người chơi hiểu ra ở Năm 3):** cá voi bỏ vùng biển này vì hết cá và rạn chết. Rạn sống lại thì cá về, cá về thì Ông về. Truyền thuyết không sai, chỉ được kể bằng ngôn ngữ khác.
- **Yếu tố huyền bí duy nhất (để mơ hồ):**
  - Từ tầng 81 trở xuống trong mỏ, thỉnh thoảng nghe **tiếng hát cá voi vọng qua đá**.
  - Có những sáng sương mù, người chơi thấy một ông già đứng mũi một chiếc ghe ngoài khơi, giống người trong tấm ảnh cũ. Game không bao giờ giải thích.

---

## 3. Nhân vật

### 3.1 Người chơi
- Khoảng 28 tuổi, giới tính và tên tự chọn. Từng làm văn phòng ở Hà Nội, nghỉ việc vì kiệt sức.
- Mẹ (**Liên**) sống ở Hà Nội, không biết người chơi đã đi Làng Vĩnh Hy cho đến cuộc gọi tối ngày 1.

### 3.2 NPC chính (12 người)

**Có thể kết đôi (6 người, không phụ thuộc giới tính người chơi):**

| Nhân vật | Vai | Tính cách | Cung truyện (khép lại ở 10 tim) | Gắn với hoạt động |
|---|---|---|---|---|
| **Hải** | Tình nguyện viên khôi phục san hô, kiêm nghiên cứu dơi | Ít nói, kiên nhẫn | Làng cũ của anh mất rạn vì đánh mìn → cùng người chơi dựng rạn nhân tạo | Câu cá, hang dơi |
| **Đạt** | Sinh viên kỹ thuật mỏ, con nhà thợ mỏ | Nhiệt tình, nóng vội | Muốn mở lại mỏ để thanh niên có việc → học cách làm an toàn, hòa giải với Ông Lực | Đào mỏ |
| **Lan Anh** | Bác sĩ trạm y tế xã, lên theo nghĩa vụ 2 năm | Thẳng tính, hoài nghi | Định đi khi hết nghĩa vụ → ở lại | — |
| **Khuê** | Họa sĩ kiêm vlogger, thuê phòng ở homestay | Sôi nổi, sợ cam kết | Quay làng để câu view → làm phim tài liệu thật | — |
| **Hạnh** | Cô giáo điểm trường | Ấm áp, cứng rắn | Điểm trường sắp bị sáp nhập → giữ được trường | — |
| **Tùng** | Chủ quán hải sản kiêm homestay | Hài hước, giấu buồn | Nợ nần vì vắng khách → mở bếp cộng đồng | Câu cá, trồng trọt (nguyên liệu) |

**Không kết đôi:**

| Nhân vật | Vai | Cung truyện |
|---|---|---|
| **Bà Thào** | Trưởng thôn | Đặt cược uy tín vào chương trình "Về Làng"; chủ trì buổi minh oan và cuộc họp cuối Năm 3 |
| **Ông Lực** | Thợ rèn kiêm thợ đóng ghe, từng là thợ mỏ dưới quyền ông Bảy | Bạn thân thời trẻ của Liên. Biết sự thật vụ sập mỏ nhưng 30 năm không dám nói |
| **Cô Mai** | Chủ tạp hóa (hạt giống) | Con trai đi làm Hàn Quốc; mong con về |
| **Ông Từ Kha** | Người giữ Lăng Ông, kể truyền thuyết | Người cuối cùng còn nhớ Cá Ông |
| **Bé Na** | Học sinh 9 tuổi, cháu cô Mai | Sợ dơi, về sau thành "người đếm dơi" của nông trại |
| **Ông Quyền** | Giám đốc công ty Biển Vàng | Đề xuất mở lại mỏ và hút cát; xuất thân thợ mỏ nghèo, tin công nghiệp là lối thoát |
| **Ông Bảy Thiếc** *(đã mất)* | Ông ngoại người chơi, cai mỏ cũ | Chỉ xuất hiện qua đồ vật: mũ thợ mỏ, 2 quyển sổ tay, lá thư, bản vẽ mỏ |

### 3.3 NPC phụ (gợi ý, dùng lại sprite)
Các ngư dân già ở bến, bà bán cá chợ sáng, bác lái xe khách, khách du lịch, cán bộ biên phòng, con trai cô Mai (xuất hiện ở Năm 3).

---

## 4. Cấu trúc thời gian

| Đơn vị | Độ dài | Ghi chú |
|---|---|---|
| Ngày | 6:00 → 2:00 sáng (tối đa 12 phút thật; trung bình 8,5–10,5 phút, xem phần cân bằng trong tài liệu nhiệm vụ) | Quá 2:00 thì ngất, sáng hôm sau tỉnh ở nhà, mất một ít tiền |
| Tuần | 7 ngày; **Chủ Nhật là chợ phiên** (sau khi mở khóa) | |
| Mùa | 28 ngày × 4 mùa | |
| Năm | 112 ngày | Ngày 1 Xuân từ Năm 2 trở đi là **Mùng 1 Tết** |
| Mạch chính | 3 năm (Hồi 1–2–3) | Sau Năm 3 vẫn chơi tiếp không giới hạn |

**Nhịp hoạt động theo mùa:** mỗi mùa có một hoạt động "chính" để người chơi luân chuyển tự nhiên.

| Mùa | Thời tiết | Hoạt động nổi bật | Biến cố thời tiết |
|---|---|---|---|
| Xuân | Nồm, sương mù, gió cát | Trồng trọt, câu ở bãi đá | Gió cát làm hỏng cây non nếu chưa có phi lao |
| Hạ | Nắng gắt, giông chiều | Câu cá biển, câu mực đêm, dơi sinh sản | Nắng nóng kéo dài (Năm 2) |
| Thu | **Mùa bão** | Thu hoạch, Hội Thi Câu Cá | Áp thấp (Năm 1), **bão lớn** (Năm 2) |
| Đông | Gió mùa Đông Bắc, biển động | **Mùa đào mỏ** (ghe nhỏ không ra khơi xa được) | Biển động: đóng các vùng câu xa |

---

## 5. Lịch lễ hội cố định (lặp lại hằng năm)

| Mùa · Ngày | Lễ hội | Hoạt động | Phần thưởng / ý nghĩa |
|---|---|---|---|
| Xuân 1 *(từ Năm 2)* | **Tết Nguyên Đán** | Xông đất, lì xì Bé Na, gói bánh tét | NPC được xông đất +1 tim |
| Xuân 6 | **Lễ Ra Khơi** | Ghe trong làng ra biển chuyến đầu năm, cúng ở bến | Mở bán mồi câu đặc biệt của mùa |
| Xuân 15 | **Rằm Tháng Giêng** | Thả hoa đăng trên biển | Ông Từ Kha kể một đoạn truyền thuyết Cá Ông |
| Xuân 24 | **Hội Diều Bãi Nam** | Thi thả diều trên bãi cát | Đồ trang trí; sự kiện hẹn hò nhẹ |
| Hạ 5 | **Tết Đoan Ngọ** | Ăn hoa quả "giết sâu bọ" | Bán thuốc trừ sâu thảo mộc (an toàn cho dơi) |
| Hạ 16 | **Lễ Cầu Ngư** | Lễ lớn nhất làng: rước, hát bả trạo, cúng Cá Ông | **Đỉnh cốt truyện ở Năm 3** |
| Hạ 24 | **Đêm Câu Mực** | Ra ghe câu mực đêm cùng một NPC | Sự kiện hẹn hò chính |
| Thu 10 | **Hội Thi Câu Cá** | Thi câu ở cầu tàu, tính tổng trọng lượng | Cần câu đặc biệt |
| Thu 15 | **Trung Thu** | Rước đèn, phá cỗ với lũ trẻ | Cung truyện Hạnh / Bé Na; mẹ về (Năm 2–3) |
| Thu 25 | **Hội Chợ Nông–Ngư Sản Huyện** | Trưng bày nông sản, cá, khoáng vật để chấm điểm | Tiền thưởng, điểm làng |
| Đông 12 | **Ngày Ghe Về** | Ghe đi đánh xa và người đi làm ăn xa về làng tránh mùa biển động | NPC "về quê" xuất hiện |
| Đông 23 | **Ông Công Ông Táo** | Thả cá chép ở vịnh Vĩnh Hy | Bà Thào nhận xét tiến độ năm (không chấm điểm) |
| Đông 28 | **Tất Niên & Giao Thừa** | Ăn tất niên ở nhà NPC thân nhất | Chuyển năm; cảnh tóm tắt năm |

---

## 6. Hệ thống cốt lõi gắn với cốt truyện

### 6.1 Bảy công trình chung
Mỗi công trình cần **vật phẩm + tiền + công của một NPC** (phải đạt số tim tối thiểu). Các yêu cầu được trộn để buộc người chơi dùng cả bốn hoạt động.

| # | Công trình | Mở yêu cầu | Cần | Mở khóa |
|---|---|---|---|---|
| 1 | **Hàng phi lao chắn cát** | Năm 1, Xuân 10 | 30 cây phi lao con (trồng trong vườn ươm), 2.000đ*, Ông Lực 2 tim | Hết gió cát; mở rộng ruộng phía biển |
| 2 | **Chợ cá sáng & chợ phiên** | Năm 1, Hạ 1 | Nông sản 3 loại + cá 6 loại, 5.000đ, Cô Mai 3 tim | Chợ Chủ Nhật, giá bán tốt hơn |
| 3 | **Điểm trường** | Năm 1, Thu 1 | Gỗ, 10 khoáng vật từ mỏ, Hạnh 3 tim | Tủ trưng bày khoáng vật/cá (sưu tầm) |
| 4 | **Xưởng đóng ghe** | Năm 2, Xuân 10 | Gỗ, 30 thỏi đồng + 20 thỏi sắt, 15.000đ, Ông Lực 5 tim | **Ghe riêng**; mở Hòn Nghê |
| 5 | **Rạn nhân tạo** | Năm 2, Hạ 1 | 300 đá + 50 thỏi sắt (từ mỏ), xác ghe cũ, Hải 4 tim | Cá rạn, cá hiếm; **cấp rạn 1→5** tăng dần theo mùa |
| 6 | **Cầu tàu mới** | Năm 2, Thu (sau bão) | Gỗ, đá, toàn làng góp công | Bến lớn, ghe khách, khu câu cầu tàu |
| 7 | **Trùng tu Lăng Ông** | Năm 3, Xuân 5 | Gỗ quý, 5 đá quý từ mỏ, 3 cá hiếm, toàn làng góp | Điều kiện cho cảnh Cá Ông về |

*\*Đơn vị tiền tạm, cân bằng lại sau.*

### 6.2 Đàn dơi (thay cho lựa chọn "dơi hay nấm")
- **Cấp đàn dơi 0 → 5.** Bắt đầu ở cấp 0 (chỉ còn vài con).
- **Tăng cấp bằng:** trồng cây ăn trái quanh nông trại, không dùng thuốc trừ sâu hóa học trong mùa, treo hộp dơi (Ông Lực rèn), không đào phá ngách hang trong mùa Hạ (mùa sinh sản).
- **Lợi ích theo cấp:**

| Cấp | Lợi ích |
|---|---|
| 1 | Rơi phân dơi (phân bón tốt) mỗi sáng |
| 2 | **Thanh long đậu trái** (dơi thụ phấn ban đêm); ít sâu bệnh trên nông trại |
| 3 | Rơi trái cây rừng; cảnh đàn dơi bay ra lúc hoàng hôn |
| 4 | Phân dơi cao cấp (cây lớn nhanh hơn) |
| 5 | Mở ngách sâu nối vào mỏ tầng 40 (lối tắt); Bé Na thành "người đếm dơi" |

- Đàn dơi **không bao giờ giảm cấp**. Phun thuốc chỉ làm chậm việc tăng cấp trong mùa đó (trụ cột 5).

### 6.3 Mỏ Vĩnh Hy: 120 tầng, 3 khu, 3 tầng mốc truyện

| Khu | Tầng | Tài nguyên | Sinh vật | Mốc truyện |
|---|---|---|---|---|
| **Đá Ong** | 1–40 | Đồng, sắt, đá | Cua đá, dơi mỏ | Tầng 10: mũ thợ mỏ · Tầng 40: sổ tay quyển 1 |
| **Thạch Anh** | 41–80 | Bạc, thạch anh, đá quý | Rết hang, slime khoáng | Tầng 80: sổ tay quyển 2 |
| **Dưới Biển** | 81–120 | Thiếc, ngọc trai hóa thạch | Sứa hang, cua ẩn sĩ khổng lồ | Tầng 120: bản vẽ mỏ gốc, lối ra Hang Ông |

Chiến đấu nhẹ, có thể tùy chọn mức độ khó. Thang máy mở ở mỗi tầng chia hết cho 5.

### 6.4 Câu cá: 6 vùng, 6 cá huyền thoại

| Vùng | Cá huyền thoại | Điều kiện |
|---|---|---|
| Bãi đá phía Bắc | Cá Mú Đá Già | Xuân, mưa |
| Vịnh Vĩnh Hy | Cá Chình Bông | Đêm, Hạ |
| Cầu tàu | Cá Thu Vua | Thu, sau Hội Thi Câu Cá |
| Rạn nhân tạo | Cá Bò Hòm Vàng | Rạn cấp 4 trở lên |
| Hòn Nghê | Cá Ngừ Đại Dương | Ghe cấp 2 |
| Hang Ông | Cá Mặt Trăng | Đông, sau khi mở Hang Ông |

---

## 7. Dòng thời gian chi tiết

Ký hiệu: 📜 Cốt truyện chính · 🎉 Lễ hội · ❤️ NPC/tình cảm · 🔓 Mở khóa · 🌧 Thời tiết/biến cố · 📞 Cuộc gọi của mẹ · ⛏ Mỏ · 🦇 Hang dơi · 🎣 Câu cá

### NĂM 1 — HỒI 1: "VỀ LÀNG"
*Mục tiêu cảm xúc: lạ lẫm, vất vả, tò mò về mỏ và hang. Kết thúc bằng việc biết mình thực sự là ai ở đây.*

#### Xuân, Năm 1
| Ngày | Loại | Sự kiện | Điều kiện / Ghi chú |
|---|---|---|---|
| 1 | 📜 | **Đến làng.** Xe khách thả người chơi ở ngã ba trong gió cát. Bà Thào đón, dẫn lên đồi: *"Đất nhà ông Bảy, bỏ hoang hai năm rồi."* Nhận cuốc, bình tưới, 15 hạt cải | Cảnh mở đầu (khoảng 3 phút). Người chơi chưa biết ông Bảy là ai |
| 1 | 📞 | Mẹ gọi, hoảng hốt khi biết con ở Làng Vĩnh Hy: *"Sao con lại lên đó?"* rồi cúp máy | Tối ngày 1 |
| 2 | 📜 | Bà Thào dẫn đi chào làng: bến ghe, chợ cá, trạm y tế, quán Tùng, lò rèn | Hướng dẫn di chuyển |
| 2 | 🎣 | Ông Lực tặng một **cần câu tre cũ**, nhìn người chơi rất lâu rồi hỏi: *"Cháu là con nhà ai?"* Nghe tên mẹ, ông im lặng quay vào lò | Mở câu cá. Gieo bí ẩn |
| 3 | 🔓 | Cô Mai bán hạt giống mùa Xuân | |
| 4 | 🌧 | **Gió cát** thổi vào ruộng làm héo cây non | Giới thiệu vấn đề cho Công trình 1 |
| 5 | ⛏ | Ông Lực dọn xong đá lở ở cửa **Mỏ Vĩnh Hy**, đưa cuốc chim: *"Đừng xuống sâu quá. Cái mỏ này nợ làng nhiều rồi."* | **Mở mỏ** |
| 6 | 🎉 | **Lễ Ra Khơi** | Lần đầu thấy cả làng tụ họp |
| 8 | 🦇 | Bé Na dắt đi xem "hang ma" ở góc nông trại. Bên trong chỉ còn vài con dơi | Mở hang dơi (cấp 0) |
| 10 | 🔓 | Bà Thào nói về gió cát → **mở Công trình 1** (Hàng phi lao) | |
| 12 | ❤️ | Hải đến làng, lặn khảo sát và báo rạn san hô Bãi Nam gần như chết hết | Mở cung Hải |
| 15 | 🎉 | **Rằm Tháng Giêng**: Ông Từ Kha kể **truyền thuyết đoạn 1** (Cá Ông cứu ngư dân trong bão) | Lần đầu nhắc đến Cá Ông |
| 18 | ❤️ | Lan Anh than: *"Còn 23 tháng nữa là tôi về."* | Mở cung Lan Anh |
| 20 | ❤️ | Khuê đến làng, thuê phòng ở homestay của Tùng | |
| 22 | ⛏📜 | **Tầng 10:** tìm thấy **mũ thợ mỏ cũ** khắc chữ "B.T.". Đưa cho Ông Lực xem thì ông nói: *"Của ông Bảy đấy."* | **Ký ức #1** |
| 24 | 🎉 | **Hội Diều Bãi Nam** | |
| 28 | 📜 | Nếu Công trình 1 xong: cảnh hàng phi lao non đứng chắn gió, cát ngừng bay | Nếu chưa: hạn dời sang Hạ, Ông Lực động viên |

#### Hạ, Năm 1
| Ngày | Loại | Sự kiện | Điều kiện / Ghi chú |
|---|---|---|---|
| 1 | 🔓 | **Mở Công trình 2** (Chợ cá). Mở Bãi Nam và vịnh Vĩnh Hy | |
| 3 | ❤️⛏ | Đạt về làng nghỉ hè, đo đạc cửa mỏ: *"Mỏ này mở lại được, nếu làm cho đúng."* | Mở cung Đạt |
| 5 | 🎉 | **Tết Đoan Ngọ** | |
| 8 | 🦇 | Hải cùng người chơi khảo sát hang dơi. Dơi giảm vì thuốc trừ sâu và cây trái bị chặt. Hải giải thích dơi thụ phấn cho thanh long | **Mở cơ chế đàn dơi**; Cô Mai bán hom thanh long |
| 12 | 📞 | Mẹ hỏi bâng quơ: *"Cái hang dơi trên đồi còn không con?"* Người chơi chưa hề kể với mẹ về hang dơi | **Ký ức #2.** Gợi ý mẹ từng sống ở đây |
| 16 | 🎉 | **Lễ Cầu Ngư** lần đầu: nhỏ và buồn. Ông Từ Kha: *"Mười hai năm rồi Ông không về."* | Gieo mục tiêu cuối game |
| 20 | ❤️ | Tùng lỡ lời kể chuyện nợ ngân hàng | Mở cung Tùng |
| 22 | ❤️ | Hạnh nhận tin điểm trường có thể bị sáp nhập | Mở cung Hạnh |
| 24 | 🎉 | **Đêm Câu Mực** | Hẹn hò đầu tiên |
| 27 | 📜 | Ông Quyền (Biển Vàng) khảo sát cửa mỏ và Bãi Nam, chào hỏi lịch sự | Gieo quyết định Năm 3 |
| 28 | 🔓 | Nếu Công trình 2 xong: chợ phiên Chủ Nhật đầu tiên | |

#### Thu, Năm 1
| Ngày | Loại | Sự kiện | Điều kiện / Ghi chú |
|---|---|---|---|
| 1 | 🔓 | **Mở Công trình 3** (Điểm trường) | |
| 3 | 🌧 | **Áp thấp nhiệt đới:** ghe neo bến 2 ngày, ngư dân kéo ghe lên bờ | Hướng dẫn mùa bão, gieo cho bão Năm 2 |
| 7 | ⛏📜 | **Tầng 40:** tìm **sổ tay thợ mỏ, quyển 1** của ông Bảy: ghi chép tỉ mỉ từng mốc an toàn trong lò | **Ký ức #3** |
| 10 | 🎉 | **Hội Thi Câu Cá** | |
| 12 | 📜 | Dọn gác nhà, tìm thấy **tấm ảnh cũ**: một cô gái 19 tuổi đứng trước chính căn nhà này, cạnh một ông già cầm mũ thợ mỏ. Cô gái là mẹ. **Nông trại là nhà ông ngoại** | **Ký ức #4 (twist lớn)** |
| 13 | 📞 | Người chơi gọi mẹ. Mẹ thừa nhận ông Bảy là ông ngoại, rồi không nói gì thêm | |
| 15 | 🎉 | **Trung Thu** | |
| 18 | ❤️ | Khuê quay người chơi đào mỏ mà không xin phép; video nổi trên mạng | Chọn: giận / cho qua / nhờ Khuê quay cả làng |
| 20 | ❤️📜 | Ông Lực (cần 4 tim) kể vụ sập mỏ 30 năm trước: ông Bảy bị đổ lỗi, cả nhà bị xa lánh, Liên cãi cha rồi bỏ đi. *"Ông ấy không cãi. Không có giấy tờ thì cãi ai nghe."* | Đặt mục tiêu: tìm bằng chứng dưới mỏ |
| 25 | 🎉 | **Hội Chợ Nông–Ngư Sản Huyện** | |

#### Đông, Năm 1
| Ngày | Loại | Sự kiện | Điều kiện / Ghi chú |
|---|---|---|---|
| 2 | 🌧 | **Gió mùa Đông Bắc**, biển động. Ông Lực: *"Mùa này dân làng xưa xuống mỏ."* | Gợi ý nhịp mùa đông |
| 5 | ❤️ | Lan Anh ốm nhưng vẫn trực trạm; người chơi mang cháo cá đến | 4 tim Lan Anh |
| 8 | 🦇 | Đàn dơi trú đông. Nếu cấp ≥ 2: Hải phát hiện gió lùa từ một ngách sâu, có thể nối vào mỏ | Gieo lối tắt (mở ở cấp 5) |
| 12 | 🎉 | **Ngày Ghe Về**: con trai cô Mai **không về** | Gieo cho Năm 3 |
| 15 | ❤️ | Hải kể làng cũ của anh mất rạn vì người ta đánh cá bằng mìn | Cần Hải 3 tim |
| 20 | 📜 | Ông Từ Kha mở cửa Lăng Ông cho xem bộ xương Cá Ông: *"Ông về là biển còn sống."* | Đặt mục tiêu dài hạn thứ hai: làm biển sống lại |
| 23 | 🎉 | **Ông Công Ông Táo**: Bà Thào tổng kết năm | |
| 28 | 🎉 | **Tất Niên**: cảnh tóm tắt năm | **Hết Hồi 1** |

---

### NĂM 2 — HỒI 2: "DƯỚI LÒNG ĐẤT, DƯỚI MẶT NƯỚC"
*Mục tiêu cảm xúc: tự tin, làng bắt đầu sống lại, rồi khủng hoảng và bão. Cả làng gượng dậy cùng nhau và ông ngoại được minh oan.*

#### Xuân, Năm 2
| Ngày | Loại | Sự kiện | Điều kiện / Ghi chú |
|---|---|---|---|
| 1 | 🎉 | **Tết** lần đầu ở làng | |
| 2 | 📞 | Mẹ gọi chúc Tết, lần đầu nói: *"Cho mẹ gửi lời hỏi thăm chú Lực."* | Cần đã có Ký ức #4 |
| 6 | 🎉 | **Lễ Ra Khơi** | |
| 10 | 🔓 | **Mở Công trình 4** (Xưởng đóng ghe) | |
| 14 | ❤️⛏ | Đạt và Ông Lực cãi nhau: Đạt muốn mở lại mỏ cho thanh niên có việc, Ông Lực không muốn ai xuống lò nữa | **Lựa chọn nhỏ:** ủng hộ Đạt / Ông Lực / đề xuất mỏ nhỏ do làng tự quản (cần Đạt 4 tim) |
| 15 | 🎉 | **Rằm Tháng Giêng**: **truyền thuyết đoạn 2** (ngư dân chôn cất Ông, Ông chỉ về khi biển có cá cho con của Ông) | |
| 20 | ⛏📜 | **Tầng 80:** **sổ tay quyển 2**: ông Bảy ghi lại việc chủ mỏ ép đào vượt mốc và ông từ chối ký lệnh | **Ký ức #5.** Chưa đủ làm bằng chứng vì chỉ là lời ông tự ghi |
| 22 | ⛏ | Từ tầng 81 trở xuống bắt đầu nghe **tiếng hát cá voi vọng qua đá** | Âm thanh môi trường, không giải thích |
| 28 | 🎣 | Nếu Công trình 4 xong: **hạ thủy ghe riêng**, mở Hòn Nghê | |

#### Hạ, Năm 2
| Ngày | Loại | Sự kiện | Điều kiện / Ghi chú |
|---|---|---|---|
| 1 | 🔓 | **Mở Công trình 5** (Rạn nhân tạo) cần đá và sắt từ mỏ | Nối mỏ với biển |
| 5 | 🎉 | **Tết Đoan Ngọ** | |
| 8–18 | 🌧 | **Nắng nóng kéo dài, biển mất mùa:** cá bỏ đi xa, ngư dân trắng tay | **Biến cố lớn.** Nông trại thành nguồn sống. Người chơi chọn bán nông sản ra chợ hay góp vào **bếp chung** của Tùng. Góp: +1 tim toàn làng |
| 12 | 📜 | Ông Từ Kha: *"Hồi còn rạn, chưa bao giờ mất mùa cá thế này."* | Củng cố lý do dựng rạn |
| 16 | 🎉 | **Lễ Cầu Ngư**: nếu rạn đã có cấp 1, người chơi thấy **một đàn cá heo** ngoài khơi | Dấu hiệu đầu tiên biển đang hồi lại |
| 19 | 🌧 | Gió Nam mát về, cá trở lại gần bờ | |
| 22 | ❤️ | Tùng định bán homestay cho Ông Quyền | Nếu đã có bếp chung: Tùng có lối thoát |
| 24 | 🎉 | **Đêm Câu Mực** | |
| 26 | ❤️ | Hạnh: điểm trường được hoãn sáp nhập 1 năm nếu đủ 15 học sinh | Số học sinh = biến số ẩn, tăng theo số gia đình quay về làng |

#### Thu, Năm 2
| Ngày | Loại | Sự kiện | Điều kiện / Ghi chú |
|---|---|---|---|
| 3 | 🌧 | **BÃO LỚN** (cảnh báo từ Thu 1) | **Biến cố lớn nhất game.** Đêm bão, người chơi giúp kéo ghe và chằng nhà |
| 4 | 📜 | Sáng sau bão: cầu tàu cũ gãy. **Hàng phi lao giữ cho nông trại không bị cát vùi**, đây là phần thưởng của Công trình 1. Không mất công trình nào | Cây ngoài trời hỏng một phần; ghe riêng an toàn nếu đã kéo lên bờ |
| 5 | 📜 | Họp làng → **mở Công trình 6** (Cầu tàu mới) | NPC từ 2 tim trở lên đến góp công |
| 6 | 🎣📜 | ⭐ **Một con cá voi con dạt vào Bãi Nam sau bão.** Cả làng cùng người chơi giữ ướt và đẩy nó ra biển lúc triều lên. Ông Từ Kha: *"Con của Ông đấy."* | Cảnh cảm xúc lớn; đặt cờ `saved_whale_calf` |
| 12 | ❤️ | Khuê đăng video cứu cá voi con → được quyên góp | Nếu đã chọn "quay cả làng" ở Năm 1: quyên góp gấp đôi |
| 15 | 🎉📜 | **Trung Thu: mẹ về làng lần đầu sau 30 năm.** Mẹ đứng rất lâu trước căn nhà cũ | Điều kiện: Ký ức #4 + đã gọi mẹ + Ông Lực 6 tim. Thiếu thì dời sang Trung Thu Năm 3 |
| 15 | 📜 | Mẹ và Ông Lực gặp nhau ở bến. Người chơi đứng xa, không nghe được hội thoại | Cảnh im lặng, chỉ có nhạc |
| 16 | 📞 | Trước khi về, mẹ nói: *"Hồi nhỏ mẹ hay trốn trong hang dơi. Ông ngoại có giấu một cái hộp sắt trong đó."* | Manh mối |
| 20 | 🦇📜 | Trong hang dơi, tìm thấy **hộp sắt** đựng **lá thư ông Bảy viết cho Liên** nhưng chưa bao giờ gửi: *"Ba không cãi vì ba không có gì trong tay. Nhưng ba đã giấu bản vẽ gốc ở chỗ sâu nhất."* | **Ký ức #6.** Chỉ đường xuống tầng 120 |
| 25 | 🎉 | **Hội Chợ Huyện** | |
| 28 | 🔓 | Nếu Công trình 6 xong: cầu tàu mới, ghe khách bắt đầu ghé làng | |

#### Đông, Năm 2
| Ngày | Loại | Sự kiện | Điều kiện / Ghi chú |
|---|---|---|---|
| 2 | 🌧 | Gió mùa, biển động; mùa đào mỏ chính | |
| 8 | ⛏📜 | **Tầng 120:** trong hốc đá bọc vải dầu, tìm **bản vẽ mỏ gốc** có chữ ký chủ mỏ ra lệnh đào vượt mốc. Phía sau là lối mở ra **Hang Ông**, hang biển nghe rõ tiếng sóng và tiếng cá voi | **Ký ức #7.** Mở Hang Ông |
| 12 | 🎉 | **Ngày Ghe Về** | |
| 15 | ❤️ | Lan Anh nhận giấy chuyển về Hà Nội, phải trả lời trước Xuân Năm 3 | Nút thắt cung Lan Anh |
| 18 | 📜 | Ông Quyền gửi **đề xuất chính thức**: mở lại mỏ quy mô công nghiệp và hút cát titan ở Bãi Nam, cam kết tuyển 80 lao động | Gieo quyết định Năm 3 |
| 20 | 📜 | ⭐ **BUỔI MINH OAN.** Người chơi đưa bản vẽ cho Bà Thào. Cả làng họp ở đình, Ông Lực đứng lên kể sự thật sau 30 năm im lặng. Cả làng thắp hương cho ông Bảy | Cần Ký ức #7. Nếu chưa có: sự kiện dời đến khi tìm được |
| 21 | 📞 | Mẹ gọi, khóc, lần đầu nói về cha mình | Kết sợi chỉ cảm xúc của Hồi 2 |
| 23 | 🎉 | **Ông Công Ông Táo** | |
| 28 | 🎉 | **Tất Niên** | **Hết Hồi 2** |

---

### NĂM 3 — HỒI 3: "ÔNG VỀ"
*Mục tiêu cảm xúc: quyết định tương lai của làng, khép lại các vòng tròn, chờ Cá Ông.*

#### Xuân, Năm 3
| Ngày | Loại | Sự kiện | Điều kiện / Ghi chú |
|---|---|---|---|
| 1 | 🎉 | **Tết**: nếu đã minh oan, mẹ hứa Trung Thu sẽ về ở lâu | |
| 5 | 🔓 | **Mở Công trình 7** (Trùng tu Lăng Ông) | |
| 6 | 🎉 | **Lễ Ra Khơi** | |
| 15 | 🎉 | **Rằm Tháng Giêng**: **truyền thuyết đoạn cuối**: *"Ông không phải thần. Ông về khi người ta biết giữ biển cho con cháu Ông, và cho con cháu mình."* | |
| 20 | 📜 | **Họp làng về đề xuất Biển Vàng** | **Quyết định lớn**, xem mục 8.2 |
| 22 | ❤️ | Lan Anh quyết định đi hay ở | Ở lại nếu đạt 8 tim. Nếu không, cô vẫn về thăm mỗi Ngày Ghe Về |
| 24 | 🎉 | **Hội Diều** | |
| 28 | 🎣 | Hải kiểm tra rạn: nếu rạn cấp ≥ 3 thì **san hô non đã bám lên rạn**, cá rạn về | |

#### Hạ, Năm 3
| Ngày | Loại | Sự kiện | Điều kiện / Ghi chú |
|---|---|---|---|
| 1 | 📜 | Nếu Công trình 7 xong: khánh thành Lăng Ông trùng tu | |
| 5 | 🎉 | **Tết Đoan Ngọ** | |
| 10 | 🦇 | Nếu đàn dơi cấp 5: cảnh hoàng hôn với hàng nghìn con dơi bay ra; Bé Na đếm không xuể | |
| 16 | 🎉📜 | ⭐ **LỄ CẦU NGƯ LỚN: CÁ ÔNG VỀ.** Giữa buổi lễ, cả làng thấy **cột nước phun ngoài khơi**. Một con cá voi lớn bơi vào gần bờ, có một con nhỏ đi cùng | **Cảnh đỉnh của game.** Điều kiện: Lăng Ông xong + rạn cấp ≥ 3 + `saved_whale_calf`. Thiếu thì dời sang Lễ Cầu Ngư năm sau, không giới hạn |
| 22 | ❤️ | Con trai cô Mai về làng vì xem video của Khuê | Cần có video quyên góp (Thu Năm 2) |
| 24 | 🎉 | **Đêm Câu Mực** | |
| 26 | ❤️ | Hạnh: điểm trường có đủ 15 học sinh không? | Đủ: trường được giữ. Chưa đủ: vẫn hoãn thêm 1 năm, có thư của huyện |

#### Thu, Năm 3
| Ngày | Loại | Sự kiện | Điều kiện / Ghi chú |
|---|---|---|---|
| 10 | 🎉 | **Hội Thi Câu Cá** | |
| 15 | 🎉📜 | **Trung Thu**: mẹ về (hoặc về lần đầu nếu bị dời từ Năm 2). Mẹ thắp hương ở Lăng Ông và mộ ông Bảy | Nếu Ông Lực 10 tim: mẹ ở lại lâu, gợi ý sẽ về hẳn |
| 25 | 🎉 | **Hội Chợ Huyện**: làng đi thi với tư cách **hợp tác xã nông–ngư** | |

#### Đông, Năm 3
| Ngày | Loại | Sự kiện | Điều kiện / Ghi chú |
|---|---|---|---|
| 12 | 🎉 | **Ngày Ghe Về**: những người từng rời làng quay về (số người theo Điểm Làng) | |
| 20 | 📜 | ⭐ **HỌP HỘI ĐỒNG LÀNG.** Xét giao đất lâu dài cho người chơi | Xem mục 8.1 |
| 23 | 🎉 | **Ông Công Ông Táo** | |
| 28 | 🎉 | **Tất Niên Năm 3**: cảnh tóm tắt 3 năm bằng ảnh của Khuê, rồi credits | **Hết Hồi 3**, chuyển sang hậu truyện |

---

## 8. Nhánh, quyết định và kết thúc

### 8.1 Điểm Làng (biến số ẩn, tính ở Đông 20 Năm 3)

| Thành phần | Điểm tối đa | Cách tính |
|---|---|---|
| Công trình chung hoàn thành | 35 | 5 điểm × 7 công trình |
| Cá Ông đã về | 15 | Có hoặc không |
| NPC chính từ 6 tim trở lên | 24 | 2 điểm × 12 NPC |
| Hội Chợ Huyện | 9 | 3 điểm mỗi năm đạt giải |
| Quyết định Biển Vàng (8.2) | 10 | Theo lựa chọn |
| Ký ức gia đình thu được | 7 | 1 điểm × 7 mảnh |
| **Tổng** | **100** | |

| Mức | Điểm | Kết thúc |
|---|---|---|
| **Bén rễ** | ≥ 75 | Giao đất vĩnh viễn. Người chơi làm chủ nhiệm hợp tác xã nông–ngư. Mẹ chuyển về sống ở căn nhà cũ. Cảnh cuối: hoàng hôn trên nông trại, đàn dơi bay ra, ngoài khơi có cột nước phun |
| **Đâm chồi** | 45–74 | Giao đất vĩnh viễn. Người chơi vào ban quản trị hợp tác xã. Mẹ hứa năm sau sẽ về |
| **Gieo hạt** | < 45 | Gia hạn khoán thêm 3 năm. Bà Thào: *"Biển không vội. Cháu cũng đừng vội."* Có cuộc họp bổ sung vào cuối các năm sau |

> Không có kết thúc "bị đuổi khỏi làng". Mức thấp nhất vẫn là một lời mời ở lại.

### 8.2 Quyết định đề xuất Biển Vàng (Xuân 20, Năm 3)

| Lựa chọn | Điều kiện | Hệ quả | Điểm |
|---|---|---|---|
| **A. Từ chối** | Không | Ông Quyền rời đi trong tôn trọng; mỏ và Bãi Nam giữ nguyên | 7 |
| **B. Hợp tác có điều kiện**: mỏ nhỏ do hợp tác xã quản lý, Đạt làm kỹ sư an toàn, mở tour "mỏ di sản", **không hút cát** | Đạt 6 tim + đã chọn "mỏ nhỏ tự quản" ở Xuân 14 Năm 2 | Ông Quyền ở lại, mở cung truyện riêng (cha ông từng là thợ mỏ bị thương trong vụ sập năm xưa); thêm NPC khách du lịch và thợ mỏ | 10 |
| **C. Đồng ý toàn bộ** | Không | Nhận một khoản tiền lớn; Bãi Nam thu hẹp, mất 1 vùng câu; Hải −2 tim nhưng không bỏ làng; mỏ có thêm thang máy công nghiệp | 4 |

> Lựa chọn C là một đánh đổi hợp lý, không phải "kết thúc xấu". Thế giới phản ánh lựa chọn đó, không phán xét. Rạn nhân tạo vẫn hoạt động, Cá Ông vẫn có thể về.

### 8.3 Các lựa chọn nhỏ có hệ quả về sau

| Thời điểm | Lựa chọn | Hệ quả |
|---|---|---|
| Thu 18 Năm 1 | Phản ứng với video của Khuê | Quyết định quy mô quyên góp (Thu Năm 2) → con trai cô Mai về (Hạ Năm 3) |
| Xuân 14 Năm 2 | Đạt hay Ông Lực về chuyện mỏ | "Mỏ nhỏ tự quản" mở khóa lựa chọn B ở Năm 3 |
| Hạ 8–18 Năm 2 | Bán nông sản hay góp bếp chung | Góp: +1 tim toàn làng, Bà Thào nhắc lại ở cuộc họp cuối |
| Đêm bão Năm 2 | Giúp nhà nào trước | NPC được giúp trước có thêm hội thoại riêng; không ai bị thiệt |

---

## 9. Sự kiện tim của NPC kết đôi (tóm tắt)

| NPC | 2 tim | 4 tim | 6 tim | 8 tim | 10 tim |
|---|---|---|---|---|---|
| **Hải** | Chỉ cách soi dơi bằng đèn đỏ | Lặn xem rạn chết | Kể chuyện làng cũ bị đánh mìn | Thả khối rạn đầu tiên cùng người chơi | Đặt tên một mảng san hô mới theo tên người chơi |
| **Đạt** | Khoe bản vẽ gia cố lò | Bị Ông Lực mắng | Cùng người chơi xuống tầng 80 | Hòa giải với Ông Lực | Đội mũ thợ mỏ của ông Bảy trong buổi khánh thành mỏ di sản |
| **Lan Anh** | Băng bó tay sau khi đào mỏ, càu nhàu | Người chơi mang cháo lúc cô ốm | Đi khám tại nhà cho ngư dân già | Kể lý do cô chọn ngành y | Quyết định ở lại làng |
| **Khuê** | Xin quay người chơi | Xem bản dựng video đầu tiên | Bị chỉ trích trên mạng, người chơi an ủi | Bỏ vlog, quay phim tài liệu | Chiếu phim ở bến ghe |
| **Hạnh** | Nhờ dọn lớp | Đi đếm học sinh từng nhà | Bé Na viết bài văn về người chơi | Cãi nhau với cán bộ huyện | Khai giảng ở điểm trường được giữ lại |
| **Tùng** | Ăn thử món mới | Lỡ kể chuyện nợ | Cùng nghĩ món đặc sản làng | Đoàn khách đầu tiên từ ghe khách | Bếp cộng đồng khai trương |

Từ 8 tim: tặng **vòng ngọc trai** (ngọc trai từ Hang Ông) để ngỏ lời. Đám cưới tổ chức trên cầu tàu mới.

---

## 10. Sự kiện ngẫu nhiên

| Sự kiện | Mùa | Xác suất/ngày | Mô tả |
|---|---|---|---|
| Lưới mắc đồ lạ | Mọi mùa | 4% | Ngư dân nhờ gỡ lưới, nhận một món đồ trôi dạt |
| Rùa biển lên bãi đẻ | Hạ (đêm) | 2% | Canh trứng rùa đến sáng: +tim Hải |
| Khách lạc đường | Xuân, Thu | 4% | Dẫn đường thì nhận tiền boa |
| Sứa trôi dạt | Hạ | 5% | Bãi Nam đóng câu một ngày; nhặt được sứa làm mồi |
| Sương mù sáng | Xuân, Đông | 5% | Có thể thấy "ông già đứng mũi ghe" ngoài khơi (6:00–7:00) |
| Tầng mỏ đặc biệt | Mọi mùa | 3%/tầng | Tầng đầy quặng hoặc tầng có rương cũ của thợ mỏ |
| Dơi lạc vào nhà | Thu | 3% | Bé Na hoảng hốt; thả dơi ra thì +1 tiến độ đàn dơi |

---

## 11. Gợi ý cấu trúc dữ liệu (Godot)

Mọi sự kiện viết thành **dữ liệu**, không viết cứng trong script, để dễ chỉnh và sau này mở rộng (DLC, năm 4+).

### 11.1 Schema một sự kiện

```json
{
  "id": "Y2_WIN_20_CLEAR_GRANDFATHER_NAME",
  "type": "story",
  "priority": 100,
  "trigger": {
    "year": 2,
    "season": "winter",
    "day": 20,
    "time_range": ["09:00", "18:00"],
    "location": "village_hall",
    "weather": null,
    "require_flags": ["found_original_mine_map"],
    "forbid_flags": ["grandfather_cleared"],
    "min_hearts": { "luc": 6 },
    "min_levels": { "mine_depth": 120 }
  },
  "fallback": {
    "if_missed": "retry_next_day",
    "max_delay_days": 112
  },
  "actions": [
    { "do": "play_cutscene", "id": "cs_clear_grandfather" },
    { "do": "set_flag", "flag": "grandfather_cleared" },
    { "do": "add_hearts_all", "amount": 1 },
    { "do": "schedule_event", "id": "Y2_WIN_21_CALL_MOTHER" }
  ]
}
```

### 11.2 Quy ước
- **ID:** `Y{năm}_{MÙA}_{ngày}_{TÊN}`. Lễ hội lặp lại: `FEST_{TÊN}`.
- **Cờ:** `snake_case`, đặt theo việc đã xảy ra (`saved_whale_calf`, `grandfather_cleared`).
- **Chỉ số hệ thống** dùng trong điều kiện: `mine_depth`, `bat_colony_level`, `reef_level`, `boat_level`. Mỗi chỉ số do một hệ thống riêng quản lý và phát signal khi thay đổi.
- **Trường `fallback`** bắt buộc với mọi sự kiện cốt truyện (trụ cột 5).
- **Ưu tiên:** cốt truyện (100) > lễ hội (80) > tim NPC (50) > ngẫu nhiên (10). Mỗi ngày tối đa một sự kiện cốt truyện và một sự kiện tim.
- File: `events_y1.json`, `events_y2.json`, `events_y3.json`, `festivals.json`, `random_pool.json`; DLC thêm `events_dlc_*.json`.

---

## 12. Câu hỏi còn mở

1. **Tên game:** "Làng Vĩnh Hy" là tên tạm; cần tra Steam/itch.io.
2. **Chiến đấu trong mỏ:** giữ nhẹ như hiện tại (cua, sứa, rết) hay bỏ hẳn, thay bằng câu đố và sập đá?
3. **Độ dài:** chốt mục tiêu **40–60 giờ** cho người chơi bình thường (mạch chính khoảng 48–58 giờ). Chi tiết cân bằng ở *Lang-Ganh_Nhiem-vu-chinh.md*, mục 11.
4. **"Ông già đứng mũi ghe":** giữ mơ hồ, hay để hậu truyện có một cảnh xác nhận?
5. **Hậu truyện (từ Năm 4):** gợi ý: làng bên mời giúp dựng rạn (tái dùng hệ thống công trình), mỏ di sản mở tour, rạn cấp 6–10, cá huyền thoại biến thể.
6. **Bản thử đầu tiên:** chỉ làm **Xuân Năm 1** (28 ngày), kèm mỏ tầng 1–20 và câu ở bãi đá, để kiểm tra vòng lặp 4 hoạt động trước khi viết sâu.
