-- Bảng inventory_balance (module B: Kho và phân phối). Chạy bằng user LAPSTORE.
SET DEFINE OFF
SET SQLBLANKLINES ON
CREATE TABLE inventory_balance (
  variant_id NUMBER(19) NOT NULL,
  branch_id NUMBER(19) NOT NULL,
  on_hand NUMBER(10) NOT NULL,
  held_qty NUMBER(10) NOT NULL,
  version NUMBER(10) DEFAULT 0 NOT NULL,
  updated_at TIMESTAMP WITH TIME ZONE,
  CONSTRAINT pk_inventory_balance PRIMARY KEY (variant_id, branch_id),
  CONSTRAINT ck_inventory_balance_on_hand CHECK (on_hand >= 0),
  CONSTRAINT ck_inventory_balance_held_qty CHECK (held_qty >= 0),
  CONSTRAINT ck_inventory_balance_1 CHECK (held_qty <= on_hand)
);
