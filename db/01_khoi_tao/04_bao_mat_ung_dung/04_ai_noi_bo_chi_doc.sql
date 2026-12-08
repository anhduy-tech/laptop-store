-- Run as SYS in PDB LAPTOP. Define AI_PWD_SALES/CONSULT/WAREHOUSE/ADMIN first.
-- Idempotent setup only: no business rows are changed. Runtime identities receive SELECT on projections only.
SET ECHO OFF
SET VERIFY OFF
SET FEEDBACK OFF
SET DEFINE ON
SET SQLBLANKLINES ON
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

CREATE OR REPLACE VIEW lapstore.ai_catalog AS
SELECT p.id product_id, v.id variant_id, p.name product_name, b.name brand_name,
 p.brand_id, p.category_id, v.sku, v.variant_name, v.cpu, v.gpu, v.ram_gb, v.storage_gb,
 c.name color_name, v.warranty_months, v.low_stock_threshold, p.status product_status,
 v.status variant_status, ph.price base_price
FROM lapstore.product p JOIN lapstore.product_variant v ON v.product_id=p.id
JOIN lapstore.brand b ON b.id=p.brand_id JOIN lapstore.color c ON c.id=v.color_id
LEFT JOIN lapstore.price_history ph ON ph.variant_id=v.id AND ph.status='APPROVED'
 AND ph.effective_from<=SYSTIMESTAMP AND (ph.effective_to IS NULL OR ph.effective_to>SYSTIMESTAMP)
 AND NOT EXISTS (SELECT 1 FROM lapstore.price_history n WHERE n.variant_id=v.id AND n.status='APPROVED'
  AND n.effective_from<=SYSTIMESTAMP AND (n.effective_to IS NULL OR n.effective_to>SYSTIMESTAMP)
  AND (n.effective_from>ph.effective_from OR (n.effective_from=ph.effective_from AND n.id>ph.id)))
WHERE p.deleted_at IS NULL;

CREATE OR REPLACE VIEW lapstore.ai_public_catalog AS
SELECT * FROM lapstore.ai_catalog WHERE product_status='ACTIVE' AND variant_status='ACTIVE';

CREATE OR REPLACE VIEW lapstore.ai_branches AS
SELECT id branch_id, name branch_name, address, branch_type FROM lapstore.branch WHERE is_active=TRUE;

CREATE OR REPLACE VIEW lapstore.ai_availability AS
SELECT c.product_id, c.variant_id, c.product_name, c.sku, c.variant_name, c.brand_name, c.cpu, c.gpu, c.ram_gb, c.storage_gb,
 b.branch_id, b.branch_name, GREATEST(0,NVL(i.on_hand,0)-NVL(i.held_qty,0)) available
FROM lapstore.ai_public_catalog c CROSS JOIN lapstore.ai_branches b
LEFT JOIN lapstore.inventory_balance i ON i.variant_id=c.variant_id AND i.branch_id=b.branch_id;

CREATE OR REPLACE VIEW lapstore.ai_inventory AS
SELECT c.product_id, c.variant_id, c.product_name, c.sku, c.variant_name, c.brand_name, c.cpu, c.gpu, c.ram_gb, c.storage_gb,
 b.branch_id, b.branch_name, NVL(i.on_hand,0) on_hand, NVL(i.held_qty,0) held_qty,
 GREATEST(0,NVL(i.on_hand,0)-NVL(i.held_qty,0)) available, c.low_stock_threshold,
 c.product_status, c.variant_status
FROM lapstore.ai_catalog c CROSS JOIN lapstore.ai_branches b
LEFT JOIN lapstore.inventory_balance i ON i.variant_id=c.variant_id AND i.branch_id=b.branch_id;

CREATE OR REPLACE VIEW lapstore.ai_campaigns AS
SELECT id, code, name, discount_type, discount_value, max_discount, min_order_value, priority, is_stackable, end_at
FROM lapstore.campaign WHERE status='ACTIVE' AND start_at<=SYSTIMESTAMP AND end_at>SYSTIMESTAMP;

