# Hỗ trợ Remote Bluetooth Xiaomi Mi Box S 4K (3rd Gen)

## 1. Vấn đề trên ROM gốc DaiVietPDA
- Trong bản gốc `TX3Mini-2021-ATV9-v3.1.img`, thư mục `/vendor/usr/keylayout/` **không có** file ánh xạ cho thiết bị Xiaomi (`Vendor_2717`).
- Khi ghép nối Bluetooth với remote Mi Box S / Xiaomi TV Box S (1st, 2nd, 3rd Gen), Android dùng `Generic.kl` khiến một số phím (`HOME`, `BACK`, `VOICE_ASSIST`, phím tắt) hoạt động sai hoặc không phản hồi.

## 2. Giải pháp trong ROM custom
- Tích hợp file [Vendor_2717_xiaomi_bt.kl](file:///e:/Documents/GitHub/tx3-mini-rom/overlays/vendor/usr/keylayout/Vendor_2717_xiaomi_bt.kl) vào `/vendor/usr/keylayout/` cho toàn bộ các Product ID trong [product_ids.txt](file:///e:/Documents/GitHub/tx3-mini-rom/overlays/vendor/usr/keylayout/product_ids.txt) (`2717`, `3144`, `3200`, `32b0`–`32bf`).
- Giữ nguyên `Bluetooth.apk`, `BluetoothRemote.apk`, `AtvRemoteService.apk` và `Katniss.apk` (Google Assistant) để hỗ trợ tìm kiếm giọng nói qua mic trên remote.

## 3. Cách ghép nối (Pair) trên TX3 Mini
1. Vào **Cài đặt** $\rightarrow$ **Điều khiển từ xa và phụ kiện** $\rightarrow$ **Thêm phụ kiện**.
2. Trên remote Mi Box S, nhấn giữ đồng thời 2 phím **Apps/Back** (hoặc **Mi/Home** + **Back/Menu** tùy đời remote) khoảng 5 giây cho đến khi nghe tiếng bíp / đèn nhấp nháy.
3. Chọn tên remote Xiaomi trên màn hình để kết nối.
