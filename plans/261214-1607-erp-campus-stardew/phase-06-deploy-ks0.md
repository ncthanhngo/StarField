# Phase 6: Lên máy chủ thật (ks0, erp.evselab.com)

Trạng thái: chưa làm, cần chủ hệ thống đồng ý từng bước. Mọi bước dưới đây chạy trên ks0. Không bước nào đụng dữ liệu ERP, chỉ thêm database `nakama`.

## Chuẩn bị
1. Sao lưu cấu hình nginx: `sudo cp /etc/nginx/sites-enabled/evselab-portal /root/evselab-portal.nginx.bak-$(date +%Y%m%d)`.
2. Tạo user và database riêng trên Postgres của ERP: `CREATE ROLE nakama LOGIN PASSWORD '…'; CREATE DATABASE nakama OWNER nakama;`.
3. Chép `server/modules/*.lua` của repo game vào `/opt/evselab-farm/modules/`.
4. Tạo `deploy/farm/.env` từ `.env.example` (khóa sinh bằng `openssl rand -hex 32`, không commit).

## Chạy
5. `docker compose -f deploy/farm/docker-compose.yml --env-file deploy/farm/.env up -d`, rồi kiểm `curl -s 127.0.0.1:7350/healthcheck` = 200.
6. Thêm env cho container frontend: `NAKAMA_URL` (địa chỉ container frontend với tới được cổng 7350 của host), `NAKAMA_HTTP_KEY`.
7. Chép bản Web vào `/var/www/farm/`. Chép `deploy/nginx/farm-location.conf` vào `/etc/nginx/snippets/`, `include` trong vhost erp.evselab.com trước `location /`, rồi `sudo nginx -t && sudo systemctl reload nginx`.
8. Deploy FE nhánh `feat/campus-stardew`.

## Đo sau khi lên
- Chưa đăng nhập: `curl -I https://erp.evselab.com/farm/index.html` trả 302 về `/login`.
- `curl -X POST https://erp.evselab.com/nakama/v2/rpc/erp_session` trả 404; `authenticate/custom` bằng server key bị từ chối.
- Hai tài khoản ở hai trình duyệt: cả hai vào `/campus` thấy game; console có `Backend: online as … (<tên ERP>)`; người A mở cửa, người B sang thăm được.
- Tab Văn phòng: tầng có ghế, người đã chấm công hiện như trước.

## Lui
- Gỡ `include snippets/farm-location.conf` rồi `nginx -t && reload`. Lui FE bằng `git revert` commit campus.
- `docker compose -f deploy/farm/docker-compose.yml down`. Database `nakama` giữ nguyên, hoặc sao lưu rồi drop.
