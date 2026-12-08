package com.lapstore.internalai;

import com.lapstore.internalai.InternalAiPlanner.Request;
import com.lapstore.sales.pricing.PricingEngine;
import com.lapstore.sales.pricing.PricingEngine.CampaignRule;
import com.lapstore.sales.pricing.PricingEngine.Scope;
import java.text.Normalizer;
import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Service;

/** All SQL is application-owned and bound. Returned facts never need a model to rewrite them. */
@Service
public class InternalAiQueries {
    public static final int PAGE_SIZE = 20;
    private static final ZoneId ZONE = ZoneId.of("Asia/Ho_Chi_Minh");
    private final InternalAiDatabase database;
    public record Row(List<String> cells, String href) {}
    public record Result(String title, String summary, List<String> columns, List<Row> rows, long total,
                         int page, String checkedAt) {}
    public record Outcome(Result result, List<Map<String, Object>> selection) {}
    private record Column(String key, String label) {}
    public InternalAiQueries(InternalAiDatabase database) { this.database = database; }

    public Outcome execute(InternalAiAccess access, Request request, List<Map<String, Object>> selection) {
        access.require(request.action());
        return database.read(access, jdbc -> query(jdbc, access, request, selection));
    }

    Outcome query(NamedParameterJdbcTemplate jdbc, InternalAiAccess access, Request r, List<Map<String, Object>> selection) {
        var parameters = new LinkedHashMap<String, Object>();
        Map<String, Object> selected = Map.of();
        if (r.selectionIndex() != null) {
            if (r.selectionIndex() > selection.size()) throw new Clarification("Bạn muốn xem mục nào? Danh sách trước không có vị trí này.");
            selected = selection.get(r.selectionIndex() - 1);
        }
        Long branch = resolveBranch(jdbc, r.branch());
        if(branch==null&&r.useSelectedBranch()) {
            if(selected.containsKey("branch_id"))branch=num(selected,"branch_id");
            else {
                var ids=selection.stream().filter(s->s.containsKey("branch_id")).map(s->num(s,"branch_id")).distinct().toList();
                if(ids.size()!=1)throw new Clarification("Bạn muốn dùng chi nhánh nào trong kết quả trước?");
                branch=ids.getFirst();
            }
        }
        if (branch != null) parameters.put("branch", branch);
        if (r.query() != null) parameters.put("q", like(r.query()));
        if (r.reference() != null) parameters.put("ref", r.reference().toUpperCase(Locale.ROOT));
        if (r.status() != null) parameters.put("status", r.status().toUpperCase(Locale.ROOT));
        String action = r.action();
        return switch (action) {
            case "catalog", "product_count" -> catalog(jdbc, access, r, parameters, selected);
            case "availability", "inventory" -> inventory(jdbc, access, r, parameters, selected);
            case "offers" -> page(jdbc, access, r, "Khuyến mãi đang áp dụng",
                    "SELECT code, name, discount_type, discount_value, min_order_value, max_discount, end_at FROM ai_campaigns",
                    parameters, "code", columns("code:Mã", "name:Chương trình", "discount_type:Loại giảm", "discount_value:Mức giảm", "min_order_value:Đơn tối thiểu", "max_discount:Trần giảm", "end_at:Kết thúc"),
                    "Chỉ áp dụng đúng phạm vi chương trình; trần giảm không phải quà tặng.");
            case "serials" -> {
                String sql = "SELECT * FROM ai_serials WHERE 1=1" + productConditions(r, parameters, selected);
                if (r.reference() != null) sql += " AND UPPER(serial_number)=:ref";
                else if(selected.containsKey("serial_number")){parameters.put("selectedSerial",selected.get("serial_number"));sql+=" AND serial_number=:selectedSerial";}
                if (branch != null) sql += " AND branch_id=:branch";
                if (r.status() != null) sql += " AND status=:status";
                yield page(jdbc, access, r, "Tra cứu serial", sql, parameters, "serial_id DESC",
                        columns("serial_number:Serial", "product_name:Sản phẩm", "sku:SKU", "branch_name:Chi nhánh", "status:Trạng thái", "warranty_start:Bắt đầu BH", "warranty_end:Hết BH"), "");
            }
            case "receipts", "transfers" -> {
                boolean receipt = action.equals("receipts");
                String sql = "SELECT * FROM " + (receipt ? "ai_receipts" : "ai_transfers") + " WHERE 1=1";
                if (r.reference() != null) sql += " AND UPPER(code)=:ref";
                else if(selected.containsKey("code")){parameters.put("selectedCode",selected.get("code"));sql+=" AND code=:selectedCode";}
                if (r.query() != null) sql += " AND LOWER(code) LIKE :q ESCAPE '\\'";
                if (r.status() != null) sql += " AND status=:status";
                if (branch != null) sql += receipt ? " AND branch_id=:branch" : " AND (from_branch_id=:branch OR to_branch_id=:branch)";
                sql += period(r.from(), r.to(), receipt ? "received_at" : "shipped_at", parameters, "date");
                long quantity=jdbc.queryForObject("SELECT NVL(SUM("+(receipt?"received_quantity":"item_count")+"),0) FROM ("+sql+")",parameters,Long.class);
                yield page(jdbc, access, r, receipt ? "Phiếu nhập kho" : "Phiếu chuyển kho", sql, parameters, "id DESC",
                        receipt ? columns("code:Mã phiếu", "branch_name:Chi nhánh", "status:Trạng thái", "item_count:Số dòng cấu hình", "received_quantity:Số máy", "received_at:Ngày nhận")
                                : columns("code:Mã phiếu", "from_branch:Từ kho", "to_branch:Đến kho", "status:Trạng thái", "item_count:Số máy", "shipped_at:Ngày chuyển", "received_at:Ngày nhận"),
                        receipt?"Tổng số máy trong các phiếu phù hợp: "+quantity+".":"Tổng số lượt máy trong các phiếu chuyển phù hợp: "+quantity+".");
            }
            case "orders", "customers" -> {
                String sql = "SELECT * FROM ai_orders WHERE 1=1" + orderConditions(r, parameters, selected);
                if (branch != null) sql += " AND branch_id=:branch";
                sql += period(r.from(), r.to(), "placed_at", parameters, "date");
                if (action.equals("customers")) {
                    sql = "SELECT customer_id, customer_name, customer_phone, COUNT(*) order_count, MAX(placed_at) last_order FROM (" + sql
                            + ") GROUP BY customer_id, customer_name, customer_phone";
                    yield page(jdbc, access, r, "Khách hàng theo đơn hàng", sql, parameters, "last_order DESC, customer_phone",
                            columns("customer_name:Khách hàng", "customer_phone:Số điện thoại", "order_count:Số đơn", "last_order:Đơn gần nhất"),
                            "Thống kê theo thông tin khách trên đơn, không bao gồm đơn nháp.");
                }
                yield page(jdbc, access, r, "Tra cứu đơn hàng", sql, parameters, "placed_at DESC, order_id DESC",
                        columns("order_code:Mã đơn", "customer_name:Khách hàng", "customer_phone:Số điện thoại", "status:Trạng thái", "payment_status:Thanh toán", "total_amount:Tổng tiền", "branch_name:Chi nhánh", "placed_at:Ngày đặt"), "");
            }
            case "order_details" -> orderDetails(jdbc, access, r, parameters, selected);
            case "warranty", "returns" -> {
                boolean warranty = action.equals("warranty");
                String sql = "SELECT * FROM " + (warranty ? "ai_warranty" : "ai_returns") + " WHERE 1=1";
                if (r.reference() != null) sql += warranty ? " AND (UPPER(code)=:ref OR UPPER(serial_number)=:ref)" : " AND (UPPER(code)=:ref OR UPPER(order_code)=:ref)";
                else if(selected.containsKey("code")){parameters.put("selectedCode",selected.get("code"));sql+=" AND code=:selectedCode";}
                else if(!warranty&&selected.containsKey("order_code")){parameters.put("selectedOrder",selected.get("order_code"));sql+=" AND order_code=:selectedOrder";}
                if (r.query() != null) sql += warranty ? " AND (LOWER(product_name) LIKE :q ESCAPE '\\' OR LOWER(sku) LIKE :q ESCAPE '\\')" : " AND LOWER(order_code) LIKE :q ESCAPE '\\'";
                if (r.status() != null) sql += " AND status=:status";
                if (warranty && selected.containsKey("variant_id")) { parameters.put("variant", selected.get("variant_id")); sql += " AND variant_id=:variant"; }
                if (branch != null) sql += " AND branch_id=:branch";
                sql += period(r.from(), r.to(), warranty ? "received_at" : "requested_at", parameters, "date");
                yield page(jdbc, access, r, warranty ? "Tra cứu bảo hành" : "Tra cứu đổi trả", sql, parameters, "id DESC",
                        warranty ? columns("code:Mã bảo hành", "serial_number:Serial", "product_name:Sản phẩm", "status:Trạng thái", "in_warranty:Trong hạn BH", "received_at:Tiếp nhận", "completed_at:Hoàn tất")
                                : columns("code:Mã yêu cầu", "order_code:Đơn hàng", "request_type:Loại", "status:Trạng thái", "branch_name:Chi nhánh", "requested_at:Ngày yêu cầu", "resolved_at:Ngày xử lý"), "");
            }
            case "report", "bestsellers" -> report(jdbc, access, r, parameters);
            default -> throw new IllegalArgumentException("Không có truy vấn cho yêu cầu này");
        };
    }

