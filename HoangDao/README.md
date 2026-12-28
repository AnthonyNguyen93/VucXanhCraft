# Hoang Đảo · Ánh đèn cuối vịnh

[**Tải bản v1 gói trong một tệp HTML**](https://github.com/AnthonyNguyen93/VucXanhCraft/raw/refs/heads/feat/hoang-dao-v1/HoangDao/dist/Hoang-Dao-v1.html) · [Kết quả kiểm tra](../AUDIT_REPORT.md) · [Bàn giao](../HANDOFF.md)

An, một người vẽ hải đồ, lần theo tín hiệu cuối cùng của mẹ rồi bị đắm tàu ở Bãi Trăng. Đèn biển đã tắt. Trên bờ, một người vá lưới còn giữ mảnh buồm cũ. Ngoài khơi, một chiếc tàu chở 23 người đang tìm đường về. Muốn thắp lại ngọn đèn, An phải gây dựng lại xóm chài từng nuôi mình khôn lớn.

![An bên xác tàu ở Bãi Trăng](docs/bai-trang.webp)

## Vào game

Tải [Hoang-Dao-v1.html](dist/Hoang-Dao-v1.html) về máy và mở bằng trình duyệt hiện đại hỗ trợ Canvas, WebP và ES Modules. Tệp đã chứa tranh, phông chữ, CSS và mã trò chơi. Nếu trình duyệt giới hạn tệp cục bộ, chạy lệnh sau từ gốc kho rồi mở [bản đóng gói](http://127.0.0.1:4173/HoangDao/dist/Hoang-Dao-v1.html) hoặc [bản phát triển](http://127.0.0.1:4173/HoangDao/index.html).

```sh
node server.mjs
```

Không cần cài thư viện để chơi. Tệp `HoangDao/index.html` dùng module bên ngoài và cần máy chủ HTTP. GitHub Pages của kho vẫn phục vụ Vực Xanh 3D.

**Năm phút đầu**. Chạm xác tàu gần bờ, nhặt đá cuội rồi mở Chế tạo để làm rìu. Chặt dừa và nhặt bông trắng lấy sợi. Mở Xây dựng, chọn Mái trú rồi chạm đất trống hoặc dùng Đặt tự động. Dọn cành và đá nhỏ nếu thiếu chỗ. Nhóm lửa, về nhà ngủ hoặc tiếp tục khám phá đến sáng.

## Điều khiển

| Việc | Bàn phím | Chuột hoặc cảm ứng |
|---|---|---|
| Đi, chạy | WASD hoặc mũi tên, giữ Shift | Chạm đất hoặc kéo nửa trái màn hình. Kéo xa để chạy |
| Tương tác | E | Chạm thẳng vào vật hoặc nút bàn tay |
| Săn và né | F, Space | Chạm thú hoặc nút kiếm, nút chạy để né |
| Ăn, uống, hồi máu | 1, 2, 3 | Chạm thanh no, nước, máu |
| Túi đồ, chế tạo, xây dựng | I, C, B | Ba nút đầu trên thanh công cụ |
| Nhật ký, bản đồ | J, M | Nút sổ và bản đồ. Chạm bản đồ để ghim |
| Tạm dừng, đóng | Esc | Nút menu hoặc dấu đóng |
| Câu cá | E khi phao vào vùng vàng | Chạm Kéo cần |
| Lái thuyền | WASD, Shift tăng tốc | Chạm đích hoặc kéo hướng đi |

### Nhịp chơi

- 15 chương có 58 mục tiêu. Mỗi ngày dài 8 phút ở tốc độ thường. Thời gian dừng khi mở bảng. Hoàn thành chương cho phép ngủ sớm ở nhà. Khi chưa xong, An có thể ngủ từ 19 giờ. Nhiệm vụ dở dang vẫn còn vào sáng hôm sau.
- Lời thoại trong nhật ký nhắc lại câu chuyện. Chạm một nguyên liệu trong công thức để tìm nguồn gần nhất hoặc xem cách làm. Dấu thoi vàng chỉ mục tiêu. Bỏ ghim để tiếp tục đi theo truyện.
- Mái trú nâng thành nhà lá rồi nhà sàn. Có thể dời công trình miễn phí. Bàn mộc, bếp, lò mở công thức trên toàn đảo. Dân làng làm việc mỗi 90 giây chơi. Nhận hàng tại Bảy, Mai hay kho. Cối xay và hai nhà ngư dân đầu tiên tăng sản lượng.
- Lấy nước ở suối hoặc bể hứng. Gieo rồi tưới từng luống, đóng bảng và quay lại sau 69 giây. Mưa cũng tưới cây. Thú rừng có thể lao theo đường cảnh báo đỏ. Lửa và nhà giúp hồi máu. Khi gục, An được đưa về trại. Có kho sẽ bảo toàn khẩu phần.
- Bến có hai cách đi biển. Lắp buồm ở chương 3 rồi đến Hòn Mầm. Hòn Mắt mở khi sương tan ở chương 10. Dùng thuyền ở bờ tây để trở lại. Mục **Hải trình** dành cho các chuyến tự lái. Tìm phao vàng, tránh đá ngầm, vớt thùng để sửa tàu. Mở bảng góc trái để bỏ chuyến và về bến.
- Mỗi chương mở thêm một điểm cắm cờ trong **Nhật ký → Khôi phục**. Mang đủ vật liệu đến để sửa điểm đó. Từ đó có thể nhận sản vật mỗi 6 phút chơi và đặt trang trí tương ứng trong làng.
- Có 8 đơn hàng, 12 thư, 12 chuyến biển, 15 điểm khôi phục và hai kết truyện. Cả hai đều mở chơi tự do. Hai giờ là mục tiêu cho lượt khám phá và phát triển làng. Thời lượng tùy cách chơi, nhất là khi ngủ sớm hoặc bỏ qua việc phụ.

![Chuyến hải trình đầu tiên giữa các bãi san hô](docs/hai-trinh.webp)

### Chuyển máy

Game dùng khóa riêng `hoang_dao_v1`, dự phòng `hoang_dao_v1.bak` và tùy chọn `hoang_dao_v1.mute`. Tự lưu sau khoảng 15 giây chơi, ở các mốc truyện, khi xây nhà, khi đổi vùng và lúc chuyển cửa sổ. Đang chặt cây hoặc câu dở thì phải thao tác lại khi nạp. Chuyến biển lưu cả vị trí, tình trạng thuyền, phao và thùng hàng. Bản dự phòng được đọc nếu bản chính không hợp lệ.

Mở menu → **Xuất bản lưu** trước khi đổi trình duyệt, máy, đường dẫn, dùng chế độ riêng tư hoặc tạo ván khác. Trên máy mới chọn **Mở tệp lưu**. Một trình duyệt có thể tách kho dữ liệu theo đường dẫn tệp, tên miền và cổng.

## Phát triển

```sh
node HoangDao/tools/pack.mjs HoangDao/dist/Hoang-Dao-v1.html
node --test HoangDao/tests/*.test.js
```

Bài kiểm tra so sánh từng byte bản đóng gói với mã nguồn. Khi sửa game, chạy đóng gói trước. Tùy chọn chạy `node HoangDao/tools/check-browser.mjs` trên máy có Chromium và Playwright Core. Có thể đặt `CHROMIUM` trỏ đến tệp chạy trình duyệt, `PLAYWRIGHT_CORE` trỏ đến thư mục module, `HOANG_CAPTURE` trỏ tới thư mục ngoài kho để lưu ảnh và bản lưu tái hiện.

| Phần | Nơi sửa |
|---|---|
| Chương truyện, vật phẩm, yêu cầu | `src/data.js` |
| Địa hình, đảo, thú và tài nguyên | `src/world.js` và `src/terrain.js` |
| Sinh tồn, chế tạo, chiến đấu và lưu | `src/game.js` |
| Khôi phục, trang trí và hải trình | `src/projects.js` và `src/sea.js` |
| Vẽ, bảng, âm thanh, đầu vào | `src/render.js`, `src/ui.js`, `src/icons.js`, `src/audio.js`, `src/main.js` |
| Tuyến chơi và hồi quy | `tests/campaign.test.js`, `tests/rules.test.js` |

Mỗi đảo có tâm và bán kính riêng. Khi thêm đảo, cập nhật `SIZE`, `ISLANDS`, hàm chọn vùng `island`, bến về, tuyến `travel` và mục tiêu bản đồ. Giữ ID tài nguyên ổn định hoặc bổ sung chuyển đổi bản lưu khi thay đổi bộ sinh. Các hải trình dùng hạt giống riêng. Thêm mục ở cuối danh sách để duy trì thành tích cũ.

Tranh bìa và năm bộ hình được tạo riêng cho Hoang Đảo bằng công cụ tạo ảnh và đóng gói WebP. Hình trên trang này là ảnh chụp game. Phông Noto Sans được rút gọn từ tài nguyên của kho theo [SIL OFL](assets/OFL.txt). Tiếng sóng, lá, bước chế tạo và hiệu ứng được tổng hợp trực tiếp qua Web Audio.
