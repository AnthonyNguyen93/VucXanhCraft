# Vực Xanh — Audit gọn + kế hoạch đo thời lượng (chuẩn bị ngày 2026-12-05)

> Đây là bản chuẩn bị, KHÔNG phải audit/build đã hoàn thành.
> Không có code nào bị sửa, không có nhánh mới nào được push trong lần chuẩn bị này.
> Mục đích: cho Nam (hoặc Codex / Antigravity trên máy của Nam, nơi có Godot) một điểm bắt đầu đúng, thay vì làm lại từ đầu.

## 1. Link chơi đúng — sửa ngay trong đầu Nam

- Link cũ Nam gửi: `https://anthonynguyen93.github.io/Game-Promts/` → **404**, vì repo đổi tên từ `Game-Promts` thành `VucXanhCraft`, GitHub Pages không tự chuyển hướng.
- Link đúng: `https://anthonynguyen93.github.io/VucXanhCraft/`
- Đã kiểm chứng bằng trình duyệt thật ngày 2026-12-05 (01:32–01:40 +07): tải được, vào được game Vực Xanh 3D, bấm "Chơi mới" thì đi được bằng W, Tab mở Túi đồ, Nước tụt 84% → 82%, Đói 88% → 87% theo thời gian. Không crash, không trang trắng.
- Lưu ý: console DevTools không xem được trong lần kiểm tra đó, nên "0 lỗi console" là CHƯA được xác minh cho link mới này.

## 2. Game thực tế đã ở đâu — đừng nhầm với nhánh `main`

- `main` (commit `369df27`) chỉ có Abyss Haven 2D v1 + `game3d/` Godot P0+P1 (đi/bơi/O2 thôi). Đây KHÔNG phải bản đang chơi.
- Bản đang chơi là nhánh `feat/vucxanh-visual-playtest`, commit `b0f52c1` trong worktree local `~/workspace/VucXanhCraft-playtest`, thư mục Godot `VucXanh/`.
- Bản này đã có: quần đảo 1.050 × 1.050 m, 2 đảo lớn cách đảo chính ~450 m, bè, tàu đắm ven bờ + tàu hàng 25–42 m, hang ngầm dưới 42 m, chế tạo (19 công thức theo README), xây căn cứ, săn bắt (lợn rừng, hươu, mực, bạch tuộc, cá mập rạn), nấu thịt ở Bếp lửa, save v2, tháp tín hiệu làm điểm kết.
- Test headless trên nhánh này: **234/234** (route 13, collision 22, full 34, save 24, playtest 14, expedition 49, balance 50, wilderness 28) — theo `VucXanh/README.md` và `HANDOFF.md`. Đây là test tự động theo kịch bản bố trí sẵn, không phải một lượt chơi liền mạch bằng tay.

## 3. Tuyến campaign hiện có (trong `VucXanh/scripts/core/quest_model.gd`)

1. Dựng trại: nền + rương + bếp lửa (gỗ trôi, đá cuội, sợi dừa; uống ở suối Tây Bắc).
2. Lặn lần đầu tới xuồng cứu hộ (~4 m): lấy mô-đun cắt, đồng, cao su.
3. Dựng bàn chế tạo + trạm bơm, chế Máy cắt cầm tay (cần thạch anh quanh vòm đá).
4. Cắt cửa khoang tàu đắm ven bờ, lấy Lõi tín hiệu.
5. Mang lõi về sửa tháp tín hiệu trên đồi phía Tây → màn hoàn thành → chơi tự do.
- Tuyến mở rộng đã có trong code/README nhưng nằm ngoài chuỗi quest chính: đảo Đông Bắc (nhật ký khảo sát, gỗ cứng, sắt), đảo Đá Nam (bản vẽ chân vịt / balo / bình lớn), tàu hàng (pin, linh kiện, bản vẽ chịu áp suất), hang ngầm (Titan bằng cuốc hợp kim, lõi ở nhánh phải).

## 4. Khoảng cách tới mục tiêu 3–4 giờ

- README của bản playtest ghi rõ: **"Mốc 2–3 giờ là mục tiêu thiết kế. Chưa đo bằng một lượt chơi trọn tuyến trên bản quần đảo."**
- HANDOFF.md lặp lại nhiều lần: còn cần một lượt chơi tay trọn tuyến để đo thời gian, nhịp chèo bè, độ khó áp sát hươu/mực, và cân bằng một phiên 1–2 giờ (khí khi quay về, thể lực, nhịp chuẩn bị giữa các đảo).
- Kết luận: thiếu nhất lúc này KHÔNG phải thêm một hệ thống mới, mà là **một lượt chơi đo thật**. Chỉ sau khi đo xong mới biết cần thêm ~30–60 phút nội dung ở đâu (thường là: kéo dài tuyến quần đảo/tàu hàng/hang, hoặc thêm 1–2 nhiệm vụ phụ săn + chế tạo), chứ không nên chèn khóa thời gian để ép đủ giờ.

