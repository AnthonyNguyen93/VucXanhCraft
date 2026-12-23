# Nhật ký thay đổi Vực Xanh 3D

[Chơi trên Web](https://anthonynguyen93.github.io/VucXanhCraft/) · [Cách chơi](VucXanh/README.md) · [Báo cáo kiểm thử](AUDIT_REPORT.md) · [Bàn giao](HANDOFF.md)

## 23/12/2026 · Sửa lỗi sau đợt 10

Đã hợp nhất [PR #11](https://github.com/AnthonyNguyen93/VucXanhCraft/pull/11) vào `main` tại `c16082e`. [Bản Web b52e353](https://anthonynguyen93.github.io/VucXanhCraft/) đã qua [kiểm tra trực tiếp bằng Chrome](https://github.com/AnthonyNguyen93/VucXanhCraft/actions/runs/51310016989/job/158506898495).

### Lặn và nhặt vật tư

- Có thể nhặt mô-đun cắt từ phía cầu tàu mà không bị thân thuyền cứu hộ chắn. Tìm hộp có nẹp cam trên cát, rồi bơi dọc thuyền lấy đồng và cao su. Hai cụm thạch anh và đồng ở vòm đá nằm trong luồng bơi.
- Pin kín nước, linh kiện tàu, nước sạch trên Đảo Đá Nam và tinh thể rời trong hang đã có mô hình. Tinh thể nằm cách mạch Titan để ngắm được khi bơi vào nhánh trái.
- La bàn giữ tối đa ba mốc, ưu tiên hướng nạp O2. Trên bờ, la bàn chọn trạm bơm gần nhất khi bình yếu. Trong hang, người đã có đồ chịu áp suất thấy hướng tới cột bọt khẩn cấp.
- Phao Lõi tín hiệu và túi trôi cách nhau khi rơi cùng vị trí. Tải lại ván cũ cũng tách các phao chồng nhau. Lấy hết rồi đóng túi sẽ dọn phao rỗng.

### Điều khiển và kho đồ

- Bảng nhiệm vụ đầu ván tạm dừng sinh tồn và để chuột tự do. Bấm chuột trái hoặc Enter để bắt đầu. Cú bấm đóng bảng không đánh, đặt công trình hoặc xoay camera.
- Bấm hoặc kéo để chuyển cả chồng giữa túi và kho. Giữ **Shift** khi bấm để chuyển một món. Giao diện báo khi chuyển được một phần hoặc không đủ sức mang. Thả sau khi đổi kho hoặc thay vật phẩm trong ô sẽ bị hủy.
- Túi thu hồi chỉ cho lấy đồ. Màn hình mở khoang bè và rương có hướng dẫn riêng. Hai cột vừa khung cuộn.
- Dùng **V** để chuyển rương có sẵn cạnh chòi. Khóa thao tác tháo rương này để tránh nhận vật liệu miễn phí sau mỗi lần tải. Rương tự xây vẫn tháo được theo quy tắc cũ.

### Lưu ván và phần thưởng

- Nếu túi và rương thiếu chỗ, game giữ nguyên gói thưởng rồi tự trao một lần khi đủ chỗ, kể cả sau khi lưu và tải lại. Lưu nhanh và tự lưu khi sửa tháp tính cả phần thưởng vừa đạt.
- Giữ định dạng v2 và mã vật phẩm. Các món đã nhặt giữ nguyên trạng thái. Ván cũ thiếu lịch sử thưởng không nhận lại thưởng của các mốc đã qua. Dữ liệu thưởng sai kiểu bị từ chối.
- Giữ đèn đang bật khi tải lại lúc cầm máy cắt hoặc dụng cụ. Chơi mới từ menu tạm dừng đặt lại bộ đếm tự lưu, đòn đánh và trạng thái xây dựng.

### Công cụ kiểm tra

- Thêm `first_dive_test.gd` để đi bộ, xây nền, lặn và nhặt bằng E từ ván mới. Thêm `audit_regression_test.gd` cho kho đồ, bảng nhiệm vụ, đèn, cứu hộ, mục tiêu dưới nước và tệp lưu.
- Bản xuất Web kèm trang thử iframe chặn khóa chuột. `tools/check-web.cjs` kiểm tra nội dung tải qua HTTP, mở ván mới trong Chromium và đọc lại tệp lưu thử từ IndexedDB. Playwright chỉ phục vụ kiểm thử.

## 23/12/2026 · Đợt 7–10

- **Đợt 7** thêm bảng nhiệm vụ và phần thưởng, rương cạnh chòi, chỉ hướng nạp khí, giới hạn độ sâu 42 m, hiệu ứng vung tay và tiếng thở.
- **Đợt 8** đưa túi và rương lên hai cột, thêm chuyển tất cả, âm thanh môi trường và tiếng bước chân theo bề mặt.
- **Đợt 9** thay đổi hải đăng, tán dừa, cá mập và san hô.
- **Đợt 10** thêm kéo thả giữa túi và rương, khôi phục rương có sẵn khi mở ván cũ thiếu rương.

## 18/12/2026 · Sinh vật và môi trường

- Lưu vị trí thú còn đủ máu, tránh hồi sinh sát người chơi và ngăn tấn công xuyên vật cản. Điều chỉnh vùng nước cho mực, bạch tuộc, cá mập và thống nhất tầm săn với lời nhắc.
- Làm mới cảnh đảo nhiệt đới. Thêm kiểm tra hồi quy sinh vật và xác minh lưu ván Web.

## 03–14/12/2026 · Quần đảo và đợt 1–5

- Mở rộng tới hai đảo xa, Rạn Ngoài, Tàu Hàng và Hang Ngầm. Thêm bè, khoang hàng, hải đồ, săn bắt, chế biến, thể lực, khí nén và áp suất.
- Bổ sung cách xoay camera khi trình duyệt từ chối khóa chuột. Cải thiện chỉ dẫn từ vòm đá tới sửa tháp, trình tự mở bản vẽ và lưu ngay khi hoàn thành.
- Duy trì tuyến ven bờ cho ván v2 cũ. Tách bản xuất Web khỏi dự án desktop.
