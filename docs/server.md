# Máy chủ Nakama (chơi mạng)

Game chơi một mình không cần máy chủ. Máy chủ chỉ để: đăng nhập, lưu mây, bạn bè, nhóm "Về Làng", sang thăm nhau (relay realtime) và "Mạng lưới Về Làng" (nhiệm vụ chung, công trình liên làng, quà, thi câu).

## Chạy trên máy mình (phát triển, test)
```
docker compose -f server/docker-compose.yml up -d     # Nakama 3.25 + Postgres, cổng 127.0.0.1:7350 (API), :7351 (console)
docker compose -f server/docker-compose.yml down      # tắt (thêm -v để xóa dữ liệu)
```
- Module `server/modules/ve_lang.lua` được nạp khi Nakama khởi động (sửa module thì khởi động lại container `nakama`).
- Test với máy chủ thật: `$GODOT --headless --path . --script res://tests/nakama_live_test.gd` (không có máy chủ thì in SKIP và PASS).
- Console: http://127.0.0.1:7351 (tài khoản mặc định của Nakama `admin` / `password`).

## Nối game vào máy chủ
Tạo `user://net.cfg` (trên macOS: `~/Library/Application Support/Godot/app_userdata/<tên project>/net.cfg`):
```
[nakama]
host="127.0.0.1"
port=7350
scheme="http"
server_key="defaultkey"
account=""            ; optional: the same secret id on every machine = one account (6–128 characters)
```
Có file này thì game tự đăng nhập bằng mã thiết bị, đồng bộ save trước màn tiêu đề và sau mỗi đêm, mở trang Bạn bè.

## Chạy thật cho người chơi
Cấu hình trong `server/docker-compose.yml` dùng khóa mặc định công khai của Nakama: chỉ để chạy trên máy mình. Máy chủ thật cần ít nhất:
- đổi `server_key`, mật khẩu console, khóa phiên (`--socket.server_key`, `--console.username/password`, `--session.encryption_key`, `--session.refresh_encryption_key`), cùng `server_key` trong `net.cfg` của người chơi;
- HTTPS/WSS phía trước (đặt `scheme="https"`, game tự dùng `wss` cho relay);
- Postgres có sao lưu.

## Module `ve_lang.lua`
| RPC | Làm gì | Giới hạn |
|---|---|---|
| `vl_board` | Tổng và phần góp từng người của các nhiệm vụ, các mốc người gọi đã nhận | Chỉ thành viên nhóm |
| `vl_contribute` | Cộng phần góp (khóa `w<tuần>:<id>` hoặc `proj:<id>`) | Thành viên; tối đa 100 một lần, 300 một ngày mỗi người mỗi nhiệm vụ; chỉ tuần hiện tại |
| `vl_claim` | Ghi nhận một mốc, `ok` chỉ lần đầu | 0–9 |
| `vl_gift_send` / `vl_gift_take` | Gửi quà cho bạn / nhận quà đang chờ | Chỉ bạn hai chiều; 5 lần gửi một ngày, tối đa 99 món |
| `vl_fish_report` / `vl_fish_board` | Cộng cân nặng cá ngày Thu 10 cho nhóm / bảng xếp hạng nhóm | Thành viên; một lần ≤ 50 kg |

`vl_help_share` {to, item, count}: chủ nhà gửi người đã chăm cây hộ một phần nông sản (1–3 món, 40 lần một ngày mỗi chủ, không cần là bạn). Quà và phần chia ký tên bằng tên hiển thị (tên ERP).

Tuần tính theo giờ thật, bắt đầu thứ Hai (máy chủ và `NetworkDB.week_now` tính giống nhau). Mục tiêu và phần thưởng nằm trong game (`scripts/data/network_db.gd`); máy chủ chỉ cộng, chặn và nhớ.

## Module `cung_lam.lua` (việc làng hôm nay)
| RPC | Làm gì | Giới hạn |
|---|---|---|
| `cl_board` | Ngày (số ngày từ 1970), tổng đã góp, phần và tên từng người, người gọi đã nhận công chưa | |
| `cl_give` | Cộng phần góp cho việc của hôm nay | 1–100 một lần, không vượt mục tiêu |
| `cl_claim` | Ghi nhận công, `ok` chỉ lần đầu | Việc đủ số, từ 2 người góp, người gọi đã góp |

Việc xoay theo ngày, mục tiêu trong `GOALS` phải khớp `CoopDB.TASKS` (plaza_test kiểm). Điều kiện "có người khác ở làng" do game kiểm (`CoopNet.others_here`). Máy chủ chỉ bắt buộc từ 2 người góp.

Phòng relay `lang-vinh-hy-cho-chung` (match có tên, `Plaza`) là nơi gặp nhau ngoài trại và kéo lưới rùng. Phòng này không lưu gì trên máy chủ.

