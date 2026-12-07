# Quy tắc làm việc trên Repo `tx3-mini-rom`

Tài liệu này quy định nguyên tắc phát triển và vận hành cho dự án ROM TX3 Mini (Amlogic S905W).

## 1. Nguyên tắc chung & Bảo mật
- **Nghiên cứu & duyệt trước khi build:** Mọi thay đổi lớn về phân vùng, bootloader, hoặc danh sách ứng dụng cần được đánh giá tương thích trước khi chạy build ROM.
- **Lưu toàn bộ link tải vào GitHub Secrets:** Tuyệt đối **không** ghi cứng (hardcode) link tải Google Drive, Yandex Disk hoặc URL chứa tài nguyên riêng tư vào mã nguồn, tài liệu hay lịch sử Git. Mọi link nguồn (`BASE_ROM_URL`, `DUALBOOT_ROM_URL`, `EXTRA_APK_URLS`) phải được lưu trong **GitHub Repository Secrets** (hoặc truyền qua `workflow_dispatch` inputs lúc chạy).
- **Không commit file nhị phân lớn vào Git:** Không đẩy file `.img`, `.zip`, `.apk` vượt quá giới hạn GitHub (`100 MB`) vào repository. Phát hành thành phẩm qua **GitHub Releases**.
- **Luôn kiểm tra kiến trúc ABI:** TX3 Mini ATV9 chạy hệ điều hành 32-bit (`armeabi-v7a`). Mọi APK tích hợp sẵn bắt buộc phải có thư viện `armeabi-v7a` (không dùng APK chỉ có `arm64-v8a`).

## 2. Quy tắc sửa đổi ROM (`ext4` & Amlogic v2)
- **Bảo toàn SELinux xattrs:** Khi chỉnh sửa phân vùng `system`, `vendor`, `product`, phải convert từ sparse sang raw `ext4` (`simg2img`), mount `loop`, giữ nguyên context của hệ thống, và dùng `setfattr -n security.selinux` cho mọi file mới thêm vào (`.apk`, `.xml`, `.kl`, `.rc`, `hosts`).
- **Whitelist quyền `priv-app`:** Mọi ứng dụng đặt trong `/system/priv-app/` có khai báo quyền privileged (như `WRITE_SECURE_SETTINGS`) phải có file cấu hình trong `/system/etc/permissions/`.
- **Cài sẵn app có thể gỡ bỏ:** Các app người dùng cài thêm đặt vào `/vendor/preinstall/` và cài qua `pm install -r` một lần khi boot để người dùng có thể gỡ cài đặt bình thường.
- **Đóng gói chuẩn Amlogic v2:** Dùng `scripts/aml_img_tool.py` để tự động cập nhật `VERIFY` SHA1SUM và CRC32 header.

## 3. Quy tắc GitHub Actions Workflow
- **Chia nhỏ thành các job độc lập:** Workflow `.github/workflows/build-rom.yml` tách thành `build-launcher` $\rightarrow$ `build-rom` $\rightarrow$ `release` để khi một bước gặp lỗi có thể dùng **Re-run failed jobs** mà không chạy lại các bước đã thành công.
- **Thành phẩm Release:** Nén file `.img` thành `.img.zip` kèm file `.sha256` để giảm dung lượng tải về (không đính kèm file `.apk` rời lên Release).
