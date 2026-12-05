# Migration Flyway cu (chi de tham khao)
Flyway da bi tat (`spring.flyway.enabled=false`). Cau truc va du lieu nay da duoc tach thanh script trong `db/01_khoi_tao` (V1 -> tao bang theo module, V2/V3/V5/V6 + V10 bo sung -> du lieu theo module).
V4 va V7 duoc gop thang vao lenh CREATE TABLE cua `product_variant` va `attendance`. V8/V9 (anh dai dien) khong con tac dung nen khong chuyen.
