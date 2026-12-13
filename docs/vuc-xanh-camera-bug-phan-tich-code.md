# Vực Xanh — Lỗi camera ngửa lên trời: phân tích code + bài test chốt lỗi

> Chuẩn bị ngày 2026-12-05 (sáng, giờ +07), sau khi Nam chọn hướng "soi tiếp lỗi camera, ghi lại bước tái hiện".
> Đây là phân tích code, KHÔNG phải sửa code. Không có file game nào bị sửa, không push nhánh mới.
> File gốc: `vuc-xanh-audit-gap-va-ke-hoach-choi-thu.md` và `vuc-xanh-playtest-log.md` (cùng thư mục).

## Triệu chứng đã thấy (bản web)

- Sau khi bấm "Chơi mới", có lúc camera ngửa hẳn lên trời xám, chỉ thấy cành dừa, la bàn "Bắc 003°".
- Menu trước đó vẫn thấy rõ bãi biển; di chuyển (W) và mở túi (Tab) vẫn hoạt động.
- Chỉ xảy ra "có lúc", không phải lần nào cũng bị.

## Kết luận nhanh

**Không phải lỗi góc spawn.** `main.gd:76-77` (`start_new_game()`) reset `diver.pitch = 0.0` và
`head_pivot.rotation.x = 0.0` đồng bộ trong cùng một lần bấm nút, và `island_reef_world.gd`
chỉ đặt yaw `-72°`, không đặt pitch. Trong toàn bộ code, `pitch` chỉ bị ghi ở 2 chỗ:
`first_person_diver.gd:275` (`_rotate_look`, chuột/phím mũi tên) và `:1341` (`deserialize`,
chỉ khi nạp save cũ — không liên quan tới "Chơi mới").

**Nghi phạm chính là cửa sổ mong manh giữa lúc bấm "Chơi mới" và lúc pointer lock được cấp.**
Trong cửa sổ đó, game vẫn nhận chuyển động chuột / phím mũi tên làm lệnh xoay camera,
dù con trỏ chưa bị khóa. Hai cơ chế cụ thể dưới đây, theo thứ tự khả năng cao → thấp.

## Cơ chế 1 (khả năng cao nhất): chuột vẫn xoay camera khi chưa khóa pointer

`VucXanh/scripts/player/first_person_diver.gd:284` (`_input`):

```gdscript
var mouse_looks := _mouse_captured() or _look_drag or (_recover_capture_on_click and not _uses_cursor())
if event is InputEventMouseMotion and mouse_looks:
    _rotate_look(event.relative)
```

Và `first_person_diver.gd:431-442` (`_sync_mouse_mode`, được gọi khi tắt title screen):

```gdscript
elif not _mouse_captured():
    _recover_capture_on_click = _web_pointer_lock != null and bool(_web_pointer_lock.allowed())
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
```

Diễn biến:

1. Bấm "Chơi mới" → `hide_title_screen()` → `_sync_mouse_mode()` đặt
   `_recover_capture_on_click = true` (trên web, `allowed()` đúng vì trang chạy top-level)
   rồi mới yêu cầu pointer lock. Yêu cầu lock trên trình duyệt là bất đồng bộ — có độ trễ.
2. Trong lúc chờ lock, `_recover_capture_on_click` vẫn `true`, nên **mọi chuyển động chuột
   đều được tính là xoay camera**, dù con trỏ vẫn đang hiện trên màn hình.
3. Chỉ khi lock thực sự được cấp, `_watch_browser_pointer_lock()` (`:445-454`) mới tắt cờ này.

Định lượng (`_rotate_look`, `:273-276`, độ nhạy `0.0022` rad/px, kẹp pitch ±82°):

- Cần tổng cộng `82° ≈ 1,43 rad / 0,0022 ≈ 650 px` di chuột lên để chạm trần 82° (trời xám + cành dừa).
- Nút "Chơi mới" nằm ở card giữa màn hình. Từ giữa màn hình 1080p lên tới mép trên là
  ~540–600 px → đã đủ ~68–75°, thêm một chút di chuột nữa là chạm 82°.
- Yaw gần như không đổi trong lúc này → khớp với la bàn "Bắc 003°" đã ghi nhận.
- Tính "có lúc": tùy pointer lock được cấp nhanh hay chậm, và tùy Nam có di chuột ngay sau
  khi bấm nút hay không. Không di chuột → không bị; di chuột lên → bị.

## Cơ chế 2: phím mũi tên xoay camera rất nhanh khi chưa khóa chuột

`first_person_diver.gd:1007-1011` (`_physics_process`):

```gdscript
if not _mouse_captured():
    var look := Input.get_vector("look_left", "look_right", "look_up", "look_down")
    if look != Vector2.ZERO:
        _rotate_look(look * 830.0 * delta)
```

- Phím ↑ (`look_up`, xem `:122-125`) giữ chưa tới **0,8 giây** đã đưa pitch từ 0° lên trần 82°
  (~105°/giây ở 60 fps: `830 × 0,0167 × 0,0022 ≈ 0,0305 rad/khung ≈ 1,75°/khung`).
- Đây là fallback có chủ đích cho người chơi bàn phím, nhưng nó chạy ngay trong cửa sổ
  chưa khóa chuột sau khi bấm "Chơi mới". Nếu Nam bấm/phím ↑ ngay sau khi vào game
  (ví dụ tay còn đặt trên cụm phím mũi tên), lỗi xuất hiện gần như tức thì.