    private Outcome catalog(NamedParameterJdbcTemplate jdbc, InternalAiAccess access, Request r,
            Map<String, Object> p, Map<String, Object> selected) {
        String stockView = access.warehouse() ? "ai_inventory" : "ai_availability";
        // Aggregate before joining so one configuration appears once even when it exists at multiple branches.
        String sql = "SELECT * FROM (SELECT c.*, NVL(s.available,0) available FROM " + (access.warehouse() ? "ai_catalog" : "ai_public_catalog")
                + " c LEFT JOIN (SELECT variant_id, SUM(available) available FROM " + stockView
                + (p.containsKey("branch") ? " WHERE branch_id=:branch" : "")
                + " GROUP BY variant_id) s ON s.variant_id=c.variant_id) WHERE 1=1" + productConditions(r, p, selected);
        var rules = campaignRules(jdbc);
        var candidates = new ArrayList<Map<String, Object>>();
        jdbc.query(sql, p, rs -> {
            var row = new LinkedHashMap<String, Object>();
            var meta = rs.getMetaData();
            for (int i = 1; i <= meta.getColumnCount(); i++) row.put(meta.getColumnLabel(i).toLowerCase(Locale.ROOT), rs.getObject(i));
            Long price = sellingPrice(row, rules);
            row.put("selling_price", price);
            if (matchesPrice(price, r) && (!r.inStock() || num(row,"available") > 0) && num(row,"available") >= r.minQuantity()) candidates.add(row);
        });
        Comparator<Map<String, Object>> sort = switch (r.sort()) {
            case "price_asc", "price_desc" -> Comparator.comparing(row -> (Long) row.get("selling_price"),
                    Comparator.nullsLast(r.sort().equals("price_desc") ? Comparator.<Long>reverseOrder() : Comparator.<Long>naturalOrder()));
            case "available_asc" -> Comparator.comparingLong(row -> num(row,"available"));
            case "available_desc" -> Comparator.<Map<String, Object>>comparingLong(row -> num(row,"available")).reversed();
            default -> Comparator.<Map<String, Object>>comparingLong(row -> num(row,"variant_id")).reversed();
        };
        candidates.sort(sort.thenComparingLong(row -> num(row,"variant_id")));
        long products = candidates.stream().map(row -> num(row,"product_id")).distinct().count();
        long machines = candidates.stream().mapToLong(row -> num(row,"available")).sum();
        String summary = "Có " + products + " mẫu sản phẩm, " + candidates.size() + " cấu hình; " + machines
                + " máy có thể bán" + (r.branch() == null ? " tại mọi chi nhánh." : " tại " + branchLabel(jdbc, p) + ".")
                + " Giá cho một máy sau campaign, chưa áp voucher và phí giao hàng.";
        return fromRows(access, r, r.action().equals("product_count") ? "Số lượng sản phẩm và cấu hình" : "Sản phẩm và giá bán", summary,
                candidates, columns("product_name:Sản phẩm", "sku:SKU", "variant_name:Cấu hình", "cpu:CPU", "gpu:GPU", "ram_gb:RAM (GB)",
                        "storage_gb:SSD (GB)", "base_price:Giá niêm yết", "selling_price:Giá sau campaign", "available:Có thể bán", "variant_status:Trạng thái"));
    }
    static boolean matchesPrice(Long price, Request r) {
        if (price == null) return r.minPrice() == null && r.maxPrice() == null;
        return (r.minPrice() == null || (r.minExclusive() ? price > r.minPrice() : price >= r.minPrice()))
                && (r.maxPrice() == null || (r.maxExclusive() ? price < r.maxPrice() : price <= r.maxPrice()));
    }
    private Long sellingPrice(Map<String,Object> row, List<CampaignRule> rules) {
        Object base=get(row,"base_price");
        if(base==null)return null;
        long price=((Number)base).longValue();
        var line=new PricingEngine.Line(num(row,"variant_id"),num(row,"variant_id"),num(row,"product_id"),
                num(row,"brand_id"),num(row,"category_id"),price,1);
        return price-PricingEngine.price(List.of(line),rules).campaignDiscount();
    }

