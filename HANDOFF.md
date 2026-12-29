# Bàn giao Hoang Đảo v1.3 · 29/12/2026

[Chơi trên GitHub Pages](https://anthonynguyen93.github.io/VucXanhCraft/HoangDao/) · [Tệp tự chứa](HoangDao/dist/Hoang-Dao-v1.html) · [Hướng dẫn](HoangDao/README.md) · [Kiểm thử](AUDIT_REPORT.md)

Tiếp tục trên `feat/hoang-dao-v1` của `AnthonyNguyen93/VucXanhCraft`. Nhánh nguồn trước vòng này ở `7ff1698`. Chỉ xuất tệp đóng gói thành `HoangDao/index.html` trên `gh-pages`, mốc trước khi xuất là `ed3a538`. Giữ nguyên `main` và trang gốc Vực Xanh 3D.

[Bản đầu vòng kiểm tra e1216d6](https://github.com/AnthonyNguyen93/VucXanhCraft/commit/e1216d6cc8eab47315c4be9dfaee846613fdf1fa) đã [triển khai thành công](https://github.com/AnthonyNguyen93/VucXanhCraft/actions/runs/52467602102). SHA-256 của tệp HTML là `ed1d1c8310f0770bc079d0c12cf7179bce8dd35cdb44dee465b109d172a547f4`. [Ba lượt kiểm tra trên bản đầu v1.3](https://github.com/AnthonyNguyen93/VucXanhCraft/actions/runs/52467266415) đã đạt, trong đó có ván mới gặp Mai, giao đồ rồi về Bãi Trăng lúc 7 giờ ngày 4.

[Kiểm tra trước vòng chơi liên tục](https://github.com/AnthonyNguyen93/VucXanhCraft/actions/runs/52467783483) dùng mã nguồn `e11effb`. Cả hai tác vụ kiểm tra đã chọn đều đạt. Chrome nhận đúng 4.068.426 byte ở máy tính và màn hình cảm ứng mô phỏng. Thử lại lặn, chiến đấu, gia đình và chơi tự do sau khi tải lại thành công. Vực Xanh 3D mở được, di chuyển và lưu được. Từ `ed3a538` đến `e1216d6` trên Pages chỉ đổi `HoangDao/index.html`.

### Chơi liền mạch tới khi đón con

Dùng `node HoangDao/tools/play-to-mai.mjs --family` với Chrome và Playwright Core. Commit có `[family-pages]` trên nhánh này chạy một trình duyệt duy nhất từ lúc chọn An nam tới khi cưới Mai và đặt tên con. Các bước theo dõi đọc dòng báo chương trong nhật ký kiểm thử của cùng tiến trình. Không nạp tệp hay tạo mốc để tiếp tục giữa chừng. [Lượt công khai đầu](https://github.com/AnthonyNguyen93/VucXanhCraft/actions/runs/52468802034) tới cửa trạm chương 8. Công cụ đã bỏ sót từ “thổi” trong câu đố. Đã sửa cách đọc, thêm nhắc số chữ số khi nhập sai, sửa điểm dừng ngoài bãi cạn khi thử từ đất liền, hướng dẫn đúng bến, giao hàng và trồng rau. Bản đóng gói qua 41/41 bài kiểm tra. [Lượt thứ hai](https://github.com/AnthonyNguyen93/VucXanhCraft/actions/runs/52471489813) bắt đầu trên [bản sửa hướng dẫn](https://github.com/AnthonyNguyen93/VucXanhCraft/actions/runs/52471375730) và đã vượt bãi cạn.

### Mỹ thuật và thiết bị

- Thay hình ghép bằng tranh cùng phong cách Bãi Trăng. Bốn vùng lặn, Đèo Trúc, động tác của An, vật phẩm và sáu tranh kể chuyện dùng WebP cục bộ. `src/wild-art.js` dùng chung tọa độ với logic lặn. `src/render.js` chọn động tác theo mốc va chạm của game. `src/chapters.js` giữ tên kỷ vật khi đường bơi qua đàn cá.
- Đã thử giao diện mở đầu và vào đảo ở 390×844, 852×393, 1130×755. Đã kiểm tra 45 bài, gồm tranh, dụng cụ, hướng dẫn và tệp HTML. Màn hình ngang 852×393 đã hiện đủ hai nút chọn nhân vật mà không phải cuộn. Bản 8.049.828 byte có SHA-256 `32da45a3c3bf90f15490d01ea151092cd5427c7cafdfb590f2e07301b345c185`. [Bản 2da1118](https://github.com/AnthonyNguyen93/VucXanhCraft/actions/runs/52472771612) đã lên Pages. [Lượt Chrome trên bản tranh](https://github.com/AnthonyNguyen93/VucXanhCraft/actions/runs/52472905840) kiểm tra nội dung HTTP trước khi mở Cách chơi. [Lượt trên bản 8da49cf](https://github.com/AnthonyNguyen93/VucXanhCraft/actions/runs/52471489813) dừng ở bước 712, chương 19. Chrome hiển thị MAI VÀ AN. Công cụ so sánh phân biệt chữ hoa và chữ thường nên dừng trước lời thề. Sửa xác nhận ở lễ cưới và màn đặt tên, kiểm tra cả khi sai tên. Chạy lại từ đầu trên bản có hướng dẫn cứu hộ.
- Khi thử từ đầu có lần phải quay về trại liên tiếp ở mỏ đồng. Bản tiếp theo ghi nguyên nhân cứu hộ qua sự kiện trong phiên chơi. Bảng cứu hộ cho biết phím đỡ, né, tìm nước hoặc thức ăn và có nút mở nhật ký. Thêm cảnh báo màu trên thanh sinh tồn. Đạt 46/46 bài kiểm tra, bao gồm đòn húc ngay trước khi cạn nước. Thử lại vào đảo ở ba kích thước màn hình không có lỗi JavaScript. Kiểm tra thêm tên hiển thị được viết hoa trên trình duyệt, tổng cộng 47/47. [Ván mới aa830b6](https://github.com/AnthonyNguyen93/VucXanhCraft/actions/runs/52477170323) đã tải đúng tệp 2da1118 và chọn An nam. [Bản cứu hộ 35eabd8](https://github.com/AnthonyNguyen93/VucXanhCraft/actions/runs/52477455272) chứa 8.051.206 byte, SHA-256 `3565ba42d1f2eb696e6454de983fe44edfc17a7221d0b005cfb1bba5f1a37383`. Từ `e1216d6` đến đây trên Pages chỉ đổi `HoangDao/index.html`. Cần đối chiếu ở Chrome trực tuyến trên đúng bản này.

### Mốc tiến độ và cách thử

- Tạo ván để chọn An nam hoặc nữ sau đoạn mở đầu. Trong ván cũ An vẫn là nữ. Cờ `ending` giữ lựa chọn của An ở hải đăng. Truyện nối tiếp qua giấc ngủ sang chương 16. Chỉ `stat('child')` mới xác nhận phá đảo. Sau đó người chơi có thể tự do xây làng. Giữ khóa lưu `hoang_dao_v1`.
- Thử từ bờ bằng **Ra khơi → Lặn từ bờ**. Thử ngoài khơi ở chương 9 bằng **Nhật ký → Lái tới Xác tàu kéo → Thả neo → Nhảy xuống**. Bơi ngược về dây neo bằng Q, lên thuyền bằng E rồi nhổ neo bằng N. Hành trình có thể tiếp tục sau khi nạp giữa lượt lặn.
- Trong `HoangDao/src`, sửa khu lặn và trận đấu ở `expedition.js`, hình và chuyển động ở `wild-art.js`, cảnh truyện ở `chapters.js`, gia đình và câu đố ở `family.js`. `guide.js` quyết định việc nên làm tiếp. Chỉnh chương trong `data.js` rồi đóng gói lại theo [hướng dẫn](HoangDao/README.md#phát-triển).
- Khi quay lại lượt lặn gặp cá mập, hai lần bấm sau tín hiệu cũ vẫn mất 64 máu. Chuyển “Né ngay!” lên trước cú lao nửa giây và kéo dài động tác né qua đoạn nguy hiểm. Đã thử bấm ngay, trễ 300 và 450 ms trong mô phỏng. Cả hai lượt lao đều né được.
- Đã qua 37/37 bài kiểm tra và 45 lượt mô phỏng tiếp từ bản lưu cũ. Đã thử thao tác chạm trên Chromium mô phỏng, các trận đấu, lễ cưới, sinh con và mở lại chơi tự do. `[check-pages]` kiểm tra hai trò chơi, `[story-pages]` chơi ván mới tới Mai, `[depth-pages]` tạo mốc lưu từ chiến dịch rồi thử lặn và đoạn cuối trên Pages. Chỉ thêm các nhãn này vào commit sau khi bản công khai đã cập nhật.
- Lần tiếp theo nên thử trên Safari và Android thật, đo độ dễ hiểu của nhịp né và hỏi người chơi mới có tự tìm được dây neo hay không. Khi mở rộng truyện sau chương 20, giữ bản lưu có tên con và lựa chọn địa điểm cưới.

---

# Bàn giao Hoang Đảo v1.2 · 28/12/2026

**Nhánh làm việc** `feat/hoang-dao-v1`, tách từ `main` ở [118bc4d](https://github.com/AnthonyNguyen93/VucXanhCraft/commit/118bc4dcedd845793c0a88a399cef9f753f91a60). Kho `AnthonyNguyen93/Game-Promts` hiện mang tên `AnthonyNguyen93/VucXanhCraft`. Game mới độc lập trong [HoangDao/](HoangDao/). Giữ `main` và trang gốc của `gh-pages` cho Vực Xanh. Hoang Đảo có đường dẫn riêng [Chơi v1.2 trên GitHub Pages](https://anthonynguyen93.github.io/VucXanhCraft/HoangDao/). Trên máy khác, dùng `git fetch origin` rồi `git switch feat/hoang-dao-v1` để tiếp tục.

[**Bản HTML tự chứa**](HoangDao/dist/Hoang-Dao-v1.html) · [Hướng dẫn](HoangDao/README.md) · [Báo cáo kiểm tra](AUDIT_REPORT.md) · [Nhật ký](CHANGELOG.md)

## Phát hành thử trên GitHub Pages

Chỉ chép `HoangDao/dist/Hoang-Dao-v1.html` vào `HoangDao/index.html` trên nhánh `gh-pages`. [Bản hiện tại ed3a538](https://github.com/AnthonyNguyen93/VucXanhCraft/commit/ed3a53821fa5fbe7fe04ececd2fffb285d8d2d3a) có thanh công cụ cảm ứng với tên từng nút. Mốc trước khi cập nhật là [11487bf](https://github.com/AnthonyNguyen93/VucXanhCraft/commit/11487bfad6447be64c7d20e019fc32ac5289742d). Thư mục này tách khỏi [Vực Xanh 3D ở trang gốc](https://anthonynguyen93.github.io/VucXanhCraft/). Đã kiểm tra 29/29 bài Hoang Đảo và đối chiếu tệp HTML tự chứa. Khi phát hành lại, kiểm tra cả hai đường dẫn, giữ `keep_files: true` trong quy trình xuất Vực Xanh và chỉ cập nhật đúng thư mục trò chơi.

Để kiểm tra bản công khai sau khi GitHub Pages triển khai xong, chạy `node HoangDao/tools/check-browser.mjs --pages`. Trên `feat/hoang-dao-v1`, thêm `[check-pages]` vào thông điệp commit cuối của lần đẩy để GitHub Actions chạy Chrome với cả hai trò chơi. Tác vụ này chỉ đọc. Bài thử đối chiếu bản HTML với mã nguồn rồi thử điều khiển và lưu. Lần sau nên kiểm tra lưu trên thiết bị cảm ứng thật.

## Chơi thử theo chỉ dẫn

Dùng `node HoangDao/tools/play-to-mai.mjs` với Chrome và Playwright Core hoặc đẩy commit có `[story-pages]` trên nhánh Hoang Đảo để thử bản công khai. Lượt thử bắt đầu từ màn hình chính trên hồ sơ mới, dùng chữ trong nhật ký, chấm màu trên hải đồ, nút thao tác và phao câu. Không đọc trạng thái trong game hay nạp tệp lưu. Đã đi từ ván mới đến giao đồ cho Mai trên [v1.1 công khai](https://github.com/AnthonyNguyen93/VucXanhCraft/actions/runs/52258992588). [Lượt v1.2 đầu tiên](https://github.com/AnthonyNguyen93/VucXanhCraft/actions/runs/52260224641) đã xác nhận lời đáp của Mai, nhật ký ghi 1/1 và thuyền về Bãi Trăng lúc 07 giờ ngày 4. [Lượt cuối trên bản ed3a538](https://github.com/AnthonyNguyen93/VucXanhCraft/actions/runs/52261480131) đạt cả hai tác vụ với mã nguồn `11da0d9`. Đã xác nhận lời nhờ cũ biến mất, Mai nhận đồ, thuyền cập Bãi Trăng và Vực Xanh vẫn mở, đi lại và lưu được. Xem [ảnh gặp Mai](HoangDao/docs/mai-tra-loi.png) và [nhật ký trên màn hình cảm ứng mô phỏng](HoangDao/docs/nhat-ky-gap-mai.png). Trên v1.2 có thêm nút Đi tới. Lệnh thử ưu tiên nút này, vẫn để người chơi tự bấm tương tác.

## Thay đổi v1.2

- `src/title.js` vẽ lớp chuyển động khớp vị trí tranh bìa. Tôn trọng tùy chọn giảm chuyển động. `tools/pack.mjs` đóng gói cả lớp mới. Nếu thay tranh, cần căn lại mốc sóng, vách và hải đăng.
- `src/guide.js` tính chỉ dẫn và lượng cần chế, chọn điểm đi vòng trên đất liền. `src/main.js` xử lý Đi tới, dừng khi điều khiển thủ công. `src/ui.js` tách nhãn trên hải đồ, thêm phản hồi của Bảy và Mai, nút Làm đủ cho công thức.
- Lời đáp của bác Bảy và Mai nằm ở `STORY[].reply`. Sau khi giao, nhật ký thay yêu cầu cũ bằng ghi chép của An. Hiển thị lời đáp thay cho thông báo chung. Kiểm tra hồi quy ở `tests/guide-combat.test.js`.
- Đã kiểm tra 30 bản lưu thử của v1.0 và v1.1. Trên màn hình cảm ứng mô phỏng, kiểm tra nút Đi tới, Dừng lại, chạm Xác tàu và tên nút Hải đồ ở thanh dưới. Khi mở nhật ký, lời nhắc của lần nhặt trước sẽ ẩn.
- Kiểm tra tiếp trên điện thoại thật với người chưa từng chơi. Lượt thử bằng Chrome dùng nút và vị trí hiển thị, chưa đo độ dễ hiểu qua quan sát người mới.

## Nội dung đã bàn giao

- Trò sinh tồn Canvas 2D góc nhìn từ trên xuống, dành cho trình duyệt máy tính và điều khiển cảm ứng. Màn đầu dùng tranh vịnh biển. Mười ảnh WebP gồm bìa, bộ cây, nhân vật và thú, công trình, vật phẩm, đi biển, bộ trang bị và ba bộ động tác. Dùng Noto Sans trong kho, hiệu ứng âm thanh tổng hợp tại máy.
- An dựng lại làng và tìm mẹ trong 15 chương. Có 58 mục tiêu, 3 đảo, Bảy và Mai, săn, trồng trọt, nấu ăn, chế tạo, nâng nhà, phân công dân làng, 12 hải trình, 15 điểm khôi phục, 8 đơn hàng, 12 lá thư và hai kết truyện. Đã cho phép tiếp tục xây làng sau khi thắp đèn.
- Vào game từ tệp tải về hoặc chạy `node server.mjs` ở gốc và mở [bản phát triển](http://127.0.0.1:4173/HoangDao/index.html). Thư mục `dist/` có bản đóng gói đồng bộ. Gốc `/` của máy chủ vẫn là game đời trước.
- Chuyển máy bằng menu → Xuất bản lưu → Mở tệp lưu. Mỗi trình duyệt dùng một ván chính và bản dự phòng. Mã lưu `hoang_dao_v1` độc lập với cả ba trò cũ.

## Điểm mới của v1.1

- Giảm cây và đồ trang trí. Bộ sinh vẫn tạo đủ chuỗi ngẫu nhiên v1.0, sau đó lọc theo khoảng trống. Giữ ID cũ của những cây còn lại. Xem [Bãi Trăng](HoangDao/docs/bai-trang.webp).
- **R** mở Ra khơi. Theo dấu vàng, giúp Bảy rồi dựng bến ở chương 3. Sau 5 mẻ câu, nướng 4 cá, may 1 buồm và đem thêm 3 nước đến bến. Lắp buồm, chọn Đến Hòn Mầm để mở chương 4, trở về bằng thuyền bờ tây. Hai lựa chọn theo cốt truyện và tự lái đã tách riêng. Xem [bảng chỉ đường](HoangDao/docs/ra-khoi.webp) và [lúc cập đảo](HoangDao/docs/hon-mam.webp).
- **V** mở [Vũ khí](HoangDao/docs/vu-khi.webp). Dao cấp I phát tre và chém gần. Lao, cung cấp II chuyên chặn lợn rừng hoặc săn xa. Đinh ba cấp III xuyên giáp. An chỉ gây sát thương khi đã trang bị. Nút F đánh trong tầm, Space né và hủy đòn đang chuẩn bị.
- `src/guide.js` lấy thông tin từ mục tiêu, kho đồ và công thức. Khi thêm chương hoặc công cụ, kiểm tra cả gợi ý khi thiếu nguyên liệu và đường về từ đảo phụ. Dùng `Game.gesture`, `Game.tick` và `Renderer.drawActor` để đồng bộ hoạt ảnh với mốc tác động. Danh sách `WEAPONS` và `TOOL_ART` quy định vai trò và hình của từng vũ khí.
- Giữ khóa `hoang_dao_v1` và tên tệp trong `dist`. Bản lưu v1.0 tự chọn vũ khí đã có nếu thiếu trường `weapon`. Bản v1.1 có thêm dao, cung, nên trước khi chuyển máy hãy dùng bản HTML mới ở cả hai nơi.

## Tiếp tục công việc

Luật thuần ở `src/game.js`. Bản đồ ở `src/world.js`. Nội dung ở `src/data.js`, `src/projects.js` và `src/sea.js`. Tách vẽ, UI và đầu vào trong `src/render.js`, `src/ui.js` và `src/main.js`. Chỉnh trong `HoangDao/`. Khi thêm module, cập nhật thứ tự trong `tools/pack.mjs`. Giữ nguyên ID và thứ tự điểm tài nguyên, động vật, công trình, thư và tuyến biển hoặc viết chuyển đổi bản lưu.

```sh
node HoangDao/tools/pack.mjs HoangDao/dist/Hoang-Dao-v1.html
node --test HoangDao/tests/*.test.js
node HoangDao/tools/check-browser.mjs
```

Lần cuối đạt 28/28 bài Hoang Đảo, gồm hai kết truyện và lượt 7.454 giây mô phỏng. Đã nạp 15 bản lưu v1.0. Thử trên Chromium 1440 × 900 và 390 × 844, nhập ván cũ, qua bến và về xóm, đổi vũ khí rồi tải lại. Bộ kiểm thử ở gốc đạt 6/6. Xem [báo cáo](AUDIT_REPORT.md) để phân biệt các lượt mô phỏng với kiểm tra giao diện.

**Việc đáng thử tiếp**. Đo xem người chơi mới có tự tìm được bến, chuẩn bị hàng rồi gặp Mai mà không cần hướng dẫn ngoài game hay không. Thử trên điện thoại thật và mở tệp cục bộ trên Windows. Cân nhắc tìm đường vòng theo bờ cho thao tác chạm xa. Hiện chạm đất đi theo đường thẳng và chạm mặt nước mở Ra khơi. Mở thêm đảo bằng tuyến bến riêng sau khi đã có kiểm thử chuyển đổi bản lưu. Tài liệu phía dưới lưu lại lịch sử của Vực Xanh.

---

# Bàn giao Vực Xanh 3D · 28/12/2026

[Chơi trên GitHub Pages](https://anthonynguyen93.github.io/VucXanhCraft/) · [Hướng dẫn và cách xuất](VucXanh/README.md) · [Số đo, cách thử và giới hạn](AUDIT_REPORT.md) · [Nhật ký](CHANGELOG.md)

## Trạng thái

[PR #12](https://github.com/AnthonyNguyen93/VucXanhCraft/pull/12) đã hợp nhất vào `main` tại [`5feeb69`](https://github.com/AnthonyNguyen93/VucXanhCraft/commit/5feeb69aeb195e4e771cc682d3e4effdce999dff). Mã nguồn [`1c88ebf`](https://github.com/AnthonyNguyen93/VucXanhCraft/commit/1c88ebfe72a6a07b087e890f2bcacff4d5737c91) được [xuất và triển khai](https://github.com/AnthonyNguyen93/VucXanhCraft/actions/runs/52221736706) lên `gh-pages` tại [`592a8fb`](https://github.com/AnthonyNguyen93/VucXanhCraft/commit/592a8fbc052ee9e5a7c6bdc4aad41eacd6e73159). [GitHub Pages](https://github.com/AnthonyNguyen93/VucXanhCraft/actions/runs/52221819226) và [kiểm tra trực tiếp bằng Chrome](https://github.com/AnthonyNguyen93/VucXanhCraft/actions/runs/52221736706/job/161489291766) đều thành công.

Cây tệp Git của commit hợp nhất trùng nhánh đã kiểm tra. Lần ghi kết quả phát hành sau đó chỉ cập nhật tài liệu. Bắt đầu công việc tiếp theo từ `main`.

Đã đi từ Chơi mới đến sửa tháp với bình lớn và bình cơ bản. Thử thêm một ván bình cơ bản bỏ lỡ lần nạp khí lúc về, mức oxy thấp nhất chỉ còn 0,28 đơn vị. Mỗi lượt đều tự kiếm nguyên liệu, mở hai cửa Tàu Hàng, lấy lõi trong hang, đưa về đảo, nhận đủ bảy phần thưởng và chuyển sang chơi tự do. Không nạp tệp có sẵn. Các lượt chơi dùng điều khiển theo kịch bản trong Godot. Người tự khám phá sẽ mất thời gian khác.

Kho [AnthonyNguyen93/VucXanhCraft](https://github.com/AnthonyNguyen93/VucXanhCraft) trước đây mang tên `AnthonyNguyen93/Game-Promts`. Nhánh công việc `feat/vucxanh-visual-playtest` được cập nhật từ `main` tại `2b99dfa` sau PR #11. Mốc Web trước đợt này là `b52e353`.

## Chạy và tái hiện

Dự án nằm trong `VucXanh/`. Godot `4.7.2.stable.official.ed1daf0bf`, GDScript, desktop Forward Plus, Web GL Compatibility không luồng. Từ thư mục gốc dùng `godot --path VucXanh` để chơi. Bản 3D đời đầu ở `game3d/` và trò chơi 2D ở gốc hoạt động độc lập.

```sh
godot --headless --path VucXanh --import
godot --headless --path VucXanh --fixed-fps 15 --script res://tests/archipelago_route_test.gd
godot --headless --path VucXanh --fixed-fps 15 --script res://tests/archipelago_route_test.gd -- --base-tank
godot --headless --path VucXanh --fixed-fps 15 --script res://tests/archipelago_route_test.gd -- --base-tank --miss-return-vent
```

[Bài chơi trọn tuyến](VucXanh/tests/archipelago_route_test.gd) dùng thư mục `user://tests/archipelago_route_<pid>/`. Khi lỗi, tìm dòng `[FAIL]` để xem hành động, vị trí và lời nhắc. Kiểm tra vật cản, tầm ngắm và nguyên liệu trước khi thay đường bơi. Nếu dời địa hình, chạy lại cả phép dò đường thẳng đứng trong `batch4_verify_test.gd` và lượt đi đủ hai chiều.

### Kết quả đáng chú ý

| Chặng | Điều cần lưu ý |
| --- | --- |
| Bờ và cứu hộ | Túi đạt 18,5/20 kg ngay trước khi chế dụng cụ. Dùng rương cạnh chòi trước chuyến cứu hộ 14,9 kg. |
| Hai đảo | Thùng cấp 1 trên Đảo Đông Bắc có thêm 1 cao su, nặng 5,7 kg mỗi thùng kể cả vật tư khác. Có thể phá bằng rìu đá. Thùng tự hồi sau 180 giây mô phỏng. |
| Tàu Hàng | Mốc lặn ngoài cửa Nam, sâu khoảng 33 m. Bơi qua khoang lấy pin, linh kiện và bản vẽ. Chốt Bắc chỉ mở từ trong. Bình lớn còn 187,1/220 sau khi nổi. |
| Hang Ngầm | Lặn đến 50 m ngoài cửa Tây rồi bơi về Đông theo nhánh phải. Đặt phao bằng G. Ở bệ lõi sâu 55 m, dừng 30 giây rồi trở lại qua cột khí. Lúc nổi, bình lớn còn 90,4/220 và bình cơ bản đã cạn. |
| Tháp | Để lõi trong túi rồi bấm E tại trạm đồi Tây. Kiểm tra màn thắng và các cờ thưởng trong tệp tự lưu. |

### Mã cần giữ đồng bộ

- [Thế giới quần đảo](VucXanh/scripts/world/expedition_world.gd) giữ `SITES` cho tâm địa hình và ô khám phá. `approach()` đặt mốc lặn ngoài vật cản. Bản đồ và la bàn dùng chung `knows_site()` cùng vị trí tiếp cận. Tia ngắm chỉ được chuyển từ mạn hoặc sàn của chính bè về tay lái khi người chơi ở sát bè gần mặt nước.
- Người lái đứng lệch khỏi buồm. Lúc lên bè, đặt hướng nhìn theo mũi và hạ về đường chân trời. Khi rẽ, chỉ quay góc nhìn theo góc quay thực tế của thân bè. Kiểm tra [trước](docs/audit-20261228/raft-before.jpg) và [sau](docs/audit-20261228/raft-after.jpg) tại cùng bến. Máy cắt phải giữ đèn vai khi người chơi chọn lại phím 5.
- [Nhân vật](VucXanh/scripts/player/first_person_diver.gd) chuyển mục tiêu theo việc đã vào tàu, đọc bản vẽ, lấy lõi và ra khỏi hang. [HUD](VucXanh/scripts/ui/compact_hud.gd) xử lý cảnh báo dưới trần và hồi cột khí. `normal_swim_seconds()` dùng cho dự trù và tiếp tục ván. `take_vent_air()` tính theo lượng khí thực nhận và tốc độ hiện tại.
- [Sinh tồn](VucXanh/scripts/core/survival_model.gd) lưu khí theo đơn vị tương đương một giây ở mặt nước. Khi bơi thường ở 55 m, chia lượng khí cho 3,475. Nổi lên chỉ hồi hơi thở, nạp bình ở bơm hoặc cột khí. Giữ mức áp suất 42 m, dung tích và chi phí cũ.
- Save v2 giữ đường đi cũ của ván ven bờ. Tệp chính ở `user://vuc_xanh_v2_save.json`, bản dự phòng ở `user://vuc_xanh_v2_save.bak.json`. Trên Web, IndexedDB gắn với nguồn trang và hồ sơ trình duyệt. Không ghi đè dữ liệu người chơi khi thử. Phần thưởng có giá trị `false` đang chờ chỗ trống. Chỉ đánh dấu `true` sau khi cấp đầy đủ.

## Kiểm thử và phát hành

- Godot headless đạt 685/685 trong 19 bộ. Hai lượt bình cơ bản đều đạt 124/124. Cửa sổ X11 đạt 17/17. Chromium xác nhận bản Web cục bộ chơi mới, đi và lưu được. Bản game3d đạt 4/4 và npm đạt 6/6.
- Xem [báo cáo](AUDIT_REPORT.md) để chạy lại toàn bộ. Hai lượt bình cơ bản được tính riêng. Lượt bình lớn nằm trong tổng số kiểm tra headless.
- Xuất vào thư mục chưa tồn tại bằng `node VucXanh/tools/export-web.mjs VucXanh/build/web-local` với Node.js 20 trở lên và mẫu Web 4.7.2. Chạy `check-web.cjs` bằng Chromium với hồ sơ trống.
- [Workflow](.github/workflows/deploy-web.yml) tự chạy khi đẩy `feat/vucxanh-visual-playtest` hoặc được gọi thủ công. Kiểm tra cục bộ trước khi đẩy vì tác vụ này cập nhật ngay gốc `gh-pages`. Đợi cả triển khai Pages lẫn `verify-live`. Đối chiếu mã nguồn và cây tệp sau hợp nhất. Lần ghi nhận kết quả trên `main` chỉ đụng tới tài liệu.
- Khi cần phục hồi, lấy trọn bộ tệp từ bản `gh-pages` đã xác nhận gần nhất, tạo commit khôi phục rồi chạy lại kiểm tra Chrome. Tránh ghép HTML, PCK và WebAssembly của các lần xuất khác nhau.

## Việc nên thử tiếp

1. Cho người mới tự tìm cửa Nam và cửa Tây, ghi thời gian tìm đường và số lần cần phao thu hồi. Đường tự động đã biết tọa độ nên không đo được mốc trải nghiệm 2–3 giờ.
2. Chơi lượt tùy chọn rẽ nhánh trái đào Titan, quay lại khi cột khí còn chờ. Đo rủi ro khi dùng Shift và khi không có chân vịt trước khi chỉnh mức tiêu hao.
3. Đo thời gian tải, tốc độ khung hình và âm thanh trên Windows với GPU thật, cùng trình duyệt khác. Đợt này tập trung vào đồ họa phần mềm và logic.

---

<details>
<summary>Bàn giao và mốc phát hành trước vòng chơi trọn tuyến</summary>

# Bàn giao Vực Xanh 3D · 23/12/2026

[Chơi trên GitHub Pages](https://anthonynguyen93.github.io/VucXanhCraft/) · [Hướng dẫn chơi và xuất bản](VucXanh/README.md) · [Báo cáo và lệnh kiểm thử](AUDIT_REPORT.md) · [Nhật ký thay đổi](CHANGELOG.md)

## Đã tích hợp và phát hành

[PR #11](https://github.com/AnthonyNguyen93/VucXanhCraft/pull/11) đã hợp nhất vào [main tại c16082e](https://github.com/AnthonyNguyen93/VucXanhCraft/commit/c16082ed495debc6db501515abe574a65a180786). Cây tệp tại lần hợp nhất trùng với nhánh đã thử `68df191`. Đây là mốc xuất phát để phát triển tiếp từ `main`.

| Mốc | Kết quả |
| --- | --- |
| `bddbd42` | Bản sửa game, kịch bản thử, ảnh và tài liệu |
| `68df191` | Thêm bước `verify-live` sau khi xuất Web. Chỉ bước xuất và đẩy bản phát hành cần quyền ghi. |
| [gh-pages tại b52e353](https://github.com/AnthonyNguyen93/VucXanhCraft/commit/b52e3533f23c83d432c94d7b8fd434eaff908e8e) | [Pages triển khai thành công](https://github.com/AnthonyNguyen93/VucXanhCraft/actions/runs/51310139292) |
| [Thử trực tiếp bằng Chrome](https://github.com/AnthonyNguyen93/VucXanhCraft/actions/runs/51310016989/job/158506898495) | Bốn tệp HTTP 200 khớp bản phát hành. Ván mới di chuyển và ghi v2 bằng F5, không có lỗi trình duyệt. |

Lần ghi nhận kết quả sau hợp nhất chỉ cập nhật tài liệu. Không cần xuất lại game cho lần ghi này.

## Điểm bắt đầu

GitHub nhận cả tên cũ `AnthonyNguyen93/Game-Promts` và tên hiện tại [AnthonyNguyen93/VucXanhCraft](https://github.com/AnthonyNguyen93/VucXanhCraft) cho cùng kho. Dùng đường dẫn Pages ở đầu trang. Các ghi chú cũ bên dưới có địa chỉ và số liệu của lần phát hành trước.

- Mã đang phát triển ở `VucXanh/`, Godot `4.7.2.stable.official.ed1daf0bf`, GDScript, desktop Forward Plus, Web GL Compatibility không luồng. `game3d/` và bản 2D ở gốc là hai dự án riêng.
- Đợt này checkout `feat/vucxanh-visual-playtest` tại `ef9b5f1` sau PR số 10. `main` ban đầu là `369df27`, tổ tiên của nhánh tính năng. Bản Pages trước đợt này ở `dba7732`.
- Chạy nhanh từ thư mục gốc bằng `godot --path VucXanh`. Nhấn Enter ở bảng nhiệm vụ. Nhặt gỗ, đá, sợi bằng E, đặt nền và bếp bằng B. Bơi từ cầu tàu đến hộp nẹp cam trên cát cạnh thuyền cứu hộ, lấy đồng và cao su, đi tiếp tới hai cụm thạch anh. Nhật ký J hiển thị mục tiêu.
- Tuyến quần đảo tiếp tục qua trạm bơm và bàn chế tạo, khoang ven bờ, hải đồ, bè, hai đảo ngoài, bản vẽ, Tàu Hàng, đồ chịu áp suất, Hang Ngầm và tháp. Save v2 đời đầu giữ tuyến ven bờ.

## Phần vừa sửa và điều cần giữ

| Khu vực | Mã và hành vi cần giữ |
| --- | --- |
| Nhặt và lặn | `world/island_reef_world.gd` đặt vật tư theo nền biển ngoài va chạm thân thuyền và đá. `pickup_item.gd` dựng hình cho pin, linh kiện, nước, tinh thể. `expedition_world.gd` tách tinh thể rời khỏi Titan. Giữ ID cũ để tránh nhân vật phẩm. |
| Mở ván và HUD | `main.gd` và `ui/compact_hud.gd` mở bảng nhiệm vụ trước khi ẩn tiêu đề. Chỉ khóa chuột sau khi đóng. Khi viết bài thử mới, đóng bảng bằng Enter hoặc `hud.dismiss_quest_board()` trước khi di chuyển. Giữ chỗ trên la bàn cho hướng O2. |
| Rương và phao | `ui/inventory_craft_panel.gd` và `player/first_person_diver.gd` kiểm tra nguồn kéo, kho đích, sức chứa và báo chuyển thiếu. Bấm hoặc kéo cả chồng, Shift + bấm chuyển một. Chỉ rương có UID `starter_chest` bị khóa X, vẫn dùng V được. Túi thu hồi chỉ cho rút. Khi đã rỗng, đóng để dọn phao. |
| Lưu và nhiệm vụ | `first_person_diver.gd` đồng bộ mốc sau khi khôi phục thế giới. Trong `quest_rewards`, `false` là đã đạt nhưng đang chờ chỗ, `true` là đã nhận. Chỉ trao khi chứa đủ cả gói. Xét trước F5 và lưu khi thắng. `core/save_manager.gd` kiểm tra kiểu, chấp nhận ván cũ thiếu trường này. |
| Phiên chơi | Đặt lại bộ đếm tự lưu, đòn đánh và trạng thái di dời khi bắt đầu ván hoặc tải lại. Giữ đèn vai khi dùng công cụ. Dịch các phao chồng nhau cả lúc rơi lẫn lúc nạp ván cũ. |

Save chính ở `user://vuc_xanh_v2_save.json`, sao lưu ở `user://vuc_xanh_v2_save.bak.json`. Web lưu trong IndexedDB theo nguồn trang và hồ sơ trình duyệt. Luôn thử với dữ liệu riêng. Không có bước nâng phiên bản tệp hoặc xóa ván người chơi.

## Kiểm thử và phát hành

- Headless 548/548 trong 18 bộ. Bài lặn mới đạt 18/18 so với 9/18 trên mã gốc. Hồi quy mới 37/37. Bộ chạy có cửa sổ 17/17 ở 1280 × 720, X11, Mesa llvmpipe. `game3d` 4/4 và `npm test` 6/6. [Chi tiết từng bộ, ảnh và các lệnh chạy lại](AUDIT_REPORT.md).
- Đã chơi thử bằng Chromium với WebGL 2, kiểm tra điều khiển, bảng nhiệm vụ, bản đồ, nhật ký, di chuyển, chuyển hàng bằng chuột và lưu. Ca rương dùng ván bố trí riêng. Trên gói Pages chạy cục bộ trong iframe chặn khóa chuột, B và kéo chuột phải đổi hướng 72° thành 101°, F5 giữ đúng góc nhìn. Bài đi từ bãi đến vòm không dịch chuyển hoặc cấp sẵn vật tư. Giữa và cuối game dùng các tình huống riêng.
- Xuất bằng `node VucXanh/tools/export-web.mjs VucXanh/build/web-local` với thư mục đích chưa tồn tại, Node.js 20 trở lên và mẫu Web 4.7.2. Script chuẩn bị bản sao tạm và tạo loader cho `index.wasm-gzip.bin`. Cần phục vụ bằng HTTP. Giữ `.nojekyll`, giấy phép và [trang thử iframe](https://anthonynguyen93.github.io/VucXanhCraft/audit-no-pointer-lock.html).
- [Workflow phát hành](.github/workflows/deploy-web.yml) chạy khi đẩy lên `feat/vucxanh-visual-playtest` hoặc gọi thủ công. Kiểm tra trước khi đẩy vì thao tác này cập nhật `gh-pages`. Chỉ đẩy lên `main` sẽ không tự xuất game. Khi kiểm tra bản online, trỏ `check-web.cjs` vào checkout `gh-pages` tương ứng với bản định thử.
- Nếu cần quay lại bản trước, xác định lần xuất tốt gần nhất trong lịch sử `gh-pages`, so sánh toàn bộ tệp và tạo commit hoàn tác có kiểm soát trên nhánh phát hành. Kiểm tra lại Pages và sửa mã nguồn trước lần xuất tiếp theo. Tránh ghi đè lịch sử hoặc xóa dữ liệu trình duyệt.

## Việc nên thử tiếp

1. Đo một lượt liên tục 2–3 giờ từ bãi biển tới tháp, ghi thời gian tìm mô-đun, khí lúc quay về, sức chứa khi lấy bản vẽ và số lần phải quay lại đảo. Hiện chưa có phép đo thời lượng cả ván bằng người chơi.
2. Đo tốc độ khung hình và thời gian nạp trên Windows với GPU rời, kiểm tra âm thanh và trình duyệt khác. Các phép thử dựng hình lần này dùng phần mềm.
3. Mở rộng kịch bản chơi liền mạch từ vòm tới bàn chế tạo, bơm khí và cắt cửa. Duy trì kiểm tra bằng tia ngắm khi thay hình học hoặc vị trí vật phẩm.

</details>

---

<details>
<summary>Lịch sử bàn giao trước đợt kiểm thử 23/12/2026</summary>

# Cloud · Điều khiển xây, quần đảo và săn bắt (2026-12-04)

- Tiếp tục nhánh `feat/vucxanh-visual-playtest` từ `987044521a66ee6488b930269cceda6b6e0e59a9`. Chỉ sửa `VucXanh/` và bàn giao này.
- B mở bản vẽ và giữ góc nhìn theo chuột. Cuộn để chọn mẫu và T để hiện con trỏ. Kéo chuột phải vẫn xoay được trong chế độ có con trỏ. B hoặc Esc đóng bản vẽ. Khi trình duyệt nhả khóa chuột, bấm vào cảnh để khóa lại. Vật phẩm rời, vật tư trong khoang, phao thu hồi và xác thú dùng tầm nhặt 2,25 m tính từ mắt tới điểm ngắm.
- Gom tài nguyên đất liền theo vệt triều, cụm đá, gốc cọ và rìa rừng. Rìu/cuốc có hình bàn tay nắm cán với bộ đá và bộ rèn riêng. Cây, mạch quặng và thùng vật tư có tạo hình riêng trước và sau khi khai thác.
- Bản đồ rộng 1.050 × 1.050 m. Đảo Đông Bắc và Đảo Đá Nam cách đảo chính khoảng 450 m. Tọa độ đất liền của hai đảo cũ trở thành Đảo Bụi Sim và Bãi Đá Nam. Dữ liệu khám phá và công trình cũ giữ tọa độ save v2.
- Thêm đàn cá ven bờ và ngoài khơi, lợn rừng ở đảo chính và phía nam, hươu ở hai đảo phía bắc, mực ống ở rạn giữa, bạch tuộc dưới đáy và cá mập rạn ở luồng sâu. Có ba cấp sinh vật theo địa bàn và hành vi. Cá mập cần Lao săn gia cố. Thịt đem về Bếp lửa, nướng với gỗ và ăn bằng phím 3. Save v2 đọc thêm tình trạng săn nếu có.
- Godot `4.7.2.stable.official.ed1daf0bf`. Chạy `godot --headless --path VucXanh --import` rồi `godot --headless --path VucXanh --script res://tests/<suite>.gd` với XDG và save cách ly. Headless 234/234 gồm route 13, collision 22, full 34, save 24, playtest 14, expedition 49, balance 50 và wilderness 28.
- Xuất Web trong Cloud bằng `taskset -c 0,1 node VucXanh/tools/export-web.mjs VucXanh/build/web-wilderness-final-20261204` với mẫu Web 4.7.2. Bản công khai đóng gói tại `gh-pages` commit `cffe5166ccb1210904b973b21929847b214c92d3`. ZIP thử ngoại tuyến là `VucXanh/build/vuc-xanh-quan-dao-san-bat-20261204-web-audit.zip`. [Chơi Vực Xanh](https://anthonynguyen93.github.io/Game-Promts/) · [Trang thử iframe](https://anthonynguyen93.github.io/Game-Promts/audit-no-pointer-lock.html).
- Chromium chạy bản Web với ván mới. B giữ khóa chuột, T thả và khóa lại. Mô phỏng trình duyệt nhả khóa rồi bấm vào cảnh lấy lại điều khiển. Esc vẫn dùng được sau đó. Lượt kiểm tra trực tiếp ghi 0 lỗi trình duyệt. Trong iframe chặn khóa chuột, ảnh trước và sau khi kéo chuột phải xác nhận camera xoay khi bản vẽ vẫn mở. Ảnh và log ở `VucXanh/build/web-check-wilderness-20261204/`.
- GitHub Actions triển khai thành công. HTML, JS, PCK, WASM nén và trang iframe trên Pages đều khớp bản xuất Cloud. Chromium mở URL công khai với dữ liệu trình duyệt trống và tải được game. [Lượt triển khai Pages](https://github.com/AnthonyNguyen93/Game-Promts/actions/runs/47312317528).
- Bộ `windowed_verify_test.gd` trên Xvfb 1280 × 720 và Mesa llvmpipe vượt qua 15 ca trước khi hết thời gian. Hai ca cuối về cắt và bơi qua cửa khoang đã qua trong bộ headless.
- Tuyến chèo bè, săn, lưu xác thú và nướng thịt đã chạy tự động. Còn cần một lượt chơi tay trọn tuyến để cân nhắc nhịp chèo bè, độ khó áp sát hươu và mực, và hiệu năng Web trên máy chơi thực.

---

# Cloud · Thể lực, an toàn chuyến lặn và hải đồ ven bờ (2026-12-04)

- Mã Quần Đảo trong workspace được lưu thành commit mốc `9336ea6` trước khi sửa. Chỉ sửa `VucXanh/` và bàn giao này. Save v2 cũ vẫn đọc được. Ván cũ giữ tuyến lấy lõi ven bờ. Ván Quần Đảo đã có bè có thể tiếp tục tuyến đang chơi.
- HUD hiện đúng tên đích đến. Ván mới phải mở khoang ven bờ, lấy hộp vật tư và đọc hải đồ trước khi đóng bè. [J] đọc lại tài liệu, hướng dẫn và mục tiêu. Menu Esc có âm lượng, độ nhạy chuột và công tắc lắc camera.
- Shift hao thể lực khi thực sự di chuyển, bơi nhanh tốn 1,3 lần khí và kết hợp đúng với đai ổn định. Đói/khát xuống theo tốc độ mới. Thêm trạng thái Đủ sức, gel sơ cứu [H], cá hun khói, võng nghỉ và đèn lồng hải đăng.
- Chết xa đảo chính để lại Lõi tín hiệu trong phao thu hồi ưu tiên. Cọc neo kéo bè và hàng về bến, còn lõi từng cất vào kho bè bằng bản cũ được để lại trên phao để tránh dịch chuyển. Bè kiểm tra ba điểm trước khi tiến, có sàn đứng khi rời tay lái. Rương kho chính giới hạn ở Vịnh Trú Ẩn. Tải dưới nước hoặc khi đang lái bè ngoài khơi tự mở Tạm dừng.
- Cửa khoang cần giữ cắt 2,2 giây. Cá săn mồi báo 1,1 giây trước khi lao, có thể dụ bằng cá tươi [Q]. Thêm hai đàn cá ngoài khơi, bọt khí khẩn cấp và phần thưởng nhánh trái, tinh thể dẫn đường trong hang, hạt nước lơ lửng và âm thanh van điều áp.
- Godot 4.7.2 import thành công. Chạy script theo mẫu `godot --headless --path VucXanh --script res://tests/<suite>.gd` với XDG và save riêng. Kết quả headless 202/202 (route 13, collision 22, full 34, save 24, playtest 14, expedition 45, balance 50).
- Suite có cửa sổ đạt 17/17 ở 1280 × 720 trên Xvfb và Mesa llvmpipe. Chạy `godot --path VucXanh --display-driver x11 --rendering-method gl_compatibility --audio-driver Dummy --script res://tests/windowed_verify_test.gd -- --software-renderer` với XDG riêng. Tổng hai chế độ là 219/219.
- Lệnh xuất thành công trong Cloud là `taskset -c 0,1 node VucXanh/tools/export-web.mjs VucXanh/build/web-balance-20261204` với export templates 4.7.2. Lượt xuất đầu dừng ở bước import font với SIGABRT. Gói kiểm tra là `VucXanh/build/vuc-xanh-quan-dao-20261204-web-audit.zip`. Giữ đường dẫn iframe audit khi triển khai.
- Bản phát hành GitHub Pages được đóng gói trên `gh-pages` commit `eca5900dd0cd90d8783fff27231dbadaa49a684b`. GitHub Actions báo triển khai thành công. Đã đối chiếu `index.html`, `index.pck`, `index.wasm-gzip.bin` và trang audit với đầu ra Cloud. [Chơi bản công khai](https://anthonynguyen93.github.io/Game-Promts/).
- Chromium dùng save bố trí trước. Bản Web cục bộ hiện màn tạm dừng khi tải dưới nước, giữ 100 giây khí, mở Nhật ký bằng J và hiện thanh cắt. Nhấn E rồi nhả vẫn giữ cửa khóa. Trên GitHub Pages, giữ E mở cửa ven bờ và F5 ghi đúng cờ mở cửa, với 0 lỗi console trong lượt hoàn tất. Ảnh và log ở `VucXanh/build/web-check-balance-20261204/`.
- Còn cần đo cân bằng một phiên chơi thật dài 1–2 giờ, nhất là lượng khí khi quay về, mức tiêu hao thể lực và nhịp chuẩn bị giữa các đảo.

---

# Cloud · Phát hành bản Quần Đảo qua GitHub Pages (2026-12-03)

- Repo đã được chủ tài khoản chuyển sang public. GitHub Pages triển khai bản Web Quần Đảo từ thư mục gốc của nhánh `gh-pages`, commit `02cc3e1663dfd3a350c6f02c3359213de4831743`. Nhánh này chỉ chứa các tệp tĩnh từ ZIP audit và `.nojekyll`.
- Link công khai là https://anthonynguyen93.github.io/Game-Promts/. Trang iframe audit ở `audit-no-pointer-lock.html`. GitHub báo `built`, và `cmp` xác nhận HTML, JavaScript, PCK, WASM nén và trang iframe trên Pages khớp bản đã kiểm tra trong Cloud.
- Chromium với phiên mới chưa đăng nhập đã tải game từ Pages, mở ván mới và xem bản đồ với 0 lỗi console. Bài thử Chromium bỏ qua lỗi chứng chỉ của proxy Cloud trong riêng phiên kiểm tra. Lượt tải đối chiếu bằng `curl` giữ xác thực TLS.
- Muốn cập nhật bản chơi công khai, xuất bản Web mới và cập nhật nhánh `gh-pages`. Địa chỉ Pages dùng vùng lưu riêng với preview Cloud.

---

# Cloud · Quần đảo, khai thác và kiểm tra Web (2026-12-03)

- Nhánh `feat/vucxanh-visual-playtest`, HEAD gốc `87f7aadd76eb65cced6a68860149091a9cc2d0b0`. Công việc nằm trong `VucXanh/` trên Godot `4.7.2.stable.official.ed1daf0bf`. Giữ bản sửa đợt trước trong workspace.
- Nút túi và thanh xây xử lý ngay khi nhấn chuột. Các tab trạm cho xem trước, có thông báo khoảng cách. Thêm thao tác chuyển một món, chia chồng và chuyển nhanh hai chiều. Kho căn cứ có 18 hoặc 36 ô, kho bè 8 ô độc lập. Tháo công trình kiểm tra chỗ cho toàn bộ vật liệu trước khi hoàn trả. Lưu khi đang di dời ghi vị trí cũ.
- Rìu, cuốc, lao cá và dao lặn có biểu tượng, động tác, âm thanh và mảnh vỡ. Mạch Titan cần cuốc hợp kim. Hạ các đá rìa xuống nền cát và đỡ sống tàu ven bờ. Badge nền tối cho camera dự phòng, nhắc nạp khí khi mặt nước và bình dưới 30%.
- Ván mới có vùng chơi 450 × 450 m, hai đảo ngoài, bốn tầng lặn, 19 công thức, có bè, tàu hàng cắt nhiệt, lối thoát phụ và hang phân nhánh. Có vùng bản đồ đã khám phá, phao, chu kỳ 16 phút, ngủ, sinh vật săn mồi, bẫy cá và túi đồ nổi sau khi ngất. Save v2 cũ giữ mục tiêu Lõi tín hiệu ven bờ.
- Kiểm tra Godot bằng XDG tạm. Từ gốc repo chạy `godot --headless --path VucXanh --editor --import`, rồi `godot --headless --path VucXanh --script res://tests/<suite>.gd`. Kết quả: route 13/13, collision 22/22, full 34/34, save 24/24, playtest 14/14 và expedition 42/42. Không có lỗi GDScript trong các log cuối. Expedition dùng raycast thật để khai thác, nhặt bản vẽ và mở cửa. Bài này bố trí sẵn từng tình huống và kiểm tra các mốc tiến trình, không mô phỏng một lượt chơi liền mạch.
- Xuất Web bằng `node VucXanh/tools/export-web.mjs VucXanh/build/web-expedition-audit` với Node 24 và templates cùng phiên bản Godot. Gói gửi Anti: `VucXanh/build/vuc-xanh-quan-dao-web-audit.zip`. ZIP gồm `index.html`, `audit-no-pointer-lock.html` và hướng dẫn HTTP. Preview Cloud cổng 3000 chạy bản này. Site riêng lâu dài chưa được cập nhật.
- Chromium/WebGL 2 trang trực tiếp: khóa con trỏ hoạt động, click đổi tab và chọn công thức, click nút Đóng, chọn mẫu xây và mở bản đồ [M]. Không có lỗi console trong lượt kiểm tra trực tiếp. Trong iframe chặn Pointer Lock, camera dự phòng hoạt động và tab Rương có banner chỉ xem khi ở xa. Với save bố trí gần rương, click Cất 1 rồi Chia đôi đã giữ đúng 5 gỗ trong hai chồng ở túi và 1 gỗ trong rương. F5 ghi đúng số lượng và Tiếp tục sau reload hiện lại cả hai kho. Không có lỗi console trong lượt iframe hoàn tất. Ảnh ở `VucXanh/build/web-check-expedition/`.
- Kiểm tra Web theo từng save bố trí trước: click rìu lấy 4 sợi dừa, click cuốc lấy 2 đá và 2 đá lửa, mở cửa nhiệt sau khi bật đèn, hồi khí ở Rạn Ngoài, điều khiển bè tới bờ Đảo Đông Bắc, và nhặt Lõi tín hiệu trong hang bằng [E]. Xác nhận thay đổi qua F5 và IndexedDB. Godot headless kiểm tra lái bè sang cả hai đảo, bắt cá bằng lao, dao đẩy cá săn mồi, áp suất dưới 42 m, cửa thoát phụ và đem lõi về sửa tháp.
- Còn cần một lượt chơi trọn tuyến từ bãi đến tháp bằng người chơi để đo thời gian, nhịp chuẩn bị, thời lượng bình khí và cân bằng tài nguyên.

---

# Cloud · Sửa lỗi Web và vòng lặn (2026-12-03)

Từ `87f7aadd76eb65cced6a68860149091a9cc2d0b0` trên `feat/vucxanh-visual-playtest`. Dự án ở `VucXanh/`, Godot `4.7.2.stable.official.ed1daf0bf`.

- Trình duyệt có thể từ chối Pointer Lock. Game đọc trạng thái khóa thật của canvas, dùng kéo chuột phải hoặc bốn phím mũi tên khi chưa khóa. `P` thử khóa lại. Trong chế độ xây, con trỏ hiện để bấm chọn mẫu. Chuột phải bấm để hủy, kéo để nhìn. Ghost dùng hình học của công trình thực, xoay cùng mẫu và không có va chạm.
- HUD dùng `O2`, thêm mốc chòi, suối và tàu đắm theo ngữ cảnh. Toast và cảnh báo nằm dưới thanh xây. Khi mở túi hoặc trạm, oxy, nước, đói và sinh vật dừng theo mô phỏng. Lưu từ Pause dùng cùng đường ghi với F5 và hiện xác nhận. Giữ schema save v2. UID của rương cứu hộ bảo toàn trạng thái đã lấy phần nước.
- Chòi có bậc đi với ramp khớp nền/sàn, mái bạt nối xà/cột. Rạn có các nhánh san hô được tạo riêng, nền cát đỡ sống tàu và khoang tối hơn. Rương, bình nước và thùng trên cầu tàu có phản hồi phím E. Cụm vật liệu đầu đặt gần bậc thang, có vòng sáng khi ngắm.
- Cá bơi theo đàn, né người và có thể vồ bằng tay không qua chuột trái ở gần. Sứa đốt và đẩy lùi. Cột bọt nạp một phần khí, có thời gian hồi. Cảnh báo sinh tồn có viền và âm thanh theo nhịp. Bổ sung tiếng bước chân, xuống nước, trồi lên, nhặt, bật/tắt đèn, xây, nấu và chế tạo. Chân vịt, bình lớn, đèn mạnh vẫn có tác dụng. Bè buồm xuất hiện dưới dạng gợi ý chặng sau trong màn hoàn thành tháp.
- Kiểm tra headless với XDG tạm và save theo suite: import sạch, `route_smoke_test` 13/13, `collision_repro_test` 22/22, `full_game_suite_test` 34/34, `save_isolation_test` 24/24 và `playtest_regression_test` 14/14. Ví dụ từ gốc repo: `godot --headless --path VucXanh --import`, rồi `godot --headless --path VucXanh --script res://tests/playtest_regression_test.gd`.
- Xuất bằng `node VucXanh/tools/export-web.mjs`, với template Godot chính thức đã xác minh SHA512. Bản Cloud ở `VucXanh/build/web/` và `VucXanh/build/vuc-xanh-web.zip`. Ảnh ở `VucXanh/build/web-check/`. Các góc cảnh chòi, san hô, thân tàu và so sánh đèn được chụp bằng Godot desktop Compatibility.
- Chromium WebGL 2, iframe cố ý tắt Pointer Lock: đã thấy không có lỗi promise hay cảnh báo 2D MSAA, cả phím mũi tên và kéo chuột đổi góc, click Khung cửa chọn đúng mẫu, toast không chồng và nút Pause hiện “Đã lưu tiến trình.”. Đã tải save cách ly từ IndexedDB qua nút Tiếp tục, nhắm gỗ trên bãi, bấm E và kiểm tra F5 ghi đúng 3 gỗ. Sau một lần tải nữa, túi dưới nước vẫn hiện 3 gỗ. HUD Web hiện O2, cảnh báo khí thấp và mốc Chòi. Đã mở/đóng túi bằng Tab trong nước và xác nhận đèn đổi trạng thái khi bấm chuột trái/F. Chromium ghi nhận tám lượt phát Web Audio trong kịch bản lặn có cảnh báo và bật/tắt đèn. Bản Web mở trực tiếp cũng đã xác nhận khóa con trỏ hoạt động. Chưa kiểm âm bằng tai trên thiết bị thật.
- Chưa cập nhật Site đang xuất bản. Mở bản export qua HTTP theo README dự án.

---

# Cloud · Chuẩn bị chuyến lặn đầu (2026-12-03)

- Nhánh `feat/vucxanh-visual-playtest`, tiếp tục từ `d241697b69556cc616106a5c606677a268128398`. Chỉ sửa dự án Godot `VucXanh/`.
- HUD hướng dẫn dựng từng món và hiện lượng vật liệu còn thiếu. Lúc mới chơi có chỉ dẫn dừa và suối Tây Bắc. Khi trại đủ, HUD báo hướng và khoảng cách ngang tới xuồng cứu hộ, cùng ba thứ nên mang về: mô-đun cắt, đồng và cao su. Nếu thiếu thạch anh để chế máy cắt, mục tiêu chỉ vùng vòm đá.
- Đồng hồ hiện lượng khí trong bình cả khi ở trên mặt nước, nhắc nạp nếu sắp cạn và hiển thị thời gian thở ước tính ở độ sâu hiện tại khi lặn. Cảnh báo dưới nước vẫn có dự phòng để ra khỏi khoang. Nạp save v2 giữ lượng khí đã lưu: ca hồi quy ghi 100 giây trong bình lớn, bản cũ đọc thành 165 giây, bản sửa đọc đúng 100 giây. Chế bình mới và dùng trạm bơm vẫn hoạt động.
- Kiểm tra bằng Godot `4.7.2.stable.official.ed1daf0bf`, dữ liệu XDG tạm và save của từng suite cách ly. Từ gốc repo chạy `godot --headless --path VucXanh --import`, rồi `godot --headless --path VucXanh --script res://tests/<suite>.gd`. Mốc ban đầu 90/90. Sau sửa: `route_smoke_test` 13/13, `collision_repro_test` 22/22, `full_game_suite_test` 34/34, `save_isolation_test` 24/24. Import lần đầu trên checkout chưa có cache báo thiếu font đã nhập; import tiếp theo sạch sau khi Godot tạo cache.
- Điều khiển trực tiếp cửa sổ Cloud với save riêng: vào Chơi mới, đi ở bãi và mở chế độ xây trên bản cũ; trên bản sửa đọc chi phí nền và bình đầy, đi ra đầm cạnh cầu tàu, lặn tới độ sâu hiển thị 2,5 m rồi trồi lên và bơi về phía cầu tàu. Đã thấy bình còn 110/120 giây sau khi trồi. Chưa hoàn thành bằng tay các bước kiếm đồ ăn/nước, dựng trại, lấy đồ ở xuồng hoặc đi hết tàu đắm và tháp. Đường mở khoang, lấy lõi và sửa tháp đã qua suite tự động.
- Mở bản mới bằng `godot --path VucXanh` từ nhánh này. Chưa dựng bản Web hay cập nhật Site trong phiên Cloud. Việc tiếp theo là chơi tay trọn tuyến từ save mới, ghi lượng khí và đồ mang về ở xuồng, rồi kiểm tra xem bàn chế tạo, trạm bơm và bình lớn có tạo ra lựa chọn rõ ràng cho chuyến sau.

---

# Tiếp tục Vực Xanh trên cloud

Dùng repo `AnthonyNguyen93/Game-Promts`, nhánh `feat/vucxanh-visual-playtest`, thư mục Godot `VucXanh/`. Đây là bản 3D có asset, HUD và công cụ dựng web hiện hành. Các mục lịch sử bên dưới vẫn ghi tên nhánh cũ ở thời điểm bàn giao.

- Đọc [README dự án](VucXanh/README.md) để mở bằng Godot 4.7.2, chạy kiểm tra và xuất bản Windows hoặc Web. Nguồn luật chơi chính nằm trong `VucXanh/scripts/data/game_config.gd`. Đặc tả thiết kế tại [docs/VUC_XANH_GAME_DESIGN_HANDOFF.md](docs/VUC_XANH_GAME_DESIGN_HANDOFF.md).
- Dựng web với `node VucXanh/tools/export-web.mjs` từ thư mục gốc. Cần Node.js 20 trở lên và export templates đúng phiên bản Godot. Đầu ra mặc định ở `VucXanh/build/web`.
- Bản sao sạch trên Windows đã import và xuất Web thành công. Đã xác thực WebAssembly sau giải nén và cấu hình dự án trong gói PCK. Bốn bộ kiểm tra headless qua 90/90 ca, gồm đường lặn, va chạm, toàn bộ vòng chơi và cách ly save.
- [Link chơi thử 3D](https://vuc-xanh-playtest.kh-ng-gian-l-1577.chatgpt.site/) là Site riêng đã xuất bản. Đã xem cảnh đảo từ link và thử Chơi mới, di chuyển, mở túi đồ trên bản xuất web. Hướng dẫn cập nhật đúng Site nằm trong README dự án.
- Save Windows dùng `user://vuc_xanh_v2_save.json` và backup. Save web nằm trong bộ nhớ của trình duyệt theo địa chỉ Site. Bàn giao này đồng bộ dự án và dữ liệu thiết kế. Tiến trình đã chơi trên một máy dùng dữ liệu của trình duyệt hoặc máy đó.
- Việc tiếp theo là chơi trọn vòng sinh tồn bằng tay để cân bằng nhịp đi lặn, xây căn cứ và hoàn thành tháp tín hiệu.

---

# VỰC XANH — bản chơi thử mỹ thuật

Dự án Godot nằm tại `VucXanh/`. Bản này thay bộ ảnh tay/công cụ và icon vật phẩm, thêm chất liệu gỗ, vải và đá mới, cùng mô hình tán dừa, san hô và cá. HUD tách riêng mục tiêu, la bàn và cảnh báo. Menu túi đồ và chế tạo có mục xem trước, công dụng và nguyên liệu thiếu. Trong chế độ xây, lăn chuột đổi mẫu.

Save v2 dùng định dạng cũ. Bản này kiểm tra dữ liệu trước khi nạp, dùng file tạm khi ghi và cho tiếp tục từ backup phù hợp. Chơi mới hoặc tải thành công sẽ bật lại autosave. Các bộ test chạy với thư mục dữ liệu riêng.

Đã kiểm tra trên Godot 4.7.2: route 10/10, gameplay 34/34, va chạm 22/22, save 24/24 và cửa sổ Vulkan 1280 × 720 trên GTX 1050 Ti 17/17. Đã xem các cảnh căn cứ, vòm đá, khoang tàu và menu chế tạo. Thời lượng chơi và cảm giác điều khiển qua một lượt chơi tay còn cần đánh giá.

Preset `Windows` xuất file `VucXanh.exe` chạy độc lập. Hướng dẫn ở `VucXanh/README.md`.

---

# Session Handoff — VỰC XANH (`VucXanh/` Vertical Slice & `game3d/`) + Abyss Haven Reference

**Last updated:** 2026-12-03  
**PR Branch:** `feat/vucxanh-survival-vertical-slice` (branched from `origin/main` at `369df27`)  
**Design Spec:** [docs/VUC_XANH_GAME_DESIGN_HANDOFF.md](docs/VUC_XANH_GAME_DESIGN_HANDOFF.md)

---

## 0. VỰC XANH (`VucXanh/`) — Playable Survival & Base-Building Vertical Slice

- **Actual Path Verified:** Located inside `VucXanh/` (`D:\Game Promts\VucXanh` in the main workspace; note older draft notes mentioning `D:\VucXanh` do not exist on disk). Synchronized cleanly onto `feat/vucxanh-survival-vertical-slice` without altering `game3d/` or root Abyss Haven files.
- **Standalone Project:** Godot Engine `4.7.2.stable.official.ed1daf0bf` (`Forward Plus`), launchable via `VucXanh/CHOI_VUC_XANH.bat` (`%~dp0` project path).
- **Save Isolation & Corrupt-Save Protection (`scripts/core/save_manager.gd`, `scripts/main.gd`):**
  - `SaveManager.save_path` / `backup_path` are configurable; `SaveManager.configure_test_run("<run_id>")` redirects test saves into `user://tests/<run_id>/` and `cleanup_test_run()` removes only test artifacts.
  - `SaveManager.load_state_detailed()` validates parsed save schemas, recovers automatically from `.bak.json` on corrupt primary saves without promoting corrupt primaries or erasing files, and `MainScene.continue_saved_game()` aborts safely without calling `start_new_game()` or overwriting corrupt saves when both primary and backup are unreadable.
- **Verification Results (`VucXanh/`, Godot `4.7.2.stable.official`, exit codes checked individually):**
  - `tests/collision_repro_test.gd` (`--headless`): **22/22 PASS (`EXIT_CODE=0`)** covering terrain/boulder/arch/shipwreck hull, stairs & doorway seams, locked vs cut cargo hatch, and pre-save/post-load modular house walls/stairs/doorways.
  - `tests/collision_repro_test.gd -- --inject-defect` (`--headless`): **15 passed / 2 failed (`EXIT_CODE=1`)** proving pass-through defects cause a deterministic test failure.
  - `tests/route_smoke_test.gd` (`--headless`): **10/10 PASS (`EXIT_CODE=0`)**.
  - `tests/full_game_suite_test.gd` (`--headless`): **34/34 PASS (`EXIT_CODE=0`)** covering inventory weight/transfers, cancel/dismantle/relocate refunds, station crafting, save/reload chest & station reuse, locked/cut hatch collisions, and Signal Tower repair.
  - `tests/save_isolation_test.gd` (`--headless`): **21/21 PASS (`EXIT_CODE=0`)**, proving real `user://vuc_xanh_v2_save.json` & `.bak.json` SHA256 hashes remain byte-for-byte identical across isolated runs, abort cleanup, and corruption tests.
  - `tests/windowed_verify_test.gd` (Windowed Forward+ Vulkan GPU `1280×720`, `NVIDIA GeForce GTX 1050 Ti`): **17/17 PASS (`EXIT_CODE=0`)**.
- **Human Playtest Status:** Automated headless and automated windowed Vulkan GPU tests passed; full 2–3 hour manual human playthrough has not yet been executed in this session.

---

# Session Handoff — VỰC XANH (P0 & P1) + Abyss Haven Reference

**Last updated:** 2026-11-25  
**Branch:** `main` (`https://github.com/AnthonyNguyen93/Game-Promts.git`)  
**Design Spec:** [docs/VUC_XANH_GAME_DESIGN_HANDOFF.md](docs/VUC_XANH_GAME_DESIGN_HANDOFF.md)

---

## 1. VỰC XANH (`game3d/`) — P0 & P1 Status

### P0 Decisions (Locked)
- **Runtime & Engine:** **Godot Engine `4.7.2.stable.official.ed1daf0bf`** (`Forward Plus`, GDScript).
- **Reference PC:** Windows Desktop offline (`Intel Core i7-8700`, `NVIDIA GeForce GTX 1050 Ti 4 GB`, `15.9 GB RAM`).
- **Isolation:** `game3d/` is independent from root **Abyss Haven** (`index.html`, `src/`, `styles/`, `tests/`, `abyss_haven_save_v1`). Save target for VỰC XANH is `user://vuc_xanh_save_v1.json`.
- **Vietnamese Font:** Bundled `NotoSans-Regular.ttf` / `NotoSans-Bold.ttf` (`game3d/assets/fonts/`, SIL OFL 1.1; verified 0 missing Vietnamese glyphs).

### P1 Implemented (`game3d/`)
- `scripts/data/game_config.gd`: Unit-named balance constants (`m`, `s`, `mps`, `mps2`), palette, starter items.
- `scripts/core/survival_model.gd`: Frame-rate-invariant `SurvivalModel` (`360s` O2, `1.3x` fast swim with stamina exhaustion lockout, `simulation_dt` frozen on pause, `+30%` conservative return warning, gradual O2 starvation & respawn).
- `scripts/world/island_world.gd` & `interactable_item.gd`: Seeded low-poly island, beach, wooden pier with flush shore ramp & sea-end boarding ramp, beacon lantern, rock archway, sunken rowboat clue, `WaterVolume` `Area3D`, two-sided water shader, underwater fog, 12 `InteractableItem` nodes.
- `scripts/player/player_controller.gd`: `CharacterBody3D` walk/jump/swim/pier-climb-out, mouse look, `RayCast3D` look-at interaction, `Esc` pause click-guard.
- `scripts/ui/dive_hud.gd`: Vietnamese dive-computer HUD, return bearing indicator, non-flashing warning banner, pause menu with camera-bob toggle & FPS cap test toggle.

### Verification Status (P0 & P1)
- **Automated Headless Import & Smoke Tests:**
  - `godot --headless --path game3d --import` -> `EXIT_IMPORT=0`.
  - `godot --headless --path game3d --script res://tests/smoke_test.gd` -> **4/4 passed (`EXIT_TEST=0`)** (30/45/120 FPS invariance, pause freeze, return warning & gradual drowning, real `MainScene` pier/water/ramp climb-out/`RayCast3D` pickup).
- **Automated Windowed GPU Input/Camera Check (non-headless Vulkan 1.3.280 Forward+, FXAA, GTX 1050 Ti):**
  - Synthetic mouse motion, `WASD`/`Space`/`Ctrl`/`E`/`Esc` input dispatch -> **`P1_LIVE_GPU_CHECK_PASSED` (`EXIT_LIVE=0`)**.
  - Post-warmup frame-time measurements (240 frames/scene, separated from screenshots):
    - `1280×720` Island: `avg 12.51 ms` (`79.9 FPS`, `min 1.91`, `p95 29.79`, `max 31.68`, `0` hitches > 33.3ms).
    - `1280×720` Underwater: `avg 19.15 ms` (`52.2 FPS`, `min 2.94`, `p95 31.44`, `max 44.82`, `2` hitches > 33.3ms).
    - `1920×1080` Island: `avg 27.19 ms` (`36.8 FPS`, `p95 51.95`, `max 61.45`, `60` hitches > 33.3ms under windowed DWM).
    - `1920×1080` Underwater: `avg 30.50 ms` (`32.8 FPS`, `p95 35.09`, `max 46.75`, `84` hitches > 33.3ms).
- **Human Playtest Status:** **Chưa có người thật chơi thử trực tiếp bằng chuột/bàn phím ngoài cửa sổ** (toàn bộ kiểm tra trên là tự động hóa; cần người chơi mở `godot --path game3d` đánh giá cảm giác thực tế).

### Next Step: P2 (Survival Food/Water, Weight Inventory, Storage & Crafting)

---

# Session Handoff — Abyss Haven (Version 1)

**Last updated:** 2026-11-25  
**Branch:** `main` (`https://github.com/AnthonyNguyen93/Game-Promts.git`)

---

## What Is Built (Version 1 Complete)

1. **Core Game Loop (`index.html`, `src/main.js`, `server.mjs`)**:
   - Playable Version 1 running at `http://127.0.0.1:4173` via `npm start` (`node server.mjs`, zero dependencies).
   - Start screen, real-time 60fps loop, keyboard + mouse controls, `localStorage` autosave (`abyss_haven_save_v1`), and reset option.
2. **Spacious Procedural Pixel World (`src/world/worldGen.js`, `src/world/worldQuery.js`)**:
   - `240 × 180` tiles (`3840 × 2880` virtual px) with Starter Island + Pier, Sunlit Coral Reef, 3 explorable Sunken Shipwrecks, Twilight Trenches, Abyssal Vault, hydrothermal Air Bubble Vents, and guaranteed vertical swim shafts.
   - 29 Treasure Chests including 5 unique Relic Chests (`Captain Compass`, `Royal Amphora`, `Tidal Astrolabe`, `Abyssal Crown`, `Heart of the Deep`).
3. **Gameplay & Combat (`src/entities/diver.js`, `src/entities/enemies.js`, `src/entities/pickups.js`)**:
   - Surface walking/jumping + underwater 360° swimming + `Shift`/`Space` dash + smooth water-exit hop back onto pier/beach.
   - Tethered Harpoon (aim with mouse or `J`) for both mining nodes and fighting 6 enemy types (`Spiny Puffer`, `Reef Shark`, `Silver Barracuda`, `Volt Jellyfish`, `Abyssal Tiger Shark`, and `Dread Angler Leviathan` boss).
   - Oxygen drain by depth biome, rising air bubbles, auto-banking cargo on surface, and rescue penalty (keeps base & ~65% of unbanked haul).
4. **Surface Base Building & Upgrades (`src/core/state.js`, `src/ui/hud.js`)**:
   - 6 visible surface buildings on the island/pier (`Dive Cabin`, `Oxygen Station`, `Gear Workshop`, `Storage Vault`, `Sonar Beacon`, `Bio-Kelp Planter`), each upgradeable Lv.1–3.
   - 5 upgradeable diving gear lines (`Harpoon Gun`, `Oxygen Tank`, `Swim Flippers`, `Dive Cargo Pack`, `Headlamp`).
5. **Pixel Art & Audio (`src/rendering/sprites.js`, `src/rendering/renderer.js`, `src/rendering/minimap.js`, `src/core/audio.js`)**:
   - Crisp `480 × 270` internal pixel resolution scaled sharply, hand-crafted multi-frame pixel matrices with dark outlines, god rays, headlamp halo, explored fog-of-war radar minimap, and Web Audio retro SFX.

---

## Verification Status

* **Automated tests (`npm test`)**: **Passing** (covers world BFS reachability to Abyssal Vault, 5 relic spawns, dive bag capacity/banking/rescue, base building & workshop-gated gear upgrades, save/load round-trip, diver O2/harpoon/enemy combat, and sprite palette/dimension integrity).
* **Syntax & DOM ID checks**: Verified `node --check` on all `.js`/`.mjs` files and all 24 `getElementById` bindings in `index.html`.
* **Live Browser Visual Check**: Automated browser inspection timed out (`OP_TIMEOUT` from the IDE webview service), so **visual playtesting in your own browser on `http://127.0.0.1:4173`** is recommended first thing at home!

---

## Suggested Next Steps for Version 2 (When Resuming at Home)

To continue working seamlessly on another machine:
```bash
git pull
npm start
```
Then tell Antigravity: *"Đọc AGENTS.md và HANDOFF.md rồi làm tiếp..."*

Good Version 2 directions to explore next:
1. **Playtest & Tune Feel**: Adjust swim speed, O2 drain curve, shark windup timing, and material drop rates after playing 2–3 dives.
2. **Deeper Base Customization & Visual Life**:
   - Add NPC helper / boat / submarine dock on the surface, day/night cycle with warm glowing cabin lanterns, or free-placeable decorations (torches, trophy stands displaying unlocked Relics!).
3. **More Underwater Variety**:
   - Add a **Spear-Net / Grappling Hook** or **Harpoon Gun Modes** (Rapid Bolt vs Heavy Piercing), **Underwater Submarine / Mini-Pod** for deep transport, and additional biomes (Volcanic Hydrothermal Rift, Sunken Temple with puzzle gates).
4. **Audio Polish**: Add gentle procedural ambient ocean chiptune music toggle alongside the retro SFX.

---

## Vực Xanh (VucXanh/) — Đợt 7, 23/12/2026
- Theo góp ý chơi thử của Nam: động tác vung tay rõ theo loại (rìu/cuốc/lao/dao), tiếng thở mọi trạng thái, bảng nhiệm vụ mở đầu + thưởng chặng, rương đồ có sẵn ở chòi, balo mở rộng hiếm (gỗ già), cổng áp suất chặn ở 42 m khi chưa có đồ chịu áp suất, mốc la bàn tới bọt khí/trạm bơm O2.
- Nền: remote playtest `8119773` (fix 18/12 của Nam) — đã đồng bộ 11 file + wildlife shader, không đè.
- Test headless Godot 4.7.2: batch7 26/26; batch3/4/5, expedition, balance, route, save, playtest, full_game, collision, wilderness đều PASS toàn bộ.
- Cần chơi tay kiểm chứng cảm giác vung/thở và bảng nhiệm vụ trên web sau khi merge/publish.

</details>
