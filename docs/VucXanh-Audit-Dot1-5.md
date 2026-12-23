# Vực Xanh — Audit tĩnh + Kế hoạch Đợt 1 (30 phút đầu)

> Ngày: 2026-12-08. Worktree: `~/workspace/VucXanhCraft-playtest`, HEAD `b0f52c1`, nhánh `feat/vucxanh-visual-playtest`.
> Nhánh fix: `fix/batch1-30phut-dau`, commit `30fb768` (chỉ local, CHƯA push, CHƯA merge).
> Đây là audit tĩnh bằng cách đọc code và tài liệu. **Chưa chạy Godot, chưa chơi tay, chưa đo thời gian thật.** VM này không có Godot, chỉ có Node v24. Mọi con số thời gian dưới đây là tính từ hằng số trong code, không phải đo khi chơi.

## 1. Nhận định tổng quan

**Điểm mạnh.** Vòng chơi rõ và đã đủ khung: chuẩn bị ở căn cứ → lặn lấy đồ → canh khí và đường về → chế tạo/xây → mở mục tiêu tiếp theo. Tuyến quest chính có 5 chặng trong `VucXanh/scripts/core/quest_model.gd`, mục tiêu hiện tại luôn hiển thị kèm hướng và khoảng cách, và mỗi chặng đều có gợi ý vật liệu còn thiếu. Tài nguyên mở đầu được đặt rất gần điểm spawn (gỗ trôi, đá, sợi dừa cách vài mét), nên chặng dựng trại khả thi mà không cần công cụ. Hệ save v2 cẩn thận: ghi qua file tạm, có bản sao lưu `.bak`, không ghi đè save hỏng, test save cách ly khỏi save thật (`VucXanh/scripts/core/save_manager.gd`).

**Điểm yếu lớn nhất.** Chưa có lượt chơi liền mạch nào được đo. Test tự động ghi 234/234 ca là test theo kịch bản bố trí sẵn, không phải một lượt chơi từ bãi tới tháp. Mốc 2–3 giờ trong README là mục tiêu thiết kế, chưa đo; mục tiêu campaign 3–4 giờ của Nam vì vậy vẫn chưa có bằng chứng. Lỗi camera lúc mới chơi có nguyên nhân rõ hơn sau lần soi này (mục 3), và 30 phút đầu quá tải phím: người mới phải nhớ WASD, E, Tab, B, J, M, 1–0, F, Q, H, G, K, N, R, T, X, V, F5 trong khi toast 4 giây đầu không nhắc cả cách di chuyển.

**Kết luận audit.** Không cần thêm hệ thống mới. Cần đo Đợt 1 trước, sửa lỗi camera và hướng dẫn đầu game, rồi mới quyết định thêm nội dung ở đâu để chạm 3–4 giờ.

## 2. Bảng audit

### 2.1 Gameplay

| Hạng mục | Đánh giá | Bằng chứng trong code |
|---|---|---|
| Tuyến quest chính | Tốt, 5 chặng rõ, có gợi ý thiếu đồ | `quest_model.gd:14-95`: dựng trại → xuồng cứu hộ → bàn chế tạo + trạm bơm + máy cắt → cắt tàu đắm lấy lõi → sửa tháp |
| Tuyến mở rộng | Có trong code/README nhưng ngoài quest chính, người chơi có thể không biết phải đi | Đảo Đông Bắc, đảo Đá Nam, tàu hàng, hang ngầm chỉ xuất hiện qua hải đồ/nhật ký trong `inventory_craft_panel.gd:346-351` |
| Dựng trại mở đầu | Khả thi, tài nguyên gần spawn | Nền cần 3 gỗ trôi + 1 đá — đúng bằng 2 vật phẩm starter ở `island_reef_world.gd` (starter_wood 3, starter_stone 1); tổng dựng trại cần 10 gỗ trôi, 4 đá, 2 sợi dừa, bãi biển có 17 gỗ, 9 đá, 14 sợi |
| Lặn đầu (xuồng cứu hộ, sâu ~4,4 m) | Khả thi nhưng ngân sách khí chặt nếu lóng ngóng | Bình 120 giây + nín thở 28 giây = 148 giây; ở sâu 4 m tốc độ tiêu hao 1,18 giây/giây → khoảng 125 giây dưới nước, bơi nhanh ×1,3 còn khoảng 96 giây (`survival_model.gd`, `game_config.gd`) |
| Đói/khát | Khớp tài liệu thiết kế, không chết tức thì | Đói 88 → 0 sau khoảng 46 phút (0,032/giây), khát 84 → 0 sau khoảng 29 phút (0,048/giây); hết đói/khát mới trừ máu từ từ 1,4–1,8/giây |
| Thể lực | Chạy nhanh chỉ được khoảng 5,5 giây rồi phải hồi | Trừ 18/giây, hồi 26/giây, ngưỡng hồi lại 25 (`game_config.gd`) |
| Săn bắt | Hươu khó đuổi kịp khi đi bộ; lợn rừng nguy hiểm ở gần | Hươu chạy trốn 2,7 × 2,3 = 6,2 m/giây, nhanh hơn đi bộ 5,5 m/giây, chỉ đuổi kịp khi chạy nhanh 8,0 m/giây; lợn lao tới 2,0 × 2,4 = 4,8 m/giây, gây 11 sát thương (`wildlife_animal.gd`) |
| Bè | Nhanh, 450 m chỉ khoảng 46 giây đi thẳng | Tốc độ tối đa 9,7 m/giây (`expedition_world.gd:433`) — nhịp bè có thể không phải vấn đề, cần đo khúc cua và cập bờ thay vì đo đường thẳng |
| Chế tạo | Nhiều hơn tài liệu ghi | Code có 27 công thức (`game_config.gd`, đếm từ `RECIPES`), HANDOFF.md ghi 19 — tài liệu cũ, không phải lỗi game |
| Bản đồ | Thế giới 1.050 × 1.050 m, không phải 450 × 450 m như một đoạn HANDOFF cũ ghi | `WORLD_EDGE = 525.0` (`game_config.gd`); README đã ghi đúng 1.050 m |

### 2.2 UI

| Hạng mục | Đánh giá | Bằng chứng |
|---|---|---|
| Mục tiêu + la bàn | Tốt | HUD luôn hiện mục tiêu, tên đích, hướng và khoảng cách (`compact_hud.gd:272-279`) |
| Toast mở đầu | Yếu, đã sửa một phần ở Đợt 1 | Trước đây chỉ ghi "[E] Tương tác · [Tab] Túi đồ · [B] Xây dựng" trong 4 giây, không nhắc cách di chuyển (xem mục 5) |
| Nhật ký / điều khiển | Đúng nhưng giấu sau phím J | `inventory_craft_panel.gd:353-372` liệt kê đúng WASD, E, Tab, B, M, G, K, N, F5 — người mới không biết bấm J thì không thấy |
| Tầm tương tác | Dễ hiểu lầm khoảng cách | Ray ngắm dài 4,4 m nhưng nhặt đồ chỉ trong 2,25 m (`first_person_diver.gd:26-27,1169`); có thể thấy gợi ý mà bấm E không nhặt được cho tới khi bước lại gần |
| Chế độ xây | Phức tạp: chuột nhìn, cuộn chọn mẫu, R xoay, T hiện con trỏ, chuột phải kéo để nhìn | Đã có hướng dẫn trong README; cần đo xem người mới đặt được nền trong bao lâu ở kịch bản 1 |
| Tạm dừng / lưu | Tốt | Mở túi hoặc trạm thì mô phỏng dừng; lưu F5, autosave 90 giây; tải dưới nước/bè thì dừng lại chờ người chơi sẵn sàng (`main.gd:101-113`) |

### 2.3 Art (mỹ thuật)

| Hạng mục | Đánh giá |
|---|---|
| Phong cách | Low-poly mềm, bảng màu cát kem / teal / xanh đá đúng tài liệu thiết kế; cây cọ, san hô, tảo bẹ, mây, vỏ tàu được dựng bằng mesh thủ công trong `gouache_meshes.gd` (tán cọ, san hô quạt, tảo bẹ đung đưa, vỏ tàu đắm) |
| Điểm cần đo bằng mắt khi chơi tay | Bãi biển lúc spawn có thấy rõ cầu tàu và xuồng cứu hộ không; dưới nước 4 m có đủ sáng để thấy mô-đun cắt không; san hô/tảo bẹ có che lối bơi ở rạn không. Audit tĩnh không kết luận được — ghi vào phiếu đo Đợt 1 |
| Chưa soi | Từng asset cụ thể, hiệu năng khung hình trên máy thật (test cửa sổ cũ đo trên GTX 1050 Ti, không phải máy Nam hiện tại) |

### 2.4 Flora / Fauna (thực vật / động vật)

| Hạng mục | Đánh giá |
|---|---|
| Thực vật | Cọ (cho dừa, sợi dừa), bụi cọ, cụm lá, hoa dâm bụt, san hô, tảo bẹ, cỏ trên đồi. Dừa vừa là thức ăn (+14 đói) vừa là nước uống (+24 khát). Cây không chỉ để trang trí mà là nguồn tài nguyên mở đầu |
| Động vật, 3 cấp | Cấp 1: lợn rừng (đảo chính, lao tới khi áp sát), mực ống (rạn ngoài, sâu 7–22 m). Cấp 2: hươu (tránh người, đảo Bụi Sim và đảo Đông Bắc), bạch tuộc (đáy, sâu 15–41 m). Cấp 3: cá mập rạn (luồng sâu 12–36 m, cảnh báo trước khi lao, dụ bằng cá tươi [Q]) |
| Điểm cần đo | Độ khó áp sát hươu/mực bằng tay không và bằng lao (tầm lao 3,7 m, tầm vồ cá 1,95 m); lợn rừng có tấn công quá sớm khi người chơi mới chỉ đi nhặt gỗ không; cá có đủ gần bờ để làm thức ăn đầu game không |

### 2.5 Mâu thuẫn tài liệu — code (đã đối chiếu, không phải lỗi game)

- Công thức chế tạo: code 27, HANDOFF.md ghi 19 (tài liệu cũ từ 03/12, chưa cập nhật).
- Kích thước thế giới: code 1.050 × 1.050 m, một đoạn HANDOFF cũ ghi 450 × 450 m (README đã ghi đúng).
- Gợi ý "Dừa [3/4]" trong `quest_model.gd:78`: đã kiểm tra, **không sai** — dừa nằm trong cả hai danh sách ăn nhanh [3] và uống nhanh [4] (`first_person_diver.gd:911-920`), nên không sửa.
- Link chơi: README của bản playtest vẫn dẫn tên repo cũ `Game-Promts` (404 sau khi đổi tên repo). Link đúng theo tên repo hiện tại là `https://anthonynguyen93.github.io/VucXanhCraft/`.

## 3. Lỗi camera ngửa lên trời — chẩn đoán sau khi soi lại code

Hiện tượng: sau khi bấm "Chơi mới", có lúc camera ngửa hẳn lên trời, chỉ thấy cành dừa, la bàn khoảng Bắc 003°, di chuyển và mở túi vẫn hoạt động. Không phải lỗi góc spawn: `main.gd:76-77` reset `pitch = 0.0`, `island_reef_world.gd:61-65` chỉ đặt yaw −72°, không đặt pitch.

Ba cơ chế gây ra, theo thứ tự khả năng cao → thấp:

1. **Phím mũi tên lên là ngửa camera, không phải đi tới (khả năng cao nhất).** `first_person_diver.gd:124-127` gán phím lên/xuống/trái/phải cho hành động nhìn; `_physics_process` (dòng 1008-1011) xoay camera bằng phím mũi tên với tốc độ 830 × delta mỗi khung hình mỗi khi chuột chưa bị khóa — giữ phím lên chưa tới 1 giây là chạm mức kẹp ±82°. Người mới quen dùng phím mũi tên để đi sẽ ngửa camera lên trời ngay. Đây cũng là lý do lỗi chỉ xảy ra "có lúc".
2. **Chuột xoay camera ngay cả khi chưa khóa pointer.** `_input` (dòng 284-286): chuột được tính là "đang nhìn" khi đã khóa, đang kéo, **hoặc** khi đang chờ khóa lại (`_recover_capture_on_click`). `start_new_game()` gọi `set_paused(false)` → `_sync_mouse_mode()` đặt cờ chờ khóa lại và xin khóa pointer; trong khoảng chờ trình duyệt cấp khóa, mọi chuyển động chuột sau cú bấm "Chơi mới" đều xoay camera.
3. **Chuột nhảy vị trí sau cú bấm nút.** Cú bấm vào nút "Chơi mới" đặt con trỏ ở giữa màn hình; chuyển động chuột đầu tiên sau đó có độ lệch tương đối lớn. Đây là hệ quả của cơ chế 2, không phải nguyên nhân riêng.

**Fix đề xuất cho máy Nam (CHƯA áp dụng, cần Godot để kiểm chứng):** trong `first_person_diver.gd`, chỉ xoay camera bằng chuột khi thật sự đã khóa pointer hoặc đang kéo chuột phải; và bỏ qua input nhìn (chuột + phím mũi tên) trong khoảng 0,5–1 giây đầu sau khi `start_new_game()` chạy xong. Cách kiểm chứng: bấm "Chơi mới" rồi ngay lập tức di chuột mạnh và giữ phím mũi tên lên 1 giây — camera phải giữ nguyên hướng nhìn về phía bãi biển/cầu tàu; sau đó chuột khóa lại và nhìn bình thường; chế độ dự phòng khi iframe chặn khóa chuột (kéo chuột phải, phím mũi tên) vẫn phải hoạt động.

## 4. Đợt 1 — 3 kịch bản, tổng 30 phút

Chơi trên máy Windows của Nam, Godot 4.7.2, mở bằng file chạy `CHOI_VUC_XANH.bat` trong thư mục `VucXanh` hoặc chạy Godot với đường dẫn dự án đó. Chơi mới hoàn toàn, không dùng save cũ. Bấm giờ từng chặng bằng đồng hồ ngoài game. Ghi theo phiếu đo ở mục 4.4.

### Kịch bản 1 — Tỉnh dậy, dựng trại (dự kiến 10 phút)

- **Mục tiêu:** Nhặt đủ đồ và dựng nền + rương + bếp lửa; uống nước ở suối Tây Bắc.
- **Bước:** (1) Đọc toast và mục tiêu đầu game. (2) Nhặt gỗ trôi, đá cuội, sợi dừa quanh bãi (vật phẩm starter ở ngay gần điểm spawn). (3) Bấm B, chọn nền, đặt nền; rồi rương, rồi bếp lửa. (4) Đi bộ tới suối Tây Bắc, bấm E uống. (5) Ăn một quả dừa bằng phím 4 nếu khát.
- **Tiêu chí PASS:** Dựng đủ 3 món trong 10 phút; không kẹt di chuyển hay kẹt khi đặt công trình; không lỗi camera; biết bước tiếp theo mà không cần tra tài liệu.
- **FAIL nếu:** Quá 10 phút vẫn chưa dựng đủ; phải tra README mới biết phím; camera ngửa lên trời; đặt nền thất bại quá 3 lần mà không hiểu lý do.
- **Dữ liệu ghi:** Giờ từng bước (nhặt xong lúc mấy phút, đặt nền lúc mấy phút, uống nước lúc mấy phút); đói/khát lúc bắt đầu và lúc xong; số lần bí (không biết làm gì tiếp quá 30 giây); lỗi camera có/không và lúc nào.

