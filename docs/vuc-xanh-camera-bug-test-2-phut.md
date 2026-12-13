# Vực Xanh — Test lỗi camera trong 2 phút (không cần quay video)

> Link chơi: https://anthonynguyen93.github.io/VucXanhCraft/
> Làm trên bản web, bấm "Chơi mới" rồi chạy từng test. Mỗi test chỉ cần trả lời 1 dòng.
> Đã soi code trước: `start_new_game()` reset pitch về 0, spawn chỉ đặt yaw -72°,
> nên lỗi không nằm ở góc spawn — mà nằm ở input/pointer-lock lúc mới vào game.
> File phân tích đầy đủ: `vuc-xanh-camera-bug-phan-tich-code.md` (cùng thư mục).

## Test 1 — Không chạm gì 3 giây

Bấm "Chơi mới", tay rời chuột và bàn phím, đợi 3 giây.

- Camera vẫn ngang, thấy biển bình thường → lỗi không tự xảy ra, sang test 2.
- Camera tự ngửa lên trời dù không chạm gì → ghi rõ: "Test 1: tự ngửa".

## Test 2 — Di chuột thẳng lên sau khi bấm "Chơi mới"

Bấm "Chơi mới", rồi di chuột chậm thẳng lên trên, trước khi con trỏ biến mất.

- Camera ngửa theo tay → chốt: chuột xoay camera khi pointer lock chưa kịp bật.
- Ghi thêm: lúc đó con trỏ còn hiện hay đã biến mất (còn hiện = lock chưa được cấp).

## Test 3 — Giữ phím ↑ 0,5 giây, không chạm chuột

Bấm "Chơi mới", giữ phím mũi tên lên khoảng nửa giây, tay không chạm chuột.

- Camera ngửa nhanh lên trời → chốt: phím mũi tên xoay camera quá nhanh lúc chưa khóa chuột.
- Camera vẫn ngang → loại nguyên nhân phím mũi tên.

## Test 4 — Sau khi bị lỗi, di chuột xuống

- Camera kéo về lại được → pitch chỉ bị đẩy lên trần 82°, không kẹt.
- Camera không về được / vẫn ngửa → ghi rõ, cần soi thêm.

## Gửi lại mình theo mẫu này là đủ (copy-paste rồi điền)

```
Test 1 (không chạm gì): ...
Test 2 (di chuột lên): ... | con trỏ lúc đó: còn hiện / đã biến mất
Test 3 (giữ phím lên): ...
Test 4 (di chuột xuống sau lỗi): ...
Lỗi xảy ra: lần nào cũng bị / thỉnh thoảng
Chơi trên: link web / Godot local
```

Chỉ cần 4 dòng này là mình biết chính xác phải sửa chỗ nào trong
`VucXanh/scripts/player/first_person_diver.gd` (đã có sẵn 2 phương án sửa
trong file phân tích code, chưa áp dụng — chờ kết quả test rồi mới chọn).
