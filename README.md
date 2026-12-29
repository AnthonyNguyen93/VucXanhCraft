# Hoang Đảo · Ánh đèn cuối vịnh

**[Chơi Hoang Đảo v1.3 online](https://anthonynguyen93.github.io/VucXanhCraft/HoangDao/)** · [Tải game v1.3](https://github.com/AnthonyNguyen93/VucXanhCraft/raw/refs/heads/feat/hoang-dao-v1/HoangDao/dist/Hoang-Dao-v1.html) · [Cách chơi](HoangDao/README.md) · [Kiểm thử](AUDIT_REPORT.md) · [Bàn giao](HANDOFF.md) · [Thay đổi](CHANGELOG.md)

Trên nhánh `feat/hoang-dao-v1`, [HoangDao/](HoangDao/) là trò sinh tồn nhìn từ trên xuống. Cùng An dựng lại xóm chài, đưa thuyền qua các rạn đá và tìm mẹ trên tuyến sơ tán cuối cùng. Mở tệp HTML đã tải trong trình duyệt hiện đại hoặc chạy `node server.mjs` rồi vào [Hoang Đảo trên máy](http://127.0.0.1:4173/HoangDao/index.html).

Nhấn **R** để [tìm đường ra biển](HoangDao/README.md#ra-biển-lần-đầu), **V** để chọn vũ khí và **J** để xem nhiệm vụ hiện tại. Ở v1.3, chọn An nam hoặc nữ, [thả neo và lặn](HoangDao/README.md#thả-neo-và-lặn), tìm các kỷ vật của mẹ và xây tổ ấm. Truyện có 20 chương, đọc được các bản lưu v1.0 đến v1.2.

![Bãi Trăng trong Hoang Đảo](HoangDao/docs/bai-trang.webp)

Các phần tiếp theo dành cho những trò chơi trước của kho. Bản Vực Xanh 3D đang phát hành vẫn ở GitHub Pages.

---

# Vực Xanh 3D

[**Chơi ngay trên GitHub Pages**](https://anthonynguyen93.github.io/VucXanhCraft/) · [Hướng dẫn tiếng Việt](VucXanh/README.md) · [Nhật ký](CHANGELOG.md) · [Kiểm thử](AUDIT_REPORT.md) · [Bàn giao](HANDOFF.md)

Dự án hiện tại nằm trong [VucXanh/](VucXanh/) và dùng Godot 4.7.2. Sinh tồn trên đảo, dựng căn cứ, lặn lấy mô-đun cắt, đóng bè và mang Lõi tín hiệu về sửa tháp. Mở **Chơi mới**, đọc bảng nhiệm vụ rồi nhấn Enter. Dùng WASD để đi, E để nhặt, B để xây, Tab để mở túi và J để xem lại mục tiêu.

Từ thư mục gốc chạy `godot --path VucXanh`. Xem [cách xuất Web và Windows](VucXanh/README.md) để đóng gói. GitHub hiện dùng tên kho `AnthonyNguyen93/VucXanhCraft` cho dự án trước đây ở `AnthonyNguyen93/Game-Promts`.

Thư mục `game3d/` chứa bản thử nghiệm 3D trước đây. Phần dưới hướng dẫn chạy trò chơi 2D độc lập ở thư mục gốc.

---

# Abyss Haven — Pixel Ocean Dive & Base Builder (Version 1)

A crisp 16-bit pixel-art ocean exploration, treasure-hunting, monster-battling, and surface base-building game inspired by the core loops of **Dave the Diver** and **Subnautica**.

Dive off your starter island pier into a **240 × 180 tile (`3840 × 2880` virtual pixel)** ocean spanning four distinct depth biomes, gather salvaged materials and sunken treasure while managing oxygen and dodging/hunting sharks, and return to the surface to construct and upgrade your ocean outpost and diving gear.

---

## Core Features (Version 1)

* **True Integer Pixel Graphics (`480 × 270`)**: Crisp pixel-grid canvas with `imageSmoothingEnabled = false`, hand-crafted multi-frame pixel sprites with dark outlines for clear readability across sunlit reefs and deep trenches, animated god rays, swaying kelp, and radial headlamp lighting.
* **Spacious 4-Biome Ocean Map**:
  * **Surface Haven (`0m`)**: Tropical starter island, wooden pier, palm tree, and 6 interactive construction plots.
  * **Sunlit Coral Reef (`0m – 75m`)**: Driftwood, Sun Coral, Glow Kelp, Copper Scrap, Ocean Pearls, Spiny Puffers, and Reef Sharks.
  * **Kelp & Shipwrecks (`75m – 145m`)**: 3 explorable sunken shipwrecks with Iron Ore, Pearls, Silver Barracudas, and Relic Chests.
  * **Twilight Trenches (`145m – 215m`)**: Winding caves, Abyss Crystals, Gold, Volt Jellyfish, and Abyssal Tiger Sharks.
  * **Abyssal Vault (`215m+`)**: Hydrothermal air bubble vents, Royal Relic Chests, and the **Dread Angler Leviathan** mini-boss.
* **Harpoon Combat & Gathering**:
  * Shoot your tethered **Harpoon** toward the cursor to hunt sharks/sea monsters or mine ore/coral nodes at range.
  * Pry open **Treasure Chests** (Wood, Iron, Gold) to discover **5 passive-buff Treasure Relics**.
  * Trigger **Sonar Ping** (`Q` / Right-Click) to highlight nearby unopened chests through rock walls.
* **Surface Base Building & Gear Progression**:
  * Build and upgrade **6 surface structures** (each Lv.1 → Lv.3, visually changing on your island & pier):
    * **Dive Cabin** (Max HP + surface heal speed)
    * **Oxygen Station** (Max O2 + slower deep-water drain)
    * **Gear Workshop** (Unlocks Tier 2–4 gear crafting + Harpoon damage bonus)
    * **Storage Vault** (Expands Dive Bag carry capacity)
    * **Sonar Beacon** (Reveals chests & predators on the Minimap Radar)
    * **Bio-Kelp Planter** (Passively farms Kelp & Pearls while you play)
  * Upgrade **5 gear lines**: Harpoon Gun, Oxygen Tank, Swim Flippers, Dive Cargo Pack, and Headlamp.
* **Zero-Dependency Setup & Auto-Save**: Pure ES Modules + Node built-in server (`npm start`), retro Web Audio SFX (`M` to mute), and `localStorage` auto-save.

---

## Controls

| Action | Input |
| :--- | :--- |
| **Move / Swim / Walk** | `W A S D` or `Arrow Keys` |
| **Swim Dash / Surface Jump** | `Shift` or `Space` |
| **Fire Harpoon (Mine & Fight)** | `Left Click` (or `J`) |
| **Open Chest / Gather / Build** | `E` |
| **Sonar Ping** | `Q` or `Right Click` |
| **Base & Gear Menu** | `B` |
| **Mute / Unmute SFX** | `M` |

---

## Running Locally

Requires **Node.js** (v20+ recommended; tested on v24.18.0). Zero `npm install` dependencies required.

```bash
# Start the game server (http://127.0.0.1:4173)
npm start

# Run automated unit tests
npm test
```

Open `http://127.0.0.1:4173` in your browser and click **DIVE INTO THE OCEAN**.

---

## Project Structure

```text
├── index.html                  # Game canvas, HUD overlay, and Base/Gear modals
├── server.mjs                  # Zero-dependency local HTTP static server
├── package.json                # npm start / npm test scripts
├── styles/main.css             # Pixel UI styling & layout
├── src/
│   ├── main.js                 # Game loop, input handling, autosave
│   ├── config/gameData.js      # Biomes, materials, enemies, buildings, gear, relics
│   ├── core/
│   │   ├── audio.js            # Retro Web Audio SFX synthesizer
│   │   ├── math.js             # Deterministic Mulberry32 PRNG & vector helpers
│   │   └── state.js            # Progression state, crafting, stats & serialization
│   ├── world/
│   │   ├── worldGen.js         # Procedural 240x180 ocean, shipwrecks, caves, spawns
│   │   └── worldQuery.js       # Tile queries, collisions, minimap exploration grid
│   ├── entities/
│   │   ├── diver.js            # Surface/swim physics, O2, harpoon, gathering
│   │   ├── enemies.js          # Predator/boss AI with windup telegraphs
│   │   └── pickups.js          # Loot drops, rising O2 bubbles, particles, popups
│   ├── rendering/
│   │   ├── sprites.js          # 16-bit pixel sprite matrices & canvas cache
│   │   ├── renderer.js         # 480x270 integer pixel renderer & depth lighting
│   │   └── minimap.js          # Explored fog-of-war minimap & radar pings
│   └── ui/
│       └── hud.js              # HUD bars, resource strip, Base/Gear/Relics UI
└── tests/
    └── gameLogic.test.js       # World reachability, progression, combat & sprite tests
```