### Kịch bản 2 — Lặn đầu tới xuồng cứu hộ (dự kiến 10 phút)

- **Mục tiêu:** Từ cầu tàu lặn tới xuồng cứu hộ ở sâu khoảng 4 m, lấy mô-đun cắt, đồng và cao su, quay về bờ.
- **Bước:** (1) Đi ra cầu tàu theo chỉ dẫn mục tiêu. (2) Lặn xuống (Ctrl/C), bơi tới xuồng. (3) Nhặt mô-đun cắt, đồng, cao su bằng E. (4) Quay về mặt nước và lên bờ.
- **Tiêu chí PASS:** Lấy đủ 3 loại đồ trong 10 phút; quay về với khí còn trên 30 phần trăm (khoảng 44 giây trở lên); không chết đuối, không lạc đường về.
- **FAIL nếu:** Hết khí phải ngoi lên tay không quá 2 lần; khí về dưới 10 phần trăm; không tìm thấy xuồng trong 5 phút; không biết đường lên bờ.
- **Dữ liệu ghi:** Khí lúc xuống nước, lúc tới xuồng, lúc về tới bờ; thời gian lặn; số lần ngoi lên giữa chừng; có thấy rõ xuồng và đồ dưới nước không; có dùng bơi nhanh không và khí tụt nhanh cỡ nào.

### Kịch bản 3 — Bàn chế tạo, trạm bơm, săn và ngủ (dự kiến 10 phút)

- **Mục tiêu:** Dựng bàn chế tạo + trạm bơm khí tay; chế rìu đá hoặc cuốc đá trong túi; thử săn/nướng và ngủ qua đêm.
- **Bước:** (1) Dựng bàn chế tạo (cần đồng từ kịch bản 2) và trạm bơm (cần cao su). (2) Mở túi, chế rìu đá hoặc cuốc đá. (3) Dùng rìu/cuốc thử chặt bụi cọ hoặc đập đá. (4) Nướng cá hoặc thịt ở bếp lửa nếu có; ngủ bằng phím N dưới mái khi trời tối (nếu tới đêm trong lúc chơi).
- **Tiêu chí PASS:** Dựng đủ 2 trạm trong 10 phút; chế được 1 công cụ; hiểu công cụ dùng để làm gì; lưu game được bằng F5.
- **FAIL nếu:** Không đủ đồng/cao su vì kịch bản 2 thiếu đồ (ghi rõ thiếu món nào); không tìm thấy công thức trong túi/bàn; nướng thịt không được mà không hiểu lý do.
- **Dữ liệu ghi:** Đồng/cao su còn lại sau khi dựng; thời gian chế xong công cụ; đói/khát sau khi ăn; có thử săn lợn hoặc vồ cá không và kết quả; giờ trong game lúc kết thúc.

### 4.4 Phiếu đo chung cho cả Đợt 1 (ghi khi chơi tay)

- Thời gian từng chặng, khí còn lại sau mỗi lần lặn, đói/khát/máu lúc bắt đầu và lúc kết thúc mỗi kịch bản.
- Số lần bí (đứng yên quá 30 giây không biết làm gì), số lần kẹt (va chạm, đặt đồ thất bại, bơi mắc).
- Lỗi camera: có/không, xảy ra ngay sau khi bấm "Chơi mới" hay sau khi di chuột/bấm phím mũi tên đầu tiên, và có tự hết không.
- Câu hỏi người chơi tự đặt ra trong lúc chơi (ghi nguyên văn càng tốt) — đó là danh sách hướng dẫn còn thiếu.

## 5. Fix đã làm trong Đợt 1 (nhánh `fix/batch1-30phut-dau`, commit `30fb768`)

Chỉ sửa 2 chuỗi văn bản, không đổi logic, không đổi số cân bằng. Chưa kiểm chứng bằng Godot trên VM (không có Godot); cần Nam chạy thử trên máy Windows.

| File, dòng | Đổi gì | Vì sao |
|---|---|---|
| `VucXanh/scripts/main.gd:84` | Toast lúc "Chơi mới" thêm "Đi bằng WASD, phím mũi tên chỉ xoay camera", thời gian hiện tăng 4,0 → 6,0 giây | Toast cũ không nhắc cách di chuyển; phím mũi tên lên là ngửa camera (mục 3). Đây là hướng dẫn duy nhất người chơi thấy trong 4–6 giây đầu |
| `VucXanh/scripts/ui/inventory_craft_panel.gd:365` | Dòng "Điều khiển" trong nhật ký thêm "Phím mũi tên chỉ xoay camera, không dùng để đi" | Nhật ký đã ghi đúng WASD nhưng không nhắc phím mũi tên; người chơi tra cứu ở đây sẽ thấy cảnh báo |

Lưu ý kỹ thuật khi sửa: `main.gd` dùng xuống dòng CRLF; lần sửa đầu bằng công cụ ghi text đã đổi toàn bộ file sang LF nên đã hoàn lại và sửa lại bằng thay thế nhị phân giữ nguyên CRLF — diff cuối chỉ còn 2 dòng đổi. Commit cha: `b0f52c1`. Không push lên GitHub trong lượt này.

## 6. Fix chờ máy Nam (chưa làm, cần Godot để kiểm chứng)

1. **Lỗi camera (ưu tiên cao nhất):** áp dụng fix ở mục 3 — chỉ xoay bằng chuột khi đã khóa pointer, bỏ qua input nhìn trong 0,5–1 giây đầu sau "Chơi mới". Kiểm chứng bằng bước tái hiện ở mục 3, cả trên desktop và trên web (iframe chặn khóa chuột vẫn phải nhìn được bằng kéo chuột phải/phím mũi tên).
2. **Tầm nhặt so với tầm ngắm:** xác nhận bằng chơi tay xem gợi ý E có hiện từ xa 4,4 m trong khi phải lại gần 2,25 m mới nhặt được không; nếu có thì rút ngắn tầm hiện gợi ý hoặc tăng tầm nhặt cho vật phẩm nhẹ.
3. **Độ khó hươu/mực:** đo ở kịch bản 3 và Đợt 2; nếu hươu không bao giờ đuổi kịp khi đi bộ thì cân nhắc giảm tốc độ chạy trốn hoặc tăng tầm lao.
4. **Link chơi trong README bản playtest:** đổi link tên repo cũ sang `https://anthonynguyen93.github.io/VucXanhCraft/` khi xuất bản web tiếp theo (không sửa trong lượt này vì liên quan tới quy trình xuất bản Pages, không phải code game).
5. **Mọi cân bằng O2/đói/khát/thể lực:** giữ nguyên cho tới khi có số đo thật từ Đợt 1–2; số trong code hiện khớp tài liệu thiết kế nên không có cơ sở để đổi trước khi đo.

## 7. Phác thảo Đợt 2–5 (sau khi Đợt 1 xong, mỗi đợt 30 phút chơi + audit + sửa)

- **Đợt 2 (30–60 phút):** Tàu đắm ven bờ + đóng bè. Kịch bản: tìm thạch anh quanh vòm đá, chế máy cắt cầm tay, cắt cửa khoang lấy hải đồ; chế bè, chèo thử ra rạn ngoài và về. Đo: thời gian tìm thạch anh, khí khi cắt cửa (giữ 2,2 giây), nhịp chèo và cập bờ.
- **Đợt 3 (60–90 phút):** Hai đảo lớn. Kịch bản: chèo bè sang đảo Đông Bắc đọc nhật ký khảo sát, lấy gỗ cứng/sắt; sang đảo Đá Nam lấy bản vẽ đài quan trắc, chế chân vịt/bình lớn/balo. Đo: thời gian di chuyển giữa các đảo, có lạc không, ba lô có đủ chỗ không.
- **Đợt 4 (90–120 phút):** Tàu hàng + hang ngầm. Kịch bản: chế máy cắt nhiệt, cắt cửa tàu hàng lấy pin/linh kiện/bản vẽ chịu áp suất; chế đồ chịu áp suất, xuống hang dưới 42 m lấy lõi tín hiệu ở nhánh phải. Đo: khí và sát thương áp suất, có đủ phao/đèn không, có lạc trong hang không.
- **Đợt 5 (120–180 phút):** Sửa tháp + đo tổng. Kịch bản: mang lõi về sửa tháp tín hiệu trên đồi phía Tây, xem màn hoàn thành, chơi tự do. Đo: tổng thời gian trọn tuyến, chặng nào dài nhất, chặng nào bí nhất. Sau đợt này mới quyết định thêm nội dung ở đâu để chạm 3–4 giờ (dự kiến kéo dài tuyến tàu hàng/hang hoặc thêm 1–2 nhiệm vụ phụ săn + chế tạo), tuyệt đối không chèn khóa thời gian để ép đủ giờ.

## 8. Giới hạn và những gì KHÔNG hứa

- Chưa chạy Godot, chưa chơi tay, chưa đo thời gian thật — mọi thời gian trong báo cáo này là dự kiến hoặc tính từ hằng số code.
- Chưa audit xong toàn bộ gameplay/UI/art/động-thực vật: mới soi tuyến quest, sinh tồn, save, camera, HUD, nhật ký, thực vật/động vật qua code; chưa soi từng asset, chưa đo hiệu năng, chưa chơi trọn tuyến.
- Campaign 3–4 giờ chưa xong: khung hiện tại là 2–3 giờ theo thiết kế, chưa đo; cần Đợt 1–5 đo xong mới biết thiếu bao nhiêu.
- Fix camera bằng code chưa áp dụng; 2 fix văn bản đã làm vẫn cần Nam chạy thử trên máy Windows mới coi là xong.

## 9. Trạng thái đẩy lên GitHub — cập nhật 2026-12-08 13:42 (đã đẩy xong, PR #1 đã mở)

> **Đã đẩy xong.** Nam nói "đẩy lại đi" lúc 13:42, thẻ duyệt được bấm kịp, push-files thành công commit snapshot `855a7cf80951b6aff225e8fbf026cd81f7f64935`. Đã xác minh trên GitHub: cả 4 file đổi có blob SHA khớp hệt local HEAD `693d6b4`. PR #1 đã mở, **chưa merge**.

| Hạng mục | Trạng thái |
|---|---|
| Commit local mới | `693d6b4` trên nhánh `fix/batch1-30phut-dau` (cha `30fb768`, gốc `b0f52c1`), worktree `~/workspace/VucXanhCraft-playtest`, cây làm việc sạch |
| Nhánh trên GitHub | https://github.com/AnthonyNguyen93/VucXanhCraft/tree/fix/batch1-30phut-dau — commit snapshot `855a7cf8` |
| Đẩy file (push-files, 4 file đổi) | **Xong 13:42** — manifest 4 file (cả `inventory_craft_panel.gd` ở commit `30fb768`, lần trước ghi nhầm 3 file). Sync record: `~/workspace/VucXanhCraft-playtest.muse-github-snapshot-sync.json` |
| Đẩy bằng git thường | Không được — remote https không có thông tin đăng nhập trên VM này. Đừng đổi remote hay nhét token vào lệnh git |
| PR vào `feat/vucxanh-visual-playtest` | **PR #1: https://github.com/AnthonyNguyen93/VucXanhCraft/pull/1 — đã mở, chưa merge** |

**Lưu ý về lịch sử commit:** nhánh trên GitHub là commit gốc `b0f52c1` + 1 commit snapshot chứa toàn bộ nội dung 4 file đã sửa (cả 2 commit local `30fb768` và `693d6b4` gộp lại). Nội dung file trên GitHub giống hệt local `693d6b4`, nhưng 2 commit local không hiện riêng lẻ trên nhánh remote. Lần làm việc sau nên lấy trạng thái nhánh remote làm chuẩn, tránh đẩy chồng lên.

**File đổi trong commit `693d6b4` (đã kiểm tra diff, chỉ đúng dòng cần đổi, không vỡ CRLF):**
- `VucXanh/scripts/player/first_person_diver.gd` — camera: chuột chỉ xoay khi thật sự đã khóa pointer hoặc đang kéo chuột phải; cửa sổ ân hạn 750 ms sau "Chơi mới" bỏ qua input nhìn (chuột + phím mũi tên); gợi ý khai thác chỉ hiện `[Click]` trong 3,0 m.
- `VucXanh/scripts/main.gd` — `start_new_game()` gọi `diver.arm_look_grace()` ngay sau khi reset pitch về 0.
- `VucXanh/README.md` — 2 link `Game-Promts` đổi sang `VucXanhCraft`.

**Những gì vẫn chưa làm được vì thiếu Godot:** chưa chạy test Godot nào (suite 234 ca), chưa build/export web, chưa chơi tay kiểm chứng fix camera và gợi ý khai thác. Mọi số cân bằng (O2, đói/khát, thể lực, tốc độ hươu/bè) giữ nguyên như đã hứa.

### 9.1 Bài test camera 2 phút cho Nam trên Windows (làm sau khi bước đẩy xong và đã pull nhánh fix)

Mở game bằng `CHOI_VUC_XANH.bat` trong thư mục `VucXanh` (Godot 4.7.2), bấm "Chơi mới" rồi làm từng test, ghi lại kết quả:

1. **Không chạm gì 3 giây sau khi bấm "Chơi mới".** Tay rời chuột và bàn phím. Camera phải giữ ngang, nhìn về bãi biển/cầu tàu. Nếu tự ngửa lên thì ghi rõ — đó không phải lỗi input sau khi vào game.
2. **Bấm "Chơi mới", rồi di chuột thẳng lên trên, chậm, ngay lập tức.** Trong 0,75 giây đầu camera phải giữ nguyên (cửa sổ ân hạn); sau đó chuột khóa lại thì nhìn bình thường. Nếu camera vẫn ngửa theo tay trong 0,75 giây đầu thì fix chưa có tác dụng.
3. **Bấm "Chơi mới", giữ phím mũi tên lên khoảng 1 giây, không chạm chuột.** Trong 0,75 giây đầu camera phải giữ nguyên; sau đó phím mũi tên xoay được như chế độ dự phòng. Nếu camera ngửa nhanh ngay từ đầu thì fix chưa có tác dụng.
4. **Sau khi khóa chuột, bấm Esc để nhả chuột, rồi giữ chuột phải và kéo.** Camera phải xoay được bằng kéo chuột phải (chế độ dự phòng khi iframe/trình duyệt chặn khóa chuột vẫn phải hoạt động).
5. **Kiểm tra gợi ý khai thác:** đi tới một bụi cọ hoặc mạch đá, đứng cách xa khoảng 4 m và ngắm vào — gợi ý phải là "Lại gần hơn để khai thác", không phải "[Click] Khai thác". Bước lại gần trong 3 m thì gợi ý đổi thành "[Click] Khai thác" và chặt được.

Nếu cả 5 test đều đạt thì Đợt 1 coi như xong phần camera; sau đó chơi tiếp 3 kịch bản Đợt 1 ở mục 4 và ghi phiếu đo.

## 10. Đợt 2 — Tàu đắm ven bờ + đóng bè (30–60 phút chơi) — cập nhật 2026-12-09