    private Outcome inventory(NamedParameterJdbcTemplate jdbc, InternalAiAccess access, Request r,
            Map<String, Object> p, Map<String, Object> selected) {
        boolean full = r.action().equals("inventory");
        String sql = "SELECT * FROM " + (full ? "ai_inventory" : "ai_availability") + " WHERE 1=1" + productConditions(r,p,selected);
        var prices=new LinkedHashMap<Long,Long>();
        boolean priceSort=r.sort().equals("price_asc")||r.sort().equals("price_desc");
        if(r.minPrice()!=null||r.maxPrice()!=null||priceSort) {
            var rules=campaignRules(jdbc);
            var candidates=jdbc.queryForList("SELECT * FROM "+(access.warehouse()?"ai_catalog":"ai_public_catalog")+" WHERE 1=1"+productConditions(r,p,selected),p);
            for(var row:candidates) {
                Long price=sellingPrice(row,rules);
                if(price!=null&&matchesPrice(price,r))prices.put(num(row,"variant_id"),price);
            }
            if(prices.isEmpty())return empty(r,"Không có cấu hình phù hợp khoảng giá đã hỏi.");
            p.put("pricedVariants",prices.keySet());sql+=" AND variant_id IN (:pricedVariants)";
        }
        if (p.containsKey("branch")) sql += " AND branch_id=:branch";
        if (r.inStock()) sql += " AND available>0";
        p.put("minQty", r.minQuantity()); sql += " AND available>=:minQty";
        if (r.lowOnly()) {
            if (!full) throw new Clarification("Tra ngưỡng sắp hết cần quyền kho. Bạn có thể hỏi số máy còn bán được.");
            sql += " AND available<=NVL(low_stock_threshold,0)";
        }
        var totals = jdbc.queryForMap("SELECT COUNT(*) row_count, NVL(SUM(available),0) available"
                + (full ? ", NVL(SUM(on_hand),0) on_hand, NVL(SUM(held_qty),0) held_qty" : "") + " FROM (" + sql + ")",p);
        String summary = "Tổng có thể bán: " + num(totals,"available") + " máy."
                + (full ? " Tồn thực tế: " + num(totals,"on_hand") + "; đang giữ: " + num(totals,"held_qty") + "." : "")
                + " Có thể bán = tồn thực tế − đang giữ. Số liệu tại thời điểm tra cứu.";
        String order = r.sort().equals("available_asc") ? "available ASC, variant_id, branch_id" : "available DESC, variant_id, branch_id";
        var columns=full ? columns("product_name:Sản phẩm", "sku:SKU", "variant_name:Cấu hình", "branch_name:Chi nhánh", "on_hand:Tồn thực tế", "held_qty:Đang giữ", "available:Có thể bán", "low_stock_threshold:Ngưỡng sắp hết", "variant_status:Trạng thái cấu hình")
                : columns("product_name:Sản phẩm", "sku:SKU", "variant_name:Cấu hình", "branch_name:Chi nhánh", "available:Có thể bán");
        if(priceSort) {
            var rows=jdbc.queryForList(sql,p);
            Comparator<Map<String,Object>> comparator=Comparator.comparingLong(row->prices.get(num(row,"variant_id")));
            if(r.sort().equals("price_desc"))comparator=comparator.reversed();
            rows.sort(comparator.thenComparingLong(row->num(row,"variant_id")).thenComparingLong(row->num(row,"branch_id")));
            rows.forEach(row->row.put("selling_price",prices.get(num(row,"variant_id"))));
            var priceColumns=new ArrayList<>(columns);priceColumns.add(new Column("selling_price","Giá sau campaign"));
            return fromRows(access,r,full?"Tồn kho chi tiết":"Số máy có thể bán",summary,rows,priceColumns);
        }
        return page(jdbc,access,r,full?"Tồn kho chi tiết":"Số máy có thể bán",sql,p,order,columns,summary);
    }

