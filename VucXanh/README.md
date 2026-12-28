# VỰC XANH — Playable First-Person Survival & Base-Building Game (`VucXanh/`)

Game Godot `4.7.2.stable.official` góc nhìn thứ nhất. Sinh tồn trên đảo, lặn tìm vật liệu quý và xây căn cứ. Dự án nằm tại `VucXanh/`, độc lập với `game3d/` và bản thử Abyss Haven ở thư mục gốc.

## Chơi trên trình duyệt

Bản công khai dùng GitHub Pages và mở được khi chưa đăng nhập. [Chơi Vực Xanh Quần Đảo](https://anthonynguyen93.github.io/VucXanhCraft/) · [Kiểm tra iframe chặn Pointer Lock](https://anthonynguyen93.github.io/VucXanhCraft/audit-no-pointer-lock.html)

## Dựng bản web từ mã nguồn

Cần Node.js 20 trở lên, Godot `4.7.2.stable.official.ed1daf0bf` và export templates cùng phiên bản. Mẫu dùng để dựng là `web_nothreads_release.zip`. Từ thư mục gốc của repo, chạy:

```sh
node VucXanh/tools/export-web.mjs
python3 -m http.server 3000 --directory VucXanh/build/web
```

Script mặc định tìm `godot` trong `PATH`, hoặc đọc biến `GODOT_BIN`. Có thể truyền thư mục đầu ra mới và đường dẫn Godot làm hai tham số. Ví dụ trên Windows dùng `node VucXanh/tools/export-web.mjs VucXanh/build/web "C:/Godot/Godot_console.exe"`. Mở `http://localhost:3000/` hoặc dùng cổng preview của môi trường cloud. Script chuẩn bị một bản sao tạm với Compatibility/WebGL 2, xuất Web không luồng, nén WebAssembly và kèm các thông báo bản quyền. Bản chạy trực tiếp từ dự án dùng Forward Plus.

Mỗi lần đẩy lên `feat/vucxanh-visual-playtest`, [GitHub Actions](../.github/workflows/deploy-web.yml) xuất game và cập nhật gốc nhánh `gh-pages`. Chọn thư mục mới khi xuất cục bộ. Gói xuất có trang `audit-no-pointer-lock.html` và giấy phép. Khi triển khai cần giữ `.nojekyll`. Tệp `.wasm-gzip.bin` là dữ liệu nén mà loader tự giải nén, nên máy chủ phục vụ tệp này như tệp nhị phân thông thường. Save web nằm trong dữ liệu của trình duyệt theo địa chỉ trang chơi.

## Chơi trên Windows

- Giải nén bản ZIP chơi thử và mở **`VucXanh.exe`**. [Tải bản Windows](https://drive.google.com/file/d/1OIe7OJqDkG_9k0fvmuRXz0k3EqiEDuGW/view?usp=drivesdk)
- Chạy từ mã nguồn: nhấp đúp **`CHOI_VUC_XANH.bat`** trong thư mục này hoặc chạy `godot --path VucXanh` từ thư mục gốc. Dự án dùng Godot 4.7.2.
- Saves persist cleanly under `user://vuc_xanh_v2_save.json` (with `.bak.json` backup), supporting both **Continue (`Tiếp tục`)** and **New Game (`Chơi mới`)**.
- Automated tests isolate saves under `user://tests/<run_id>/` via `SaveManager.configure_test_run()` and never mutate or delete player saves; corrupt primary saves recover cleanly from `.bak.json` without erasing or overwriting corrupt files.

## Play Guide & Progression Loop
1. **Điều khiển**
   - Chọn **Chơi mới**. Bấm chuột trái hoặc Enter để đóng bảng nhiệm vụ, sau đó mới bắt đầu tính thời gian sinh tồn.
   - `W A S D`: Walk on island/house/pier; 3D swim toward look direction underwater
   - Dùng chuột để nhìn. Sau khi trình duyệt nhả chuột bằng `Esc`, bấm vào cảnh để khóa lại. Trong iframe chặn khóa con trỏ, giữ chuột phải rồi kéo để nhìn hoặc dùng phím mũi tên.
   - `Shift` chạy hoặc bơi nhanh và tốn thể lực. Bơi nhanh dưới mặt nước dùng thêm 30% khí. Thả Shift để hồi sức. `Space` nổi lên hoặc nhảy, `Ctrl` / `C` lặn xuống.
   - `E` nhặt vật phẩm hoặc lấy thịt khi ngắm trong tầm 2,25 m. Dùng `E` để uống ở suối Tây Bắc, mở rương và trạm, lấy nước, nạp khí, cắt cửa khoang và sửa tháp.
   - `1`: Tay không, bơi sát cá và bấm chuột trái để vồ · `2`: Cầm đèn · `F` hoặc chuột trái khi cầm đèn: Bật/tắt · `3`: Ăn nhanh · `4`: Uống nhanh · `5`: Máy cắt · `6` / `B`: Xây dựng
   - Trong chế độ xây, vẫn dùng chuột để nhìn. Cuộn để chọn mẫu, `R` xoay và chuột trái để đặt. `T` bật hoặc tắt con trỏ chọn bản vẽ. Khi con trỏ hiện, giữ chuột phải và kéo để nhìn. `B` hoặc `Esc` đóng bản vẽ. Khi đứng ngoài chế độ xây, nhìn vào công trình rồi bấm `V` để di dời hoặc `X` để tháo. Rương có sẵn cạnh chòi chỉ di dời được.
   - `Tab` / `I` mở túi. Khi mở túi hoặc trạm, mô phỏng tạm dừng. Đóng bằng `Tab`, `Esc` hoặc nút Đóng. Lưu bằng `F5` hoặc nút trong menu tạm dừng.
   - Đứng cách rương tối đa 3,5 m rồi nhấn `E`. Bấm hoặc kéo để chuyển cả chồng. Giữ `Shift` khi bấm để chuyển một món. Túi thu hồi chỉ cho lấy đồ. Nếu thưởng nhiệm vụ chưa vừa túi và rương, dọn chỗ để tự nhận.
   - `J` xem mục tiêu, tài liệu và điều khiển. `H` dùng gel sơ cứu, `Q` thả một cá tươi làm mồi khi đang lặn. Cầm máy cắt `5` và giữ `E` hoặc chuột trái trong 2,2 giây để cắt cửa khoang.
   - `7` / `8` / `9` / `0` trang bị rìu, cuốc, lao cá, dao lặn. Ngắm rồi bấm chuột trái để đánh. Bản nâng cấp tự thay vào ô dụng cụ cũ.
   - Nhấn `F` khi đang cầm máy cắt hoặc dụng cụ để bật đèn vai. Đổi sang máy cắt vẫn giữ đèn. Nhớ bật lại đèn sau khi xây dựng.
   - `M` mở bản đồ. `G` đặt phao khi lặn. `N` ngủ dưới mái vào ban đêm. Trên bè, `W/S` tiến/lùi, `A/D` lái, `E` lên/xuống và `K` mở khoang hàng. Từ mặt nước, bơi sát mạn, ngắm vào bè và bấm `E`. Góc nhìn sẽ hướng về mũi bè, có thể dùng chuột nhìn sang bên trong khi rẽ.
2. **Tuyến quần đảo trong ván mới**
   - **Bờ đảo.** Tìm gỗ trôi theo vệt triều, đá cuội ở chân vách và sợi dừa dưới tán cọ. Có thể chế rìu/cuốc ngay trong túi. Chặt bụi cọ lấy sợi dừa, đập đá lấy đá lửa. Dựng nền và bếp. Dùng rương có sẵn cạnh chòi để giảm tải trước khi đi lặn. Có thể uống nước tại suối Tây Bắc.
   - **Đầm phá 0–10 m.** Từ cầu tàu đến thuyền cứu hộ, tìm hộp mô-đun cắt có nẹp cam trên nền cát trước mũi thuyền. Bơi dọc thuyền lấy đồng và cao su rồi tới vòm đá lấy thạch anh. Dựng bàn chế tạo và trạm bơm. Mặt nước hồi hơi thở, còn khí nén cần trạm bơm hoặc cột bọt dưới biển.
   - **Tàu đắm ven bờ.** Lấy hộp vật tư và hải đồ trong khoang sau cửa khóa. Đọc lại hải đồ trong Nhật ký [J].
   - **Quần đảo rộng 1.050 × 1.050 m.** Chế bè sau khi thu hồi vật tư và hải đồ. Đảo Đông Bắc và Đảo Đá Nam đều cách trung tâm đảo chính khoảng 450 m. Đọc nhật ký ở Đảo Đông Bắc. Dùng rìu đá phá thùng xác thuyền để lấy gỗ cứng, sắt, nhựa cây và cao su. Hai thùng nặng 11,4 kg. Cất hàng trên bè bằng `K`. Thùng xuất hiện lại sau 3 phút mô phỏng. Đọc bản vẽ ở Đảo Đá Nam để mở chân vịt, balo và bình lớn. Hai đảo nhỏ ven bờ là Đảo Bụi Sim và Bãi Đá Nam. Rạn Ngoài có đồng, thạch anh, san hô và cột bọt khí.
   - **Tàu Hàng 25–42 m.** Nạp đầy bình, mang đèn và máy cắt nhiệt. Lặn theo mốc đến 33 m ngoài cửa Nam rồi nhìn về Bắc. Giữ `E` với máy cắt `5` trong 2,2 giây. Thu pin, linh kiện và bản vẽ chịu áp suất. Mở chốt Bắc từ bên trong rồi bơi ra trước khi trồi lên.
   - **Hang Ngầm dưới 42 m.** Chế đồ chịu áp suất ở bàn nghiên cứu. Nên mang chân vịt và bình lớn. Lặn đến 50 m theo mốc cửa Tây, đánh dấu bằng `G`, rồi bơi về Đông theo nhánh phải ở độ sâu 50–55 m. Sau khi lấy lõi, quay về Tây theo lối cũ tới vùng nước trống mới giữ `Space`. Mang lõi về tháp trên đồi Tây đảo chính, bấm `E` để sửa và tiếp tục chơi tự do.

**Dự trù oxy.** Ở 55 m, bình cơ bản đầy và hơi thở cho khoảng 42 giây bơi thường. Bình lớn nâng mức này lên khoảng 71 giây. Đó là thời gian nếu đã ở độ sâu đó với toàn bộ lượng khí ban đầu. Chuyến lặn xuống và bơi ra cũng tốn khí. Ở 51 m, cột bọt trong hang chỉ bù thêm khoảng 5,5 giây và cần 34 giây để hồi. La bàn hiển thị thời gian chờ. Trong lượt thử dừng 30 giây cạnh lõi với bình cơ bản, bơi lệch khỏi cột lúc về khiến oxy còn chưa đủ một giây khi sắp nổi. Tránh phụ thuộc vào lần nạp thứ hai.

Kho căn cứ mở rộng từ 18 lên 36 ô khi dựng Kho đồ lớn. Khoang bè có 8 ô riêng. Túi đồ rơi có dấu trên bản đồ, còn trang bị đã chế vẫn theo người chơi. Khi ngất ngoài khơi, tìm phao Lõi tín hiệu riêng cạnh túi trôi. Save v2 cũ giữ tuyến lấy lõi trong tàu đắm ven bờ. Chọn **Chơi mới** để bắt đầu tuyến lấy lõi trong hang.

## Săn và nướng thịt

- **Cấp 1.** Lợn rừng ở rừng đảo chính và Đảo Đá Nam có thể lao tới khi bị áp sát. Mực ống bơi theo nhóm ở rạn ngoài và ven Đảo Đá Nam, ở độ sâu 7–22 m.
- **Cấp 2.** Hươu tránh người ở Đảo Bụi Sim và rừng Đảo Đông Bắc. Bạch tuộc bám gần đáy ở độ sâu 15–41 m, quanh tàu hàng và mép rạn đông bắc.
- **Cấp 3.** Cá mập rạn giữ lãnh địa ở các luồng biển sâu 12–36 m và cảnh giới trước khi lao. Dùng cá tươi `[Q]` để dụ. Chế Lao săn gia cố ở Bàn chế tạo để săn cá mập.

Trang bị lao `[9]` rồi ngắm và bấm chuột trái trong tầm 3,7 m. Tầm săn bằng rìu và dao là 2,15 m. Khai thác tài nguyên trong tầm 3 m. Rìu `[7]` và dao `[0]` cũng dùng được khi ở gần một số loài. Bấm `E` để lấy thịt, mang thịt và gỗ tới Bếp lửa rồi chọn món nướng. Bấm `[3]` để ăn nhanh.

## Verified Route Collision Fixes (`tests/collision_repro_test.gd` & `tests/full_game_suite_test.gd`)
Reproduced and resolved the baseline pass-through and doorway/stair blockers before expansion:
- **`_add_solid_mesh()` boulders & reef pillars (`CoastalBoulder`, `ReefArchPillar`):** Previously spawned `StaticBody3D` without `CollisionShape3D`, allowing walking/swimming through solid stone. Added `create_convex_collision()`.
- **`rock_arch` & `wreck_hull` (`ReefArchCrown_FastSwim`, `ShipwreckHull_FastSwimDiag`):** Previously visual-only `MeshInstance3D`, allowing fast-swim pass-through into crown and starboard hull. Added `create_trimesh_collision()` while preserving open arch tunnel & cutout hold doorway.
- **Veranda / House Stairs (`ShelterStairs_Walk`, `PlacedPiece` stairs):** Discrete step risers snagged capsule feet; paired visual steps with smooth sloped `BoxShape3D` ramp colliders.
- **Shipwreck Cargo Doorway (`ShipwreckDoorway_SwimIn`):** Expanded doorway clearance to `2.9m × 2.3m` and lowered diver swim capsule (`0.32m` radius, `1.52m` height, `safe_margin = 0.015`, `max_slides = 6`).
- **Modular House Pieces & Post-Load / Post-Cut Collision:** Verified player-built `foundation`, `floor`, `wall`, `doorway` (open center gap), `roof`, `stairs`, and stations retain solid/passable collisions immediately, after save/reload, and after cutting open `LockedCargoHatch`.

## Kiểm tra trên Godot 4.7.2

[Báo cáo ngày 28/12/2026](../AUDIT_REPORT.md) ghi cách chạy 19 bộ headless, 17 ca cửa sổ và bài thử Chromium/WebGL 2. Từ thư mục gốc, chạy lượt đi trọn tuyến với từng loại bình bằng các lệnh sau.

```sh
godot --headless --path VucXanh --import
godot --headless --path VucXanh --fixed-fps 15 --script res://tests/archipelago_route_test.gd
godot --headless --path VucXanh --fixed-fps 15 --script res://tests/archipelago_route_test.gd -- --base-tank
godot --headless --path VucXanh --fixed-fps 15 --script res://tests/archipelago_route_test.gd -- --base-tank --miss-return-vent
```

Mỗi lệnh chơi bắt đầu một ván mới trong thư mục kiểm thử riêng. Kịch bản đi theo tọa độ đã biết, dừng 30 giây ở bệ lõi, sửa tháp, kiểm tra màn thắng và đọc lại tệp tự lưu. Thời gian mô phỏng khoảng 9 phút 35 giây cho tuyến này. Mốc 2–3 giờ vẫn là mục tiêu thiết kế cho người tự khám phá.

## Xuất bản Windows

Đặt mẫu xuất Windows x86-64 của Godot 4.7.2 trước khi chạy từ thư mục gốc:

```powershell
New-Item -ItemType Directory -Path build -Force
godot --headless --path VucXanh --import
godot --headless --path VucXanh --export-release Windows ../build/VucXanh.exe
```

Khi đóng gói, kèm `LICENSE.txt` và `COPYRIGHT.txt` từ bản Godot tương ứng cùng `assets/fonts/OFL.txt` của Noto Sans.