> Chơi tay trên máy Windows của Nam, Godot 4.7.2, tiếp tục từ save cuối Đợt 1 (đã dựng trại, bàn chế tạo, trạm bơm). **Chưa chạy Godot, chưa chơi tay, chưa đo thời gian thật** — mọi số dưới đây tính từ hằng số code.

### 10.1 Audit tĩnh Đợt 2

| Hạng mục | Đánh giá | Bằng chứng trong code |
|---|---|---|
| Thạch anh | Có 2 nguồn, nhưng nguồn chính không có la bàn chỉ đường | Nhặt trên mặt đất quanh vòm đá (31,0 / 1,5): 2 điểm × 2 viên, không cần cuốc (`island_reef_world.gd:1007-1008`); mạch thạch anh ở rạn ngoài (74–95, 31) cần cuốc, mỗi mạch 3 viên. Mục tiêu `craft_cutter` trong `quest_model.gd:66-70` trước đây chỉ có text, không có `destination` nên la bàn không chỉ được |
| Máy cắt | Công thức khả thi với đồ Đợt 1, nhưng gợi ý không nhắc đồng | Cần mô-đun cắt 1 + đồng 2 + thạch anh 1. Đồng ở xuồng cứu hộ có 6, bàn chế tạo tốn 2 → còn 4, đủ chế máy cắt. Nhưng nếu đã chế dao/đèn thì có thể thiếu, mà gợi ý cũ không bao giờ nhắc đồng — chỉ nhắc thạch anh hoặc câu chung chung |
| Khí khi cắt cửa tàu đắm | Đủ nếu nạp đầy bình, chật nếu lơ là | Tàu ở sâu 7,4 m, tốc độ hao khí 1,333 giây/giây → bình đầy 120 giây + nín thở 28 giây ≈ 111 giây dưới nước. Bơi từ cầu tàu ra tàu ~38 m mất ~7 giây (bơi thường 5,6 m/giây, bơi nhanh 7,8 m/giây). Cắt + lấy đồ + quay về tốn chừng 30–45 giây — thoải mái nếu bình đầy, rủi ro nếu xuống nước khi bình còn một nửa |
| Cột bọt khí | Có sẵn giữa đường nhưng gần như giấu kín | Ở (36,2 / −1,4), cách tàu ~11 m, nạp +24 giây khí, hồi sau 32 giây — nhưng chỉ nạp khi đứng trong 0,88 m ngang và 0,25–2,5 m phía trên, và **không có mốc/mũi tên nào chỉ tới nó** (chỉ có bọt nước + toast khi đã dùng). Người chơi chưa từng dùng sẽ không biết nó ở đó |
| Cắt cửa khoang | Cơ chế rõ nhưng dễ thất bại vì thói quen bấm thay vì giữ | Giữ [E] hoặc chuột trái liên tục 2,2 giây, máy cắt phải ở ô [5]; nhả ra mất 0,9 giây tiến độ/giây (nhả 1 giây mất ~41%), đổi mục tiêu ngắm thì tiến độ về 0 (`locked_hatch.gd:7`, `first_person_diver.gd:1844-1875`). Gợi ý trên cửa đã ghi đúng "Giữ [E] hoặc chuột trái" |
| Trong khoang tàu | Đồ rõ, khóa bè giấu sau 2 món | Hộp vật tư: 3 sắt + 2 cao su + 1 pin; hải đồ thuyền trưởng mở 2 điểm trên bản đồ. Cả hai đều có mốc [E] trong khoang (`expedition_world.gd:642-644`), nhưng chỉ tương tác được sau khi đã cắt cửa |
| Khóa đóng bè | Chặn đúng chỗ, nhưng chỉ hiện khi thử chế | Chế bè bị khóa cho tới khi đã đọc hải đồ + lấy hộp vật tư (`first_person_diver.gd:1484-1485`). Người chơi không mở công thức bè sẽ không biết mình còn thiếu gì |
| Gỗ làm bè | **Điểm dễ bí nhất Đợt 2** | Bè cần gỗ trôi 5 + sợi dừa 3 + cao su 1. Bãi biển chỉ có 17 gỗ trôi và Đợt 1 đã dùng hết 17 cho trại + bàn + trạm bơm. Gỗ còn lại phải chặt "Thân gỗ dạt" ở rừng phía Tây (8 thân × 3 gỗ, cần Rìu [7]) — phía đối diện với vòm đá/tàu đắm, và **không một gợi ý nào trong game chỉ tới đó**. Ai chưa chế Rìu đá ở Đợt 1 thì còn phải quay lại chế rìu trước |
| Lái bè | Điều khiển có hướng dẫn khi lên bè | W tiến 9,7 m/giây, S lùi 3,4 m/giây, A/D lái 1,4 rad/giây; toast khi lên bè ghi đủ phím. Bè không vào được nước nông hơn −0,30 m (tự trượt dọc bờ), rời bè ở ngoài khơi thì rơi xuống nước, kéo bè về bằng cọc neo chỉ khi bè cách bến hơn 18 m |

**Điểm tốt đã có sẵn, không cần sửa:** mục tiêu viễn chinh (`_expedition_objective`) chỉ đúng từng bước sau khi cắt cửa (vào khoang lấy vật tư/hải đồ, rồi đóng bè ở cầu tàu); văn bản `claim_core` trong `quest_model.gd` ghi sai cho tuyến mới ("thu hồi Lõi tín hiệu" trong tàu ven bờ — lõi thật ở hang ngầm) nhưng HUD đã ghi đè bằng mục tiêu viễn chinh nên người chơi không thấy câu sai đó. Sửa thẳng câu đó sẽ làm hỏng tuyến cũ (ở đó lõi đúng là trong tàu), nên để nguyên, ghi vào mục chờ.

### 10.2 Đợt 2 — 3 kịch bản, tổng 30 phút

#### Kịch bản 4 — Tìm thạch anh, chế Máy cắt cầm tay (dự kiến 10 phút)
- **Mục tiêu:** Tới vòm đá, nhặt đủ thạch anh, về bàn chế tạo ghép Máy cắt cầm tay.
- **Bước:** (1) Đọc mục tiêu — la bàn phải chỉ về Vòm đá. (2) Đi bộ/bơi tới vòm đá (31,0 / 1,5), nhặt thạch anh trên mặt đất bằng [E]. (3) Về bàn chế tạo, ghép máy cắt (mô-đun 1 + đồng 2 + thạch anh 1).
- **Tiêu chí PASS:** Chế xong máy cắt trong 10 phút; hiểu thạch anh là đồ nhặt, không cần cuốc; nếu thiếu đồng thì gợi ý nói rõ thiếu mấy và lấy ở đâu.
- **FAIL nếu:** Quá 10 phút chưa tìm thấy vòm đá/thạch anh; cố khai thác thạch anh bằng cuốc; thiếu đồng mà không biết lấy ở đâu.
- **Dữ liệu ghi:** Giờ tới vòm đá, giờ chế xong máy cắt; đồng/thạch anh còn lại sau khi chế; số lần bí.

#### Kịch bản 5 — Cắt cửa tàu đắm, lấy hải đồ + hộp vật tư (dự kiến 10 phút)
- **Mục tiêu:** Nạp đầy bình, lặn ra tàu đắm ven bờ (46,8 / 2,0, sâu 7,4 m), giữ [E] cắt cửa khoang, vào trong lấy hộp vật tư và đọc hải đồ.
- **Bước:** (1) Nạp đầy bình ở trạm bơm. (2) Bơi từ cầu tàu ra tàu đắm theo la bàn. (3) Chọn Máy cắt [5], giữ [E] hoặc chuột trái liên tục tới khi cửa mở. (4) Bơi vào khoang, lấy hộp vật tư [E] và đọc hải đồ [E]. (5) Quay về bờ.
- **Tiêu chí PASS:** Cắt xong trong tối đa 2 lần giữ; lấy đủ cả 2 món trong 10 phút; về tới bờ với khí còn trên 30%.
- **FAIL nếu:** Bấm [E] từng cái thay vì giữ nên tiến độ cứ tụt về 0; khí về dưới 10%; không tìm thấy hộp/hải đồ trong khoang; chết đuối phải hồi sinh.
- **Dữ liệu ghi:** Khí lúc xuống nước, lúc tới tàu, lúc về bờ; số lần giữ cắt + mỗi lần giữ bao lâu; có dùng cột bọt khí không (có biết nó ở đó không); thời gian trong khoang.

#### Kịch bản 6 — Chặt gỗ, chế bè, chèo thử ra rạn ngoài và về (dự kiến 10 phút)
- **Mục tiêu:** Kiếm đủ 5 gỗ trôi, chế Bè buồm, lái từ cầu tàu ra Rạn Ngoài (95, 26) rồi quay về bến.
- **Bước:** (1) Đọc mục tiêu/công thức bè — phải biết gỗ lấy ở rừng phía Tây. (2) Tới rừng phía Tây, dùng Rìu [7] chặt Thân gỗ dạt tới đủ 5 gỗ trôi. (3) Về bàn chế tạo ghép bè (gỗ 5 + sợi dừa 3 + cao su 1). (4) Ra cầu tàu, [E] lên bè, lái W/S + A/D ra rạn ngoài, mở khoang [K], rồi lái về/chạy về bến (thử cọc neo nếu bè trôi xa).
- **Tiêu chí PASS:** Chế xong bè và chèo tới rạn rồi về trong 10 phút; không kẹt ở bờ nông; hiểu cách lên/xuống bè và kéo bè về.
- **FAIL nếu:** Không biết gỗ trôi còn ở đâu (tưởng bãi biển hết là hết); bè không chế được mà không hiểu vì sao (chưa lấy hải đồ/vật tư); bè mắc cạn/kẹt không tiến được; không biết cách rời tay lái.
- **Dữ liệu ghi:** Giờ chặt đủ gỗ, giờ chế xong bè, giờ chèo tới rạn, giờ về bến; số lần bè bị chặn ở nước nông; có dùng cọc neo không.

#### Phiếu đo chung Đợt 2
- Giờ từng chặng, khí còn lại sau mỗi lần lặn, đói/khát/máu lúc bắt đầu và kết thúc mỗi kịch bản.
- Số lần bí (đứng yên quá 30 giây không biết làm gì), số lần kẹt (va chạm, cắt không xong, bè mắc cạn).
- Lỗi camera Đợt 1 có tái phát không (sau khi bấm Chơi mới / Tiếp tục).
- Câu hỏi người chơi tự đặt ra trong lúc chơi (ghi nguyên văn).

### 10.3 Fix đã làm trong Đợt 2 (nhánh `fix/batch2-30-60phut`, commit local `2d160a6`)

Chỉ sửa text/hướng dẫn + 1 nhánh gợi ý thiếu đồ dùng đúng hàm đếm đã có sẵn, không đổi số cân bằng. Chưa kiểm chứng bằng Godot; cần Nam chạy thử trên máy Windows.

| File, dòng | Đổi gì | Vì sao |
|---|---|---|
| `VucXanh/scripts/core/quest_model.gd:66-72` | Mục tiêu chế máy cắt giờ có la bàn chỉ tới "Vòm đá" (31,0 / 1,5); gợi ý thêm "thạch anh nằm trên mặt đất, nhặt bằng [E], không cần cuốc"; nếu đủ thạch anh mà thiếu đồng thì báo rõ thiếu mấy viên và lấy ở đâu | Trước đây mục tiêu này không có đích đến nên la bàn không chỉ được; người chơi dễ tưởng thạch anh phải khai thác bằng cuốc, và thiếu đồng thì không biết |
| `VucXanh/scripts/player/first_person_diver.gd:1730` | Hướng dẫn cắt khoang thêm "Nạp đầy bình ở trạm bơm" trước khi lặn và "Cột bọt khí giữa đường ra tàu đắm nạp thêm khí" | Bình nửa vời là rủi ro chết đuối lớn nhất ở tàu sâu 7,4 m; cột bọt khí có sẵn nhưng không ai chỉ |
| `VucXanh/scripts/player/first_person_diver.gd:1735` | Mục tiêu đóng bè thêm "(cần 5 gỗ trôi — chặt Thân gỗ dạt ở rừng phía Tây bằng Rìu [7])" | Gỗ bãi biển đã hết từ Đợt 1; đây là điểm dễ bí nhất Đợt 2 |
| `VucXanh/scripts/data/game_config.gd:141` | Mô tả công thức Bè buồm thêm "Gỗ trôi: chặt Thân gỗ dạt ở rừng phía Tây bằng Rìu [7]" | Người chơi xem công thức ở bàn chế tạo cũng thấy nguồn gỗ, không chỉ lúc đọc mục tiêu |

Kiểm tra diff: chỉ 3 file, +8/−5 dòng, CRLF giữ nguyên ở 2 file `.gd` có CRLF.

### 10.4 Fix chờ máy Nam (chưa làm, cần Godot để kiểm chứng)
1. **Mốc cột bọt khí trên HUD:** thêm "Cột bọt khí" vào `_get_waypoints()` khi đang lặn gần tàu đắm — chạm tới logic hiển thị HUD nên không sửa bừa khi chưa chạy được Godot.
2. **Câu `claim_core` sai trong `quest_model.gd`:** chỉ sửa được đúng khi hàm biết đang ở tuyến mới hay tuyến cũ (hiện HUD đã ghi đè nên người chơi không thấy sai). Đừng sửa thẳng text khi chưa tách được 2 tuyến.
3. **Độ khó hươu/mực, mọi cân bằng O2/đói/khát/thể lực/tốc độ:** giữ nguyên tới khi có số đo thật Đợt 1–2.

### 10.5 Trạng thái đẩy lên GitHub — PR #2 đã mở, PR #1 vẫn mở

> **Đã đẩy xong 09/12.** Nhánh `fix/batch2-30-60phut` tạo từ đầu nhánh Đợt 1 trên GitHub (snapshot `855a7cf8`, đã xác minh 3 file gốc khớp blob local `693d6b4` trước khi đẩy). Push-files thành công commit snapshot `adc120cf7b1c5bf9daed036a3b189ebb0a47745c`; đã xác minh trên GitHub cả 3 file đổi có blob SHA khớp hệt local HEAD `2d160a6`. Sync record đã thêm entry mới, giữ entry Đợt 1.

| Hạng mục | Trạng thái |
|---|---|
| Commit local mới | `2d160a6` trên nhánh `fix/batch2-30-60phut` (cha `693d6b4`, gốc `b0f52c1`) |
| Nhánh trên GitHub | https://github.com/AnthonyNguyen93/VucXanhCraft/tree/fix/batch2-30-60phut — commit snapshot `adc120cf` |
| PR Đợt 2 | **PR #2: https://github.com/AnthonyNguyen93/VucXanhCraft/pull/2 — đã mở, chưa merge** |
| PR #1 (Đợt 1) | **Vẫn mở, chưa merge.** Nhánh Đợt 2 chứa cả fix Đợt 1 vì tạo từ nhánh Đợt 1 |

**Nam quyết sau:** (A) merge PR #1 trước, rồi PR #2 chỉ còn 3 file Đợt 2; hoặc (B) test gộp cả hai đợt trên nhánh Đợt 2 rồi merge luôn PR #2 (mang cả Đợt 1 + Đợt 2). Đừng merge cả hai PR song song mà không kiểm tra — nội dung file `first_person_diver.gd` chồng lên nhau.