## Chạy trong ERP EVSELab (`/campus`)
Bản Web (`export_presets.cfg`, preset "Web", không thread) chạy trong khung `/farm/index.html` của trang `/campus`. Mỗi tài khoản ERP là một người chơi:
- Trên Web, `Backend.login` không đăng nhập bằng mã thiết bị mà gọi `/api/farm/session` của chính trang (cookie phiên ERP). Route Next đó gọi RPC `erp_session` (`server/modules/erp_session.lua`) bằng `http_key`, nhận phiên cho tài khoản `erp:<id người dùng ERP>` rồi trả về token và địa chỉ Nakama (`/nakama` sau nginx). Không cần `net.cfg`.
- `erp_session` cho người chơi vào nhóm "EVSELab" (không còn tự kết bạn: bạn bè kết trong game, bạn cũ giữ nguyên). Chỉ gọi được từ máy chủ, phiên người chơi gọi sẽ bị từ chối.
- Máy chủ ERP chạy với `--runtime.env ERP_ONLY=1`: game không tự đăng nhập bằng custom/device được nữa, nên không ai mạo danh `erp:<id>` bằng server key công khai. Thử local: `NAKAMA_ERP_ONLY=1 docker compose -f server/docker-compose.yml up -d`.
- Xuất bản Web và đưa lên ERP: `tools/deploy_web.sh` (xuất preset "Web", chép ảnh trang tải vào `loading/`, giữ bản cũ ở `/var/www/farm.bak-<giờ>` rồi rsync lên `ks0:/var/www/farm/`); `--dry-run` chỉ xuất ra `$OUT`. Cần export template 4.7.2 web_nothreads. Trang tải là `web/shell.html` (luống đất mọc cây theo tiến độ tải, nền `web/loading/farm.png` chụp từ game). Cấu hình nginx, compose và biến môi trường ở repo ERP: `deploy/nginx/farm-location.conf`, `deploy/farm/`.
- Trong ERP game bỏ màn tiêu đề và đoạn mở đầu (`main._quick_start`): mỗi lần vào là màn Chọn nhân vật (giữ hoặc đổi; đổi thì ghi ngay vào bản lưu bằng `SaveGame.store_look`), rồi vào nông trại; người mới lấy tên ERP và đọc một đoạn hướng dẫn (`StoryDB.QUICK_START`).
- Lưu trong ERP: như Stardew Valley, game chỉ lưu và đẩy lên máy chủ khi đi ngủ (hoặc ngất); đóng trang giữa ngày thì mất việc đã làm trong ngày, lần sau chơi lại từ sáng sau đêm đã lưu. Riêng ngoại hình đổi ở màn chọn nhân vật được ghi ngay vào bản lưu đang có (`SaveGame.store_look`). Có bản game mới (`version.txt`) thì game báo và chỉ tải lại ngay sau lần lưu đêm (`main._release_seen`), trừ khi người chơi còn ở màn chọn nhân vật. Lúc vào game phải tải được bản trên máy chủ mới chơi (`main._title` hỏi Thử lại), và một phiên chưa tải được bản trên máy chủ không bao giờ đẩy đè lên (`Backend.push_save` trả `not pulled`). Bản lưu trong trình duyệt nằm ở thư mục riêng của từng tài khoản (`Backend.save_dir` = `user://saves/<user id>`), nên nhiều người dùng chung một máy không lẫn nông trại; máy mới thì tải bản trên máy chủ (`sync_down`). Mỗi lúc chỉ một lần tải lên (`Backend.sync_up`). Bản lưu trên máy chủ quyết theo **số phiên bản**, không theo giờ lưu: mỗi phiên nhớ phiên bản nó đã tải về hoặc đã đẩy lên (`Backend._synced`). Máy chủ có phiên bản cao hơn nghĩa là một phiên khác (tab thứ hai, máy khác) đã lưu, nên phiên này không ghi đè; nó ngừng lưu (`Backend.stale`, tín hiệu `superseded`) và mời tải lại (`main._superseded`). Khi tải về, phiên bản trên máy chủ mà bản cục bộ chưa thấy luôn thắng, bản cục bộ giữ làm `.bak`. Lần ghi gửi kèm phiên bản đối tượng Nakama vừa đọc, và hook `guard_saves` trong `erp_session.lua` từ chối mọi lần ghi đè một bản lưu đã có mà không kèm phiên bản (bản game cũ còn mở ở tab nào đó).
- Giữ game suốt tab ERP: khung game do `FarmFrameHost` (Frontend, `src/components/features/campus/ui/farm-frame-host.tsx`) giữ ở layout của portal, nên chỉ tải lần đầu vào tab Nông trại rồi sống tới khi đóng tab trình duyệt. Khi game khuất (tab Văn phòng hay trang ERP khác) trang gửi `postMessage({farm: "pause"})` vào khung: game lưu, dừng cây (`get_tree().paused`) và chỉ vẽ 4 khung hình mỗi giây; `{farm: "resume"}` khi quay lại (`main._follow_erp_page`). Backend chạy cả khi game tạm dừng (`PROCESS_MODE_ALWAYS`), nên lần lưu lúc bị ẩn vẫn lên máy chủ.
- Bản phát hành mới: `tools/deploy_web.sh` ghi `version.txt` (md5 của `index.pck`) cạnh trang. Game đang mở đọc file này 5 phút một lần (`main._watch_release`, chạy bằng timer của trình duyệt nên vẫn chạy khi tạm dừng). Khi có bản mới, game lưu rồi tải lại: ngay lập tức nếu đang bị ẩn trong ERP, còn đang chơi thì hỏi trước (không hỏi đè lên hội thoại hay menu, để lần kiểm sau).