    private Outcome orderDetails(NamedParameterJdbcTemplate jdbc, InternalAiAccess access, Request r,
            Map<String, Object> p, Map<String, Object> selected) {
        String reference = r.reference();
        if (reference == null && selected.containsKey("order_code")) reference = String.valueOf(selected.get("order_code"));
        if (reference == null) throw new Clarification("Bạn cho tôi mã đơn cần kiểm tra nhé.");
        p.put("ref", reference.toUpperCase(Locale.ROOT));
        var orders = jdbc.queryForList("SELECT * FROM ai_orders WHERE UPPER(order_code)=:ref",p);
        if (orders.isEmpty()) return empty(r,"Không tìm thấy đơn hàng này.");
        var o = orders.getFirst(); p.put("orderId",num(o,"order_id"));
        String summary = "Đơn " + value(o,"order_code") + "; khách: " + value(o,"customer_name") + "; SĐT: " + value(o,"customer_phone")
                + "; trạng thái: " + value(o,"status") + "; thanh toán: " + value(o,"payment_status") + "; tổng: " + money(num(o,"total_amount")) + ".";
        var events = jdbc.queryForList("SELECT to_status, changed_at FROM ai_order_history WHERE order_id=:orderId ORDER BY changed_at, id",p);
        if (!events.isEmpty()) summary += "\nLịch sử: " + events.stream().map(e -> value(e,"to_status") + " (" + value(e,"changed_at") + ")").collect(java.util.stream.Collectors.joining(" → "));
        var payments = jdbc.queryForList("SELECT method, amount, status FROM ai_payments WHERE order_id=:orderId ORDER BY id",p);
        if (!payments.isEmpty()) summary += "\nCác khoản thanh toán: " + payments.stream().map(e -> value(e,"method") + " " + money(num(e,"amount")) + " [" + value(e,"status") + "]").collect(java.util.stream.Collectors.joining("; "));
        var deliveries = jdbc.queryForList("SELECT status, tracking_code, expected_delivery_at FROM ai_deliveries WHERE order_id=:orderId",p);
        if (!deliveries.isEmpty()) summary += "\nGiao hàng: " + value(deliveries.getFirst(),"status") + "; vận đơn: " + value(deliveries.getFirst(),"tracking_code") + "; dự kiến: " + value(deliveries.getFirst(),"expected_delivery_at");
        return page(jdbc,access,r,"Chi tiết đơn " + reference,"SELECT * FROM ai_order_items WHERE order_id=:orderId",p,"order_item_id",
                columns("product_name:Sản phẩm", "sku:SKU", "quantity:Số lượng", "unit_price:Đơn giá", "line_discount:Giảm giá", "line_total:Thành tiền"), summary);
    }