## 11. Tự test trên VM — đã cài Godot và chạy test thật (09/12)

Nam yêu cầu tự test, đừng chờ máy Windows nữa. Lần này VM đã có Godot thật và đã chạy test headless, không còn chỉ đọc code.

### 11.1 Godot đã cài

- Nguồn: Godot GitHub releases chính thức, bản standard (không Mono): `Godot_v4.7.2-stable_linux.x86_64.zip`, SHA512 trong `SHA512-SUMS.txt` của release khớp (`OK`).
- Vị trí: `~/workspace/tools/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64`, phiên bản `4.7.2.stable.official.ed1daf0bf` (đúng bản README yêu cầu).
- RAM lúc test: VM 7,8 Gi, lúc đầu chỉ còn ~300 Mi trống, nhưng Godot headless chạy được, không OOM, không timeout. Import và từng suite đều chạy xong trong vài giây tới ~30 giây.
- Nhánh/commit đã test: `fix/batch2-30-60phut`, commit local `2d160a6` (chứa cả fix Đợt 1 `693d6b4` + fix Đợt 2). PR #1 (Đợt 1) theo thông tin lượt trước đã merge 09/12 13:13 (merge commit `858c78b6`); PR #2 vẫn mở, chưa merge. Lượt này KHÔNG merge, KHÔNG đẩy code mới lên GitHub.

### 11.2 Import

- `godot --headless --path VucXanh --import`: exit 0, log import 0 lỗi. Lỗi font thiếu ở lần import đầu trên checkout mới như HANDOFF từng ghi đã không tái hiện ở đây (import sạch ngay lần đầu).

### 11.3 Kết quả từng suite headless (XDG cách ly, save cách ly theo từng suite)

| Suite | Kết quả | Ghi chú |
|---|---|---|
| route_smoke | **13/13 PASS**, exit 0 | Đúng mốc cũ |
| collision_repro | **22/22 PASS**, exit 0 | Đúng mốc cũ |
| full_game_suite | **34/34 PASS**, exit 0 | Đúng mốc cũ |
| save_isolation | **24/24 PASS**, exit 0 | Đúng mốc cũ, save thật không bị đụng (không có save thật trên VM) |
| playtest_regression | **14/14 PASS**, exit 0 | Đúng mốc cũ |
| expedition | **49/49 PASS**, exit 0 | Đúng mốc cũ |
| balance_regression | **50/50 PASS**, exit 0 | Đúng mốc cũ |
| wilderness | **27/28 PASS, 1 FAIL**, exit 1 | Xem 11.4 — fail do fix camera Đợt 1 |
| windowed_verify | Không chạy | Cần GPU/Xvfb, bỏ qua trên VM này như kế hoạch |
| **Tổng headless cũ** | **233/234** |  |

Không có `SCRIPT ERROR` hay `ERROR` nào trong bất kỳ log nào (đã quét toàn bộ log import + 8 suite).

### 11.4 Wilderness FAIL duy nhất — do cửa sổ ân hạn camera Đợt 1

- Ca fail: `Right drag rotates the view even with palette cursor active` (wilderness_test.gd:47).
- Nguyên nhân đã xác minh: test này gọi `start_new_game()` rồi làm ngay chuỗi B → T → kéo chuột phải trong chưa tới 750 ms. Fix camera Đợt 1 cố tình bỏ qua mọi input nhìn trong 750 ms đầu sau "Chơi mới", nên cú kéo chuột phải đầu tiên bị nuốt, yaw không đổi, test fail. Đây không phải lỗi đường kéo chuột phải bị hỏng.
- Bằng chứng: chạy lại đúng chuỗi đó nhưng chờ 900 ms sau `start_new_game()` rồi mới kéo chuột phải thì yaw xoay bình thường (`-1,257` → `-1,389`). Script chẩn đoán tạm đã xóa sau khi chạy.
- Đánh giá: đây là tác dụng phụ thật của fix Đợt 1, nhưng chỉ ảnh hưởng 0,75 giây đầu sau khi bấm "Chơi mới" — người chơi thật gần như không bao giờ mở chế độ xây và kéo chuột phải ngay trong 0,75 giây đó. Mức độ: thấp, nhưng cần quyết hướng xử lý trước khi merge PR #2, vì suite wilderness đang đỏ.
- Đề xuất (chưa làm trong lượt test này, theo yêu cầu chỉ test không sửa): một trong hai hướng — (a) sửa test wilderness cho chờ hết 750 ms sau `start_new_game()` rồi mới kiểm tra kéo chuột phải (test cũ viết trước khi có ân hạn); hoặc (b) sửa code fix camera để cú kéo chuột phải có chủ đích được miễn ân hạn (chỉ chặn chuyển động chuột tự do/phím mũi tên trong 750 ms đầu). Hướng (b) thay đổi hành vi fix nên cần Nam quyết, đừng tự chọn.

### 11.7 Đã sửa theo hướng (a) — Nam chọn, 09/12 buổi chiều

- Nam bảo "Sửa test wilderness cho chờ hết 750ms" (chat VucXanh, 13:21). Đã sửa `VucXanh/tests/wilderness_test.gd`: thêm `OS.delay_msec(900)` ngay sau `start_new_game()` (trước `_check_build_camera`), cùng mẫu 900 ms như `batch_fix_verify_test.gd` (1d). Chỉ sửa test, không đổi code game.
- Chạy lại headless: wilderness **28/28 PASS, exit 0** — ca fail cũ "Right drag rotates the view even with palette cursor active" đã đạt. Chạy lại toàn bộ suite cũ: route 13/13, collision 22/22, full 34/34, save 24/24, playtest 14/14, expedition 49/49, balance 50/50 → **tổng cũ 234/234**; batch_fix_verify 14/14 vẫn đạt. Không có FAIL/ERROR nào.
- Chưa commit, chưa đẩy: sửa đang nằm ở working tree nhánh `fix/batch2-30-60phut` (diff +6 dòng). `batch_fix_verify_test.gd` vẫn untracked, chưa có trong PR #2 — khi đẩy fix này thì quyết luôn có commit kèm file đó không.
- Còn chờ Nam: commit + đẩy fix này lên PR #2 rồi merge, hay chơi tay 3 kịch bản Đợt 2 trên Windows trước rồi mới merge.

### 11.5 Test mới tự viết: kiểm chứng 2 fix Đợt 1 + Đợt 2

- File mới: `VucXanh/tests/batch_fix_verify_test.gd` (+ `.uid`, chưa commit, chưa đẩy lên GitHub).
- Kết quả: **14/14 PASS, exit 0**, 0 lỗi. Nội dung:
  - (a) Camera grace: `start_new_game()` reset pitch về 0 và bật ân hạn 750 ms; chuyển động chuột trong ân hạn không xoay camera; phím mũi tên trong ân hạn không xoay camera; sau 900 ms ân hạn hết, chuyển động chuột xoay lại được; phím mũi tên sau ân hạn xoay lại được (chế độ dự phòng còn nguyên).
  - (b) Hướng dẫn Đợt 2: mục tiêu chế máy cắt có la bàn chỉ tới "Vòm đá" (31.0, 1.5); gợi ý nói thạch anh nằm trên mặt đất, không cần cuốc; thiếu đồng thì báo rõ số lượng và lấy ở xuồng cứu hộ; hướng dẫn cắt khoang nhắc nạp đầy bình và cột bọt khí; mục tiêu đóng bè và công thức bè đều nói gỗ trôi chặt ở rừng phía Tây bằng Rìu [7].
- Lưu ý khi viết test: đặt `Input.mouse_mode = CAPTURED` không có tác dụng ở chế độ headless (lần chạy đầu fail 1 ca vì lý do này, không phải lỗi game). Test cuối dùng kéo chuột phải qua `root.push_input` như test wilderness, và đã sửa lại cho đúng.

### 11.6 Vẫn chưa kiểm chứng được

- Chưa phải lượt chơi tay trọn tuyến: headless không thay được cảm giác chơi, nhịp chèo bè, độ khó áp sát hươu/mực, độ sáng dưới nước, hay hiệu năng khung hình trên máy thật.
- Chưa chạy test cửa sổ (windowed_verify 17 ca) vì VM không có GPU.
- Chưa đo thời gian thật của Đợt 1/Đợt 2 — các mốc 30 phút vẫn là dự kiến.
- PR #2 vẫn cần Nam chơi tay 3 kịch bản Đợt 2 trên Windows rồi mới merge (xem mục 10).

## 12. Đợt 3 — Hai đảo lớn (60–90 phút chơi) — cập nhật 2026-12-10

> Làm tự động theo lệnh của Nam ("tự động làm đi đừng hỏi nữa"). Chơi tay trên máy Windows, Godot 4.7.2, tiếp tục từ save cuối Đợt 2 (đã có bè, máy cắt). **Chưa chơi tay, chưa đo thời gian thật** — mọi số dưới đây tính từ hằng số code hoặc đo bằng test headless.

### 12.1 Audit tĩnh Đợt 3 (đã kiểm chứng bằng code + test headless)

| Hạng mục | Đánh giá | Bằng chứng trong code |
|---|---|---|
| Khoảng cách chèo bè | Chặng dài nhất game tới lúc này là Đảo Đông Bắc → Đảo Đá Nam, 850 m | Nhà (−14, 0) → Đảo Đông Bắc (357, −285): 468 m (~48 giây ở 9,7 m/giây); Đông Bắc → Đá Nam (−80, 444): 850 m (~88 giây); Đá Nam → nhà: 449 m (~46 giây). Tổng vòng 1.767 m ≈ 3 phút chèo thẳng ở tốc độ tối đa (`game_config.gd`, `expedition_world.gd:433-436`) |
| Nhật ký khảo sát (Đảo Đông Bắc) | Đọc được qua mốc [E], mở Tàu Hàng trên bản đồ | `_interact_expedition` ghi `charts["survey_journal"]`, toast chỉ "Tàu Hàng đông nam Rạn Ngoài, sâu 33 m. Mang Máy cắt nhiệt."; `_get_waypoints()` chỉ hiện "Tàu Hàng" sau khi đã đọc nhật ký |
| Tài nguyên Đảo Đông Bắc | Đủ cho Rìu sắt + Cuốc hợp kim, nhưng tổng nặng vượt túi | 5 thùng xác thuyền (cấp 1, rìu đá): gỗ cứng 3 + sắt 3 + nhựa 1 mỗi thùng = 15 gỗ cứng + 15 sắt; 5 Gỗ già (cấp 2, cần Rìu sắt): gỗ cứng 5 mỗi cây = 25 gỗ cứng. Tổng thùng gỗ 24,0 kg > túi cơ bản 20,0 kg — **phải dùng khoang bè [K] (8 ô) hoặc đi 2 chuyến**, nhưng trước Đợt 3 không chỗ nào nhắc khoang bè khi đi đảo xa |
| Gỗ già cấp 2 | Khóa đúng tiến trình, gợi ý có sẵn tại nút khai thác | `HarvestNode` cấp 2 cần rìu/cuốc nâng cấp (`_harvest_power`, `required_tool()` hiện "Cần Rìu sắt [7]."); 1 thùng gỗ (gỗ cứng 3 + sắt 3 + nhựa 1) vừa đủ chế Rìu sắt (gỗ cứng 2 + sắt 2 + nhựa 1) |
| Bản vẽ đài quan trắc (Đảo Đá Nam) | Đọc được qua mốc [E], mở 3 công thức | `craft_tank_mk2` (đồng 3 + cao su 2), `craft_dive_fins` (cao su 2 + sợi dừa 3), `craft_cargo_pack` (sợi dừa 4 + cao su 2) — đều khóa bởi `blueprint: "observatory_blueprint"`. Tổng 3 món cần 6 cao su + 3 đồng |
| Cao su/đồng | **Không phải nút thắt** (đã kiểm chứng, khác giả thuyết ban đầu) | Cao su có ~16 viên tới lúc này: bờ nhà 4 + xuồng cứu hộ 3 + hộp vật tư 2 + rạn ngoài 7; đã dùng cho trạm bơm 1 + bè 1 (+ bồn nước 1 nếu có) → còn ~13, đủ cho 6 viên của 3 món bản vẽ. Đồng có ~21 viên (xuồng 6 + mạch rạn 15), cần 9 viên tới hết Đợt 3 |
| Lỗ hổng lớn nhất: 3 món bản vẽ bị bỏ qua | Sau khi đọc bản vẽ, mục tiêu nhảy thẳng sang Máy cắt nhiệt | Toast lúc đọc bản vẽ chỉ nói "Đã nhận bản vẽ Chân vịt, Bình khí lớn và Balo tại Bàn chế tạo." — đó là gợi ý duy nhất. Mục tiêu viễn chinh sau đó là "Chế Máy cắt nhiệt..." và không nhắc chế 3 món kia. Người chơi làm theo mục tiêu sẽ ra Tàu Hàng ở sâu 33 m với bình 120 giây thay vì 220 giây |
| Hươu Đảo Đông Bắc | Vẫn là cuộc săn khó nhất, nhưng không bắt buộc ở Đợt 3 | 3 hươu ở (344, −299), cảnh giác 9 m, chạy trốn 6,2 m/giây, nhanh hơn đi bộ 5,5 m/giây; lao tầm 3,7 m, hươu 3 máu. Săn được cho thịt hươu nướng (+52 đói) nhưng không khóa tiến trình |
| Lợn rừng Đảo Đá Nam | Ở sát sàn đọc bản vẽ, nhưng có cảnh báo trước | 2 lợn ở (−95, 452), cách sàn bản vẽ (~−79, 444) khoảng 17 m; lãnh thổ 15 m, cảnh giác 6 m, cảnh giới 0,95 giây rồi lao 4,8 m/giây, 11 sát thương. Có toast "đang cảnh giới" + âm thanh báo trước — ghi vào phiếu đo, không sửa |
| Bè cập đảo | Bè không vào nước nông hơn −0,30 m, tự trượt dọc bờ; rời bè thì rơi xuống nước cạnh bè rồi lội vào | `sail()`/`_raft_has_clearance()`; `leave_raft()` đặt người chơi cạnh bè. Cọc neo chỉ kéo bè về khi bè cách bến hơn 18 m (`can_recall_raft()`) — chết/hồi sinh ở nhà vẫn kéo được bè về từ cọc neo ở cầu tàu |

### 12.2 Đợt 3 — 3 kịch bản, tổng 30 phút

#### Kịch bản 7 — Chèo bè sang Đảo Đông Bắc, đọc nhật ký khảo sát (dự kiến 10 phút)
- **Mục tiêu:** Từ cầu tàu lái bè tới Đảo Đông Bắc (357, −285), cập đảo, đọc nhật ký khảo sát [E].
- **Bước:** (1) Đọc mục tiêu — la bàn phải chỉ về Đảo Đông Bắc. (2) [E] lên bè ở cầu tàu, lái W/S + A/D sang đảo (~468 m). (3) Rời bè ở chỗ nước nông, lội vào đảo, tới sàn gỗ đọc nhật ký [E].
- **Tiêu chí PASS:** Tới đảo và đọc xong nhật ký trong 10 phút; không lạc (la bàn + mốc đảo trên HUD); không kẹt bè ở bờ nông quá 2 lần.
- **FAIL nếu:** Quá 10 phút chưa tới đảo; bè mắc cạn không tiến được mà không hiểu vì sao; không tìm thấy sàn nhật ký trên đảo.
- **Dữ liệu ghi:** Giờ rời bến, giờ cập đảo, giờ đọc xong nhật ký; số lần bè bị chặn ở nước nông; có dùng cọc neo không.

