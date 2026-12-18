# VỰC XANH 3D · Kiểm tra gameplay và bản Web

Đợt này bắt đầu từ `862c3b3` trên `feat/vucxanh-visual-playtest`. Git xác nhận đây là hậu duệ của `b0f52c1`. Phạm vi mã nguồn là `VucXanh/`. Dùng Godot 4.7.2.stable.official.ed1daf0bf và dữ liệu XDG riêng. Giữ định dạng lưu v2.

## Năm nghi vấn

Bộ thử mới chạy trên mã gốc ghi nhận 17 lần đạt và 12 lần trượt. Một lỗi có thể làm trượt cả kiểm tra đối chứng kế tiếp. Số ca tăng sau khi sửa vì các nhóm bị bỏ qua đã xuất hiện và có thêm kiểm tra giao diện.

| Tình huống | Quan sát trên mã gốc | Sửa và cách kiểm tra |
| --- | --- | --- |
| Vị trí cá mập | Cá mập đủ máu di chuyển 1 m rồi lưu ra đĩa. Tải lại đưa nó về nhà. | Bản ghi chỉ được lược bỏ khi thú đủ máu ở đúng điểm gốc. Đọc lại từ tệp sau khi reset và so tọa độ. Save cũ thiếu dữ liệu không thể khôi phục vị trí chưa từng ghi. |
| Hồi sinh | Xác cá mập cách điểm sinh 24 m. Đứng ở điểm sinh vẫn thấy cá xuất hiện sau khi hết giờ. | Kiểm tra khoảng cách tới nơi sẽ hồi sinh. Khi người chơi trong bán kính 22 m, giữ thú ẩn và tắt va chạm. Khi đi xa, thú trở lại. Cá nhỏ dùng bán kính tránh người 3,1 m của đàn. |
| Tấn công xuyên vật cản | Đặt tường dày 10 cm giữa người chơi và thú đang lao, khoảng cách 0,9 m. Lợn rừng và cá mập vẫn gây sát thương. | Bắn tia qua lớp vật cản ở độ cao thân hoặc mắt. Mất tầm nhìn thì ngừng cảnh giới hay lao. Kiểm tra lại sát thương sau khi gỡ tường. |
| Độ sâu | Hai con mực phía nam không rời được điểm sinh. Mã sinh dùng 0,42–0,43 m trong khi chuyển động yêu cầu 0,85 m. Một số điểm bị bỏ qua hoàn toàn. | Dùng chung khoảng hở 0,85 m cho cá mập và mực, 0,38 m cho bạch tuộc. Tìm điểm hợp lệ quanh bãi cạn, giữ ID. Kiểm tra đủ 6 mực, 4 bạch tuộc, 3 cá mập và bước di chuyển đầu tiên. Chỉnh vị trí thú biển còn sống bị kẹt khi tải v2. |
| HUD ngoài tầm | Xác nhận lỗi săn bằng rìu. Phần khai thác đã chặn ở 3 m từ `855a7cf`. | Dùng chung phép đo từ mắt tới điểm raycast. Rìu và dao săn trong 2,15 m, lao trong 3,7 m, lấy thịt trong 2,25 m. Kiểm tra tay không, yêu cầu lao gia cố, rìu gần và xa, đổi sang lao ở cùng vị trí và cây ngoài tầm. Dao xua cá săn mồi dùng chung tầm 2,6 m. |

## Kiểm tra các hệ thống còn lại

| Bộ headless | Đạt | Phạm vi |
| --- | ---: | --- |
| route_smoke | 13 | Gợi ý đầu game, bố cục tay, đèn, cầu tàu, lặn |
| collision_repro | 22 | Đá, vòm, tàu đắm, cầu thang, tường, cửa trước và sau tải |
| full_game_suite | 34 | Túi, trọng lượng, kho, xây và tháo, chế tạo, bơm, tháp |
| save_isolation | 24 | Đường dẫn thử riêng, lỗi tệp, dự phòng và khôi phục |
| playtest_regression | 14 | Dừng mô phỏng, vồ cá, sứa, bọt khí, rương cứu hộ |
| expedition | 49 | Khai thác, bè, hành trình đảo, khoang tàu, áp suất, hang, save cũ |
| balance_regression | 50 | Thể lực, oxy, thức ăn, mồi, cửa cắt, hồi sinh, phao và lõi |
| wilderness | 28 | Camera, tầm nhặt, sinh cảnh, săn và nướng |
| **Tổng gốc** | **234** | **8 bộ** |
| batch3_verify, batch4_verify, batch5_verify | 30 + 45 + 30 | Định hướng hai đảo, tài nguyên, máy cắt nhiệt, hang, tháp và chơi tự do |
| wildlife_regression | 51 | Năm nghi vấn, cá nhỏ, tương thích v2, thực phẩm, menu và màn thắng |
| **Tổng headless** | **390** | **12 bộ** |

Phát hiện thêm khi chạy lại các ca cũ và xem mã

