# Hoang Đảo v1.3 · 29/12/2026

[Chơi thử](https://anthonynguyen93.github.io/VucXanhCraft/HoangDao/) · [Trận trong rừng](HoangDao/docs/bao-gai.jpg) · [Dưới xác tàu](HoangDao/docs/xac-tau.jpg) · [Trận Mực Đèn](HoangDao/docs/dong-vet-lam.jpg) · [Lễ cưới](HoangDao/docs/gia-dinh.jpg)

### Hành trình từ Bãi Trăng đến ngày đón con

**Bản đang chạy đã đạt 20/20 chương.** [Lượt Chrome trên 35eabd8](https://github.com/AnthonyNguyen93/VucXanhCraft/actions/runs/52477718584/job/162344428327) nhận HTTP 200 và đúng 8.051.206 byte. SHA-256 `3565ba42d1f2eb696e6454de983fe44edfc17a7221d0b005cfb1bba5f1a37383`. [Ảnh và nhật ký gốc của lượt này](https://github.com/AnthonyNguyen93/VucXanhCraft/actions/runs/52477718584/artifacts/18128058539) được GitHub lưu trong 14 ngày.

| Mốc | Quan sát trên giao diện |
|---|---|
| 1–4 | Không có nút Tiếp tục khi vào. Chọn An nam, 26 tuổi. Đưa đồ cho Mai và quay về Bãi Trăng lúc 07 giờ ngày 4. Nhặt vỏ ốc ở bãi cạn |
| 5–9 | Chăm vườn, làm đồ lặn, săn lợn, hạ Báo Gai. Giải mã trạm gió và máy vô tuyến. Thả neo, lặn ở Xác tàu kéo và lấy hộp tín hiệu |
| 10–15 | Mở tháp, đặt phao, sửa công trình, xuống Động Vệt Lam tìm nhật trình, chuẩn bị bữa ăn rồi chọn ở lại giữ đèn |
| 16–18 | Ghép kỷ vật với mẹ, hẹn Mai, xoay ống nước, đáp chuông, lặn lấy ngọc và trao nhẫn dưới ngọn đèn |
| 19–20 | Tổ chức tại bến thuyền. Chọn “Dẫu bão cũng về bên nhau”. Đóng nôi, gõ chuông, về nhà sàn và đặt tên Bình An. Màn kết có nút tiếp tục sống trên đảo |

Dòng `FAMILY PASS 745 5` xác nhận màn kết sau 744 bước theo nhật ký kể từ khi về Bãi Trăng. Cả 5 lần được cứu trong đoạn này đều do lợn rừng. Bảng cứu hộ hiện hướng dẫn dùng lao. Không phải nhập lại bản lưu hay thoát ván. Không có báo cáo lặp chỉ dẫn, kẹt đường hoặc lỗi JavaScript. Nên theo dõi thêm độ khó khi người mới đi qua khu khai thác quặng.

Trên [bản tranh trước thay đổi cứu hộ](https://github.com/AnthonyNguyen93/VucXanhCraft/actions/runs/52477170323/job/162342633733), Chrome nhận HTTP 200 cho tệp 8.049.828 byte. An nam trở về Bãi Trăng lúc 07 giờ ngày 4, cưới Mai tại bến thuyền và đặt tên con là Bình An. Kết quả `FAMILY PASS 734 9` gồm 733 lượt đọc và xử lý nhật ký từ khi về đảo, với 9 lần được cứu trong phần đó. Các lần được cứu diễn ra ngay trong ván. Không có bước phải tải lại.

### Các vấn đề và cách kiểm tra

- [Lượt đầu trên bản e1216d6](https://github.com/AnthonyNguyen93/VucXanhCraft/actions/runs/52468802034) tới chương 8. Công cụ chơi thử đọc thiếu chữ “thổi” và nhập hai chữ số. Đã sửa cách đọc tiếng Việt trong công cụ. Giao diện hiện số chữ số cần nhập và thêm gợi ý khi nhập sai.
- Một lượt từ đầu trên tệp đóng gói lặp thao tác **Đi tới** ở bãi cạn. Nhân vật dừng khi vẫn ở ngoài khoảng cách cho phép lặn. Đã dời đích và kiểm tra từ 360 hướng. [Ván mới trên bản sửa 8da49cf](https://github.com/AnthonyNguyen93/VucXanhCraft/actions/runs/52471489813) đã qua chỗ này.
- Đến chương 19 ở [bước 712](https://github.com/AnthonyNguyen93/VucXanhCraft/actions/runs/52471489813/job/162323991949), người chơi đã có lựa chọn lời thề. Công cụ lại so chữ “Mai” với “MAI VÀ AN” trên màn hình, nên dừng trước khi chọn. Đã sửa kiểm tra tên và thêm thử nghiệm từ chối nhầm người hoặc sai tên con. Thông báo lỗi này thuộc về bộ kiểm tra.
- [Bản tranh 2da1118](https://github.com/AnthonyNguyen93/VucXanhCraft/actions/runs/52472771612) thay đúng `HoangDao/index.html` so với `e1216d6`. Tệp 8.049.828 byte khớp bản đóng gói trên nhánh nguồn `e680edc`.
- [Bản có hướng dẫn cứu hộ](https://github.com/AnthonyNguyen93/VucXanhCraft/actions/runs/52477455272) triển khai thành công. Tệp HTML trên `gh-pages` khớp từng byte với nguồn `abb04a3`. Chạy `node --test HoangDao/tests/*.test.js` đạt 47/47 (45 bài trên bản tranh, thêm hai bài cho cứu hộ và lời thề).
- Ảnh đối chiếu màn hình lặn dùng bộ vẽ thật ở 9,9 m. Màn hình cảm ứng mô phỏng trên Chromium mở được cả hai vai. Ở 852×393, trước khi sửa phải cuộn để tìm nút chọn vai. Sau khi đặt tranh cạnh lời kể, cả hai nút hiện ngay. Thử lại ở 390×844 và 1130×755.
- Quy trình `--family` mở Chrome mới, kiểm tra màn hình đầu chưa có nút Tiếp tục, chọn An nam và điều khiển qua bàn phím, chuột. Công cụ đọc chữ, chấm màu trên bản đồ và hướng ống trên các ô ghép. Không nhập bản lưu, không đặt tọa độ, vật phẩm, thời gian hay chương. Các bài kiểm tra luật chơi và hồi quy bản lưu được báo cáo riêng.

### Những chỗ dễ bị bí

| Tình huống | Thay đổi và cách kiểm tra |
|---|---|
| Trong lúc đi lấy vật liệu, sau khi gục ngã An được đưa về trại nhưng không rõ lý do | Ở lượt chơi cục bộ có hai lần liên tiếp trong khi khai thác quặng. Bảng cứu hộ mới phân biệt khát, đói và đòn húc, chỉ cách né hoặc đỡ theo vũ khí. Kiểm thử cả trường hợp vừa trúng đòn thì nước về 0 |
| Đang ở trong làng, cần lặn để tìm dấu đầu tiên | Nhật ký dẫn ra bãi cạn. Kiểm tra đi bộ, lặn, nhặt vỏ ốc và quay về bờ |
| Đã có một phần nguyên liệu, thiếu hạt giống hoặc đang đợi luống rau | Tính số mẻ theo sản lượng, dẫn tới nguồn thiếu, hiển thị thời gian chờ và nhắc đóng bảng để cây lớn |
| Đang hẹn ở suối nhưng cần nước nấu canh | Nếu thiếu đồ cho buổi hẹn vẫn lấy được nước tại suối. Có kiểm tra hồi quy riêng |
| Mất phương hướng dưới nước, hụt hơi hoặc thua trận | Bơi tới dấu, nổi lên hoặc về thuyền. Hết oxy được cứu về đúng điểm neo, còn đồ đã nhặt. Thử lại nhận hỗ trợ, vẫn phải thắng trận |
| Lúc thấy “Né ngay!” cá mập đã ở ngay cạnh An. Sau hai cú lao còn 36/100 máu | Báo sớm nửa giây và giữ động tác né đến hết cú lao. Kiểm tra phản ứng tức thì, trễ 300 và 450 ms đều qua hai đòn với 100/100 máu |
| Ván cũ đã qua những chương nay có mục tiêu mới | Giữ lựa chọn tại hải đăng. Nhật ký sau chương 15 chỉ đường tìm bù kỷ vật và trang bị |
| Nhập sai chuỗi chuông hoặc tải lại sau lễ cưới | Có thể thử lại. Chỉ mở chơi tự do sau khi đặt tên con, không nhân đôi phần thưởng |

### Lịch sử kiểm tra công khai trước vòng chơi liền mạch

[Kiểm tra v1.3 trên Pages](https://github.com/AnthonyNguyen93/VucXanhCraft/actions/runs/52467266415) đạt cả ba tác vụ. Chrome tự động đi từ ván mới chọn An nam tới khi giao đồ cho Mai trên Hòn Mầm, đọc lời đáp và quay về Bãi Trăng lúc 7 giờ ngày 4 bằng điều khiển và chỉ dẫn hiển thị. Bài thử riêng nạp mốc qua màn hình nhập tệp để thử các trận đấu, lặn, gia đình và chơi tự do. Trang gốc Vực Xanh vẫn khởi động, đi lại và lưu được.

Sau khi chỉnh nhịp né, [lượt kiểm tra e1216d6](https://github.com/AnthonyNguyen93/VucXanhCraft/actions/runs/52467783483/job/162311878153) đạt 37/37 bài kiểm tra luật chơi. Chrome hoàn tất các mốc trên trang thật. Đã lấy được hộp tín hiệu, nhật trình, hai viên ngọc rồi về bến. Sau khi cưới và đặt tên con, tải lại vẫn có mục Chơi tự do. Lượt này thử lại các đoạn bị ảnh hưởng. Ván mới tới Mai dùng kết quả của lượt trước.

[Đối chiếu tệp phát hành](https://github.com/AnthonyNguyen93/VucXanhCraft/actions/runs/52467783483/job/162311877760) trả về HTTP 200, khớp từng byte của 4.068.426 byte trên cả hai kích thước màn hình. Vực Xanh 3D trên trang gốc khởi động WebGL, đi lại và lưu thành công, không có lỗi trình duyệt. Kiểm tra chênh lệch từ `ed3a538` tới `e1216d6` chỉ có `HoangDao/index.html`.

### Lịch sử kiểm tra cục bộ trước vòng chơi liền mạch

- `node --test HoangDao/tests/*.test.js` đạt 37/37. [Chiến dịch](HoangDao/tests/campaign.test.js) thử hai vai, hai lựa chọn ở hải đăng, hai nơi tổ chức lễ cưới, tên con khác nhau và một lượt mô phỏng sinh tồn liên tục hai giờ. Thời gian mô phỏng không đại diện cho thời lượng một người mới chơi.
- [Bài thử nhật ký](HoangDao/tests/guide-route.test.js) đi theo chỉ dẫn đầu tiên qua 749 lượt, 20 ngày trong game, không có lượt cứu hộ. Dùng luật chơi để thực hiện thao tác và giải thử thách, không tăng tài nguyên, dịch chuyển hay đặt cờ thắng. Đây là phép thử khả năng đi tiếp, chưa đo mức độ dễ hiểu đối với từng người.
- Mở và lưu lại 15 mốc mỗi phiên bản v1.0, v1.1, v1.2. So sánh chương, thời gian, vật phẩm, bộ đếm và lựa chọn kết truyện. Dùng lại bài thử nhật ký từ từng mốc, 45/45 đi được tới lúc có con. Các mốc cũ nằm ngoài kho. Có thể chạy lại bằng biến `HOANG_LEGACY` như trong [hướng dẫn phát triển](HoangDao/README.md#phát-triển).
- Chromium chạy tệp đóng gói ở màn hình ngang và dọc mô phỏng. Kiểm tra mở đầu, chọn vai, giảm chuyển động, nhặt đồ, chế rìu, xuất nhập, từ chối tệp hỏng và tải lại. [Bài thử các mốc](HoangDao/tools/check-depth.mjs) nạp tệp do chiến dịch tạo bằng nút nhập trong game. Thử lặn từ bờ, thả neo, tải lại giữa lần lặn, đánh ba đối thủ, lấy vật chứng, lên thuyền, nhổ neo, lặn tìm hai viên ngọc, nối mương, cầu hôn, cưới, ru và đặt tên con. Chưa thử trên điện thoại vật lý.
- Mở bản lưu thử tại bến ở chương 9. Sau khi tải trang cục bộ, ngắt mạng và dùng bàn phím để ra khơi, thả neo, xuống độ sâu 10,4 m, nổi lên, bơi về, nhổ neo và cập Bãi Trăng. Chính sách của Chromium trong môi trường thử chặn mở trực tiếp bằng `file://` nên lượt này dùng máy chủ HTTP trên máy.

---

# Hoang Đảo v1.2 · 28/12/2026

## Từ Bãi Trăng đến Hòn Mầm

[Chơi trực tuyến](https://anthonynguyen93.github.io/VucXanhCraft/HoangDao/) · [Mã kiểm tra hành trình](HoangDao/tools/play-to-mai.mjs) · [Bản phát hành ed3a538](https://github.com/AnthonyNguyen93/VucXanhCraft/commit/ed3a53821fa5fbe7fe04ececd2fffb285d8d2d3a)

Bắt đầu trong Chrome với hồ sơ trống. Bài chơi tự động đọc nhật ký, nút bấm, chấm trên hải đồ và vạch phao câu được vẽ trên màn hình. Chỉ điều khiển bằng chuột và bàn phím. Không nạp tiến độ, đọc biến trò chơi, truyền tọa độ thế giới hoặc đổi tốc độ thời gian. Bài thử kiểm tra xem có thể hoàn thành hành trình bằng thông tin người chơi nhìn thấy. Cần quan sát thêm người mới để đo mức dễ hiểu thực tế.

[Lượt đầu trên v1.1](https://github.com/AnthonyNguyen93/VucXanhCraft/actions/runs/52258812116) mất dấu gần cây dừa khi nhãn che chấm. Sau khi cho bộ điều khiển đọc thêm chỉ dẫn trên màn hình, [lượt thứ hai](https://github.com/AnthonyNguyen93/VucXanhCraft/actions/runs/52258992588) đã giao 4 lá thuốc, 2 vải và 3 dừa cho Mai. Tuyến cũ đi được nhưng có những điểm dễ gây nhầm.

| Quan sát | Đã sửa trong v1.2 |
|---|---|
| Nhãn trên hải đồ đè chấm. Từ bờ vịnh, đi thẳng về dấu có thể vướng nước | Tách nhãn khỏi chấm. Trong nhật ký và Ra khơi, **Đi tới** đi vòng trên đất và dừng gần đích. **Chỉ đường** giữ quyền tự đi |
| Đứng cạnh vật liệu lại được nhắc săn cua khi chưa có vũ khí | Bỏ gợi ý săn khi tay trống |
| Chưa rõ cần bện, dệt hoặc nướng bao nhiêu để đi tiếp | Hiện số còn thiếu, mục đích và nút **Làm đủ**. Kiểm tra việc nướng 4 phần cá sau 5 mẻ câu |
| Thanh dưới trên điện thoại chỉ có biểu tượng, trong khi thông báo tìm được hải đồ yêu cầu nhấn M. Thông báo có thể che nhật ký vừa mở | Thêm tên cho các nút, hướng dẫn chạm khi lấy đồ và câu cá. Đóng thông báo cũ khi mở bảng |
| Khi vừa giao đồ, một thông báo che tên cuộc trò chuyện và nhật ký vẫn ghi lời nhờ cũ | Giữ lời đáp của người nhận, ghi lại việc đã giao trong nhật ký của An. Bài thử kiểm tra cả nội dung lẫn việc không có thông báo che lời đáp |
| Dễ chuyển sang chế lao trước khi gặp Mai, giao xong lại được chỉ đi tìm đá | Ưu tiên gặp Mai. Bảy và Mai xác nhận đã nhận đồ. Sau khi giao, chỉ đến thuyền bờ tây để về Đảo Trăng |

## Kiểm tra v1.2

- [Lượt công khai đầu tiên](https://github.com/AnthonyNguyen93/VucXanhCraft/actions/runs/52260224641) trên `be60f55` đã qua xác tàu, dựng trại, giúp bác Bảy, đóng bến, câu 5 mẻ, nướng 4 phần, may buồm và sang Hòn Mầm. Mai nhận đủ đồ. Sau lời đáp, nhật ký đánh dấu “Vượt biển và đón Mai” 1/1 và chỉ ra thuyền. An về đến Bãi Trăng lúc 07 giờ ngày 4.
- [Lượt có hướng dẫn cảm ứng](https://github.com/AnthonyNguyen93/VucXanhCraft/actions/runs/52260884475) trên `2dab986` về được Bãi Trăng. Sau lượt này đã sửa lời nhắc cũ của Bảy còn xuất hiện bên dưới mục tiêu về thuyền.
- [Lượt cuối trên trang công khai](https://github.com/AnthonyNguyen93/VucXanhCraft/actions/runs/52261480131/job/161616188038) với mã `11da0d9` và bản phát hành `ed3a538` đã qua cả hai lần giao. Tại chương 4, lời đáp của Mai hiển thị không bị che, nhật ký ghi “Mai đã nhận đủ đồ” thay cho lời nhờ cũ. Theo chỉ dẫn ra thuyền, An về tới Bãi Trăng lúc 07 giờ ngày 4. Không có lỗi trình duyệt.
- Trên bản cuối, một ván mới dùng thao tác chạm trong Chromium mô phỏng 390 × 844 đã gặp Mai, giao đồ, lên thuyền về và thấy chỉ dẫn chế lao tre. Ảnh chụp từ tệp đóng gói chạy trên máy gồm [lời đáp của Mai](HoangDao/docs/mai-tra-loi.png) và [nhật ký đã cập nhật](HoangDao/docs/nhat-ky-gap-mai.png).
- Đạt 29/29 bài kiểm tra, gồm 3 lượt mô phỏng trọn 15 chương. Bản thử trên máy đi từ ván mới đến lúc Mai nhận đồ và chỉ đường về.
- [Kiểm tra hai game trên GitHub Pages](https://github.com/AnthonyNguyen93/VucXanhCraft/actions/runs/52261480131/job/161616187677) nhận HTTP 200 và đúng từng byte của bản Hoang Đảo `ed3a538`. Chrome mở tệp đã đóng gói ở khổ máy tính và điện thoại mô phỏng. Đã kiểm tra chuyển động bìa, chế độ giảm chuyển động, điều khiển, lưu và tải lại. Không tải tài nguyên phụ. Vực Xanh tại trang gốc mở WebGL, di chuyển và lưu thành công. Chưa thử trên điện thoại thật.
- Nạp và lưu lại 30 bản lưu thử từ v1.0 và v1.1, mỗi phiên bản 15 mốc. Sau khi mở lại, chương, thời gian, đồ đạc, bộ đếm nhiệm vụ và trang bị đều khớp. Thử riêng với ván mới khi kiểm tra hành trình.
- [HTML tự chứa](HoangDao/dist/Hoang-Dao-v1.html) có 4.001.426 byte. SHA-256 là `c6bc5b6bbe441fd85051c589e70ad6a59a8eb339b30a3272490d4f8121361e48`. So với `11487bf`, nhánh `gh-pages` chỉ thay `HoangDao/index.html`.

---

# Hoang Đảo v1.1 · 28/12/2026

Mốc đối chiếu là [v1.0 tại b972455](https://github.com/AnthonyNguyen93/VucXanhCraft/commit/b97245582c42ed626a27e79057e2c39148c8e9ed). Phạm vi thay đổi gồm `HoangDao/` và tài liệu ở gốc trên `feat/hoang-dao-v1`. [Bản HTML](HoangDao/dist/Hoang-Dao-v1.html) có 3.989.085 byte, 10 ảnh WebP và 2 phông. SHA-256 là `6065b2499155a3c5431128ab7a0420b79f70c5587f901c19c380052d38531654`.

## Kết quả và bằng chứng

| Vấn đề khi chơi | Thay đổi | Cách kiểm tra |
|---|---|---|
| Cây, vật liệu, trang trí lấn nhau | Giảm từ 610 xuống 250 điểm khai thác và từ 2.123 xuống 75 cụm trang trí. Điều chỉnh sản lượng gỗ và thời gian tái tạo | [Bãi Trăng](HoangDao/docs/bai-trang.webp) có 9 điểm tài nguyên trong bán kính 460 đơn vị. Ba tuyến vẫn hoàn thành |
| Khó đọc động tác | Ba bộ hình gồm 48 tư thế. Mỗi loại việc có chuỗi hình và mốc tác động. Lưỡi đồng có màu riêng | Xem từng khung cúi nhặt, uống, chặt bằng hai cấp rìu, chạy và chiến đấu. Đếm số lần phát mảnh gỗ theo nhịp bổ, kiểm tra ngắt khi di chuyển |
| Đi bộ đến biển rồi mắc kẹt | R hoặc chạm nước mở [Ra khơi](HoangDao/docs/ra-khoi.webp). Nhắc bước theo nguyên liệu và địa điểm. Bến tách tự lái và sang đảo | Từ bản lưu ngày 3, ghim bến, đi bộ, chọn Hòn Mầm, kiểm tra [chương 4](HoangDao/docs/hon-mam.webp) cùng gợi ý dệt vải cho Mai. Đi thuyền bờ tây về lại bến |
| Mở chương mới nhưng vẫn thấy bến cũ | Vẽ lại đảo đích trước khi tạm dừng để đọc thoại | Kiểm tra nền phía sau hộp thoại của Bảy khi vừa cập Hòn Mầm |
| Đấm tay hạ được thú, khó phân biệt trang bị | [Vũ khí](HoangDao/docs/vu-khi.webp) có hình, cấp, tầm và hao sức. Bỏ sát thương tay không | Thử khóa công thức, trừ nguyên liệu, chém vòng, phát tre, đỡ đòn, tầm bắn, hủy đòn, giới hạn thể lực và nạp lựa chọn |
| Nút vũ khí đè lên thanh công cụ ở màn hình hẹp | Tách nút dưới Ra khơi trên điện thoại | So sánh vùng bấm và chạm mở cả hai bảng ở 390 × 844 |

## Bộ kiểm tra

**25/25 bài Hoang Đảo đạt**, gồm 15 bài luật chung, 7 bài mới về chỉ dẫn và thao tác, 3 tuyến qua đủ 15 chương. Bộ `npm test` ở gốc đạt 6/6. Game Vực Xanh và bản phát hành của nó giữ nguyên trong vòng này.

| Tuyến mô phỏng | Thời gian chạy | Đi bộ | Làm việc và câu cá | Tự lái | Công trình |
|---|---:|---:|---:|---:|---:|
| Đủ ngày, làm nhiệm vụ phụ | 7.200 s | 1.370 s | 250 s | 1.600 s | 17 |
| Ngủ sớm, kết truyện khác | 1.331 s | 775 s | 268 s | 0 s | 17 |
| Mở rộng xóm, khai thác và giao thương | 7.454 s | 4.131 s | 1.232 s | 1.899 s | 25 |

Các tuyến chạy tăng tốc theo bước 0,1 giây với đầu vào mô phỏng. Thời gian làm tròn đến giây, không tính nhảy giờ do ngủ. Hai lượt đầy đủ qua 12 hải trình, 15 điểm khôi phục, 8 đơn và 12 thư. Tuyến nhanh vẫn sang các đảo bằng bến. Không lượt nào phải cứu An về trại. Thời lượng chơi tay của người mới còn phụ thuộc cách khám phá.

**Tương thích bản lưu**. Đọc lại 15 tệp từ v1.0 bằng `new Game(json)`, ghi ra rồi nạp lần nữa. Tất cả giữ nguyên chương và thời gian chơi. Trên Chromium còn kiểm tra ngủ sang chương 2, qua bến và về xóm, đổi đinh ba thành lao tre ở ván ngày 12, tải lại và chọn kết thúc ở lại giữ đèn. Các ca này dùng tệp kiểm tra có sẵn từ v1.0. Chúng độc lập với các tuyến tự chơi từ ván mới.

**Giao diện**. Dùng Playwright Core và Chromium 156 trên Linux. Mở bản HTML tự chứa qua HTTP cục bộ ở 1440 × 900 và 390 × 844 mô phỏng cảm ứng. Chơi mở đầu, mở Ra khơi, Vũ khí, Nhật ký, nhặt đồ, chế rìu, chặt dừa, mở bản đồ, xuất, thử tệp lỗi, nhập lại và tải lại. Ở màn hình lớn còn dựng mái trú, chạm nguyên liệu thiếu và xem điểm khôi phục. Không ghi nhận lỗi JavaScript hoặc tải tài nguyên bên ngoài. Chưa thử điện thoại thật, mở trực tiếp bằng `file://` trên Windows hay đo khả năng tự tìm đường của người mới. Chạm đất vẫn đi theo đường thẳng.

## Chạy lại từ gốc kho

```sh
node HoangDao/tools/pack.mjs HoangDao/dist/Hoang-Dao-v1.html
node --test HoangDao/tests/*.test.js
npm test
node HoangDao/tools/check-browser.mjs
```

Lệnh cuối cần Chromium và Playwright Core trên máy kiểm tra. Có thể đặt `CHROMIUM`, `PLAYWRIGHT_CORE` và `HOANG_CAPTURE` như trong [hướng dẫn](HoangDao/README.md). Chọn thư mục mới khi ghi ảnh và bản lưu để giữ dữ liệu đối chiếu phiên bản trước.

---

# Hoang Đảo v1.0 · 28/12/2026

Phạm vi gồm toàn bộ trò chơi mới trong [HoangDao](HoangDao/) trên nhánh `feat/hoang-dao-v1` từ `118bc4d`. Bản chơi là [một tệp HTML](HoangDao/dist/Hoang-Dao-v1.html) dài 2.813.580 byte, gồm cả 6 ảnh WebP, 2 phông, giấy phép và mã nguồn. Có thể tái tạo bằng Node.js. SHA-256 của tệp là `262e1a2ba3ae326ad434d7f0059eab79716e5d93697e91fbb539a14cca4e528c`.

## Kết luận

18/18 bài Node.js đạt. Ba tuyến đều từ ván mới, qua đủ 15 chương, thu thập và trả đúng nguyên liệu, nạp lại ở mỗi chương, không phải cứu về trại. Hai tuyến đầy đủ làm cả 8 đơn hàng, tìm 12 thư, khôi phục 15 địa điểm, hoàn thành 12 chuyến tự lái và nạp lại giữa các chuyến. Một tuyến chọn ra khơi cùng mẹ, hai tuyến kia ở lại giữ đèn.

| Tuyến | Thời gian mô phỏng thực sự chạy | Đi bộ | Thu hoạch, câu | Đi biển | Phần còn lại | Công trình |
|---|---:|---:|---:|---:|---:|---:|
| Theo nhịp ngày đêm, làm việc phụ | 7.200 s | 1.287 s | 283 s | 1.600 s | 4.030 s | 17 |
| Đi thẳng cốt truyện, ngủ sớm | 1.276 s | 690 s | 295 s | 0 s | 290 s | 17 |
| Sinh tồn liên tục và mở rộng xóm | 7.446 s | 4.301 s | 1.245 s | 1.694 s | 206 s | 25 |

**Ý nghĩa mốc hai giờ**. Bộ điều khiển thử gửi lệnh từng 0,1 giây trong mô phỏng tăng tốc. Ở lượt thứ ba, nó sử dụng các khoảng trống trong ngày để tiếp tục đánh cá, săn, đổi hàng, lấy tài nguyên, trang trí và chơi lại một số chuyến. Tổng ba cột hoạt động là 7.240 giây. Lượt này thực hiện 373 lần thu hoạch tài nguyên. Phần còn lại gồm chờ cây, các nhịp đứng yên và thao tác xen kẽ. Các thời lượng làm tròn đến giây.

Đây là bằng chứng cho khả năng duy trì một ván hơn hai giờ với các vòng chơi lặp lại. Chưa có phép đo hai giờ chơi tay hoặc thời lượng trung vị của người chơi mới. Tuyến đi nhanh biết sẵn đường và lời giải, không tính thời gian đọc, suy nghĩ và thao tác trong bảng. Một người chỉ đi cốt truyện và dùng ngủ sớm có thể hoàn thành nhanh hơn hai giờ đáng kể. Đi biển trong bảng tính riêng thời gian tự lái, di chuyển bằng bến vẫn có trong cả ba tuyến.

## Kiểm tra trên Chromium

Chromium 156 trên Linux, điều khiển Playwright bằng bàn phím, chuột và mô phỏng cảm ứng. Bản HTML được phục vụ riêng ở HTTP cục bộ. Máy chủ thử chỉ phục vụ một tài liệu. Sau khi nạp lại, cả hai kích thước đều có hai lần tải tài liệu, không có yêu cầu tài nguyên bên ngoài hay lỗi JavaScript trong lượt kiểm tra.

| Vùng hiển thị | Đến lúc sẵn sàng đo ở màn hình đầu | Từ lệnh bắt đầu đến khung cảnh | Mẫu khung hình đầu |
|---|---:|---:|---:|
| Máy tính 1440 × 900 | 382 ms | 982 ms | 30 khung/giây |
| Cảm ứng mô phỏng 390 × 844 | 676 ms | 1.152 ms | 64 khung/giây |

Mẫu lấy trên lượt kiểm thử cuối, từ `performance.now()` đến khi có nút và phông sẵn sàng, sau đó bấm bắt đầu ngay và chờ HUD cùng một khung hoạt ảnh. Tốc độ là số lần gọi `requestAnimationFrame` trong 2,3 giây tại bãi đầu. Máy ảo, bộ nhớ đệm, kích thước cửa sổ và tải hệ thống đều ảnh hưởng. Các số này không dự báo hiệu năng trên điện thoại thật hoặc thời gian tải qua Internet.

- Mở game, đóng hội thoại, chọn xác tàu, nhặt đá, chế rìu, chặt dừa, mở hải đồ, xuất JSON, từ chối JSON hỏng, nhập tệp tốt, tải lại và tiếp tục. Trên máy tính thử thêm bông, mái trú, chỉ đường từ vật liệu và bảng khôi phục.
- Nạp trạng thái sinh từ tuyến tự chơi. Tại ngày 1 dùng E ở mái trú, ngủ sang chương 2. Gần cuối truyện dùng E tại tháp, chọn ở lại, tải lại và xác nhận trạng thái chơi tự do. Lượt thử ở bến có tự lái, lưu giữa chuyến, tải lại và quay về bến.
- Ảnh thực tế [Bãi Trăng](HoangDao/docs/bai-trang.webp) và [ngoài khơi](HoangDao/docs/hai-trinh.webp). Kiểm tra màn dọc, tranh bìa, bảng chế đồ, bản đồ, nhà và thú, độ sáng bình minh, lớp vẽ vật thể và đường ghép mặt biển.
- Chính sách Chromium của máy kiểm thử chặn điều hướng `file://`. Tệp duy nhất đã qua HTTP cục bộ. Chưa xác thực thao tác nhấp đúp trên Windows, Safari, thiết bị cảm ứng vật lý hoặc chất lượng âm thanh trên loa ngoài.

## Lỗi đã xử lý

| Hiện tượng | Sửa và kiểm chứng |
|---|---|
| Nhặt cành mất hàng chục giây, sản lượng sai | Đọc đúng cột thời gian và vật phẩm. Thử ngắt, nhặt lại, ngăn thu hai lần và tái sinh. |
| Đủ nguyên liệu vẫn không dựng được nhà | Đọc đúng điều kiện mở khóa. Thử xây, nâng nhà, dời và kiểm tra không trừ tiền lần hai. |
| Hết đất gần trại khi đặt vườn thứ tư | Cho phép bố trí luống gần nhau, tìm vị trí hợp lệ tự động và mở rộng khu xây. Lượt dài đạt 25 công trình. |
| Khôi phục kho mỏ sớm làm cạn quặng đảo chính | Thêm các vỉa cách nhau tại Vách Đỏ. Thử lại trước khi mở Hòn Mắt. |
| Bão ngắt đường về và làm gián đoạn dệt vải | Chọn nhóm công trình có thể sửa an toàn. Kiểm tra bến và bàn mộc vẫn dùng được. |
| Giao dây đồng bị chặn bởi nhiệm vụ phía sau | Chỉ kiểm tra điều kiện đứng trước bước giao. Chạy qua chương 13 đến cả hai kết truyện. |
| Ăn nhanh dùng mất khẩu phần định giao | Ưu tiên đồ dư so với đơn hiện tại. Có bài thử riêng cho bữa ăn ở bến. |
| E ở nhà lại hái bông | Ưu tiên mục tiêu trong tầm gần. Có bài hồi quy tại đúng tọa độ và kiểm tra lại trên Chromium. |
| Hình dọc cắt An, bình minh tối, nhà che người, biển có ô ghép | Chỉnh tiêu điểm ảnh, ánh sáng, thứ tự vẽ và kết cấu nước. Đã chụp lại màn hình. |
| Bản lưu có thể sai tọa độ, thiếu công trình hoặc sai chỉ số hành trình | Kiểm tra dữ liệu trước khi nhận, lưu dự phòng và kiểm tra nạp lại từng chương. |

## Tái hiện

Chạy từ thư mục gốc, Node.js 24.22.3 trong lần kiểm tra này.

```sh
node HoangDao/tools/pack.mjs HoangDao/dist/Hoang-Dao-v1.html
node --test HoangDao/tests/*.test.js
node HoangDao/tools/check-browser.mjs
```

Lệnh cuối cần Chromium và Playwright Core trên máy kiểm tra. Cấu hình đường dẫn trong [hướng dẫn](HoangDao/README.md). Đặt `HOANG_CAPTURE` tới thư mục đã tạo ngoài kho để ghi bản lưu các ngày, `beacon.json` trước lựa chọn cuối và ảnh từ trình duyệt. Không cần các công cụ QA khi chơi.

Kiểm tra tương thích với kho cũ đạt `npm test` 6/6, `game3d/tests/smoke_test.gd` 4/4 sau khi nhập tài nguyên, `VucXanh/tests/full_game_suite_test.gd` 34/34 với Godot 4.7.2. Các tệp trò chơi cũ và quy trình GitHub Pages giữ nguyên.

---

# Vực Xanh 3D · Chơi trọn tuyến ngày 28/12/2026

[Chơi trên Web](https://anthonynguyen93.github.io/VucXanhCraft/) · [Hướng dẫn](VucXanh/README.md) · [Thay đổi](CHANGELOG.md) · [Bàn giao](HANDOFF.md) · [Đợt rà soát 23/12](https://github.com/AnthonyNguyen93/VucXanhCraft/blob/2b99dfa7c3de0b70d05ee4ac0517081af9eb96a0/AUDIT_REPORT.md)

## Kết luận

**Từ Chơi mới có thể sửa tháp và mở chế độ tự do với cả hai loại bình.** Sau khi dừng 30 giây cạnh lõi ở độ sâu 55 m, người dùng bình cơ bản phải dùng đến hơi thở dự phòng trong lúc thoát hang. Bình lớn còn 90,4/220 khi nổi lên. Cả hai lượt đều đi qua cột khí hai lần, không mất máu, không hồi sinh và nhận đủ bảy phần thưởng.

Khó nhất là tìm cửa lặn và quay lại đúng đường khi gần hết khí. Hai mốc trước đây nằm ngay trên vật cản. Đợt này dời mốc, thêm chỉ dẫn ra ngoài và sửa cách báo thời gian còn lại. Giữ nguyên sức ép của chuyến lặn sâu, sức mang và giá chế tạo. Bổ sung một nguồn cao su có thể khai thác lại để người đã dùng nhiều phao vẫn có thể chế bộ đồ chịu áp suất.

## Phương pháp

Mốc đầu là [2b99dfa](https://github.com/AnthonyNguyen93/VucXanhCraft/commit/2b99dfa7c3de0b70d05ee4ac0517081af9eb96a0) trên `main`. Đã cập nhật `feat/vucxanh-visual-playtest` tới cùng mốc trước khi sửa. Phạm vi là dự án Godot `VucXanh/`. Dùng thư mục dữ liệu tách riêng trên Linux.

1. **Lượt dò đường trước khi sửa.** Điều khiển Godot bằng các lệnh theo từng chặng, xem vị trí, va chạm và tài nguyên để chọn đường tiếp theo. Các lần vòng lại do vướng đá, mạn tàu và trần hang đều tính vào mô phỏng. Thời gian chờ nhập lệnh ở ngoài mô phỏng. Đã tới tháp ở giây 634,50 sau khi dành 25 giây tại bệ lõi. Bình lớn còn 61,5/220. Độ sâu tối đa 55,04 m, máu 100 khi kết thúc.
2. **Hai lượt so sánh sau khi sửa.** [Kịch bản Godot](VucXanh/tests/archipelago_route_test.gd) tự lái theo đường đã tìm được. Bắt đầu riêng từng ván, đóng bảng bằng Enter, di chuyển theo hướng nhìn, đập vật liệu, dùng tia ngắm và E, đặt công trình, bấm nút chế tạo qua tín hiệu của giao diện. Chuyển đồ gọi thao tác kho của người chơi với kiểm tra khoảng cách và khối lượng. Giữ nguyên va chạm, sinh vật, các chỉ số sinh tồn, chi phí và thời gian cắt. Chỉ thay lựa chọn chế bình, giữ nguyên đường đi và khoảng dừng 30 giây. Vật lý chạy 60 bước/giây, Godot chạy với `--fixed-fps 15`.
3. **Kiểm chứng kết thúc.** Không nạp ván dựng sẵn, đặt vị trí nhân vật, cấp đồ, mở khóa hộ hay ép qua nhiệm vụ trong các lượt trên. Sau khi bấm E tại tháp mới đọc tệp tự lưu. Kiểm tra `tower_repaired`, màn hình thắng, trạng thái `freeplay`, `signal_repaired` và từng mục `quest_rewards`. Các bộ hồi quy riêng vẫn có tình huống bố trí sẵn để kiểm tra lỗi hiếm.

## Số đo trong hai ván mới

Các cột khí chỉ lượng trong **bình**. Hơi thở dự phòng tối đa 28 được tính riêng. Ngay cả lộ trình giống nhau có thể chênh vài bước vật lý giữa các lượt. Mốc thời gian theo lượt bình lớn. [Nhật ký bình lớn](docs/audit-20261228/tank-mk2.txt) và [nhật ký bình cơ bản](docs/audit-20261228/tank-base.txt) ghi cả sức mang, độ sâu, đói, khát và máu.

| Mốc | Giây mô phỏng | Bình lớn | Bình cơ bản |
| --- | ---: | ---: | ---: |
| Gom vật tư trên bãi, chưa chế rìu và cuốc | 12,08 | 120/120 | 120/120 |
| Đặt nền, bếp, cất đồ và đập đá | 26,45 | 120/120 | 120/120 |
| Cứu hộ, vòm đá và đồng bổ sung | 43,27 | 110,8/120 | 110,8/120 |
| Nạp ở trạm, cắt cửa ven bờ, lấy vật tư, hải đồ, đồng và cao su ở rạn | 100,97 | 91,9/120 | 91,9/120 |
| Phá hai thùng trên Đảo Đông Bắc | 207,32 | 120/120 | 120/120 |
| Đọc bản vẽ Đảo Đá Nam, về trại, chế trang bị và nạp khí | 395,97 | 220/220 | 120/120 |
| Thoát cửa Bắc Tàu Hàng với pin, linh kiện và bản vẽ | 436,95 | 187,1/220 | 87,1/120 |
| Dựng bàn nghiên cứu, chế đồ chịu áp suất, nạp khí, đặt phao và lấy lõi | 503,78 | 206,4/220 | 106,4/120 |
| Chờ 30 giây ở bệ lõi | 533,78 | 102,1/220 | 2,1/120 |
| Qua cột khí lần hai, thoát cửa Tây, nổi lên | 545,83 | 90,4/220 | 0/120 |
| Lái bè về, mang lõi lên đồi và sửa tháp | 575,13 | 90,4/220 | 0/120 |

Lượt bình cơ bản hoàn tất ở giây 575,05. Lượng oxy thấp nhất tính cả hơi thở là **18,39** so với **118,39** ở bình lớn. Sau khi nổi, hơi thở hồi lại 28, bình cơ bản vẫn trống. Các lượt dò đường và so sánh khác nhau cả về tuyến và thời gian dừng. Không thể quy riêng chênh lệch trước và sau cho việc dời mốc.

### Nếu bỏ lỡ cột khí khi quay ra

Trong [lượt thứ ba](docs/audit-20261228/tank-base-one-refill.txt) với bình cơ bản, vẫn dừng 30 giây tại bệ. Trên đường về, bơi tới `x=165.8, z=50.1` thay vì `z=47.7`, lệch 2,4 m khỏi cột. Game chỉ ghi nhận một lần nạp trong hang. Lượng oxy thấp nhất còn **0,28 đơn vị**. Vẫn sửa được tháp ở giây 575,10 và giữ 100 máu. Dự trữ này chưa đủ một giây bơi ngay sát mặt nước. Vì vậy khuyến nghị bình lớn, chân vịt và quay đầu sớm. Không lấy 30 giây chờ làm mốc an toàn cho người chơi.

## Đánh giá độ khó và cân bằng

- **Bãi biển và đầm phá.** Chuyến gom đầu đạt 18,5/20 kg. Chế rìu, cuốc và cất vật liệu trước khi ra cầu tàu giúp mang trọn mẻ cứu hộ 14,9 kg. Đến cuối chặng ven bờ và rạn còn 91,9/120 với 11,7 kg trong túi. Áp lực chính ở đây là thứ tự chế tạo và bố trí kho.
- **Hai đảo.** Mỗi thùng cho 3 gỗ cứng, 3 sắt, 1 nhựa cây, 1 cao su. Hai thùng nặng 11,4 kg, cả năm nặng 28,5 kg. Tải này vượt túi cơ bản 20 kg nhưng vừa túi 32 kg. Đã dùng khoang bè tám ô trước khi đi đảo Nam và lấy hàng lúc về. Chỉ số đói còn 69,6 và nước còn 87,8 sau một lần uống. Cần thêm dữ liệu của người tự tìm đường trước khi chỉnh thiếu đói hay sát thương.
- **Cao su.** Trước sửa có 16 đơn vị từ bờ (4), cứu hộ (3), vỏ tàu nông (2), rạn (5) và hộp vật tư (2). Tuyến đủ đồ tiêu 10 cho bơm, bè, chân vịt, bình lớn, balo và đồ chịu áp suất, cộng 1 để làm hai phao. Trong lượt bình lớn đã nhặt 12 từ các điểm cũ và 2 từ thùng mới, còn 3. Lượt bỏ bình lớn còn 5. Thùng đầu đã hồi trong thời gian tiếp tục hành trình. Không tăng số nguyên liệu phải trả.
- **Tàu Hàng.** Ở 33 m, bơi thường tiêu 2,485 đơn vị/giây. Từ bình đầy và đủ hơi thở, trần lý thuyết tại độ sâu cố định là 59,6 giây hoặc 99,8 giây. Cả hai đều đủ qua hai cửa theo đường đã biết. Khuyến nghị nâng cấp trước chuyến đi nếu còn tìm đường hoặc khám phá thêm.
- **Hang Ngầm.** Mức tiêu hao khi bơi thường là `1 + 0,045 × độ sâu`. Ở 55 m, mức này bằng 3,475 mỗi giây. Với bình đầy và 28 hơi thở, thời gian tương ứng là 42,6 hoặc 71,4 giây nếu giữ nguyên độ sâu. Đai lặn nhân mức tiêu hao với 0,85 và bơi nhanh nhân với 1,30. Thời gian thực còn phụ thuộc chặng xuống và ra. Không nên tính cột khí là nguồn nạp chắc chắn khi quay lại. Cần đợi 34 giây từ lần trước.

## Lỗi đã tái hiện và cách xác minh

| Ảnh hưởng | Hiện tượng | Sửa và đối chứng |
| --- | --- | --- |
| Cao | Lặn thẳng tại tâm Tàu Hàng (131, 23) chạm boong ở 31,08 m. Tại tâm hang (169, 45) chạm đá ở 46,42 m. | Tách mốc dẫn đường khỏi tâm địa hình. Kiểm tra tia ở cả hai tâm và tại hai lối tiếp cận gần `x=127, z=33.3` và `x=156, z=48`. Hai lối mới thông đến 33 và 50 m. Cả hai ván đi qua bằng chuyển động vật lý. |
| Cao | Khi ngắm bè ở mép nước, tia chạm `RaftDeck` hoặc khối va chạm mạn trước điểm lái. Đã gặp ở Đảo Đông Bắc và bến nhà. | Nếu đang ở gần, mắt sát mặt nước hoặc cao hơn và tia chạm chính phần thân bè thì chuyển tương tác sang tay lái. Tường và vật cản khác vẫn chắn tia. Đi lại qua hai bến và dùng khoang. |
| Cao | Sau khi lên bè từ mặt nước, camera vẫn ngước theo hướng vừa ngắm. La bàn chỉ 188° trong khi mũi bè hướng 56°. Cánh buồm che đường và câu nhắc lái lặp hai lần. | Dời điểm đứng sang bên phải cột buồm. Đặt lại hướng và độ ngẩng khi lên. Lúc rẽ, xoay camera theo góc quay thực của bè, bảo toàn góc nhìn riêng. Kiểm tra bằng góc quay và ảnh tại cùng bến. |
| Vừa | Chọn lại máy cắt bằng 5 dập đèn vai ngay trước khi vào khoang. Bản vẽ đã nhận vẫn hiện lời nhắc lấy. | Giữ trạng thái đèn khi chuyển sang máy cắt. Dùng F để đổi. Vật đã ghi vào sổ chỉ sang J. Kiểm tra trong lượt lặn và bộ quần đảo. |
| Cao | Sau khi lấy lõi, chỉ dẫn nhắm thẳng về tháp và lời nhắc oxy khuyến khích trồi dưới mái đá. | Mốc trong hang theo bệ lõi khi đi vào và cửa Tây khi mang lõi trở ra. Cảnh báo oxy thấp cũng chỉ về Tây. Qua cửa mới trở lại hướng tháp. |
| Vừa | Cột khí hang báo tối đa 18 giây. Ở 51 m, 18 đơn vị chỉ thêm khoảng 5,5 giây. Hướng dẫn hang dùng chung một con số cho mọi bình. | Tính từ lượng nhận thực tế và mức tiêu hao. Kiểm tra nội dung thông báo, đếm ngược, hai lần nạp cùng một chuyến, cả hai loại bình, đai lặn và thời gian còn lại khi tiếp tục dưới nước. |
| Vừa | Cao su chỉ có ở các điểm nhặt một lần nhưng có thể tiêu lặp lại cho phao và công trình. | Mỗi thùng Đảo Đông Bắc có thêm 1 cao su, hồi sau 180 giây mô phỏng. Kiểm tra số lượng, khối lượng và tái xuất hiện. |

Cao su nằm ngoài vỏ tàu nông tại `x=47.9, z=3.6` có thể ngắm từ vùng nước phía trên. Trong 36 hướng dò hợp lệ, 31 tia đến được cao su và 5 tia chạm boong. Boong chắn nếu cố nhặt từ trong khoang. Giữ nguyên va chạm và vị trí vật phẩm. Lộ trình hoàn tất không cần nhặt điểm này.

## Hình ảnh kiểm tra

Các ảnh dưới đây lấy từ khung hình Godot 1280 × 720 trong lượt chơi từ ván mới bằng X11 và Mesa llvmpipe. Để giảm chi phí kết xuất phần mềm, lượt ghi ảnh chỉ kết xuất tại các mốc đã chọn, trong khi chuyển động, va chạm và oxy vẫn được tính theo từng bước vật lý.

| Trước khi sửa góc lái | Sau khi sửa góc lái |
| --- | --- |
| ![Buồm chắn giữa khung hình, la bàn chỉ 188°](docs/audit-20261228/raft-before.jpg) | ![Đường chân trời và mũi bè hướng 56°](docs/audit-20261228/raft-after.jpg) |

[Đèn vai và bản vẽ đã ghi](docs/audit-20261228/freighter.jpg) · [Cột khí đang hồi](docs/audit-20261228/vent.jpg) · [Cảnh báo đường ra khi đã có lõi](docs/audit-20261228/cave-alert.jpg) · [Tháp hoạt động và nhận thưởng](docs/audit-20261228/victory.jpg)

## Kết quả theo bộ

Godot `4.7.2.stable.official.ed1daf0bf` trên Linux. Mỗi dòng đếm các điều kiện kiểm tra trong một hoặc nhiều kịch bản.

| Bộ trong VucXanh/tests | Nội dung | Đạt |
| --- | --- | ---: |
| archipelago_route | Ván mới, thu thập và chế tạo, bè, hai đảo, tàu, hang, quay về, sửa tháp với bình lớn | 125/125 |
| first_dive | Hành trình từ bãi đến vòm đá, nhặt và tải lại | 18/18 |
| audit_regression | Bảng, kho, nhiệm vụ, ngắm, đèn, la bàn, phao | 37/37 |
| route_smoke | Bờ, cầu tàu, HUD, khoang tàu | 13/13 |
| collision_repro | Va chạm, cửa và cầu thang | 22/22 |
| full_game_suite | Túi, nhà, công trình, khóa cửa, tháp | 34/34 |
| save_isolation | Ván mới, bản sao lưu, dữ liệu hỏng | 24/24 |
| playtest_regression | Điều khiển, vật tư, sinh vật, khí | 14/14 |
| expedition | Tài nguyên, hai đảo, bè, tàu hàng, tuyến cũ | 53/53 |
| balance_regression | Thể lực, cắt cửa, hải đồ, hồi sinh, ước tính khí lúc tải | 51/51 |
| wilderness | Xây, săn, nấu, lưu xác thú | 28/28 |
| wildlife_regression | Sinh cảnh, chuyển động, vật cản, chiến đấu | 51/51 |
| batch3_verify | Bản vẽ, tải thùng trên bè và trang bị | 31/31 |
| batch4_verify | Hai cửa tàu, phao, áp suất, mốc lặn và oxy | 51/51 |
| batch5_verify | Sửa tháp, màn hoàn thành, lưu khi thắng | 30/30 |
| batch7_verify | Mốc nhiệm vụ, âm thanh, giới hạn lặn | 26/26 |
| batch8_verify | Kho hai cột và âm thanh | 30/30 |
| batch9_verify | Đảo, cảnh nước, sinh vật | 30/30 |
| batch10_verify | Tương tác rương, kéo thả, ván cũ | 17/17 |
| **Tổng headless** | **19 bộ** | **685/685** |
| archipelago_route --base-tank | **Bình cơ bản, tính riêng** | **124/124** |
| archipelago_route --base-tank --miss-return-vent | **Bỏ qua cột khí lượt về, tính riêng** | 124/124 |
| windowed_verify | **Có cửa sổ, tính riêng** | **17/17** |

Chạy cửa sổ 1280 × 720 trên X11, GL Compatibility, Mesa llvmpipe, độ phân giải 3D ở tỷ lệ 0,5. Có cảnh báo driver không hỗ trợ đổi V-Sync. Kiểm tra ảnh kết xuất, tải lại nhà và trạm, va chạm, cắt cửa rồi bơi vào khoang. Hai dự án độc lập cũng qua kiểm tra, `game3d` 4/4 và `npm test` 6/6.

## Cách chạy lại

Chạy các lệnh sau từ thư mục gốc trên Linux với Godot 4.7.2 và Node.js. Đặt dữ liệu thử trong thư mục riêng. Xuất Web cần cài mẫu Web 4.7.2 khớp phiên bản ở đường dẫn dữ liệu Godot dùng cho lần xuất.

```bash
set -e
qa=$(mktemp -d)
(
  export XDG_DATA_HOME="$qa/data" XDG_CONFIG_HOME="$qa/config" XDG_CACHE_HOME="$qa/cache"
  mkdir -p "$XDG_DATA_HOME" "$XDG_CONFIG_HOME" "$XDG_CACHE_HOME"
  npm test
  godot --headless --path game3d --import
  godot --headless --path game3d --script res://tests/smoke_test.gd
  godot --headless --path VucXanh --import
  for file in VucXanh/tests/*_test.gd
  do
    test "${file##*/}" != windowed_verify_test.gd || continue
    if test "${file##*/}" = archipelago_route_test.gd
    then
      godot --headless --path VucXanh --fixed-fps 15 --script "res://tests/${file##*/}"
    else
      godot --headless --path VucXanh --script "res://tests/${file##*/}"
    fi
  done
  godot --headless --path VucXanh --fixed-fps 15 --script res://tests/archipelago_route_test.gd -- --base-tank
  godot --headless --path VucXanh --fixed-fps 15 --script res://tests/archipelago_route_test.gd -- --base-tank --miss-return-vent
  # Chạy phần này trong phiên X11 có màn hình 1280 × 720.
  godot --path VucXanh --display-driver x11 --rendering-method gl_compatibility \
    --audio-driver Dummy --script res://tests/windowed_verify_test.gd -- --software-renderer
)
```

Với Chromium và Python 3, mở máy chủ ở một cửa sổ dòng lệnh rồi chạy bài kiểm tra ở cửa sổ khác. Dùng một thư mục xuất mới mỗi lần.

```bash
node VucXanh/tools/export-web.mjs VucXanh/build/web-audit
python3 -m http.server 4177 --bind 127.0.0.1 --directory VucXanh/build/web-audit
```

```bash
qa=$(mktemp -d)
npm install --prefix "$qa" --no-save --ignore-scripts --no-audit --no-fund playwright-core@1.56.1
export NODE_PATH="$qa/node_modules" CHROME_BIN="$(command -v chromium)"
node VucXanh/tools/check-web.cjs VucXanh/build/web-audit http://127.0.0.1:4177/
```

Để kiểm tra bản công khai, thay thư mục đầu tiên bằng thư mục checkout riêng của `gh-pages` và dùng URL `https://anthonynguyen93.github.io/VucXanhCraft/`. Bài thử so SHA-256 của HTML, JS, PCK, WASM nén, kiểm tra con trỏ khi mở bảng, di chuyển và đọc ván v2 sau F5. Hồ sơ trình duyệt đóng sau mỗi lần chạy.

## Kiểm chứng Web và giới hạn

[PR #12](https://github.com/AnthonyNguyen93/VucXanhCraft/pull/12) đã hợp nhất vào `main` tại [`5feeb69`](https://github.com/AnthonyNguyen93/VucXanhCraft/commit/5feeb69aeb195e4e771cc682d3e4effdce999dff). Mã nguồn [`1c88ebf`](https://github.com/AnthonyNguyen93/VucXanhCraft/commit/1c88ebfe72a6a07b087e890f2bcacff4d5737c91) được [xuất và triển khai](https://github.com/AnthonyNguyen93/VucXanhCraft/actions/runs/52221736706) lên `gh-pages` tại [`592a8fb`](https://github.com/AnthonyNguyen93/VucXanhCraft/commit/592a8fbc052ee9e5a7c6bdc4aad41eacd6e73159). [GitHub Pages](https://github.com/AnthonyNguyen93/VucXanhCraft/actions/runs/52221819226) và [kiểm tra trực tiếp bằng Chrome](https://github.com/AnthonyNguyen93/VucXanhCraft/actions/runs/52221736706/job/161489291766) đều thành công.

Chrome trên GitHub Actions mở [game công khai](https://anthonynguyen93.github.io/VucXanhCraft/) bằng hồ sơ mới. Trình duyệt nhận đúng bốn tệp dưới đây, khởi động game, đóng bảng đầu ván, di chuyển và ghi ván v2 bằng F5 vào IndexedDB. Bài thử đọc lại vị trí và rương khởi đầu, kết thúc với `WEB PASS` và không có lỗi trình duyệt. Đã so SHA-256 của từng phản hồi với nội dung cùng tệp trên nhánh phát hành.

| Tệp | HTTP | SHA-256 của bản công khai |
| --- | ---: | --- |
| `index.html` | 200 | `14046cf93b9ddf179f1ecd69fc6fa3fb921f3d374993babb84a28934f3774f10` |
| `index.js` | 200 | `ccfa65f05509599b5aabf7e0ba6debd0a367576125d6cb83d0d089426a3b3972` |
| `index.pck` | 200 | `7a7a1554b64943d77d87c27010b5a525ad4c3bc781ebec7c7daea75d68af200d` |
| `index.wasm-gzip.bin` | 200 | `40bf0caf55796cf82c9e68b92c8286b5e6495ebb31d4bd09b1f6b07dc99cfc95` |

Đối chiếu gói PCK xuất cục bộ với bản trên Pages cho thấy cùng 316 đường dẫn nội bộ. Cả 24 script đã biên dịch trùng từng byte. Chỉ `main.scn` khác 4 byte trong trường `node_ids`, nên hai gói có SHA-256 khác nhau. Mọi tệp còn lại do trình xuất cục bộ tạo đều khớp bản phát hành. Bảng trên dùng chính các tệp GitHub Actions đã đưa lên Web.

Cây tệp tại commit hợp nhất và nhánh đã kiểm tra trùng nhau tại `22fd1603fe57525c93bf612c26f10a222843f5ca`. Lần cập nhật sau hợp nhất chỉ ghi nhận kết quả trong ba tài liệu.

Xuất bằng Godot 4.7.2, WebGL 2 không luồng. Chromium mở bản cục bộ ở 960 × 540. HTML, JS, PCK và WebAssembly nén trả HTTP 200 và trùng SHA-256 với bản xuất. Bài thử mở Chơi mới, kiểm tra bảng không khóa con trỏ, bấm vào cảnh, đi bằng W và lưu F5. Đọc IndexedDB thấy ván v2, rương khởi đầu và nhân vật đã di chuyển. Không có lỗi trình duyệt.

Đường chơi tự động mất khoảng 9 phút 35 giây mô phỏng vì biết trước đích và công thức. Kết quả không ước lượng thời gian người mới khám phá, không chứng minh mốc 2–3 giờ, không đo FPS trên GPU rời hay Windows và không đánh giá âm thanh bằng tai. Các lượt trọn tuyến dùng Godot trên Linux. Bài kiểm tra trình duyệt tập trung vào khởi động, thao tác và lưu ván.