    private Outcome report(NamedParameterJdbcTemplate jdbc, InternalAiAccess access, Request r, Map<String,Object> p) {
        if (r.from() == null) throw new Clarification("Bạn muốn xem báo cáo từ ngày nào đến ngày nào?");
        String where = " WHERE o.status='COMPLETED'" + period(r.from(),r.to(),"o.completed_at",p,"period")
                + (p.containsKey("branch") ? " AND o.branch_id=:branch" : "");
        if (r.action().equals("bestsellers")) {
            String sql = "SELECT i.variant_id, i.product_id, i.product_name, i.sku, SUM(i.quantity) quantity, SUM(i.line_total) line_revenue"
                    + " FROM ai_order_items i JOIN ai_orders o ON o.order_id=i.order_id" + where;
            if (r.query() != null) sql += " AND (LOWER(i.product_name) LIKE :q ESCAPE '\\' OR LOWER(i.sku) LIKE :q ESCAPE '\\')";
            sql += " GROUP BY i.variant_id, i.product_id, i.product_name, i.sku";
            return page(jdbc,access,r,"Sản phẩm bán chạy",sql,p,"quantity DESC, variant_id",
                    columns("product_name:Sản phẩm", "sku:SKU", "quantity:Số máy bán", "line_revenue:Thành tiền dòng"),
                    "Kỳ " + r.from() + " đến " + r.to() + ". Chỉ đơn COMPLETED. Thành tiền dòng chưa phân bổ giảm giá cấp đơn và phí giao hàng.");
        }
        String base = " FROM ai_orders o LEFT JOIN ai_order_costs c ON c.order_id=o.order_id";
        String measures = "COUNT(*) orders, NVL(SUM(o.total_amount),0) revenue, NVL(SUM(c.cost_price),0) cost_price, "
                + "NVL(SUM(o.total_amount-NVL(c.cost_price,0)),0) profit";
        var totals = jdbc.queryForMap("SELECT " + measures + base + where,p);
        String summary = "Kỳ " + r.from() + " đến " + r.to() + ": " + num(totals,"orders") + " đơn hoàn tất; doanh thu " + money(num(totals,"revenue"))
                + "; giá vốn " + money(num(totals,"cost_price")) + "; lãi ước tính " + money(num(totals,"profit")) + "."
                + " Doanh thu là tổng tiền đơn COMPLETED theo ngày hoàn tất; giá vốn là tổng giá nhập serial gắn với đơn. Lãi là doanh thu trừ giá vốn, chưa trừ chi phí vận hành.";
        if (r.compareFrom() != null) {
            var compareP = new LinkedHashMap<String,Object>(p);
            String compareWhere = " WHERE o.status='COMPLETED'" + period(r.compareFrom(),r.compareTo(),"o.completed_at",compareP,"compare")
                    + (p.containsKey("branch") ? " AND o.branch_id=:branch" : "");
            var previous = jdbc.queryForMap("SELECT " + measures + base + compareWhere,compareP);
            summary += "\nKỳ so sánh " + r.compareFrom() + " đến " + r.compareTo() + ": " + num(previous,"orders") + " đơn; doanh thu " + money(num(previous,"revenue"))
                    + "; giá vốn " + money(num(previous,"cost_price")) + "; lãi ước tính " + money(num(previous,"profit"))
                    + ". Chênh lệch doanh thu: " + money(num(totals,"revenue")-num(previous,"revenue")) + ".";
        }
        String day = "TRUNC(CAST(o.completed_at AT TIME ZONE 'Asia/Ho_Chi_Minh' AS DATE))";
        String sql = "SELECT " + day + " report_date, o.branch_name, " + measures + base + where + " GROUP BY " + day + ", o.branch_name";
        return page(jdbc,access,r,"Báo cáo doanh thu",sql,p,"report_date DESC, branch_name",
                columns("report_date:Ngày", "branch_name:Chi nhánh", "orders:Số đơn", "revenue:Doanh thu", "cost_price:Giá vốn", "profit:Lãi ước tính"),summary);
    }

