# n8n-ubuntu-arm64

Triển khai n8n trên Ubuntu ARM64 chạy trên Parallels Desktop (macOS) với Portainer.

## Mục lục

- [Giới thiệu](#giới-thiệu)
- [Yêu cầu hệ thống](#yêu-cầu-hệ-thống)
- [Kiến trúc](#kiến-trúc)
- [Cài đặt](#cài-đặt)
  - [Bước 1: Cài đặt Ubuntu ARM64 trên Parallels](#bước-1-cài-đặt-ubuntu-arm64-trên-parallels)
  - [Bước 2: Cài đặt Docker và Portainer](#bước-2-cài-đặt-docker-và-portainer)
  - [Bước 3: Triển khai n8n](#bước-3-triển-khai-n8n)
- [Triển khai qua Portainer](#triển-khai-qua-portainer)
- [Cấu hình](#cấu-hình)
- [Backup và Restore](#backup-và-restore)
- [Troubleshooting](#troubleshooting)

## Giới thiệu

[n8n](https://n8n.io/) là một nền tảng tự động hóa workflow mã nguồn mở, cho phép bạn kết nối các ứng dụng và dịch vụ khác nhau để tự động hóa các tác vụ.

Dự án này cung cấp cấu hình Docker Compose để triển khai n8n trên Ubuntu ARM64, phù hợp cho:
- Apple Silicon Mac (M1/M2/M3) chạy Parallels Desktop
- Raspberry Pi 4/5
- Các server ARM64 khác

## Yêu cầu hệ thống

### Phần cứng
- **macOS**: Apple Silicon (M1/M2/M3) với Parallels Desktop
- **RAM**: Tối thiểu 4GB cho VM Ubuntu
- **Disk**: Tối thiểu 20GB cho VM

### Phần mềm
- Parallels Desktop 18+ (hoặc bất kỳ hypervisor nào hỗ trợ ARM64)
- Ubuntu Server 22.04+ ARM64
- Docker 24+
- Docker Compose v2+

## Kiến trúc

```
┌─────────────────────────────────────────────────────────┐
│                    macOS (Host)                         │
│  ┌───────────────────────────────────────────────────┐  │
│  │              Parallels Desktop                     │  │
│  │  ┌─────────────────────────────────────────────┐  │  │
│  │  │           Ubuntu ARM64 (VM)                  │  │  │
│  │  │  ┌─────────────────────────────────────────┐│  │  │
│  │  │  │              Docker                      ││  │  │
│  │  │  │  ┌─────────┐ ┌──────────┐ ┌─────────┐  ││  │  │
│  │  │  │  │   n8n   │ │ Postgres │ │  Redis  │  ││  │  │
│  │  │  │  │ :5678   │ │  :5432   │ │  :6379  │  ││  │  │
│  │  │  │  └─────────┘ └──────────┘ └─────────┘  ││  │  │
│  │  │  └─────────────────────────────────────────┘│  │  │
│  │  │  ┌─────────────────────────────────────────┐│  │  │
│  │  │  │           Portainer :9443               ││  │  │
│  │  │  └─────────────────────────────────────────┘│  │  │
│  │  └─────────────────────────────────────────────┘  │  │
│  └───────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────┘
```

**Các thành phần:**
- **n8n**: Workflow automation platform (port 5678)
- **PostgreSQL**: Database lưu trữ workflows và credentials
- **Redis**: Cache và queue management
- **Portainer**: Docker management UI (port 9443)

## Cài đặt

### Bước 1: Cài đặt Ubuntu ARM64 trên Parallels

1. Mở Parallels Desktop
2. Chọn **File > New**
3. Chọn **Download Ubuntu Linux**
4. Đợi quá trình cài đặt hoàn tất
5. Cấu hình VM:
   - RAM: 4GB trở lên
   - CPU: 2 cores trở lên
   - Disk: 20GB trở lên

### Bước 2: Cài đặt Docker và Portainer

SSH vào Ubuntu VM và chạy script tự động:

```bash
# Clone repository
git clone https://github.com/taipm/n8n-ubuntu-arm64.git
cd n8n-ubuntu-arm64

# Chạy script cài đặt
sudo ./scripts/setup-ubuntu.sh
```

Script sẽ tự động:
- Cập nhật hệ thống
- Cài đặt Docker và Docker Compose
- Cài đặt Portainer
- Cấu hình firewall

### Bước 3: Triển khai n8n

**Cách 1: Sử dụng Docker Compose (CLI)**

```bash
# Copy và chỉnh sửa file cấu hình
cp .env.example .env
nano .env  # Chỉnh sửa các thông số

# Khởi động n8n
docker compose up -d

# Kiểm tra trạng thái
docker compose ps
```

**Cách 2: Sử dụng Portainer (GUI)** - Xem phần [Triển khai qua Portainer](#triển-khai-qua-portainer)

## Triển khai qua Portainer

### 1. Truy cập Portainer

Mở trình duyệt và truy cập: `https://<IP-Ubuntu-VM>:9443`

Lần đầu tiên, tạo tài khoản admin.

### 2. Tạo Stack mới

1. Vào **Stacks** > **Add stack**
2. Đặt tên: `n8n`
3. Chọn **Upload** và upload file `docker-compose.yml`
4. Hoặc chọn **Web editor** và paste nội dung `docker-compose.yml`

### 3. Cấu hình Environment Variables

Trong phần **Environment variables**, thêm các biến sau:

| Variable | Value | Mô tả |
|----------|-------|-------|
| `N8N_HOST` | `<IP-Ubuntu-VM>` | IP của VM |
| `N8N_PORT` | `5678` | Port n8n |
| `N8N_PROTOCOL` | `http` | Protocol (http/https) |
| `WEBHOOK_URL` | `http://<IP>:5678/` | URL cho webhooks |
| `N8N_BASIC_AUTH_ACTIVE` | `true` | Bật xác thực |
| `N8N_BASIC_AUTH_USER` | `admin` | Username |
| `N8N_BASIC_AUTH_PASSWORD` | `your_password` | Password |
| `N8N_ENCRYPTION_KEY` | `<random-32-chars>` | Key mã hóa |
| `POSTGRES_DB` | `n8n` | Tên database |
| `POSTGRES_USER` | `n8n` | DB username |
| `POSTGRES_PASSWORD` | `your_db_password` | DB password |
| `TIMEZONE` | `Asia/Ho_Chi_Minh` | Múi giờ |

### 4. Deploy Stack

Click **Deploy the stack** và đợi các container khởi động.

### 5. Truy cập n8n

Mở trình duyệt: `http://<IP-Ubuntu-VM>:5678`

Đăng nhập với username/password đã cấu hình.

## Cấu hình

### Biến môi trường quan trọng

| Biến | Mặc định | Mô tả |
|------|----------|-------|
| `N8N_BASIC_AUTH_ACTIVE` | `true` | Bật/tắt xác thực cơ bản |
| `N8N_BASIC_AUTH_USER` | `admin` | Tên đăng nhập |
| `N8N_BASIC_AUTH_PASSWORD` | - | Mật khẩu (bắt buộc thay đổi) |
| `N8N_ENCRYPTION_KEY` | - | Key mã hóa credentials (bắt buộc thay đổi) |
| `WEBHOOK_URL` | - | URL công khai cho webhooks |
| `EXECUTIONS_DATA_MAX_AGE` | `168` | Số giờ giữ lịch sử thực thi (168 = 7 ngày) |

### Tạo Encryption Key

```bash
# Tạo key ngẫu nhiên 32 ký tự
openssl rand -hex 32
```

### Cấu hình SMTP (tùy chọn)

Để sử dụng các node gửi email, thêm các biến sau vào `.env`:

```bash
N8N_EMAIL_MODE=smtp
N8N_SMTP_HOST=smtp.gmail.com
N8N_SMTP_PORT=587
N8N_SMTP_USER=your_email@gmail.com
N8N_SMTP_PASS=your_app_password
N8N_SMTP_SENDER=your_email@gmail.com
```

## Backup và Restore

### Backup

```bash
# Chạy script backup
./scripts/backup.sh
```

Backup sẽ được lưu trong thư mục `backups/` với định dạng:
- `n8n_backup_<timestamp>_db.sql` - Database PostgreSQL
- `n8n_backup_<timestamp>_data.tar.gz` - Dữ liệu n8n
- `n8n_backup_<timestamp>_files.tar.gz` - Local files

### Restore

```bash
# Liệt kê các backup có sẵn
./scripts/restore.sh

# Restore từ backup cụ thể
./scripts/restore.sh 20241216_120000
```

### Backup tự động (Cron)

```bash
# Mở crontab
crontab -e

# Thêm dòng sau để backup hàng ngày lúc 2:00 AM
0 2 * * * cd /path/to/n8n-ubuntu-arm64 && ./scripts/backup.sh
```

## Troubleshooting

### Container không khởi động

```bash
# Xem logs
docker compose logs -f

# Xem logs của container cụ thể
docker compose logs -f n8n
docker compose logs -f postgres
```

### Lỗi kết nối database

1. Kiểm tra PostgreSQL đã sẵn sàng:
```bash
docker compose exec postgres pg_isready -U n8n
```

2. Restart các container:
```bash
docker compose restart
```

### Lỗi permission

```bash
# Sửa quyền thư mục
sudo chown -R 1000:1000 ./local-files
```

### Reset mật khẩu admin

```bash
# Dừng n8n
docker compose stop n8n

# Xóa biến auth và restart
# Chỉnh sửa .env, set N8N_BASIC_AUTH_ACTIVE=false
docker compose up -d n8n

# Sau khi vào được, bật lại auth
```

### Kiểm tra tài nguyên

```bash
# Xem tài nguyên sử dụng
docker stats

# Xem disk usage
docker system df
```

## Cấu trúc thư mục

```
n8n-ubuntu-arm64/
├── docker-compose.yml    # Cấu hình Docker Compose
├── .env.example          # Template biến môi trường
├── .env                  # Biến môi trường (không commit)
├── .gitignore            # Git ignore rules
├── LICENSE               # GPLv3 License
├── README.md             # Tài liệu này
├── local-files/          # Files cho n8n workflows
├── backups/              # Thư mục backup
└── scripts/
    ├── setup-ubuntu.sh   # Script cài đặt Ubuntu
    ├── backup.sh         # Script backup
    └── restore.sh        # Script restore
```

## License

Dự án này được phân phối dưới giấy phép [GNU General Public License v3.0](LICENSE).

## Đóng góp

Mọi đóng góp đều được hoan nghênh! Vui lòng tạo Issue hoặc Pull Request.

## Tác giả

**Phan Minh Tài**
- GitHub: [@taipm](https://github.com/taipm)