- Khác cơ chế 1 ở chỗ: cơ chế 2 không cần di chuột chút nào.

## Cơ chế 3 (ít khả năng hơn, chưa loại trừ): delta chuột đầu tiên khi lock vừa được cấp

- Khi pointer lock vừa bật, sự kiện `MouseMotion` đầu tiên có thể mang `relative` lớn bất
  thường (trình duyệt "nhảy" con trỏ về giữa). Nếu đúng, camera sẽ ngửa **ngay cả khi Nam
  không chạm chuột/phím gì** sau khi bấm nút.
- Bài test 1 dưới đây phân biệt được cơ chế 3 với cơ chế 1+2.

## Bài test 2 phút để chốt (không cần sửa code, làm trên link web)

Link: `https://anthonynguyen93.github.io/VucXanhCraft/` — bấm "Chơi mới", rồi làm từng test,
ghi lại kết quả vào `vuc-xanh-playtest-log.md` (mục lỗi camera):

1. **Không chạm gì 3 giây sau khi bấm "Chơi mới".** Tay rời chuột và bàn phím.
   - Camera vẫn ngang → loại cơ chế 3 và lỗi spawn; lỗi nằm ở input sau khi vào game.
   - Camera tự ngửa lên dù không chạm gì → cơ chế 3 (delta đầu tiên khi lock) hoặc lỗi spawn.
2. **Bấm "Chơi mới", rồi di chuột thẳng lên trên, chậm, trước khi con trỏ biến mất.**
   - Camera ngửa theo tay → chốt cơ chế 1. Ghi thêm: lúc đó con trỏ còn hiện hay đã biến mất
     (con trỏ còn hiện = pointer lock chưa được cấp).
3. **Bấm "Chơi mới", giữ phím ↑ khoảng 0,5 giây, không chạm chuột.**
   - Camera ngửa nhanh lên trời → chốt cơ chế 2.
4. **Sau khi bị lỗi, di chuột xuống.**
   - Camera kéo về được → pitch chỉ bị đẩy lên trần 82°, không kẹt; ngược lại thì ghi rõ.

Chỉ cần kết quả 4 test này là đủ để chọn đúng cách sửa, không cần quay video dài.

## Hướng sửa tối thiểu (đề xuất cho Nam / Codex — CHƯA áp dụng)

Vấn đề gốc: cờ `_recover_capture_on_click` vừa dùng để "bấm để lấy lại lock",
vừa được dùng làm điều kiện cho phép xoay camera bằng chuột khi chưa lock
(`:284`). Tách hai việc này ra:

- **Phương án A (khuyến nghị, sửa 1 dòng điều kiện):** ở `:284`, chỉ xoay camera bằng
  chuột khi `_mouse_captured() or _look_drag` (giữ chuột phải để xoay — cơ chế này đã có
  sẵn ở `:289-290`). Bỏ nhánh `_recover_capture_on_click` khỏi `mouse_looks`, nhưng giữ
  nguyên nhánh bấm chuột trái ở `:292-293` để bấm vào game vẫn gọi `_sync_mouse_mode()`
  xin lại pointer lock. Hệ quả: trước khi lock được cấp, chuột thường không xoay camera
  nữa; người chơi vẫn xoay được bằng giữ chuột phải hoặc phím mũi tên.
- **Phương án B (giữ fallback chuột, thêm cửa sổ ân hạn):** sau `start_new_game()`, bỏ qua
  các sự kiện `MouseMotion` trong ~300 ms đầu, hoặc bỏ qua sự kiện motion đầu tiên sau khi
  lock thay đổi trạng thái, và/hoặc kẹp `event.relative` mỗi sự kiện (ví dụ bỏ qua
  `|relative| > 200 px` trong một sự kiện). Ít thay đổi hành vi hơn, nhưng vẫn còn cửa sổ lỗi.
- **Riêng cơ chế 2:** giảm hệ số `830.0` ở `:1011` (ví dụ về ~400, tức ~50°/giây) hoặc chỉ
  bật look bằng phím mũi tên sau khi pointer lock đã từng được cấp một lần trong phiên
  (`_had_web_capture`), để một lần bấm ↑ vô tình sau khi vào game không vọt thẳng lên trời.

Sau khi sửa, kiểm thử lại bằng đúng 4 test trên + chạy lại suite headless
(`VucXanh/tests/`, README ghi 234/234 ở nhánh `feat/vucxanh-visual-playtest`).

## Nguồn đã đọc

- `~/workspace/VucXanhCraft-playtest/VucXanh/scripts/player/first_person_diver.gd`
  (`:46` độ nhạy, `:55` pitch, `:273-276` `_rotate_look`, `:282-296` `_input`,
  `:431-454` `_sync_mouse_mode` / `_watch_browser_pointer_lock`,
  `:1007-1011` look bằng phím mũi tên, `:1341-1342` nạp pitch từ save)
- `~/workspace/VucXanhCraft-playtest/VucXanh/scripts/main.gd:51-84`
  (`start_new_game()` reset pitch, `hide_title_screen()`)
- `~/workspace/VucXanhCraft-playtest/VucXanh/scripts/ui/compact_hud.gd:156-171, 873-874`
  (title screen khóa input, nút "Chơi mới")
- `~/workspace/VucXanhCraft-playtest/VucXanh/scripts/world/island_reef_world.gd:61-65`
  (spawn chỉ đặt yaw `-72°`, đã dẫn trong file audit gốc)
