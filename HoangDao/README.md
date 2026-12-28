# Hoang Đảo · Ánh đèn cuối vịnh

[**Chơi Hoang Đảo v1.2 online**](https://anthonynguyen93.github.io/VucXanhCraft/HoangDao/) · [**Tải bản v1.2 gói trong một tệp HTML**](https://github.com/AnthonyNguyen93/VucXanhCraft/raw/refs/heads/feat/hoang-dao-v1/HoangDao/dist/Hoang-Dao-v1.html) · [Kết quả kiểm tra](../AUDIT_REPORT.md) · [Bàn giao](../HANDOFF.md)

An, một người vẽ hải đồ, lần theo tín hiệu cuối cùng của mẹ rồi bị đắm tàu ở Bãi Trăng. Đèn biển đã tắt. Trên bờ, một người vá lưới còn giữ mảnh buồm cũ. Ngoài khơi, một chiếc tàu chở 23 người đang tìm đường về. Muốn thắp lại ngọn đèn, An phải gây dựng lại xóm chài từng nuôi mình khôn lớn.

![An bên xác tàu ở Bãi Trăng](docs/bai-trang.webp)

## Vào game

Màn hình đầu có sóng, ánh nước, chim biển, đèn hải đăng và gió thổi qua tóc, khăn của An. Để dùng tranh tĩnh, bật tùy chọn giảm chuyển động trên thiết bị.

Tải [Hoang-Dao-v1.html](dist/Hoang-Dao-v1.html) về máy và mở bằng trình duyệt hiện đại hỗ trợ Canvas, WebP và ES Modules. Tệp đã chứa tranh, phông chữ, CSS và mã trò chơi. Nếu trình duyệt giới hạn tệp cục bộ, chạy lệnh sau từ gốc kho rồi mở [bản đóng gói](http://127.0.0.1:4173/HoangDao/dist/Hoang-Dao-v1.html) hoặc [bản phát triển](http://127.0.0.1:4173/HoangDao/index.html).

```sh
node server.mjs
```

Không cần cài thư viện để chơi. Tệp `HoangDao/index.html` dùng module bên ngoài và cần máy chủ HTTP. Trên GitHub Pages, Hoang Đảo dùng đường dẫn riêng `/VucXanhCraft/HoangDao/`. [Vực Xanh 3D](https://anthonynguyen93.github.io/VucXanhCraft/) ở trang gốc.

**Năm phút đầu**. Chạm xác tàu gần bờ, nhặt đá cuội rồi mở Chế tạo để làm rìu. Chặt dừa và nhặt bông trắng lấy sợi. Mở Xây dựng, chọn Mái trú rồi chạm đất trống hoặc dùng Đặt tự động. Dọn cành và đá nhỏ nếu thiếu chỗ. Nhóm lửa, về nhà ngủ hoặc tiếp tục khám phá đến sáng.

## Ra biển lần đầu

Chọn **Ra khơi** hoặc nhấn **R** bất cứ lúc nào trên bờ. Chạm vào nước cũng mở bảng này. Mục **Việc tiếp theo** dựa trên số đồ đang có. Chọn **Đi tới** để An đi bộ đến gần mục tiêu, rồi nhấn **E** hoặc chạm vật. Có thể đổi hướng hoặc chọn **Dừng lại** giữa đường. Muốn tự đi, chọn **Chỉ đường** để ghim đích. Khi đã đủ nguyên liệu, mở công thức được đánh dấu và chọn **Làm đủ** để chế đúng số còn thiếu. Chạm vào tên nhiệm vụ bên trái hay nhấn **J** để đọc lại lời của nhân vật.

1. **Dạt vào Bãi Trăng**. Lục xác tàu, làm rìu, dựng mái trú và lửa trại. Về mái trú chọn **Ngủ đến sáng**.
2. **Người vá lưới**. Lấy nước ở suối Lưng Đồi, dựng bàn mộc, mang 2 nước, 4 quả và 2 dây thừng đến cho bác Bảy. Làm cần câu rồi ngủ ở nhà.
3. **Con nước bạc**. Dựng bến trên cát sát nước. Có thể dùng **Đặt tự động** gần dấu vàng ở Bãi Trăng. Tại bến, chọn **Thả câu**. Chạm **Kéo cần** hoặc nhấn **E** mỗi khi phao vào vạch vàng. Câu thành công 5 mẻ, vào **Chế tạo → Nấu ăn** để nướng 4 phần cá rồi **Vật liệu → May buồm**. Mang 1 buồm, 4 phần đồ nướng và 3 nước tới bến. Chọn **Lắp buồm và chất lương**.
4. **Sang Hòn Mầm**. Mở lại bến và chọn **Đến Hòn Mầm**. Chuyến đầu qua đêm mở chương 4. Mai cần 4 lá thuốc, 2 vải và 3 dừa. Có thể tìm thêm trên đảo. Giao đồ cho Mai để nhận 5 hạt giống và 3 nước. Chọn **Đi tới** ở cuối lời nhắn của Mai để ra thuyền bờ tây, sau đó chọn **Về Đảo Trăng**. Khi về xóm, chế lao tre để phòng thân.

**Hải trình phụ** cho phép tự lái qua phao và đá ngầm. Bến mở tuyến đến Hòn Mắt ở chương 10.

## Chế tạo và đổi vũ khí

Nhấn **V** để xem hình, cấp, tầm đánh, sát thương và hao sức. Chế xong, An cầm ngay vũ khí mới. Có thể đổi lại miễn phí. Nhấn **F** khi có thú trong tầm hoặc chạm thẳng vào con muốn đánh. Cần trang bị vũ khí mới gây được sát thương. Rìu, cuốc và cần câu tự dùng khi làm việc.

| Vũ khí | Nơi mở | Vật liệu | Công dụng |
|---|---|---|---|
| Dao phát · I | Từ đầu | 2 gỗ, 2 đá, 3 sợi | Chém vòng gần, phát tre lấy thêm 3 sợi |
| Lao tre · II | Bàn mộc | 7 gỗ, 4 đá, 2 dây | Đỡ lúc lợn rừng lấy đà để chặn cú lao và tăng sát thương |
| Cung săn · II | Bàn mộc | 8 gỗ, 3 dây, 1 vải, 2 đá | Săn hươu từ xa, hiệu quả thấp với lợn rừng |
| Đinh ba đồng · III | Lò luyện | 5 thỏi đồng, 2 dây, 7 gỗ | Chặn cú lao, gây 6 sát thương lên lợn rừng |

![Bốn vũ khí và công dụng trong bảng Vũ khí](docs/vu-khi.webp)

## Điều khiển

| Việc | Bàn phím | Chuột hoặc cảm ứng |
|---|---|---|
| Đi, chạy | WASD hoặc mũi tên, giữ Shift | Chạm đất hoặc kéo nửa trái màn hình. Kéo xa để chạy |
| Tương tác | E | Chạm thẳng vào vật hoặc nút bàn tay |
| Hướng dẫn đi biển, đổi vũ khí | R, V | Ra khơi, Vũ khí |
| Săn và né | F, Space | Chạm thú hoặc nút kiếm, nút chạy để né |
| Ăn, uống, hồi máu | 1, 2, 3 | Chạm thanh no, nước, máu |
| Túi đồ, chế tạo, xây dựng | I, C, B | Chạm Túi đồ, Chế tạo hoặc Xây dựng ở thanh dưới |
| Nhật ký, bản đồ | J, M | Chạm Nhật ký hoặc Hải đồ ở thanh dưới. Chạm bản đồ để ghim |
| Tạm dừng, đóng | Esc | Nút menu hoặc dấu đóng |
| Câu cá | E khi phao vào vùng vàng | Chạm Kéo cần |
| Lái thuyền | WASD, Shift tăng tốc | Chạm đích hoặc kéo hướng đi |

### Nhịp chơi

- 15 chương có 58 mục tiêu. Mỗi ngày dài 8 phút ở tốc độ thường. Thời gian dừng khi mở bảng. Hoàn thành chương cho phép ngủ sớm ở nhà. Khi chưa xong, An có thể ngủ từ 19 giờ. Nhiệm vụ dở dang vẫn còn vào sáng hôm sau.
- Lời thoại trong nhật ký nhắc lại câu chuyện. Chạm một nguyên liệu trong công thức để tìm nguồn gần nhất hoặc xem cách làm. Dấu thoi vàng chỉ mục tiêu. Bỏ ghim để tiếp tục đi theo truyện.
- Mái trú nâng thành nhà lá rồi nhà sàn. Có thể dời công trình miễn phí. Bàn mộc, bếp, lò mở công thức trên toàn đảo. Dân làng làm việc mỗi 90 giây chơi. Nhận hàng tại Bảy, Mai hay kho. Cối xay và hai nhà ngư dân đầu tiên tăng sản lượng.
- Lấy nước ở suối hoặc bể hứng. Gieo rồi tưới từng luống, đóng bảng và quay lại sau 69 giây. Mưa cũng tưới cây. Thú rừng có thể lao theo đường cảnh báo đỏ. Lửa và nhà giúp hồi máu. Khi gục, An được đưa về trại. Có kho sẽ bảo toàn khẩu phần.
- Khi tự lái, tìm phao vàng, tránh đá ngầm, vớt thùng để sửa tàu. Mở bảng góc trái để bỏ chuyến và về bến.
- Mỗi chương mở thêm một điểm cắm cờ trong **Nhật ký → Khôi phục**. Mang đủ vật liệu đến để sửa điểm đó. Từ đó có thể nhận sản vật mỗi 6 phút chơi và đặt trang trí tương ứng trong làng.
- Có 8 đơn hàng, 12 thư, 12 chuyến biển, 15 điểm khôi phục và hai kết truyện. Cả hai đều mở chơi tự do. Hai giờ là mục tiêu cho lượt khám phá và phát triển làng. Thời lượng tùy cách chơi, nhất là khi ngủ sớm hoặc bỏ qua việc phụ.

![Chuyến hải trình đầu tiên giữa các bãi san hô](docs/hai-trinh.webp)

### Chuyển máy

Bản v1.2 mở được bản lưu v1.0 và v1.1. An tự cầm đinh ba đồng hoặc lao tre nếu đã chế từ trước. Game dùng khóa riêng `hoang_dao_v1`, dự phòng `hoang_dao_v1.bak` và tùy chọn `hoang_dao_v1.mute`. Tự lưu sau khoảng 15 giây chơi, ở các mốc truyện, khi xây nhà, khi đổi vùng và lúc chuyển cửa sổ. Đang chặt cây hoặc câu dở thì phải thao tác lại khi nạp. Chuyến biển lưu cả vị trí, tình trạng thuyền, phao và thùng hàng. Bản dự phòng được đọc nếu bản chính không hợp lệ.

Mở menu → **Xuất bản lưu** trước khi đổi trình duyệt, máy, đường dẫn, dùng chế độ riêng tư hoặc tạo ván khác. Trên máy mới chọn **Mở tệp lưu**. Một trình duyệt có thể tách kho dữ liệu theo đường dẫn tệp, tên miền và cổng.

## Phát triển

```sh
node HoangDao/tools/pack.mjs HoangDao/dist/Hoang-Dao-v1.html
node --test HoangDao/tests/*.test.js
```

Bài kiểm tra so sánh từng byte bản đóng gói với mã nguồn. Khi sửa game, chạy đóng gói trước. Tùy chọn chạy `node HoangDao/tools/check-browser.mjs` trên máy có Chromium và Playwright Core. Thêm `--pages` để thử link công khai và đối chiếu từng byte với bản đóng gói. Có thể đặt `CHROMIUM` trỏ đến tệp chạy trình duyệt, `PLAYWRIGHT_CORE` trỏ đến thư mục module, `HOANG_CAPTURE` trỏ tới thư mục ngoài kho để lưu ảnh và bản lưu tái hiện.

Lệnh `node HoangDao/tools/play-to-mai.mjs` chơi thử từ ván mới trên GitHub Pages đến khi nhật ký xác nhận đón Mai. Có thể truyền URL bản thử cục bộ làm tham số đầu tiên. Lệnh này chỉ đọc chỉ dẫn, điểm đánh dấu và điều khiển hiển thị. Dùng `HOANG_CAPTURE` nếu cần lưu ảnh các mốc truyện.

| Phần | Nơi sửa |
|---|---|
| Chương truyện, vật phẩm, yêu cầu | `src/data.js` |
| Địa hình, đảo, thú và tài nguyên | `src/world.js` và `src/terrain.js` |
| Dẫn truyện, nguyên liệu và đường ra biển | `src/guide.js` |
| Sinh tồn, chế tạo, chiến đấu và lưu | `src/game.js` |
| Khôi phục, trang trí và hải trình | `src/projects.js` và `src/sea.js` |
| Hoạt cảnh màn hình đầu | `src/title.js` |
| Vẽ, bảng, âm thanh, đầu vào | `src/render.js`, `src/ui.js`, `src/icons.js`, `src/audio.js`, `src/main.js` |
| Tuyến chơi và hồi quy | `tests/campaign.test.js`, `tests/rules.test.js`, `tests/guide-combat.test.js` |

Mỗi đảo có tâm và bán kính riêng. Khi thêm đảo, cập nhật `SIZE`, `ISLANDS`, hàm chọn vùng `island`, bến về, tuyến `travel` và mục tiêu bản đồ. Giữ ID tài nguyên ổn định hoặc bổ sung chuyển đổi bản lưu khi thay đổi bộ sinh. Các hải trình dùng hạt giống riêng. Thêm mục ở cuối danh sách để duy trì thành tích cũ.

Tranh bìa và chín bộ hình được tạo riêng cho Hoang Đảo bằng công cụ tạo ảnh và đóng gói WebP. Hình trên trang này là ảnh chụp game. Phông Noto Sans được rút gọn từ tài nguyên của kho theo [SIL OFL](assets/OFL.txt). Tiếng sóng, lá, bước chế tạo và hiệu ứng được tổng hợp trực tiếp qua Web Audio.