CREATE OR REPLACE VIEW lapstore.ai_campaign_scopes AS
SELECT s.owner_id campaign_id, s.scope_type, s.target_id, s.is_exclude
FROM lapstore.campaign_scope s JOIN lapstore.ai_campaigns c ON c.id=s.owner_id
WHERE s.owner_type='CAMPAIGN';

CREATE OR REPLACE VIEW lapstore.ai_serials AS
SELECT s.id serial_id, s.serial_number, c.product_id, s.variant_id, c.product_name, c.sku, c.variant_name, c.brand_name, c.cpu, c.gpu, c.ram_gb, c.storage_gb,
 b.branch_id, b.branch_name, s.status, s.warranty_start, s.warranty_end
FROM lapstore.serial_item s JOIN lapstore.ai_catalog c ON c.variant_id=s.variant_id
JOIN lapstore.ai_branches b ON b.branch_id=s.branch_id;

CREATE OR REPLACE VIEW lapstore.ai_receipts AS
SELECT r.id, r.code, b.branch_id, b.branch_name, r.received_at, r.status,
 (SELECT COUNT(*) FROM lapstore.goods_receipt_item i WHERE i.receipt_id=r.id) item_count,
 (SELECT NVL(SUM(i.quantity),0) FROM lapstore.goods_receipt_item i WHERE i.receipt_id=r.id) received_quantity
FROM lapstore.goods_receipt r JOIN lapstore.ai_branches b ON b.branch_id=r.branch_id;

CREATE OR REPLACE VIEW lapstore.ai_transfers AS
SELECT t.id, t.code, f.branch_id from_branch_id, f.branch_name from_branch,
 b.branch_id to_branch_id, b.branch_name to_branch, t.status, t.shipped_at, t.received_at,
 (SELECT COUNT(*) FROM lapstore.stock_transfer_item i WHERE i.transfer_id=t.id) item_count
FROM lapstore.stock_transfer t JOIN lapstore.ai_branches f ON f.branch_id=t.from_branch_id
JOIN lapstore.ai_branches b ON b.branch_id=t.to_branch_id;

CREATE OR REPLACE VIEW lapstore.ai_orders AS
SELECT o.id order_id, o.order_code, o.customer_id, o.customer_name, o.customer_phone,
 o.status, o.payment_status, o.total_amount, o.placed_at, o.completed_at,
 o.fulfill_branch_id branch_id, b.name branch_name, o.channel
FROM lapstore.customer_order o LEFT JOIN lapstore.branch b ON b.id=o.fulfill_branch_id WHERE o.status<>'DRAFT';

CREATE OR REPLACE VIEW lapstore.ai_order_items AS
SELECT i.order_id, i.id order_item_id, c.product_id, i.variant_id, c.product_name, c.sku,
 i.quantity, i.unit_price, i.line_discount, i.line_total
FROM lapstore.order_item i JOIN lapstore.ai_orders o ON o.order_id=i.order_id
JOIN lapstore.ai_catalog c ON c.variant_id=i.variant_id;

CREATE OR REPLACE VIEW lapstore.ai_order_history AS
SELECT h.id, h.order_id, h.to_status, h.changed_at
FROM lapstore.order_status_history h JOIN lapstore.ai_orders o ON o.order_id=h.order_id;

CREATE OR REPLACE VIEW lapstore.ai_payments AS
SELECT p.id, p.order_id, p.method, p.payment_type, p.amount, p.status, p.paid_at
FROM lapstore.payment p JOIN lapstore.ai_orders o ON o.order_id=p.order_id;

CREATE OR REPLACE VIEW lapstore.ai_deliveries AS
SELECT d.order_id, d.carrier_code, d.tracking_code, d.status, d.expected_delivery_at, d.shipped_at, d.delivered_at
FROM lapstore.delivery d JOIN lapstore.ai_orders o ON o.order_id=d.order_id;

CREATE OR REPLACE VIEW lapstore.ai_warranty AS
SELECT w.id, w.code, s.serial_number, s.variant_id, c.product_name, c.sku, s.branch_id, b.name branch_name,
 w.status, w.received_at, w.completed_at, w.in_warranty