## 5. Lỗi camera lúc mới bắt đầu — đã soi code, chưa kết luận nguyên nhân

- Hiện tượng đã thấy trên bản web: sau khi bấm "Chơi mới", có lúc camera ngửa hẳn lên trời xám, chỉ thấy cành dừa (la bàn "Bắc 003°"), dù cảnh bãi biển ở menu vẫn rõ. Di chuyển và mở túi vẫn hoạt động.
- Code đã đọc:
  - `VucXanh/scripts/main.gd` — `start_new_game()` CÓ reset `diver.pitch = 0.0` và `head_pivot.rotation.x = 0.0`.
  - `VucXanh/scripts/world/island_reef_world.gd:61-65` — `get_spawn_transform()` chỉ đặt yaw `-72°`, vị trí `(-15.4, mặt đất + 0.14, 3.2)`, không đặt pitch.
  - `VucXanh/scripts/player/first_person_diver.gd:275-276` — pitch bị kẹp trong ±82°, đổi bằng chuột (`_rotate_look`) và phím mũi tên lên/xuống.
- Suy ra: lỗi KHÔNG giải thích được bằng code spawn — khả năng cao liên quan tới input lúc bấm "Chơi mới" (chuột nhảy relative trước/khi pointer lock được cấp, hoặc phím mũi tên), chứ không phải góc spawn sai sẵn. Cần tái hiện có ghi bước: bấm ở đâu, pointer lock đã bật chưa, có chạm chuột/phím mũi tên ngay sau khi vào game không. Đừng sửa code spawn khi chưa tái hiện được.

## 6. Việc tiếp theo — làm trên máy của Nam (Godot KHÔNG có trên VM này)

VM này không có Godot (`godot: command not found`), chỉ có Node v24. Nên lượt chơi đo thật phải làm trên máy Nam:

1. Mở bằng `VucXanh/CHOI_VUC_XANH.bat` hoặc `godot --path VucXanh` (Godot 4.7.2).
2. Chơi mới, đi hết 5 bước ở mục 3 + tuyến mở rộng, bấm giờ từng chặng, ghi lại: lượng khí còn khi quay về, thể lực, lúc nào bí nguyên liệu, lúc nào không biết phải làm gì tiếp.
3. Ghi lại lỗi camera nếu gặp: nó xảy ra ngay sau khi bấm "Chơi mới" hay sau khi di chuột/bấm chuột đầu tiên?
4. Đưa file này + `HANDOFF.md` + `VucXanh/README.md` cho Codex/Antigravity đọc trước khi giao việc sửa — đó chính là cầu nối đã nói với Nam: Muse chuẩn bị task bằng file, Codex/Antigravity trên máy Nam đọc file đó mà làm tiếp. Khi máy Nam tắt, Codex/Antigravity offline; chỉ còn file/task đã chuẩn bị sẵn.

## 7. Những gì KHÔNG nên hứa lúc này

- Không hứa "đã audit xong toàn bộ gameplay/UI/art/động-thực vật" — mới chỉ soi tuyến quest, spawn/camera và README/HANDOFF, chưa chơi trọn tuyến, chưa soi art từng asset.
- Không hứa "đã có campaign 3–4 giờ" — mới có khung 2–3 giờ theo thiết kế, chưa đo.
- Không hứa link mới không có lỗi console — chưa kiểm chứng được.

## Nguồn đã đọc (ngày 2026-12-05)

- `~/workspace/VucXanhCraft-playtest/VucXanh/README.md` (tuyến quần đảo, test 234/234, mốc 2–3 giờ chưa đo)
- `~/workspace/VucXanhCraft-playtest/HANDOFF.md` (các lần kiểm tra Cloud, còn cần chơi tay trọn tuyến)
- `~/workspace/VucXanhCraft-playtest/VucXanh/scripts/core/quest_model.gd` (5 chặng quest)
- `~/workspace/VucXanhCraft-playtest/VucXanh/scripts/main.gd` (`start_new_game()` reset pitch = 0)
- `~/workspace/VucXanhCraft-playtest/VucXanh/scripts/world/island_reef_world.gd` (`get_spawn_transform()`)
- `~/workspace/VucXanhCraft-playtest/VucXanh/scripts/player/first_person_diver.gd` (pitch clamp ±82°, mouse/arrow look)
- Kiểm chứng link chơi ngày 2026-12-05 trong `~/memory/2026-12-05.md` và tin nhắn assistant 2026-12-04T18:40:10Z.