- Khoảng chờ 750 ms lúc vào ván chặn thao tác kéo chuột phải có chủ đích. Đã giữ khoảng chờ cho chuột bị khóa và phím nhìn, cho phép kéo trực tiếp. Ca kéo khi mở bảng xây đã qua.
- Esc đóng trạng thái modal nhưng có thể để lại màn thắng che góc nhìn. Đã đồng bộ màn thắng với thao tác đóng. Lỗi tải save có nhãn riêng trên nền menu.
- Các cụm đảo trang trí cũ nằm trên tuyến đi tàu hàng trong bản đồ mở rộng. Đã đưa chúng ra ngoài ranh giới di chuyển. Ẩn mây và đường chân trời trang trí khi lặn.

## Đồ họa và chơi thử

- ImageGen tạo cảnh chia trên và dưới mặt biển cùng 10 hình thức ăn. Dùng WebP trong túi, công thức nướng và ô ăn nhanh. Tranh chỉ dùng ở menu. Cảnh chơi dùng mesh 3D và shader.
- Sóng có gợn sáng và bọt bờ. Vân sáng trên cát giảm theo khoảng cách. Chỉnh sương, nắng chiều và độ sáng dưới nước, thêm san hô đĩa, cọ lay động, dừa và buồm tam giác. Chân thú, đuôi cá mập và xúc tu chuyển động theo mô phỏng. Dừng vẽ 3D dưới nền menu kín.
- X11, OpenGL Compatibility, Mesa llvmpipe, 1280 × 720, tỷ lệ dựng 3D 0,5. Bộ windowed đạt **17/17**, không bỏ ca. Gồm tải thật, sử dụng lại trạm, bơi về bờ, va chạm, cắt cửa khoang và bơi qua.
- Điều khiển trực tiếp trên cửa sổ Cloud từ Chơi mới, đi tới cầu tàu, mở B, thoát bằng Esc, xuống nước, lặn tới 1,1 m, F5 và tạm dừng. Thấy O2, độ sâu và xác nhận lưu. Sau khi chỉnh sáng, dùng camera bố trí sẵn để xem lại đảo, rạn và cá mập. Chromium WebGL 2 cục bộ đã vào ván, giữ khóa khi mở B, nhả khi bấm T, mở túi và hiện xác nhận F5.
- Máy Cloud dùng CPU dựng hình, phản hồi chậm. Chưa đo FPS trên GTX 1050 Ti hay chơi tay liên tục 2–3 giờ. Các tuyến dài dùng kịch bản tự động có bố trí trạng thái. Cần chơi tiếp trên máy đích để đánh giá thời gian chèo, khả năng đuổi hươu và mực, đọc hướng trong hang và nhịp quay về nạp khí.

## Chạy lại

Từ gốc repo với Godot 4.7.2 và mẫu web_nothreads_release.zip cùng phiên bản. Dùng thư mục XDG mới để cách ly cấu hình và save. Lệnh cuối cần màn hình X11.

```bash
set -e
qa=$(mktemp -d)
export XDG_DATA_HOME="$qa/data" XDG_CONFIG_HOME="$qa/config" XDG_CACHE_HOME="$qa/cache"
godot --headless --path VucXanh --import
for suite in VucXanh/tests/*_test.gd; do
  [ "$(basename "$suite")" = windowed_verify_test.gd ] && continue
  godot --headless --path VucXanh --script "res://tests/$(basename "$suite")"
done
godot --path VucXanh --display-driver x11 --rendering-method gl_compatibility --audio-driver Dummy --script res://tests/windowed_verify_test.gd -- --software-renderer
```

## Phát hành

Dựng bằng `taskset -c 0,1 node VucXanh/tools/export-web.mjs /workspace/qa/web-final` sau khi đặt mẫu xuất trong thư mục dữ liệu Godot của phiên. Đã kiểm SHA-512 của gói mẫu chính thức. Bản tĩnh `gh-pages` tại `4876c04` giữ trang iframe và giấy phép. PCK 5.610.824 byte, SHA-256 `fafacdf826a380f2b97a48d66a9661fbc1b622b0d63e7d5ac63f098fcef679b0`. WASM nén 10.153.810 byte.

GitHub đã nhận mã `37b41f7` và bản Web `4876c04`. Sau khi fetch lại, SHA-256 của PCK trên nhánh phát hành khớp bản xuất. [GitHub Actions #50320629240](https://github.com/AnthonyNguyen93/VucXanhCraft/actions/runs/50320629240) hoàn tất thành công và báo địa chỉ [VucXanhCraft](https://anthonynguyen93.github.io/VucXanhCraft/). Chromium chạy chính bản xuất cục bộ đã xác nhận F5 và thấy nút Tiếp tục hành trình sau khi tải lại, không ghi nhận lỗi console. Khi thử HTTP sau triển khai, proxy Cloud từ chối CONNECT 403 cho cả `/Game-Promts/` và `/VucXanhCraft/` trước khi tới máy chủ Pages. Chưa xác nhận được HTTP công khai và chuyển hướng từ địa chỉ cũ.