FROM lapstore.warranty_claim w JOIN lapstore.serial_item s ON s.id=w.serial_id
JOIN lapstore.ai_catalog c ON c.variant_id=s.variant_id JOIN lapstore.branch b ON b.id=s.branch_id;

CREATE OR REPLACE VIEW lapstore.ai_returns AS
SELECT r.id, r.code, o.order_code, o.branch_id, o.branch_name, r.request_type, r.status, r.requested_at, r.resolved_at
FROM lapstore.return_request r JOIN lapstore.ai_orders o ON o.order_id=r.order_id;

CREATE OR REPLACE VIEW lapstore.ai_order_costs AS
SELECT i.order_id, SUM(s.cost_price) cost_price FROM lapstore.serial_item s
JOIN lapstore.order_item i ON i.id=s.order_item_id GROUP BY i.order_id;

-- SELECT-only identities, not members of LAP_R_ADMIN or other writable application roles.
DECLARE
 n NUMBER;
 PROCEDURE ensure_user(p_user VARCHAR2, p_password VARCHAR2) IS
 BEGIN
  SELECT COUNT(*) INTO n FROM all_users WHERE username=p_user;
  IF n=0 THEN
   EXECUTE IMMEDIATE 'CREATE USER '||p_user||' IDENTIFIED BY "'||p_password||'" PROFILE LAP_APP_PROFILE';
  END IF;
  EXECUTE IMMEDIATE 'GRANT CREATE SESSION TO '||p_user;
 END;
BEGIN
 ensure_user('LAP_AI_SALES','&AI_PWD_SALES');
 ensure_user('LAP_AI_CONSULT','&AI_PWD_CONSULT');
 ensure_user('LAP_AI_WAREHOUSE','&AI_PWD_WAREHOUSE');
 ensure_user('LAP_AI_ADMIN','&AI_PWD_ADMIN');
END;
/
DECLARE
 PROCEDURE allow_view(p_view VARCHAR2, p_user VARCHAR2) IS
 BEGIN EXECUTE IMMEDIATE 'GRANT SELECT ON lapstore.'||p_view||' TO '||p_user; END;
BEGIN
 FOR u IN (SELECT column_value name FROM TABLE(sys.odcivarchar2list('LAP_AI_SALES','LAP_AI_CONSULT','LAP_AI_WAREHOUSE','LAP_AI_ADMIN'))) LOOP
  FOR v IN (SELECT column_value name FROM TABLE(sys.odcivarchar2list('AI_PUBLIC_CATALOG','AI_BRANCHES','AI_AVAILABILITY','AI_CAMPAIGNS','AI_CAMPAIGN_SCOPES'))) LOOP
   allow_view(v.name,u.name);
  END LOOP;
 END LOOP;
 FOR u IN (SELECT column_value name FROM TABLE(sys.odcivarchar2list('LAP_AI_WAREHOUSE','LAP_AI_ADMIN'))) LOOP
  FOR v IN (SELECT column_value name FROM TABLE(sys.odcivarchar2list('AI_CATALOG','AI_INVENTORY','AI_SERIALS','AI_RECEIPTS','AI_TRANSFERS'))) LOOP
   allow_view(v.name,u.name);
  END LOOP;
 END LOOP;
 FOR u IN (SELECT column_value name FROM TABLE(sys.odcivarchar2list('LAP_AI_SALES','LAP_AI_ADMIN'))) LOOP
  FOR v IN (SELECT column_value name FROM TABLE(sys.odcivarchar2list('AI_ORDERS','AI_ORDER_ITEMS','AI_ORDER_HISTORY','AI_PAYMENTS','AI_DELIVERIES','AI_WARRANTY','AI_RETURNS'))) LOOP
   allow_view(v.name,u.name);
  END LOOP;
 END LOOP;
 allow_view('AI_ORDER_COSTS','LAP_AI_ADMIN');
END;
/
PROMPT Internal AI SELECT-only views and users ready.