#### Kịch bản 8 — Khai thác Đảo Đông Bắc: thùng gỗ, Gỗ già, săn hươu (dự kiến 10 phút)
- **Mục tiêu:** Mở 5 thùng xác thuyền và chặt Gỗ già lấy gỗ cứng + sắt; thử săn hươu; cất đồ nặng vào khoang bè [K].
- **Bước:** (1) Dùng Rìu [7] chặt thùng xác thuyền (cấp 1) lấy gỗ cứng/sắt/nhựa. (2) Chế Rìu sắt ở Bàn chế tạo (cần về nhà) hoặc dùng rìu đá chặt tiếp nếu chưa đủ — ghi rõ. (3) Dùng Rìu sắt chặt Gỗ già (cấp 2). (4) Cất đồ nặng vào khoang bè [K] khi túi đầy. (5) Thử áp sát hươu bằng Lao [9] (tùy chọn).
- **Tiêu chí PASS:** Lấy đủ sắt + gỗ cứng cho Rìu sắt/Cuốc hợp kim trong 10 phút; hiểu vì sao Gỗ già cần Rìu sắt; túi đầy thì biết dùng khoang bè [K] thay vì bỏ đồ lại.
- **FAIL nếu:** Túi đầy mà không biết làm gì (bỏ đồ/không lấy được sắt); chặt Gỗ già bằng rìu đá mãi không xong mà không hiểu vì sao; hươu không bao giờ đuổi kịp thì ghi lại (không tính FAIL, chỉ ghi độ khó).
- **Dữ liệu ghi:** Giờ lấy đủ sắt/gỗ cứng; tổng kg mang theo lúc túi đầy; số lần bí vì túi đầy; kết quả săn hươu (số lần áp sát, có hạ được không).

#### Kịch bản 9 — Sang Đảo Đá Nam lấy bản vẽ, chế Chân vịt/Bình lớn/Balo (dự kiến 10 phút)
- **Mục tiêu:** Chèo bè từ Đảo Đông Bắc sang Đảo Đá Nam (−80, 444, ~850 m — chặng dài nhất), đọc bản vẽ đài quan trắc [E], về nhà chế cả 3 món bản vẽ ở Bàn chế tạo.
- **Bước:** (1) Đọc mục tiêu — la bàn chỉ về Đảo Đá Nam. (2) Lái bè sang đảo, tránh cá mập rạn ở luồng sâu nếu gặp. (3) Đọc bản vẽ [E] trên sàn (cẩn thận 2 lợn rừng gần đó). (4) Chèo về nhà, mở Bàn chế tạo, chế Chân vịt (cao su 2 + sợi dừa 3), Bình khí lớn (đồng 3 + cao su 2), Balo (sợi dừa 4 + cao su 2).
- **Tiêu chí PASS:** Đọc xong bản vẽ và chế đủ 3 món trong 10 phút (không tính thời gian chèo về nếu quá — ghi riêng giờ chèo); hiểu 3 món cần cao su/đồng/sợi dừa lấy ở đâu.
- **FAIL nếu:** Không tìm thấy bản vẽ trên đảo; thiếu cao su/đồng mà không biết lấy ở đâu; bị lợn rừng tấn công lúc đọc bản vẽ mà không có cảnh báo trước.
- **Dữ liệu ghi:** Giờ rời Đông Bắc, giờ tới Đá Nam, giờ đọc bản vẽ, giờ chế xong 3 món; cao su/đồng/sợi dừa còn lại sau khi chế; có gặp cá mập/lợn rừng không và kết quả.

#### Phiếu đo chung Đợt 3
- Giờ từng chặng, đói/khát/máu lúc bắt đầu và kết thúc mỗi kịch bản; thể lực khi chạy đuổi hươu.
- Số lần bí (đứng yên quá 30 giây không biết làm gì), số lần lạc (sai hướng quá 1 phút), số lần kẹt (bè mắc cạn, túi đầy).
- Câu hỏi người chơi tự đặt ra trong lúc chơi (ghi nguyên văn).

### 12.3 Fix đã làm trong Đợt 3 (nhánh `fix/batch3-60-90phut-v2`, commit local `618dac5`)

Chỉ sửa text/hướng dẫn, không đổi số cân bằng. Đã kiểm chứng bằng test headless thật (mục 12.4).

| File, dòng | Đổi gì | Vì sao |
|---|---|---|
| `VucXanh/scripts/player/first_person_diver.gd:1737` | Mục tiêu Đảo Đông Bắc thêm "Thùng gỗ và Gỗ già trên đảo cho sắt và gỗ cứng — đồ nặng thì cất vào khoang bè [K]." | Tổng thùng gỗ 24 kg vượt túi cơ bản 20 kg; trước đây không chỗ nào nhắc khoang bè khi đi đảo xa |
| `VucXanh/scripts/player/first_person_diver.gd:1741` | Mục tiêu Máy cắt nhiệt thêm "Chế Chân vịt, Bình khí lớn và Balo ở Bàn chế tạo rồi chế Máy cắt nhiệt." | Sau khi đọc bản vẽ, mục tiêu cũ nhảy thẳng sang máy cắt nhiệt; người chơi làm theo sẽ bỏ qua 3 món bản vẽ rồi ra Tàu Hàng với bình 120 giây thay vì 220 giây |

Kiểm tra diff: chỉ 1 file game, +2/−2 dòng, CRLF giữ nguyên. Thêm file test mới `VucXanh/tests/batch3_verify_test.gd` (+ `.uid` do Godot import tạo).

### 12.4 Test headless thật trên VM (Godot 4.7.2, nhánh `fix/batch3-60-90phut`, commit local `618dac5`)

| Suite | Kết quả |
|---|---|
| batch3_verify (mới, 30 ca) | **30/30 PASS**, exit 0 — khoảng cách 3 chặng (468/850/449 m), loot thùng gỗ 15+15, Gỗ già 25, túi 24 kg > 20 kg, 3 hươu + 2 lợn, 3 công thức khóa bởi bản vẽ (tổng 6 cao su + 3 đồng), la bàn + gợi ý ở cả 3 mục tiêu |
| route_smoke | 13/13 PASS |
| collision_repro | 22/22 PASS |
| full_game_suite | 34/34 PASS |
| save_isolation | 24/24 PASS |
| playtest_regression | 14/14 PASS |
| expedition | 49/49 PASS |
| balance_regression | 50/50 PASS |
| wilderness | **27/28 PASS, 1 FAIL** — ca cũ đã biết: kéo chuột phải trong 0,75 giây đầu sau "Chơi mới" bị ân hạn camera nuốt. Không sửa trong Đợt 3 |
| **Tổng suite cũ** | **233/234** (như Đợt 2) + batch3 mới 30/30 |

Không có `SCRIPT ERROR` hay `ERROR` mới trong log. Chưa chạy windowed_verify (cần GPU). Chưa chơi tay trọn tuyến, chưa đo thời gian thật Đợt 3.

### 12.5 Trạng thái đẩy lên GitHub — PR #3 đã mở

> **Đã đẩy xong 10/12.** Nhánh `fix/batch3-60-90phut-v2`, commit snapshot `633c33d0`; đã xác minh trên GitHub cả 3 file đổi có blob SHA khớp hệt local HEAD `618dac5`. Sync record đã thêm entry mới, giữ entry Đợt 1–2.

| Hạng mục | Trạng thái |
|---|---|
| Commit local mới | `618dac5` trên nhánh `fix/batch3-60-90phut-v2` (cha `2d160a6`, gốc `b0f52c1`) |
| Nhánh trên GitHub | https://github.com/AnthonyNguyen93/VucXanhCraft/tree/fix/batch3-60-90phut-v2 — commit snapshot `633c33d0` |
| PR Đợt 3 | **PR #3: https://github.com/AnthonyNguyen93/VucXanhCraft/pull/3 — đã mở, chưa merge** |

**Lưu ý về tên nhánh:** lần tạo nhánh đầu tiên dùng sai tên tham số (`sourceBranch` thay vì `from_branch`) nên GitHub tạo nhánh `fix/batch3-60-90phut` từ nhánh mặc định (main, commit `369df27`) — nhánh đó không có thư mục `VucXanh/` nên không dùng được, và connector không có tool xóa nhánh. Nhánh Đợt 3 thật sự là `fix/batch3-60-90phut-v2`, tạo đúng từ `feat/vucxanh-visual-playtest` (merge commit `33066301`). Nhánh sai cứ để đó (không có PR nào trỏ tới nó); Nam xóa trên github.com khi tiện.

**Lưu ý về stash:** working tree lúc bắt đầu Đợt 3 còn 2 thay đổi chưa commit từ lượt trước (sửa `wilderness_test.gd` chờ 900 ms + file `batch_fix_verify_test.gd`) — đã stash riêng (`stash@{0}`, "held: wilderness test 900ms fix + batch_fix_verify test (not part of Batch 3)"), KHÔNG đưa vào nhánh/commit/PR Đợt 3, không áp dụng lại. Muốn dùng tiếp thì quyết riêng sau.

### 12.6 Fix chờ (chưa làm)
1. Mốc giữa chặng Đông Bắc → Đá Nam (850 m, chặng dài nhất): hiện chỉ có la bàn + khoảng cách; đo chơi tay xem người chơi có lạc/khó chịu không rồi mới quyết có cần thêm mốc/phao giữa đường không.
2. Độ khó săn hươu (6,2 m/giây, lao tầm 3,7 m): đo ở kịch bản 8; nếu không bao giờ hạ được thì cân nhắc giảm tốc độ chạy trốn hoặc tăng tầm lao — giữ nguyên tới khi có số đo thật.
3. Lợn rừng sát sàn bản vẽ Đảo Đá Nam: đo ở kịch bản 9; nếu tấn công quá sớm thì cân nhắc dời điểm spawn lợn ra xa sàn thêm vài mét.

## 13. Đợt 4 — Tàu hàng + hang ngầm (90–120 phút chơi) — cập nhật 2026-12-10

> Làm tự động theo lệnh của Nam ("tự động làm đi đừng hỏi nữa"). Chơi tay trên máy Windows, Godot 4.7.2, tiếp tục từ save cuối Đợt 3 (đã có bè, máy cắt nhiệt chưa chế). **Chưa chơi tay, chưa đo thời gian thật** — mọi số dưới đây tính từ hằng số code hoặc đo bằng test headless.

### 13.1 Audit tĩnh Đợt 4 (đã kiểm chứng bằng code + test headless)

| Hạng mục | Đánh giá | Bằng chứng trong code |
|---|---|---|
| Máy cắt nhiệt | Công thức khả thi với đồ Đợt 3 | Sắt 2 + đồng 2 + thạch anh 1, cần Máy cắt cầm tay, chế ở Bàn chế tạo (`game_config.gd:144`); sắt có 15 từ thùng gỗ Đảo Đông Bắc, đồng ~21 viên |
| Tàu Hàng (131, 23), sâu ~33 m | Cửa vào đầu nam, cửa thoát đầu bắc, loot vừa đủ 1 bộ đồ chịu áp | Cửa nhiệt ở đầu nam cần Máy cắt nhiệt, giữ 2,2 giây (`locked_hatch.gd`, `expedition_world.gd:167-199`); trong khoang có pin 2 + linh kiện 3 — đúng bằng công thức đồ chịu áp (linh kiện 2 + pin 1 + cao su 2); bản vẽ chịu áp suất ở cuối khoang (đầu bắc); chốt thoát đầu bắc chỉ mở từ trong khoang |
| Mục tiêu Tàu Hàng | Thiếu 4 mẩu thông tin quan trọng | Text cũ chỉ nói "Nạp khí và mang đèn. Cắt cửa Tàu Hàng ở 33 m, lấy pin, linh kiện và bản vẽ." — không nói cầm Máy cắt nhiệt [5], không nói giữ [E] 2,2 giây, không nói cửa đầu nam hay bản vẽ ở cuối khoang, không nói chốt thoát phía Bắc hay bọt khí Rạn Ngoài. Thông tin có ở prompt khi ngắm cửa, nhưng mục tiêu là thứ dẫn người chơi tới đó |
| Khí ở Tàu Hàng | Đủ với bình lớn, chật với bình cơ bản | Hao khí ở 33 m là 2,485 giây/giây → bình lớn 220 giây + nín thở 28 giây ≈ 100 giây dưới nước; bình cơ bản 120 giây chỉ ≈ 60 giây. Xuống 33 m + cắt 2,2 giây + qua khoang + lên lại tốn ~25–30 giây dưới nước — bình cơ bản không còn biên độ cho lóng ngóng hay cá mập |
| Đồ chịu áp suất | Bắt buộc, không phải tùy chọn | Dưới 42 m không có đồ thì mất máu (4 + (sâu − 42) × 0,24)/giây; ở 55 m là ~7,1 máu/giây → chết sau ~14 giây. Chế ở Bàn nghiên cứu (gỗ trôi 4 + đồng 1 + thạch anh 1), công thức linh kiện 2 + pin 1 + cao su 2, khóa bởi bản vẽ trong tàu hàng |
| Lỗi hướng dẫn: phím phao | Mục tiêu ghi sai phím | Text cũ: "Chuẩn bị phao [Tab]." — phao chế trong Túi [Tab] (cao su 1 + sợi dừa 1 → ×2) nhưng **thả bằng [G]**. Đọc theo text cũ, người chơi sẽ bấm Tab ở cửa hang và không thấy phao đâu |
| Hang Ngầm (169, 45), sâu ~55 m | Khí đầy chỉ đủ ~71 giây, sai nhánh tốn nửa bình | Hao khí ở 55 m là 3,475 giây/giây → 248 giây ≈ 71 giây dưới nước. Lõi ở cuối nhánh phải (186, 49); nhánh trái có ghi chép cuối (186,5, 41), tinh thể lẻ và 3 mạch Titan (tổng 6 Titan); nhánh phải có 3 mạch tinh thể sâu (tổng 6). Đi nhầm nhánh rồi quay lại tốn thêm ~15–25 giây dưới nước. Bọt khí ở cửa hang (165,8, 47,7) nạp +18 giây, hồi 34 giây |
| Titan / tinh thể | Không bắt buộc cho tuyến chính | Chỉ dùng để chế Đai lặn ổn định (Titan 2 + nhựa 1 + tinh thể 1, giảm 15% hao khí) — nâng cấp tùy chọn. Người chơi không cần cuốc hợp kim để lấy lõi, nhưng nếu muốn khai thác thì cần Cuốc hợp kim (cấp 2) |
| Cá mập rạn | Nhà của nó nằm ngay cạnh bọt khí Rạn Ngoài | Cá mập tuần tra quanh (99, −17, 24), bọt khí Rạn Ngoài ở (96, −20, 28) — cách ~5 m. Nạp khí ở đây có thể gặp cá mập; dao lặn đẩy được nó lùi (đã kiểm chứng ở expedition_test) |
| Văn bản quest cũ | `claim_core` trong quest_model vẫn chỉ tàu đắm ven bờ | HUD đã ghi đè bằng mục tiêu viễn chinh khi tới chặng này (`first_person_diver.gd:1226-1227`), nên người chơi không thấy text sai — để nguyên như Đợt 2 đã quyết, không sửa để khỏi hỏng tuyến save cũ |

