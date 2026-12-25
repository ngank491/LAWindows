# lawstats – nơi nhận thống kê ẩn danh của LAWindows

Dịch vụ Python 3.6 chỉ dùng thư viện chuẩn, lưu bằng SQLite. Đang chạy trên server Oracle CentOS 7 (`ssh oracle`) sau Caddy.

| Đường | Ai truy cập được | Việc |
|---|---|---|
| `https://dns.manhdungfd.com/lawindows/ping` | Internet | LAWindows gửi (POST) mỗi ngày một lần. GET trả `LAWindows stats OK`. |
| `https://centos7-oci.tailc343c.ts.net/lawindows/` | Chỉ qua Tailscale | Trang tổng hợp: số máy hoạt động 1/7/30 ngày, máy mới, theo phiên bản, theo Windows, theo RAM, theo ngày |
| `…/lawindows/api/summary` | Chỉ qua Tailscale | Số liệu dạng JSON |

Dịch vụ chỉ trả trang tổng hợp khi có header `X-Lawstats-Admin: 1`. Header này do Caddy thêm ở site Tailscale; ở site công khai, Caddy xóa header này khỏi yêu cầu gửi vào. Dịch vụ không lưu IP.

## Trên server

- **Mã:** `/opt/lawstats/lawstats.py` (root, 755).
- **Dữ liệu:** `/var/lib/lawstats/stats.db` (user `lawstats`, thư mục 700).
- **Dịch vụ:** `lawstats.service`, chạy bằng user `lawstats`, nghe `127.0.0.1:8791`, giới hạn 80 MB RAM.
- **Caddy:** `/etc/caddy/Caddyfile` có 2 chỗ.
  - Trong khối `dns.manhdungfd.com`: `route /lawindows/ping`, có `log_skip` để không ghi nhật ký truy cập (IP).
  - Trong khối `centos7-oci.tailc343c.ts.net`: `handle_path /lawindows/*`.
  - Bản sao lưu: `Caddyfile.bak-lawstats-2026-12-15` và `Caddyfile.bak-lawstats-ping-2026-12-15`, `Caddyfile.bak-20261225-065222` (trước khi thêm `log_skip`).

## Cập nhật mã

```sh
scp lawstats.py oracle:/tmp/
ssh oracle 'sudo install -o root -g root -m 755 /tmp/lawstats.py /opt/lawstats/lawstats.py && sudo systemctl restart lawstats'
```

## Xem nhanh trên server

```sh
sudo -u lawstats python3 -I /opt/lawstats/lawstats.py --summary
```
