# Vực Xanh 3D · Báo cáo kiểm thử ngày 23/12/2026

[Chơi trên Web](https://anthonynguyen93.github.io/VucXanhCraft/) · [Hướng dẫn](VucXanh/README.md) · [Thay đổi](CHANGELOG.md) · [Bàn giao](HANDOFF.md) · [Báo cáo trước](https://github.com/AnthonyNguyen93/VucXanhCraft/blob/ef9b5f14c526dd23d3278c73fecd0aedffac6eb8/AUDIT_REPORT.md)

## Kết luận

Lỗi nghiêm trọng nhất nằm ở chuyến lặn đầu. Thân thuyền cứu hộ chặn tia ngắm mô-đun cắt, khiến người chơi có thể kẹt trước cửa khoang ven bờ. Sau khi dời vật tư ra nền cát, một ván mới đã đi từ bãi đến vòm đá, nhặt đủ vật tư, nổi lên, lưu và tải lại với đúng một mô-đun. Các ca khác kiểm tra việc dùng máy cắt, mở bản đồ quần đảo, lấy lõi và sửa tháp.

Phạm vi là dự án Godot [VucXanh/](VucXanh/) trên nhánh `feat/vucxanh-visual-playtest`, bắt đầu từ [ef9b5f1](https://github.com/AnthonyNguyen93/VucXanhCraft/commit/ef9b5f14c526dd23d3278c73fecd0aedffac6eb8) sau đợt 10. Mốc `main` trước khi tích hợp là `369df27`. Đã rà soát mã, kịch bản thử, cấu hình xuất, dữ liệu lưu và quy trình phát hành. Dữ liệu thử dùng thư mục XDG riêng hoặc hồ sơ Chromium trống.

## Cách tái hiện và kết quả sửa

| Mức ảnh hưởng | Tình huống trước khi sửa | Thay đổi và bằng chứng |
| --- | --- | --- |
| Chặn tiến trình | Từ cầu tàu, ngắm hộp trong thuyền. Cả 50 tia hợp lệ đều trúng thuyền trước khi tới mô-đun. Một cụm thạch anh chỉ trúng 1/38 tia. | Dời vật tư ra phía người bơi tới và tính cao độ theo đáy biển. 37/38 tia trúng mô-đun. Bài lặn thật nhặt đủ 6 điểm bằng E. Giữ UID, số lượng và tầm nhặt 2,25 m. |
| Cao | Pin, linh kiện, nước sạch và tinh thể nhặt được có vùng va chạm nhưng không có hình. Khi bơi vào nhánh trái, tia ngắm tinh thể trúng Titan. | Bổ sung bốn mô hình và dời tinh thể ra cạnh mạch. Kiểm tra hình học tất cả vật phẩm và tia ngắm tại bốn vị trí. |
| Cao | Bấm giữa bảng đầu ván có thể xoay góc nhìn mà bảng vẫn mở. Thời gian sinh tồn tiếp tục chạy. | Mở bảng trước khi ẩn tiêu đề, tạm dừng mô phỏng. Bấm hoặc nhấn Enter để đóng. Kiểm tra đồng hồ, con trỏ và di chuyển sau khi đóng. |
| Cao | Khi kho gần đầy, một phần thưởng có thể mất trong lúc game vẫn đánh dấu đã nhận. Tự lưu lúc sửa tháp có thể xảy ra trước lần xét thưởng. | Thử cả gói trên bản sao túi và rương, chỉ ghi khi đủ chỗ. Bảo toàn trạng thái chờ qua tải lại. Xét thưởng trước khi ghi tệp. Đọc lại ván thắng, xác nhận chỉ nhận một lần. |
| Cao | Ngất khi mang lõi ngoài khơi sinh hai phao chồng nhau. Phao trống che túi còn đồ. Giao diện cho thử cất vào phao. | Tách phao lúc tạo và khi đọc ván cũ. Chỉ cho rút. Dọn phao rỗng khi đóng. Dùng tia ngắm và E để lấy cả hai túi liên tiếp. |
| Cao | Tháo rương miễn phí rồi tải lại tạo vòng nhận vật liệu. Kéo quá cân có thể báo thành công, hoặc kéo từ ô đã thay đổi chuyển nhầm món. | Giữ V để di dời, khóa X riêng với `starter_chest`. Kiểm tra kho, ô, loại và số lượng tại lúc thả. Chặn lượng âm. Báo rõ chuyển một phần và thêm Shift + bấm để chuyển một món. |
| Vừa | Vào ván mới từ tạm dừng có thể mang theo bộ đếm tự lưu và đòn đánh. Tải ván khi cầm dụng cụ làm tắt đèn. | Đặt lại trạng thái tạm và khôi phục đèn. Kiểm tra khi sắp tự lưu, đang vung rìu, đang dùng máy cắt hoặc dao. |
| Vừa | Chỉ đường O2 bỏ qua bọt khí hang hoặc bị nhiều phao đẩy ra khỏi la bàn. | Ưu tiên O2, chọn bơm gần nhất, chỉ dẫn vào hang khi có đồ chịu áp suất. Thử với 12 phao và cả hai trạng thái trang bị. |

Phép đo tia dùng khoảng cách 2 m tới tâm vật phẩm, 12 hướng ngang và 5 góc cao từ 0 tới 90 độ. Bỏ điểm quan sát thấp hơn nền tại đó cộng 1,3 m. Mẫu hợp lệ thay đổi khi vị trí vật phẩm đổi. Đây là phép dò vật cản, không phải tỷ lệ người chơi nhặt thành công.

## Chơi thử

- **Ván mới từ bãi biển.** [first_dive_test.gd](VucXanh/tests/first_dive_test.gd) dùng chuyển động vật lý, hướng ngắm lập trình sẵn và đầu vào của game. Không dịch chuyển tức thời, cấp vật liệu hay thay thế cảnh. Đóng bảng bằng Enter, nhặt gỗ, đá và sợi, đặt nền bằng B và chuột trái, đi qua cầu tàu rồi lặn. Nhặt 1 mô-đun, 6 đồng, 3 cao su, 4 thạch anh. Nổi lên và dùng F5. Độ sâu lớn nhất 4,75 m, bình còn 115,18/120 giây. Thời gian mô phỏng 13,45 giây thuộc đường đi tự động này, bỏ qua dựng bếp.
- **So sánh cùng kịch bản.** Trên `ef9b5f1`, các bộ có sẵn đạt 493/493 nhưng bài lặn mới chỉ đạt 9/18. Sau sửa đạt 18/18. Bản đầu của bộ hồi quy mới đạt 6/25 trước sửa. Khi mở rộng kiểm tra vật phẩm, có thêm ca Titan che tinh thể. Bộ [audit_regression_test.gd](VucXanh/tests/audit_regression_test.gd) cuối cùng đạt 37/37. Một lỗi có thể làm nhiều điều kiện sau đó thất bại.
- **WebGL 2.** Dùng Chromium ở 960 × 540, điều khiển bằng chuột và bàn phím. Trong quá trình sửa đã thử Chơi mới, đi bộ, B/T, Esc, M, J, F5, tải lại và Tiếp tục. Với ván thử đặt cạnh rương, kéo 5 gỗ vào rương rồi Shift + bấm lấy 1. Đọc IndexedDB xác nhận 1 trong túi, 4 trong rương. Thử riêng bản đóng gói bằng `check-web.cjs`.
- **Giữa và cuối game.** Dựng tình huống riêng cho chế tạo, chèo bè, săn, cắt cửa, trang bị chịu áp suất, cứu hộ, thu hồi lõi, sửa tháp và tải lại khi thắng. Các phép thử này kiểm tra từng mốc, chưa đo độ khó của cả hành trình liền mạch.

Ảnh trong lượt thử gồm [bảng nhiệm vụ Web](docs/audit-20261223/web2-board.png), [mô-đun trên cát](docs/audit-20261223/mod_rescue.png), [tinh thể cạnh mạch Titan](docs/audit-20261223/cave_left_crystal.png) và [rương sau khi lấy một món](docs/audit-20261223/oneback.png). Ảnh dưới nước dùng góc quan sát bố trí sẵn để kiểm tra hình và lời nhắc.

## Kết quả theo bộ

Godot `4.7.2.stable.official.ed1daf0bf` trên Linux. Mỗi dòng đếm các điều kiện kiểm tra trong một hoặc nhiều kịch bản.

| Bộ trong VucXanh/tests | Nội dung | Đạt |
| --- | --- | ---: |
| first_dive | Hành trình từ bãi đến vòm đá, nhặt và tải lại | 18/18 |
| audit_regression | Bảng, kho, nhiệm vụ, ngắm, đèn, la bàn, phao | 37/37 |
| route_smoke | Bờ, cầu tàu, HUD, khoang tàu | 13/13 |
| collision_repro | Va chạm, cửa và cầu thang | 22/22 |
| full_game_suite | Túi, nhà, công trình, khóa cửa, tháp | 34/34 |
| save_isolation | Ván mới, bản sao lưu, dữ liệu hỏng | 24/24 |
| playtest_regression | Điều khiển, vật tư, sinh vật, khí | 14/14 |
| expedition | Tài nguyên, hai đảo, bè, tàu hàng, tuyến cũ | 49/49 |
| balance_regression | Thể lực, cắt cửa, hải đồ, hồi sinh, lưu ván | 50/50 |
| wilderness | Xây, săn, nấu, lưu xác thú | 28/28 |
| wildlife_regression | Sinh cảnh, chuyển động, vật cản, chiến đấu | 51/51 |
| batch3_verify | Bản vẽ, khoang bè và trang bị | 30/30 |
| batch4_verify | Tàu hàng, phao, áp suất, hang | 45/45 |
| batch5_verify | Sửa tháp, màn hoàn thành, lưu khi thắng | 30/30 |
| batch7_verify | Mốc nhiệm vụ, âm thanh, giới hạn lặn | 26/26 |
| batch8_verify | Kho hai cột và âm thanh | 30/30 |
| batch9_verify | Đảo, cảnh nước, sinh vật | 30/30 |
| batch10_verify | Tương tác rương, kéo thả, ván cũ | 17/17 |
| **Tổng headless** | **18 bộ** | **548/548** |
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
    godot --headless --path VucXanh --script "res://tests/${file##*/}"
  done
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

## Bản Web và giới hạn

### Xác nhận trực tiếp trên GitHub Pages

[Quy trình xuất và thử Chrome](https://github.com/AnthonyNguyen93/VucXanhCraft/actions/runs/51310016989) dùng mã `68df191`. [Pages](https://github.com/AnthonyNguyen93/VucXanhCraft/actions/runs/51310139292) báo thành công lúc 10:32:01 UTC ngày 23/12/2026 với gói [b52e353](https://github.com/AnthonyNguyen93/VucXanhCraft/commit/b52e3533f23c83d432c94d7b8fd434eaff908e8e). Môi trường Cloud không truy cập được tên miền Pages qua proxy. Vì vậy, [Chrome trên GitHub Actions](https://github.com/AnthonyNguyen93/VucXanhCraft/actions/runs/51310016989/job/158506898495) thực hiện phép thử trực tiếp tại [URL công khai](https://anthonynguyen93.github.io/VucXanhCraft/) trong một job riêng có quyền đọc.

| Tệp thực tải | HTTP | SHA-256 khớp `gh-pages` |
| --- | ---: | --- |
| index.html | 200 | `15593f975645c01a1b8a36cc67120b424d6d1fb35d52584a2f5428d1f607d26a` |
| index.js | 200 | `ccfa65f05509599b5aabf7e0ba6debd0a367576125d6cb83d0d089426a3b3972` |
| index.pck | 200 | `8ac64c3bb5e9095774c9dd70415f524b7b4178abc803ef5549aae0e94f383423` |
| index.wasm-gzip.bin | 200 | `40bf0caf55796cf82c9e68b92c8286b5e6495ebb31d4bd09b1f6b07dc99cfc95` |

Kết quả `WEB PASS` lúc 10:33:47 UTC. Chrome mở ván mới, xác nhận bảng nhiệm vụ không khóa con trỏ, bấm bắt đầu, giữ W rồi nhấn F5. Đọc lại IndexedDB thấy phiên bản 2, rương `starter_chest` và tọa độ x từ −15,40 tới −6,26 m. Không ghi nhận sự kiện lỗi trang hay lỗi console. Cùng bài thử cũng đạt trên máy chủ cục bộ dùng chính checkout của `gh-pages`.

**Iframe chặn Pointer Lock.** Với chính gói `b52e353` chạy qua HTTP cục bộ, mở `audit-no-pointer-lock.html`, xác nhận không có phần tử khóa con trỏ rồi bấm B. [Kéo chuột phải](docs/audit-20261223/iframe-drag.png) đổi hướng từ 72° tới 101° trong khi bảng xây còn mở. Đóng bằng B rồi nhấn F5. Giá trị `yaw` đọc từ IndexedDB chuyển từ −1,257 sang −1,755 radian. Không ghi nhận lỗi trang hoặc console trong lượt thử này.

Sau khi hai quy trình thành công, [PR #11](https://github.com/AnthonyNguyen93/VucXanhCraft/pull/11) đã hợp nhất tại `c16082e`. Cây tệp Git tại commit hợp nhất và `68df191` có cùng mã `2c3b12a95d73ecf5b21eda8bdfde2faf7ae7aa93`.

### Đối chiếu hai lần xuất

Bản xuất Linux dùng Node.js 24.22.3 và Web không luồng. SHA-256 cục bộ của `index.pck` là `11c0858e854d313487737e7f46ae1388605dbc390f92d957da11f30cae1d63bc`. Đối chiếu bản công khai theo chính tệp do GitHub Actions phát hành, vì lần xuất khác có thể thay đổi dữ liệu đóng gói. Hai gói có cùng 316 đường dẫn nội bộ. Cả 24 script đã biên dịch đều giống từng byte. Chênh lệch duy nhất trong nội dung tài nguyên nằm ở 4 byte `node_ids` của `main.scn`. Tất cả tệp ngoài PCK trong thư mục xuất cục bộ khớp bản phát hành.

Các bài thử không đo FPS trên Windows hoặc GPU rời, không đánh giá chất lượng âm thanh bằng tai và chưa đo một lượt chơi tay liên tục 2–3 giờ. Mốc thời lượng vẫn là mục tiêu thiết kế.