### 13.2 Đợt 4 — 3 kịch bản, tổng 30 phút

#### Kịch bản 10 — Chế máy cắt nhiệt, ra tàu hàng, cắt cửa đầu nam (dự kiến 10 phút)
- **Mục tiêu:** Chế Máy cắt nhiệt ở Bàn chế tạo (sắt 2 + đồng 2 + thạch anh 1), chèo bè ra Tàu Hàng (131, 23), lặn xuống cửa đầu nam ở 33 m, giữ [E] 2,2 giây để cắt.
- **Bước:** (1) Đọc mục tiêu — la bàn chỉ về Tàu Hàng, text phải nói rõ [5] và 2,2 giây. (2) Nạp đầy bình ở trạm bơm, mang đèn. (3) Chèo bè tới tàu hàng, lặn xuống cửa đầu nam. (4) Chọn Máy cắt nhiệt [5], ngắm cửa, giữ [E] tới khi cửa mở.
- **Tiêu chí PASS:** Cắt xong cửa trong tối đa 2 lần giữ; vào được khoang; lúc trồi lên khí còn trên 30%.
- **FAIL nếu:** Ngắm nhầm chốt thoát phía Bắc rồi không hiểu vì sao không cắt được; giữ [E] từng cái thay vì giữ liên tục; xuống tàu với bình chưa nạp đầy.
- **Dữ liệu ghi:** Giờ chế xong máy cắt, giờ tới tàu, giờ cắt xong cửa; khí lúc xuống/lúc vào khoang/lúc lên; số lần giữ cắt.

#### Kịch bản 11 — Lấy đồ trong khoang, thoát chốt Bắc, chế đồ chịu áp suất (dự kiến 10 phút)
- **Mục tiêu:** Qua khoang lấy pin, linh kiện và bản vẽ chịu áp suất ở cuối khoang; mở chốt thoát phía Bắc từ trong khoang; về nhà dựng Bàn nghiên cứu, chế Đồ chịu áp suất sâu và chế phao.
- **Bước:** (1) Bơi qua khoang, nhặt pin [E] và linh kiện [E]. (2) Lấy bản vẽ [E] ở cuối khoang. (3) Bấm [E] vào chốt thoát phía Bắc từ trong khoang. (4) Về nhà dựng Bàn nghiên cứu (gỗ trôi 4 + đồng 1 + thạch anh 1), chế đồ chịu áp suất; chế phao ở Túi [Tab].
- **Tiêu chí PASS:** Lấy đủ 3 món trong khoang; thoát bằng chốt Bắc; chế xong đồ chịu áp suất và có phao trong túi trong 10 phút.
- **FAIL nếu:** Bỏ sót bản vẽ ở cuối khoang rồi về nhà mới biết thiếu; thử mở chốt thoát từ ngoài khoang; không biết đồ chịu áp suất chế ở Bàn nghiên cứu chứ không phải Bàn chế tạo; bấm [Tab] ở cửa hang để thả phao.
- **Dữ liệu ghi:** Giờ lấy xong bản vẽ, giờ thoát khoang, giờ chế xong đồ; pin/linh kiện/cao su còn lại sau khi chế; có gặp cá mập ở Rạn Ngoài không.

#### Kịch bản 12 — Xuống hang ngầm, lấy lõi ở nhánh phải (dự kiến 10 phút)
- **Mục tiêu:** Nạp đầy bình, mang đèn và phao; chèo bè tới Hang Ngầm (169, 45); thả phao [G] ở cửa hang; lặn xuống nhánh phải lấy Lõi tín hiệu (186, 49) rồi quay về.
- **Bước:** (1) Nạp đầy bình ở trạm bơm. (2) Chèo bè tới hang, thả phao [G] ở cửa hang. (3) Lặn xuống, bơi theo nhánh phải (la bàn chỉ tới cửa hang, trong hang tự định hướng). (4) Lấy lõi [E] trên bệ đá, quay ra qua bọt khí cửa hang nếu cần.
- **Tiêu chí PASS:** Lấy được lõi trong 10 phút; không chết vì áp suất (đã mặc đồ chịu áp) hay hết khí; biết đường về qua bọt khí cửa hang.
- **FAIL nếu:** Đi nhầm nhánh trái trước rồi hết khí phải quay ra; xuống hang mà bình chưa nạp đầy; không mặc đồ chịu áp suất; không tìm thấy lõi vì la bàn chỉ tới cửa hang chứ không chỉ trong hang.
- **Dữ liệu ghi:** Khí lúc xuống/lúc lấy lõi/lúc về tới mặt nước; máu lúc vào hang và lúc ra; có đi nhầm nhánh không và mất thêm bao lâu; có khai thác Titan/tinh thể không (tùy chọn).

#### Phiếu đo chung Đợt 4
- Giờ từng chặng, khí còn lại sau mỗi lần lặn, máu/đói/khát lúc bắt đầu và kết thúc mỗi kịch bản.
- Số lần bí (đứng yên quá 30 giây không biết làm gì), số lần lạc (sai hướng/nhầm nhánh), số lần kẹt (cửa không cắt được, chốt không mở được).
- Câu hỏi người chơi tự đặt ra trong lúc chơi (ghi nguyên văn).

### 13.3 Fix đã làm trong Đợt 4 (nhánh `fix/batch4-90-120phut`, commit local `8ccc049`)

Chỉ sửa text/hướng dẫn, không đổi số cân bằng. Đã kiểm chứng bằng test headless thật (mục 13.4).

| File, dòng | Đổi gì | Vì sao |
|---|---|---|
| `VucXanh/scripts/player/first_person_diver.gd:1743` | Mục tiêu Tàu Hàng thêm "cầm Máy cắt nhiệt [5]", "cửa đầu nam", "giữ [E] 2,2 giây", "bản vẽ ở cuối khoang", "thoát bằng chốt phía Bắc", "Bọt khí Rạn Ngoài nạp thêm khí" | Text cũ không nói 4 mẩu này; người chơi tới tàu mà không biết cửa nào, giữ bao lâu, hay thoát đường nào |
| `VucXanh/scripts/player/first_person_diver.gd:1745` | Mục tiêu đồ chịu áp suất thêm giá Bàn nghiên cứu (gỗ trôi 4 + đồng 1 + thạch anh 1), nguồn đồ từ pin/linh kiện trong tàu hàng; sửa "Chuẩn bị phao [Tab]" thành "Chế phao ở Túi [Tab], thả bằng [G] ở cửa hang" | [Tab] không thả phao — thả bằng [G]; người chơi đọc text cũ sẽ bấm nhầm phím ở cửa hang |
| `VucXanh/scripts/player/first_person_diver.gd:1746` | Mục tiêu Hang Ngầm thêm "sâu ~55 m, khí đầy chỉ đủ ~70 giây", "bọt khí ở cửa hang nạp thêm 18 giây", "Titan và tinh thể nhánh trái chỉ để chế Đai ổn định, không bắt buộc" | Người chơi cần biết ngân sách khí trước khi xuống; nếu không sẽ đi nhầm nhánh rồi hết khí, hoặc tưởng Titan là bắt buộc |

Kiểm tra diff: chỉ 1 file game, +3/−3 dòng, CRLF giữ nguyên. Thêm file test mới `VucXanh/tests/batch4_verify_test.gd` (+ `.uid` do Godot import tạo).

### 13.4 Test headless thật trên VM (Godot 4.7.2, nhánh `fix/batch4-90-120phut`, commit local `8ccc049`)

| Suite | Kết quả |
|---|---|
| batch4_verify (mới, 45 ca) | **45/45 PASS**, exit 0 — công thức máy cắt nhiệt/đồ chịu áp/Bàn nghiên cứu, loot tàu hàng pin 2 + linh kiện 3, cửa nam cần máy cắt nhiệt / cửa bắc chỉ mở từ trong, lõi ở nhánh phải (186, 49), Titan 6 + tinh thể 6, hao khí 33 m ≈ 100 giây / 55 m ≈ 71 giây với bình lớn, mất máu dưới 42 m không có đồ, 3 mục tiêu Đợt 4 có đủ thông tin mới |
| route_smoke | 13/13 PASS |
| collision_repro | 22/22 PASS |
| full_game_suite | 34/34 PASS |
| save_isolation | 24/24 PASS |
| playtest_regression | 14/14 PASS |
| expedition | 49/49 PASS |
| balance_regression | 50/50 PASS |
| wilderness | **27/28 PASS, 1 FAIL** — ca cũ đã biết: kéo chuột phải trong 0,75 giây đầu sau "Chơi mới" bị ân hạn camera nuốt. Không sửa trong Đợt 4 (CẤM sửa test wilderness) |
| **Tổng suite cũ** | **233/234** (như Đợt 2–3) + batch4 mới 45/45 |

Không có `SCRIPT ERROR` hay `ERROR` mới trong log. Lưu ý: lần chạy đầu batch4_verify fail 2 ca do lỗi test tự viết (đã cấp đồ chịu áp suất trước khi kiểm tra mục tiêu chế đồ) — đã sửa test, chạy lại 45/45. Chưa chạy windowed_verify (cần GPU). Chưa chơi tay trọn tuyến, chưa đo thời gian thật Đợt 4.

### 13.5 Trạng thái đẩy lên GitHub — PR #4 đã mở

