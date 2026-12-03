package com.lapstore.catalog.repo;

import java.util.List;
import java.util.Locale;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Repository;

import com.lapstore.catalog.dto.ProductSearchFilter;
import com.lapstore.catalog.dto.SpecChoices;

import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import jakarta.persistence.TypedQuery;

/**
 * Tìm sản phẩm theo từ khóa, hãng và thông số, phân trang. Điều kiện được ghép động và chỉ
 * có tham số khi người dùng
 * thật sự lọc: Oracle coi chuỗi rỗng là NULL nên kiểu "(:q = '' or ...)" sẽ cho
 * kết quả sai.
 */
@Repository
public class ProductSearchRepository {
    private static final String FROM = " from ProductVariant v join v.product p join p.brand b";

    @PersistenceContext
    private EntityManager em;

    public SpecChoices filterChoices() {
        String activeVariants = " from ProductVariant v join v.product p join p.brand b "
                + "where p.status = 'ACTIVE' and p.deletedAt is null and v.status = 'ACTIVE' and b.active = true";
        List<SpecChoices.Choice> cpus = em.createQuery(
                "select distinct v.cpu" + activeVariants + " and v.cpu is not null order by v.cpu", String.class)
                .getResultList().stream().map(value -> new SpecChoices.Choice(value, value)).toList();
        List<SpecChoices.Choice> gpus = em.createQuery(
                "select distinct v.gpu" + activeVariants + " and v.gpu is not null order by v.gpu", String.class)
                .getResultList().stream().map(value -> new SpecChoices.Choice(value, value)).toList();
        List<SpecChoices.Choice> rams = em.createQuery(
                "select distinct v.ramGb" + activeVariants + " order by v.ramGb", Integer.class)
                .getResultList().stream().map(value -> new SpecChoices.Choice(value.toString(), value + " GB")).toList();
        List<SpecChoices.Choice> storages = em.createQuery(
                "select distinct v.storageGb" + activeVariants + " order by v.storageGb", Integer.class)
                .getResultList().stream().map(value -> new SpecChoices.Choice(value.toString(), storageLabel(value)))
                .toList();
        return new SpecChoices(cpus, gpus, rams, storages);
    }

    /** @param q null = không lọc theo tên; @param brand null = mọi hãng */
    public Page<ProductRow> search(String q, String brand, ProductSearchFilter filter, Pageable pageable) {
        StringBuilder where = new StringBuilder(
                " where p.status = 'ACTIVE' and p.deletedAt is null and v.status = 'ACTIVE' and b.active = true");
        if (q != null)
            where.append(" and lower(p.name) like :pattern");
        if (brand != null)
            where.append(" and b.name = :brand");
        if (filter.minPrice() != null)
            where.append(" and v.currentPrice >= :minPrice");
        if (filter.maxPrice() != null)
            where.append(" and v.currentPrice <= :maxPrice");
        if (filter.cpu() != null)
            where.append(" and v.cpu = :cpu");
        if (filter.gpu() != null)
            where.append(" and v.gpu = :gpu");
        if (filter.ramGb() != null)
            where.append(" and v.ramGb = :ramGb");
        if (filter.storageGb() != null)
            where.append(" and v.storageGb = :storageGb");
        if (filter.inStock())
            where.append(" and exists (select ib.id.variantId from InventoryBalance ib "
                    + "where ib.id.variantId = v.id and ib.branch.active = true and ib.onHand > ib.heldQty)");

        TypedQuery<ProductRow> data = em.createQuery(
                "select new com.lapstore.catalog.repo.ProductRow(p.id, p.name, b.name, p.thumbnailUrl, min(v.currentPrice))"
                        + FROM + where + " group by p.id, p.name, b.name, p.thumbnailUrl order by p.name, p.id",
                ProductRow.class);
        TypedQuery<Long> count = em.createQuery("select count(distinct p.id)" + FROM + where, Long.class);
        if (q != null) {
            String pattern = "%" + q.toLowerCase(Locale.ROOT) + "%";
            data.setParameter("pattern", pattern);
            count.setParameter("pattern", pattern);
        }
        if (brand != null) {
            data.setParameter("brand", brand);
            count.setParameter("brand", brand);
        }
        if (filter.minPrice() != null) {
            data.setParameter("minPrice", filter.minPrice());
            count.setParameter("minPrice", filter.minPrice());
        }
        if (filter.maxPrice() != null) {
            data.setParameter("maxPrice", filter.maxPrice());
            count.setParameter("maxPrice", filter.maxPrice());
        }
        if (filter.cpu() != null) {
            data.setParameter("cpu", filter.cpu());
            count.setParameter("cpu", filter.cpu());
        }
        if (filter.gpu() != null) {
            data.setParameter("gpu", filter.gpu());
            count.setParameter("gpu", filter.gpu());
        }
        if (filter.ramGb() != null) {
            data.setParameter("ramGb", filter.ramGb());
            count.setParameter("ramGb", filter.ramGb());
        }
        if (filter.storageGb() != null) {
            data.setParameter("storageGb", filter.storageGb());
            count.setParameter("storageGb", filter.storageGb());
        }
        data.setFirstResult((int) pageable.getOffset()).setMaxResults(pageable.getPageSize());
        List<ProductRow> rows = data.getResultList();
        return new PageImpl<>(rows, pageable, count.getSingleResult());
    }

    private static String storageLabel(int gb) {
        return gb >= 1024 && gb % 1024 == 0 ? (gb / 1024) + " TB" : gb + " GB";
    }
}
