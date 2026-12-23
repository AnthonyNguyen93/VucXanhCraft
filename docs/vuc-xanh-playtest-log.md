# Vực Xanh — Phiếu ghi lượt chơi đo giờ (chuẩn bị lặng, 2026-12-05)

> Dùng khi Nam chọn hướng (a): tự chơi trọn tuyến trên máy có Godot 4.7.2,
> hoặc đưa cho Codex / Antigravity trên máy Nam làm theo.
> Chưa phải kết quả audit. Chỉ ghi lại những gì đo được trong MỘT lượt chơi liền mạch,
> để sau đó mới biết cần thêm bao nhiêu nội dung cho đủ 3–4 giờ.
> File gốc: `vuc-xanh-audit-gap-va-ke-hoach-choi-thu.md` (cùng thư mục).

## Cách chơi để đo

- Mở bằng `VucXanh/CHOI_VUC_XANH.bat` hoặc `godot --path VucXanh` (Godot 4.7.2),
  nhánh `feat/vucxanh-visual-playtest`, commit `b0f52c1`.
- Chơi mới, đi hết 5 chặng ở bảng dưới theo đúng thứ tự, đừng nhảy chặng.
- Bấm giờ từng chặng (giờ bắt đầu → giờ xong). Tổng 5 chặng + tuyến mở rộng
  là con số thật để so với mốc thiết kế 2–3 giờ trong README.
- Chơi liền một mạch càng tốt; nếu nghỉ giữa chừng thì ghi rõ thời gian nghỉ
  để trừ ra khỏi tổng.

## Bảng ghi 5 chặng chính (từ `VucXanh/scripts/core/quest_model.gd`)

| Chặng | Việc phải làm | Bắt đầu | Xong | Khí còn khi quay về | Thể lực | Chỗ bí / không biết làm gì tiếp |
|---|---|---|---|---|---|---|
| 1. Dựng trại | Nền + rương + bếp lửa (gỗ trôi, đá cuội, sợi dừa; uống ở suối Tây Bắc) | | | — | | |
| 2. Lặn lần đầu | Xuồng cứu hộ (~4 m): lấy mô-đun cắt, đồng, cao su | | | | | |
| 3. Chế Máy cắt | Dựng bàn chế tạo + trạm bơm; cần thạch anh quanh vòm đá | | | | | |
| 4. Tàu đắm ven bờ | Cắt cửa khoang, lấy Lõi tín hiệu | | | | | |
| 5. Tháp tín hiệu | Mang lõi về sửa tháp trên đồi phía Tây → màn hoàn thành → chơi tự do | | | — | | |

**Tổng thời gian 5 chặng (trừ giờ nghỉ): ____ giờ ____ phút**

## Tuyến mở rộng (ngoài chuỗi quest chính — ghi giờ nếu có chơi)

| Tuyến | Việc làm | Thời gian | Ghi chú |
|---|---|---|---|
| Đảo Đông Bắc | Nhật ký khảo sát, gỗ cứng, sắt | | |
| Đảo Đá Nam | Bản vẽ chân vịt / balo / bình lớn | | |
| Tàu hàng (25–42 m) | Pin, linh kiện, bản vẽ chịu áp suất | | |
| Hang ngầm (dưới 42 m) | Titan bằng cuốc hợp kim, lõi ở nhánh phải | | |

## Lỗi camera lúc mới vào — ghi lại nếu gặp

Hiện tượng đã thấy trên bản web: sau khi bấm "Chơi mới", camera có lúc ngửa
hẳn lên trời xám, chỉ thấy cành dừa (la bàn "Bắc 003°"), dù menu vẫn rõ.
Code spawn đã soi: `start_new_game()` reset pitch về 0, spawn chỉ đặt yaw -72°,
nên chưa kết luận được nguyên nhân — cần đúng bước tái hiện:

- [ ] Xảy ra ngay sau khi bấm "Chơi mới", chưa chạm chuột/phím nào?
- [ ] Hay xảy ra sau cú di chuột / bấm chuột đầu tiên?
- [ ] Có bấm phím mũi tên lên/xuống ngay sau khi vào game không?
- [ ] Pointer lock đã bật chưa lúc đó (con trỏ có bị khóa vào giữa màn hình không)?
- [ ] Bấm "Chơi mới" bằng chuột ở vị trí nào trên nút? Có di chuột ngay sau khi bấm không?
- [ ] Lỗi có tự hết khi di chuột xuống, hay phải thoát ra vào lại?

## Các lỗi / điểm khó khác gặp trong lượt chơi

| Lúc nào (chặng mấy) | Hiện tượng | Có lặp lại được không? |
|---|---|---|
| | | |
| | | |
| | | |

## Sau lượt chơi này mới trả lời được

- Tổng thời gian thật là bao nhiêu → còn thiếu khoảng ____ phút mới đủ 3–4 giờ.
- Nội dung thiếu nằm ở đâu: kéo dài tuyến quần đảo / tàu hàng / hang,
  hay thêm 1–2 nhiệm vụ phụ săn + chế tạo (đừng chèn khóa thời gian để ép đủ giờ).
- Chỗ nào người chơi bí lâu nhất → đó là chỗ cần sửa hướng dẫn / quest trước tiên.

## Nguồn

- `~/workspace/VucXanhCraft-playtest/VucXanh/README.md` — mốc 2–3 giờ là mục tiêu
  thiết kế, "Chưa đo bằng một lượt chơi trọn tuyến trên bản quần đảo".
- `~/workspace/VucXanhCraft-playtest/HANDOFF.md` — còn cần chơi tay trọn tuyến
  để đo thời gian, nhịp chèo bè, độ khó áp sát hươu/mực, cân bằng phiên 1–2 giờ.
- `VucXanh/scripts/core/quest_model.gd` — 5 chặng quest chính.