> **Đã đẩy xong 10/12.** Nhánh `fix/batch4-90-120phut` tạo đúng từ `feat/vucxanh-visual-playtest` (merge commit PR #3 `794787b6`, dùng đúng tham số `from_branch`); commit snapshot `0c228ad6`; đã xác minh trên GitHub cả 3 file đổi có blob SHA khớp hệt local HEAD `8ccc049`. Sync record đã thêm entry mới, giữ entry Đợt 1–3.

| Hạng mục | Trạng thái |
|---|---|
| Commit local mới | `8ccc049` trên nhánh `fix/batch4-90-120phut` (cha `618dac5`, gốc `b0f52c1`) |
| Nhánh trên GitHub | https://github.com/AnthonyNguyen93/VucXanhCraft/tree/fix/batch4-90-120phut — commit snapshot `0c228ad6` |
| PR Đợt 4 | **PR #4: https://github.com/AnthonyNguyen93/VucXanhCraft/pull/4 — đã mở, chưa merge** |

### 13.6 Fix chờ (chưa làm)
1. Trong hang không có la bàn chỉ tới lõi (la bàn chỉ tới cửa hang 169, 45) — đo chơi tay kịch bản 12 xem người chơi có lạc trong hang không, rồi mới quyết có cần mốc dẫn trong hang hay không.
2. Cá mập rạn ở ngay cạnh bọt khí Rạn Ngoài (~5 m) — đo ở kịch bản 10/11; nếu nó tấn công lúc đang nạp khí thì cân nhắc dời bọt khí hoặc điểm tuần tra ra xa vài mét.
3. Text `claim_core` trong quest_model vẫn chỉ tàu đắm ven bờ — HUD đã ghi đè nên người chơi không thấy; chỉ sửa khi tách tuyến save cũ/mới, không sửa trong Đợt 4.
4. Stash `stash@{0}` (sửa test wilderness chờ 900 ms + test batch_fix_verify) vẫn giữ nguyên, không động vào trong Đợt 4.

## 14. Đợt 5 — Sửa tháp + đo tổng (120–180 phút chơi, đợt cuối tuyến chính) — cập nhật 2026-12-10

> Làm tự động theo lệnh của Nam ("tự động làm đi đừng hỏi nữa"). Chơi tay trên máy Windows, Godot 4.7.2, tiếp tục từ save cuối Đợt 4 (đã có lõi tín hiệu trong túi). **Chưa chơi tay, chưa đo thời gian thật** — mọi số dưới đây tính từ hằng số code hoặc đo bằng test headless.

### 14.1 Audit tĩnh Đợt 5 (đã kiểm chứng bằng code + test headless)

| Hạng mục | Đánh giá | Bằng chứng trong code |
|---|---|---|
| Đường lên đồi Tây | Dốc nhẹ, đi bộ được, không có vách chặn | Tháp ở (−23,5 / 1,5), cách spawn (−15,4 / 3,2) ~8,3 m; mặt đất ở tháp ~2,26 m so với ~0,95 m ở spawn; bước cao nhất trên đường đi 0,18 m mỗi mét (`island_reef_world.gd`, đã đo bằng test) |
| Đường về từ hang | Ngắn, bè chạy ~19 giây | Hang (169, 45) → đảo chính (−14, 0) = 188 m; bè 9,7 m/giây → ~19 giây đi thẳng; từ cầu tàu (9 / 5,5) đi bộ tới tháp ~33 m |
| Màn hoàn thành | **Text sai 2 chỗ** (đã sửa) | Ghi lõi lấy "từ Tàu đắm" trong khi tuyến mới lấy lõi ở Hang Ngầm; gợi ý "nâng cấp bè buồm" trong khi trong code không có nâng cấp bè nào (`compact_hud.gd:899`) |
| Chơi tự do sau tháp | Có khung nhưng không có mục tiêu phụ nào được nêu | Mục tiêu freeplay cũ chỉ nói "Tiếp tục khám phá và xây dựng." — trong khi game có sẵn: Lao săn gia cố để săn cá mập, Titan + tinh thể chế Đai lặn ổn định, Kho đồ lớn, Đèn bến, 2 đảo nhỏ Đảo Bụi Sim / Bãi Đá Nam |
| Lõi khi chết ở vùng nhà | An toàn, lõi ở lại trong túi | Lõi có `quest_protected: true`; `_drop_recovery_bag()` chỉ rơi đồ không được bảo vệ khi chết trong vùng nhà |
| Lõi khi chết ngoài khơi | Rơi thành phao thu hồi ưu tiên, HUD chỉ đường về | `_drop_recovery_bag()` chuyển lõi sang cache ưu tiên tại chỗ chết; `get_hud_state()` ghi đè mục tiêu thành "Thu hồi Lõi tín hiệu rồi trở về đảo chính an toàn." với đích là phao |
| Lõi trong khoang bè | Bị chặn đúng chỗ | `transfer_storage("raft")` từ chối lõi với lý do "Giữ Lõi tín hiệu trong túi để mang về đảo." |
| Lõi chỉ ở trong rương | **Kẹt nhỏ** (đã sửa bằng text) | Mục tiêu tính cả lõi trong rương (`count_combined`), nhưng bấm [E] ở tháp chỉ lấy lõi trong túi — nếu lõi chỉ ở rương thì bấm E báo "Mang Lõi tín hiệu trong túi để sửa trạm." mà không nói phải lấy ra khỏi rương trước |
| Lưu sau khi thắng | **Khe hở mất save** (đã sửa) | Sửa tháp xong chỉ hiện màn hoàn thành (`set_modal_open(true)` làm mô phỏng dừng) mà không lưu; autosave 90 giây chỉ chạy khi mô phỏng chạy lại, còn lưu nhanh F5 bị chặn khi modal mở (`first_person_diver.gd:319`) — thoát game ngay sau khi thắng có thể mất trạng thái đã sửa tháp |
| Lưu/tải sau thắng | Khôi phục đúng | `signal_repaired` nằm trong save (`serialize_all`, `save_manager.gd:148`); nạp lại khôi phục cả cờ lẫn hình tháp đã sửa (`first_person_diver.gd:1397-1398`) |

**Điểm tốt đã có sẵn, không cần sửa:** la bàn chỉ đúng tới tháp (`repair_tower` có `destination` là `SIGNAL_TOWER_POS`); tháp sau khi sửa hiện prompt "đang hoạt động" và bấm [E] lại chỉ báo trạng thái, không tốn lõi lần nữa; text `claim_core` sai tuyến vẫn để nguyên như các đợt trước đã quyết (HUD ghi đè nên người chơi không thấy).

### 14.2 Đợt 5 — 3 kịch bản, tổng 30 phút

#### Kịch bản 13 — Chèo bè về đảo chính, mang lõi lên đồi Tây sửa tháp (dự kiến 10 phút)
- **Mục tiêu:** Từ Hang Ngầm chèo bè về cầu tàu đảo chính, đi bộ lên đồi phía Tây, bấm [E] ở tháp để gắn lõi và sửa trạm.
- **Bước:** (1) Đọc mục tiêu — la bàn phải chỉ về đảo chính/tháp, text phải nói rõ lõi để trong túi. (2) [E] lên bè, lái về cầu tàu (~188 m). (3) Đi bộ từ cầu tàu lên đồi Tây (~33 m). (4) Ngắm tháp, bấm [E] sửa trạm.
- **Tiêu chí PASS:** Sửa xong tháp trong 10 phút; màn hoàn thành hiện ra; không lạc đường lên đồi.
- **FAIL nếu:** Lõi để trong rương/khoang bè nên bấm [E] ở tháp báo lỗi mà không hiểu vì sao; đi bộ lên đồi bị kẹt; bè cập bến xong không tìm thấy đường lên đồi.
- **Dữ liệu ghi:** Giờ rời hang, giờ cập bến, giờ sửa xong tháp; lõi ở trong túi hay rương lúc bấm [E]; số lần bí.

#### Kịch bản 14 — Màn hoàn thành, lưu/tải, chơi tự do (dự kiến 10 phút)
- **Mục tiêu:** Đọc màn hoàn thành, bấm "Tiếp tục chơi & xây dựng", lưu game (F5), thoát và nạp lại để chắc tháp vẫn sửa xong, rồi xem mục tiêu freeplay.
- **Bước:** (1) Đọc màn hoàn thành — text phải nói lõi từ Hang Ngầm và gợi ý chơi tự do có thật. (2) Bấm "Tiếp tục chơi & xây dựng", di chuyển được bình thường. (3) Lưu bằng F5, thoát game, mở lại, bấm "Tiếp tục" — tháp phải vẫn ở trạng thái đã sửa. (4) Đọc mục tiêu freeplay (J/HUD).
- **Tiêu chí PASS:** Màn hoàn thành đúng tuyến; sau khi nạp lại tháp vẫn sửa xong, không phải sửa lại; mục tiêu freeplay liệt kê được việc để làm.
- **FAIL nếu:** Màn hoàn thành ghi sai nguồn lõi hoặc gợi ý việc không có trong game; nạp lại mất trạng thái sửa tháp; sau khi bấm tiếp tục thì game đứng yên/không điều khiển được.
- **Dữ liệu ghi:** Màn hoàn thành ghi gì (nguyên văn nếu sai); tháp sau khi nạp lại: sửa rồi hay chưa; mục tiêu freeplay hiện gì.

#### Kịch bản 15 — Chơi tự do: Titan, cá mập, mở rộng căn cứ (dự kiến 10 phút)
- **Mục tiêu:** Thử 3 việc chơi tự do có thật: khai thác Titan ở hang (cần Cuốc hợp kim), săn cá mập rạn bằng Lao săn gia cố, dựng Kho đồ lớn hoặc Đèn bến.
- **Bước:** (1) Chế Cuốc hợp kim nếu chưa có, xuống hang nhánh trái lấy Titan + tinh thể, chế Đai lặn ổn định ở Bàn nghiên cứu. (2) Chế Lao săn gia cố ở Bàn chế tạo, ra Rạn Ngoài dụ cá mập bằng cá tươi [Q] và săn thử. (3) Dựng Kho đồ lớn (gỗ cứng 3 + sắt 2) hoặc Đèn bến ở căn cứ.
- **Tiêu chí PASS:** Làm được ít nhất 2 trong 3 việc trong 10 phút (không tính thời gian di chuyển dài); hiểu mỗi việc cần nguyên liệu/công cụ gì.
- **FAIL nếu:** Không biết Titan ở đâu/dùng để làm gì; không biết chế Lao săn gia cố ở đâu; Kho đồ lớn/Đèn bến không dựng được mà không hiểu vì sao.
- **Dữ liệu ghi:** Việc nào làm được, việc nào bí và bí ở đâu; Titan/tinh thể lấy được bao nhiêu; có hạ được cá mập không.

#### Phiếu đo chung Đợt 5
- Giờ từng chặng, khí/máu/đói/khát lúc bắt đầu và kết thúc mỗi kịch bản.
- Số lần bí (đứng yên quá 30 giây không biết làm gì), số lần kẹt (lên đồi, bấm E ở tháp, nạp lại save).
- Câu hỏi người chơi tự đặt ra trong lúc chơi (ghi nguyên văn).

### 14.3 Fix đã làm trong Đợt 5 (nhánh `fix/batch5-120-180phut`, commit local `e33b5a6`)

Chỉ sửa text/hướng dẫn + 1 dòng lưu khi thắng, không đổi số cân bằng. Đã kiểm chứng bằng test headless thật (mục 14.4).

| File, dòng | Đổi gì | Vì sao |
|---|---|---|
| `VucXanh/scripts/ui/compact_hud.gd:899` | Màn hoàn thành: lõi "từ Hang Ngầm" (không phải "từ Tàu đắm"); bỏ "nâng cấp bè buồm", thay bằng chơi tự do có thật: săn cá mập rạn bằng Lao săn gia cố, khai thác Titan chế Đai lặn ổn định, mở rộng căn cứ, khám phá Đảo Bụi Sim / Bãi Đá Nam | Text cũ sai tuyến mới và gợi ý việc không tồn tại trong game |
| `VucXanh/scripts/core/quest_model.gd:54` | Mục tiêu sửa tháp thêm "Chèo bè về đảo chính" và "(để trong túi)" | Người chơi từ hang về cần biết phải về đảo chính trước; lõi trong rương thì bấm E ở tháp sẽ lỗi |
| `VucXanh/scripts/core/quest_model.gd:50` | Mục tiêu freeplay thêm "săn cá mập, khai thác Titan, mở rộng căn cứ và khám phá 2 đảo nhỏ" | Freeplay cũ không nêu việc gì để làm |
| `VucXanh/scripts/main.gd:35` | Khi thắng thì lưu ngay: `victory_triggered` vừa hiện màn hoàn thành vừa gọi `_on_save_requested(true)` | Tránh mất trạng thái sửa tháp nếu thoát game trước kỳ autosave 90 giây (F5 bị chặn khi modal mở) |

Kiểm tra diff: chỉ 3 file game, +4/−4 dòng, CRLF giữ nguyên. Thêm file test mới `VucXanh/tests/batch5_verify_test.gd` (+ `.uid` do Godot import tạo).

### 14.4 Test headless thật trên VM (Godot 4.7.2, nhánh `fix/batch5-120-180phut`, commit local `e33b5a6`)

| Suite | Kết quả |
|---|---|
| batch5_verify (mới, 30 ca) | **30/30 PASS**, exit 0 — tháp cách spawn ~8,3 m, đường lên đồi bước lớn nhất 0,18 m, hang → nhà 188 m (~19 giây bè), lõi giữ trong túi khi chết ở vùng nhà / thành phao ưu tiên khi chết ngoài khơi + HUD chỉ phao, khoang bè từ chối lõi, mục tiêu sửa tháp/freeplay đúng text, sửa tháp → màn hoàn thành → lưu ngay (nạp lại vẫn sửa xong), các mục tiêu freeplay đều có thật trong game |
| route_smoke | 13/13 PASS |
| collision_repro | 22/22 PASS |
| full_game_suite | 34/34 PASS |
| save_isolation | 24/24 PASS |
| playtest_regression | 14/14 PASS |
| expedition | 49/49 PASS |
| balance_regression | 50/50 PASS |
| wilderness | **27/28 PASS, 1 FAIL** — ca cũ đã biết: kéo chuột phải trong 0,75 giây đầu sau "Chơi mới" bị ân hạn camera nuốt. Không sửa trong Đợt 5 (CẤM sửa test wilderness) |
| **Tổng suite cũ** | **233/234** (như Đợt 2–4) + batch5 mới 30/30 |

Không có `SCRIPT ERROR` hay `ERROR` mới trong log. Chưa chạy windowed_verify (cần GPU). Chưa chơi tay trọn tuyến, chưa đo thời gian thật Đợt 5.

### 14.5 Trạng thái đẩy lên GitHub — PR #5 đã mở

> **Đã đẩy xong 10/12.** Nhánh `fix/batch5-120-180phut` tạo đúng từ `feat/vucxanh-visual-playtest` (merge commit PR #4 `76b47033`, dùng đúng tham số `from_branch`); commit snapshot `7ad592ba`; đã xác minh trên GitHub cả 5 file đổi có blob SHA khớp hệt local HEAD `e33b5a6`. Sync record đã thêm entry mới, giữ entry Đợt 1–4.

| Hạng mục | Trạng thái |
|---|---|
| Commit local mới | `e33b5a6` trên nhánh `fix/batch5-120-180phut` (cha `8ccc049`, gốc `b0f52c1`) |
| Nhánh trên GitHub | https://github.com/AnthonyNguyen93/VucXanhCraft/tree/fix/batch5-120-180phut — commit snapshot `7ad592ba` |
| PR Đợt 5 | **PR #5: https://github.com/AnthonyNguyen93/VucXanhCraft/pull/5 — đã mở, chưa merge** |

**Sự cố lúc đẩy:** lần đẩy đầu bị gián đoạn do service restart (lệnh không hoàn thành, `/tmp` bị xóa nên mất cả file manifest). Đã kiểm tra remote trước khi thử lại: nhánh vẫn ở base, chưa có file nào đổi — lần đẩy đó không áp dụng gì. Tạo lại manifest rồi đẩy lại, thành công ngay, đã xác minh blob.

### 14.6 Fix chờ (chưa làm)
1. Trong hang không có la bàn chỉ tới lõi (la bàn chỉ tới cửa hang) — đo chơi tay kịch bản 12 (Đợt 4) xem người chơi có lạc trong hang không, rồi mới quyết có cần mốc dẫn trong hang hay không.
2. Cá mập rạn ở ngay cạnh bọt khí Rạn Ngoài (~5 m) — đo ở kịch bản 10/11 (Đợt 4); nếu nó tấn công lúc đang nạp khí thì cân nhắc dời bọt khí hoặc điểm tuần tra ra xa vài mét.
3. Text `claim_core` trong quest_model vẫn chỉ tàu đắm ven bờ — HUD đã ghi đè nên người chơi không thấy; chỉ sửa khi tách tuyến save cũ/mới, không sửa trong Đợt 5.
4. Stash `stash@{0}` (sửa test wilderness chờ 900 ms + test batch_fix_verify) vẫn giữ nguyên, không động vào trong Đợt 5.

## 15. Tổng kết toàn bộ 5 đợt — tuyến chính hiện tại và khoảng cách tới 3–4 giờ

### 15.1 Tuyến chính sau 5 đợt (đã merge PR #1–#4, PR #5 đang mở)

| Đợt | Chặng chơi | Kịch bản | Fix chính | PR |
|---|---|---|---|---|
| 1 (0–30') | Tỉnh dậy, dựng trại, lặn đầu, bàn chế tạo + trạm bơm | 1–3 | Ân hạn camera 750 ms, chuột chỉ xoay khi khóa pointer/kéo phải, gợi ý khai thác trong 3 m, toast WASD, link README | #1 đã merge |
| 2 (30–60') | Thạch anh, máy cắt, tàu đắm ven bờ, bè | 4–6 | La bàn chỉ vòm đá, thạch anh nhặt tay, nạp khí + bọt khí trước khi cắt khoang, gỗ bè ở rừng Tây bằng rìu | #2 đã merge |
| 3 (60–90') | Hai đảo lớn, nhật ký, bản vẽ, 3 món Chân vịt/Bình lớn/Balo | 7–9 | Nhắc khoang bè [K] khi đồ nặng, chế 3 món bản vẽ trước khi chế máy cắt nhiệt | #3 đã merge |
| 4 (90–120') | Tàu hàng 33 m, đồ chịu áp suất, hang ngầm 55 m, lõi nhánh phải | 10–12 | Cửa nam tàu hàng + giữ [E] 2,2 giây + chốt Bắc, sửa phím phao [G] (không phải [Tab]), cảnh báo khí hang ~70 giây | #4 đã merge |
| 5 (120–150') | Về đảo chính, sửa tháp, màn hoàn thành, chơi tự do | 13–15 | Sửa text màn hoàn thành (lõi từ hang, không phải tàu đắm; bỏ nâng cấp bè), mục tiêu sửa tháp + freeplay, lưu ngay khi thắng | #5 đã merge 10/12 (cda80b0a) |

### 15.2 Đo tổng thời gian tuyến chính

- **Thời gian thiết kế (cộng 5 đợt, mỗi đợt 3 kịch bản × 10 phút): ~150 phút = 2,5 giờ.** Đây là thời gian của người chơi đã biết mục tiêu và đi đúng đường, tính từ số liệu code (tốc độ đi/bơi/chèo, ngân sách khí, khoảng cách các đảo).
- **Người chơi mới lần đầu sẽ chậm hơn:** học phím, tìm đường, chết và quay lại, đọc nhầm gợi ý — thực tế có thể +30–50%, tức khoảng **3 giờ 15 phút đến 3 giờ 45 phút** cho một lượt chơi đầu hoàn chỉnh. Con số này là ước tính, chưa đo bằng lượt chơi tay trọn tuyến.
- **Kết luận:** tuyến hiện tại **chưa chắc chạm 3 giờ** nếu tính theo thời gian thiết kế (thiếu ~30 phút), và **chưa chạm 4 giờ** (thiếu ~90 phút). Không nên chèn khóa thời gian hay tăng giá đồ để ép đủ giờ.

### 15.3 Đề xuất thêm nội dung để chạm 3–4 giờ (chỉ đề xuất, KHÔNG làm trong Đợt 5)

| Đề xuất | Nội dung | Thêm khoảng |
|---|---|---|
| A. Nhiệm vụ phụ săn cá mập rạn | Mục tiêu chính thức: chế Lao săn gia cố, dụ cá mập bằng cá tươi [Q], hạ và nướng thịt cá mập (+57 đói); thưởng: danh hiệu/kỷ vật hoặc công thức riêng | +15–20 phút |
| B. Titan / Đai ổn định thành tuyến phụ chính thức | Mục tiêu chính thức: xuống hang nhánh trái lấy Titan + tinh thể, chế Đai lặn ổn định ở Bàn nghiên cứu (hiện là đồ tùy chọn không ai chỉ tới) | +10–15 phút |
| C. Khám phá 2 đảo nhỏ | Mốc + nhật ký/mẩu chuyện ở Đảo Bụi Sim và Bãi Đá Nam, kèm săn hươu/lợn ở đó | +15–20 phút |
| D. Mở rộng căn cứ cấp 2 | Mục tiêu chính thức: dựng Kho đồ lớn, Đèn bến, Võng, Bẫy cá | +10 phút |

- A + B ≈ +25–35 phút → tuyến thiết kế ~2 giờ 55 phút – 3 giờ 25 phút (chạm 3 giờ).
- A + B + C ≈ +40–55 phút → ~3 giờ 10 phút – 3 giờ 25 phút.
- A + B + C + D ≈ +50–65 phút → ~3 giờ 20 phút – 3 giờ 35 phút (vẫn chưa chạm 4 giờ).
- **Muốn chạm 4 giờ cần thêm một tuyến mới lớn** (ví dụ: khu vực núi lửa/vực sâu theo tài liệu thiết kế, hoặc tầng hang thứ hai), không thể chỉ cộng nhiệm vụ phụ. Quyết định này để Nam chọn sau khi chơi tay trọn tuyến và đo thời gian thật.

### 15.4 Còn thiếu để coi là hoàn tất

1. **Lượt chơi tay trọn tuyến** từ bãi tới tháp trên máy thật (Windows/Godot 4.7.2 hoặc bản web mới) để đo thời gian thật từng chặng, nhịp chèo bè, độ khó săn, độ sáng dưới nước — headless 233/234 + test mới 30/30 không thay được việc này.
2. **Test cửa sổ (windowed_verify, 17 ca)** — chưa chạy được trên VM (cần GPU).
3. **Quyết định nội dung thêm** cho 3–4 giờ (mục 15.3) sau khi có số đo thật.
4. **Xuất bản web mới** từ nhánh playtest (PR #5 đã merge 10/12) — xem mục 16: bản export đã dựng xong trên VM, nhưng chưa đẩy lên `gh-pages` được (xem mục 16.4).

## 16. Xuất bản web mới từ nhánh playtest — cập nhật 2026-12-10

> Ngày 2026-12-10 (chiều, giờ +07). Nhánh playtest đã merge PR #1–#5 (merge cuối `cda80b0a`). **Kết quả: bản web mới đã export thành công và kiểm tra cục bộ, nhưng CHƯA lên được GitHub Pages** — mọi đường đẩy nhị phân từ VM này đều bị chặn (mục 16.4). Link công khai hiện tại vẫn là bản cũ ngày 04/12.

### 16.1 Nguồn đã export

- Worktree: `~/workspace/VucXanhCraft-playtest`, nhánh `fix/batch5-120-180phut`, commit `e33b5a6` — nội dung bằng với playtest đã merge (PR #1–#5). Đã kiểm tra code trước khi export: `arm_look_grace` (Đợt 1), mục tiêu "Vòm đá" (31.0, 1.5) (Đợt 2), gợi ý khoang bè [K] (Đợt 3), phao thả bằng [G] (Đợt 4), màn hoàn thành "Lõi tín hiệu từ Hang Ngầm" + lưu ngay khi thắng (Đợt 5) đều có mặt.
- Godot: `~/workspace/tools/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64`, `4.7.2.stable.official.ed1daf0bf`.
- Export templates: tải chính thức từ GitHub releases Godot 4.7.2, file `Godot_v4.7.2-stable_export_templates.tpz` (1,2 GB), SHA512 khớp `SHA512-SUMS.txt` chính thức (`ca4d71c4…`). Cài tại `~/.local/share/godot/export_templates/4.7.2.stable/` (có `web_nothreads_release.zip` 9,8 MB).
- Lệnh export: `node VucXanh/tools/export-web.mjs VucXanh/build/web-20261210 <đường dẫn Godot>` (chạy từ gốc repo, giới hạn CPU `taskset -c 0,1` như lần xuất Cloud trước). Import sạch, **không lỗi font**, export xong sau ~24 giây: `Web playtest ready: VucXanh/build/web-20261210`.

### 16.2 File đầu ra (đã kiểm tra)

| File | Kích thước | Ghi chú |
|---|---|---|
| `index.html` | 5.815 B | Tiêu đề "Vực Xanh · Chơi thử", `lang="vi"`, khai báo `"index.wasm":10153810` khớp đúng kích thước file wasm-gzip thật; có chặn `DecompressionStream` |
| `index.js` | 279.988 B | Loader Godot, đã sửa để tải `index.wasm-gzip.bin` rồi giải nén |
| `index.pck` | 4.046.860 B | Bản cũ trên `gh-pages` là 4.045.564 B (+1.296 B, khớp với các dòng text thêm qua 5 đợt) |
| `index.wasm-gzip.bin` | 10.153.810 B | gzip hợp lệ (`gzip -t` OK); kích thước y hệt bản cũ vì đây là engine Godot, không chứa code game |
| `index.png`, `index.icon.png`, `index.apple-touch-icon.png` | 21.443 / 5.700 / 11.944 B | Icon, không đổi |
| `index.audio.worklet.js`, `index.audio.position.worklet.js` | 7.298 / 2.973 B | Không đổi |
| `godot-license.txt`, `godot-third-party.txt`, `noto-ofl.txt` | 1.149 / 100.108 / 4.396 B | Bản quyền kèm theo |

- Script game trong `.pck` được xuất dạng binary token nén (`script_export_mode=2`) nên không grep được chuỗi text trong `.pck` để đối chiếu từng fix; việc build chứa đủ fix Đợt 1–5 được đảm bảo bằng cấu trúc (script copy toàn bộ project đã kiểm tra rồi mới export) + độ lệch kích thước `.pck` khớp.
- `audit-no-pointer-lock.html` **không** do script export tạo ra; bản cũ trên `gh-pages` (403 B, iframe `src="index.html"` tương đối, không dính tên repo cũ) đã được tải về và lưu tại `/tmp/gh-pages-new/audit-no-pointer-lock.html` để kèm theo khi đẩy.
- Máy chủ HTTP local (`python3 -m http.server`, cổng 8931): cả 4 file chính (`index.html`, `index.js`, `index.pck`, `index.wasm-gzip.bin`) đều trả 200 với đúng kích thước.

### 16.3 Kiểm tra bằng trình duyệt — CHƯA làm được trên VM

- Chromium có sẵn trên VM (`/opt/meta-chromium/chrome`) từ chối khởi động khi chạy trực tiếp: `Hatch WebGL domain policy is required for browser startup` (exit 13). Không tìm cách vòng qua chính sách này.
- Vì vậy **chưa mở được bản web mới bằng trình duyệt thật trên VM**, chưa thấy màn hình tựa game, chưa bấm được "Chơi mới", chưa đọc được log console. Việc kiểm tra bằng trình duyệt phải làm sau khi bản mới lên Pages, bằng trình duyệt thật của Nam hoặc của agent chính.
- Link công khai hiện tại đã kiểm tra bằng cách đọc trang: https://anthonynguyen93.github.io/VucXanhCraft/ vẫn tải được và hiện "Vực Xanh · Chơi thử / Đang tải bản chơi thử 3D" — đó là **bản cũ ngày 04/12** (gh-pages commit `cffe5166`), chưa có fix Đợt 1–5. Link tên repo cũ https://anthonynguyen93.github.io/Game-Promts/ vẫn 404 sau khi đổi tên repo.

### 16.4 Vì sao chưa đẩy lên `gh-pages` được — nút thắt thật sự

Nhánh `gh-pages` hiện tại (head `cffe5166`, ngày 04/12) chứa: `index.html`, `index.js`, `index.pck`, `index.wasm-gzip.bin`, `audit-no-pointer-lock.html`, `.nojekyll`, `godot-license.txt`, `noto-ofl.txt`. Muốn cập nhật phải thay ít nhất `.pck` + `.wasm-gzip.bin` + `.html`/`.js`. Cả 3 đường đẩy từ VM này đều không đi được:

1. **GitHub connector `push-files`**: theo `snapshot-push.md`, snapshot chỉ nhận file UTF-8, tối đa 16 MiB, **nội dung không phải UTF-8 sẽ bị từ chối toàn bộ**. Bộ export có ~13,6 MB nhị phân (`.pck` 4,0 MB + `.wasm-gzip.bin` 10,2 MB + 3 PNG) nên chắc chắn bị từ chối — không thử đẩy để khỏi tốn thẻ duyệt cho một lệnh đã biết sẽ rớt.
2. **`create_or_update_file`**: `content` là chuỗi text, server tự base64 — không truyền được nhị phân 14 MB qua JSON. Không dùng được cho `.pck`/`.wasm`.
3. **Git trực tiếp**: remote là `https://github.com/...` nhưng VM không có thông tin đăng nhập và không có credential helper; SSH tới `git@github.com` bị proxy reset (`Connection reset by 198.19.0.1:3128`). Không đổi remote, không nhét token.

Đẩy riêng các file text (`index.html`, `index.js`) cũng **không làm** — `.pck` mới mới là file chứa fix, đẩy lệch bản sẽ làm site hỏng (html/js mới chạy với `.pck` cũ).

### 16.5 Còn lại để xuất bản xong — 2 phương án

- **Phương án A (khuyên dùng nếu Nam muốn tự làm nhanh):** trên máy Windows của Nam, pull nhánh `feat/vucxanh-visual-playtest` (đã merge PR #1–#5), chạy `node VucXanh/tools/export-web.mjs` với Godot 4.7.2 + templates, rồi push toàn bộ file trong `VucXanh/build/web` lên nhánh `gh-pages` bằng git của máy Nam (nơi đã có đăng nhập). Sau đó mở https://anthonynguyen93.github.io/VucXanhCraft/ kiểm tra: tải được, bấm "Chơi mới" không trắng trang, làm bài test camera 2 phút ở mục 9.1.
- **Phương án B (tự động về sau):** thêm GitHub Actions workflow vào nhánh playtest để CI tự export web và đẩy lên `gh-pages` mỗi lần merge — cần Nam duyệt vì đây là hạ tầng CI mới, không phải fix game, và cần kiểm tra quyền Pages/Actions của repo. Chưa làm trong lần này.
- File export đã dựng sẵn trên VM tại `VucXanh/build/web-20261210` (worktree `~/workspace/VucXanhCraft-playtest`) và trang audit tại `/tmp/gh-pages-new/audit-no-pointer-lock.html` — dùng được làm đối chiếu khi Nam xuất lại trên máy của mình (so `index.pck` ~4.046.860 B, `index.wasm-gzip.bin` 10.153.810 B).

## Nguồn đã đọc

- `VucXanh/scripts/core/quest_model.gd`, `survival_model.gd`, `save_manager.gd`
- `VucXanh/scripts/main.gd`, `VucXanh/scripts/player/first_person_diver.gd`
- `VucXanh/scripts/world/island_reef_world.gd`, `expedition_world.gd`, `wildlife_animal.gd`, `gouache_meshes.gd`
- `VucXanh/scripts/data/game_config.gd`, `VucXanh/scripts/ui/compact_hud.gd`, `inventory_craft_panel.gd`
- `VucXanh/README.md`, `HANDOFF.md`, `docs/VUC_XANH_GAME_DESIGN_HANDOFF.md`
- File chuẩn bị `vuc-xanh-audit-gap-va-ke-hoach-choi-thu.md` (cùng thư mục)

## 17. Push toàn bộ phần còn sót lên GitHub — cập nhật 2026-12-14

> Nam yêu cầu: "Mày push hết tất cả mọi thứ đến thời điểm hiện tại lên git đi nhé" (14/12). Mục này ghi rõ cái gì đã có sẵn, cái gì vừa đẩy thêm, và phần duy nhất không đẩy được từ VM này.

### 17.1 Đã có sẵn trên GitHub từ trước

- Code game Đợt 1–5: PR #1–#5 đã merge vào `feat/vucxanh-visual-playtest` (merge cuối `cda80b0a`). Nhánh `fix/batch1` đến `fix/batch5` đều đã đẩy qua snapshot.
- `docs/VUC_XANH_GAME_DESIGN_HANDOFF.md` đã có trên nhánh playtest.

### 17.2 Vừa đẩy thêm trong lần này

Đẩy lên nhánh mới `docs/push-tat-ca-audit-workflow` (tạo từ `feat/vucxanh-visual-playtest`), mở PR vào `feat/vucxanh-visual-playtest`, chưa merge:

- `docs/deploy-web-workflow.yml` — bản sao của GitHub Actions workflow tự export web Godot 4.7.2 bằng `node VucXanh/tools/export-web.mjs` (đúng script đã kiểm chứng, có chuyển GL Compatibility + nén wasm) rồi đẩy lên `gh-pages` mỗi lần push lên nhánh playtest, hoặc chạy tay bằng `workflow_dispatch`. **Đẩy thẳng vào `.github/workflows/deploy-web.yml` từ VM bị GitHub trả 403 "Resource not accessible by integration"** (GitHub App không có quyền workflows; đã thử đẩy cả 6 file, bị chặn ở bước tạo tree, nhánh remote không đổi; đẩy riêng 5 file docs thì thành công). Vì vậy nội dung workflow được lưu ở `docs/` để không mất — Nam cần chuyển file thành `.github/workflows/deploy-web.yml` trên máy Windows / github.com, hoặc cấp quyền workflows cho app rồi đẩy lại. Khi workflow nằm đúng chỗ và chạy trên GitHub, nó sẽ tự export lại bản web — không cần đẩy binary từ VM.
- `docs/VucXanh-Audit-Dot1-5.md` — báo cáo audit Đợt 1–5 này.
- `docs/vuc-xanh-audit-gap-va-ke-hoach-choi-thu.md`
- `docs/vuc-xanh-camera-bug-phan-tich-code.md`
- `docs/vuc-xanh-camera-bug-test-2-phut.md`
- `docs/vuc-xanh-playtest-log.md`

Link PR: ghi ở cuối mục này sau khi PR được mở (bản trên repo được cập nhật bằng lần đẩy thứ hai trên cùng nhánh).

### 17.3 Phần không đẩy được từ VM này

- **Workflow ở đúng vị trí `.github/workflows/deploy-web.yml`**: bị chặn 403 như trên; nội dung đã đẩy vào `docs/deploy-web-workflow.yml` thay thế.

- **Binary web export** `VucXanh/build/web-20261210` (~14 MB, `.pck`/`.wasm-gzip.bin`): connector `push-files` chỉ nhận file UTF-8 tối đa 16 MiB, git trực tiếp không có đăng nhập, SSH bị proxy chặn (chi tiết mục 16.4). Đây là phần duy nhất không đẩy được; workflow `deploy-web.yml` khi chạy trên GitHub sẽ tự export lại từ code, nên không cần đẩy binary này.
- **Stash trong worktree**: không đẩy, không áp dụng lại theo chỉ đạo.