    private Outcome page(NamedParameterJdbcTemplate jdbc, InternalAiAccess access, Request r, String title,
            String sql, Map<String,Object> p, String order, List<Column> columns, String summary) {
        long total = jdbc.queryForObject("SELECT COUNT(*) FROM (" + sql + ")", p, Long.class);
        var args = new LinkedHashMap<>(p); args.put("offsetRows",r.page()*PAGE_SIZE); args.put("pageRows",PAGE_SIZE);
        var rows = jdbc.queryForList(sql + " ORDER BY " + order + " OFFSET :offsetRows ROWS FETCH NEXT :pageRows ROWS ONLY",args);
        return render(access,r,title,summary,rows,columns,total);
    }
    private Outcome fromRows(InternalAiAccess access, Request r, String title, String summary, List<Map<String,Object>> all, List<Column> columns) {
        int from = Math.min(all.size(),r.page()*PAGE_SIZE), to = Math.min(all.size(),from+PAGE_SIZE);
        return render(access,r,title,summary,all.subList(from,to),columns,all.size());
    }
    private Outcome render(InternalAiAccess access, Request r, String title, String summary, List<Map<String,Object>> rows, List<Column> columns, long total) {
        var selection = new ArrayList<Map<String,Object>>();
        var rendered = new ArrayList<Row>();
        for (var row : rows) {
            var context = new LinkedHashMap<String,Object>();
            // Local-only references. The planner sends only positions/kinds, never these values, to the model.
            for (String key : List.of("variant_id","product_id","sku","product_name","branch_id","branch_name","order_code","code","serial_number","customer_id","customer_name","customer_phone"))
                if (get(row,key) != null) context.put(key,get(row,key));
            selection.add(context);
            rendered.add(new Row(columns.stream().map(c -> display(row,c.key())).toList(), link(access,row,r.action())));
        }
        if (total==0) summary = "Không tìm thấy dữ liệu phù hợp. " + summary;
        return new Outcome(new Result(title,summary,columns.stream().map(Column::label).toList(),rendered,total,r.page(),
                OffsetDateTime.now(ZONE).format(DateTimeFormatter.ofPattern("HH:mm:ss dd/MM/yyyy"))),selection);
    }
    private Outcome empty(Request r, String message) {
        return new Outcome(new Result("Kết quả tra cứu",message,List.of(),List.of(),0,r.page(),OffsetDateTime.now(ZONE).toString()),List.of());
    }
    private String link(InternalAiAccess a, Map<String,Object> row, String action) {
        if (a.warehouse() && a.portal()!=com.lapstore.config.Portal.ADMIN && get(row,"variant_id")!=null && get(row,"branch_id")!=null)
            return "/staff/warehouse/stock/" + num(row,"variant_id") + "/" + num(row,"branch_id");
        if (a.sales() && !a.admin() && get(row,"order_id")!=null)
            return "/staff/sales/orders/" + num(row,"order_id");
        if (a.admin() && Set.of("report","bestsellers").contains(action)) return "/admin/reports";
        return null;
    }
    private String productConditions(Request r, Map<String,Object> p, Map<String,Object> selected) {
        String sql = "";
        if (r.query()!=null) sql += " AND (LOWER(product_name) LIKE :q ESCAPE '\\' OR LOWER(sku) LIKE :q ESCAPE '\\' OR LOWER(variant_name) LIKE :q ESCAPE '\\')";
        if (r.brand()!=null) { p.put("brand",like(r.brand())); sql += " AND LOWER(brand_name) LIKE :brand ESCAPE '\\'"; }
        if (r.cpu()!=null) { p.put("cpu",like(r.cpu())); sql += " AND LOWER(cpu) LIKE :cpu ESCAPE '\\'"; }
        if (r.gpu()!=null) { p.put("gpu",like(r.gpu())); sql += " AND LOWER(gpu) LIKE :gpu ESCAPE '\\'"; }
        if (r.ramGb()!=null) { p.put("ram",r.ramGb()); sql += " AND ram_gb>=:ram"; }
        if (r.storageGb()!=null) { p.put("storage",r.storageGb()); sql += " AND storage_gb>=:storage"; }
        if (selected.containsKey("variant_id")) { p.put("variant",selected.get("variant_id")); sql += " AND variant_id=:variant"; }
        return sql;
    }
    private String orderConditions(Request r, Map<String,Object> p, Map<String,Object> selected) {
        String sql = "";
        if (r.query()!=null) sql += " AND (LOWER(order_code) LIKE :q ESCAPE '\\' OR LOWER(customer_name) LIKE :q ESCAPE '\\' OR customer_phone LIKE :q ESCAPE '\\'"
                + " OR EXISTS (SELECT 1 FROM ai_order_items search_item WHERE search_item.order_id=ai_orders.order_id"
                + " AND (LOWER(search_item.product_name) LIKE :q ESCAPE '\\' OR LOWER(search_item.sku) LIKE :q ESCAPE '\\')))";
        if (r.reference()!=null) sql += " AND UPPER(order_code)=:ref";
        else if (selected.containsKey("order_code")) { p.put("selectedOrder",selected.get("order_code")); sql += " AND order_code=:selectedOrder"; }
        else if(selected.containsKey("customer_id")){p.put("selectedCustomer",selected.get("customer_id"));sql+=" AND customer_id=:selectedCustomer";}
        else if(selected.containsKey("customer_phone")){p.put("selectedPhone",selected.get("customer_phone"));p.put("selectedName",selected.get("customer_name"));sql+=" AND customer_phone=:selectedPhone AND customer_name=:selectedName";}
        if (r.status()!=null) sql += " AND status=:status";
        return sql;
    }
    private Long resolveBranch(NamedParameterJdbcTemplate jdbc, String name) {
        if (name==null) return null;
        var branches = jdbc.queryForList("SELECT branch_id, branch_name FROM ai_branches", Map.of());
        String normalized=fold(name);
        var exact=branches.stream().filter(b -> fold(value(b,"branch_name")).equals(normalized)).toList();
        var matches=exact.isEmpty()?branches.stream().filter(b -> fold(value(b,"branch_name")).contains(normalized)).toList():exact;
        if (matches.size()!=1) throw new Clarification(matches.isEmpty()?"Không tìm thấy chi nhánh “"+name+"”. Bạn cho tên cụ thể nhé."
                :"Có nhiều chi nhánh phù hợp: "+matches.stream().map(b->value(b,"branch_name")).collect(java.util.stream.Collectors.joining(", "))+". Bạn chọn chi nhánh nào?");
        return num(matches.getFirst(),"branch_id");
    }
    private String branchLabel(NamedParameterJdbcTemplate jdbc, Map<String,Object> p) {
        return jdbc.queryForObject("SELECT branch_name FROM ai_branches WHERE branch_id=:branch",p,String.class);
    }
    private List<CampaignRule> campaignRules(NamedParameterJdbcTemplate jdbc) {
        var scopes=jdbc.queryForList("SELECT * FROM ai_campaign_scopes", Map.of());
        return jdbc.queryForList("SELECT * FROM ai_campaigns",Map.of()).stream().map(c -> new CampaignRule(num(c,"id"),value(c,"code"),value(c,"name"),value(c,"discount_type"),
                num(c,"discount_value"),get(c,"max_discount")==null?null:num(c,"max_discount"),num(c,"min_order_value"),(int)num(c,"priority"),Boolean.TRUE.equals(get(c,"is_stackable")),
                scopes.stream().filter(s->num(s,"campaign_id")==num(c,"id")).map(s->new Scope(value(s,"scope_type"),get(s,"target_id")==null?null:num(s,"target_id"),Boolean.TRUE.equals(get(s,"is_exclude")))).toList())).toList();
    }
    private String period(LocalDate from, LocalDate to, String column, Map<String,Object> p, String prefix) {
        if (from==null) return "";
        p.put(prefix+"Start",from.atStartOfDay(ZONE).toOffsetDateTime()); p.put(prefix+"End",to.plusDays(1).atStartOfDay(ZONE).toOffsetDateTime());
        return " AND "+column+">=:"+prefix+"Start AND "+column+"<:"+prefix+"End";
    }
    private static List<Column> columns(String... entries) {
        return java.util.Arrays.stream(entries).map(e->{String[] parts=e.split(":",2);return new Column(parts[0],parts[1]);}).toList();
    }
    static Object get(Map<String,Object> row, String key) {
        Object value=row.get(key); return value==null?row.get(key.toUpperCase(Locale.ROOT)):value;
    }
    static long num(Map<String,Object> row,String key) { Object value=get(row,key);return value instanceof Number n?n.longValue():0; }
    private static String value(Map<String,Object> row,String key) {
        Object value=get(row,key);
        if (value==null) return "—";
        if (value instanceof java.sql.Timestamp t) return t.toLocalDateTime().format(DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm"));
        if (value instanceof OffsetDateTime t) return t.atZoneSameInstant(ZONE).format(DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm"));
        return String.valueOf(value);
    }
    private static String display(Map<String,Object> row,String key) {
        if (get(row,key)==null) return key.equals("base_price")||key.equals("selling_price")?"Chưa có giá":"—";
        if (Set.of("base_price","selling_price","min_order_value","max_discount","total_amount","unit_price","line_discount","line_total","revenue","cost_price","profit","line_revenue").contains(key)) return money(num(row,key));
        return value(row,key);
    }
    static String fold(String text) { return Normalizer.normalize(text,Normalizer.Form.NFD).replaceAll("\\p{M}","").replace('đ','d').replace('Đ','D').toLowerCase(Locale.ROOT).trim(); }
    private static String like(String text) { return "%"+text.toLowerCase(Locale.ROOT).replace("\\","\\\\").replace("%","\\%").replace("_","\\_")+"%"; }
    private static String money(long amount) { return String.format(Locale.forLanguageTag("vi-VN"),"%,d đ",amount); }
    public static class Clarification extends RuntimeException { public Clarification(String message){super(message);} }
}
