package com.lapstore.sales.service;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import org.junit.jupiter.api.Test;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.lapstore.catalog.domain.Product;
import com.lapstore.catalog.domain.ProductVariant;
import com.lapstore.catalog.repo.PriceHistoryRepository;
import com.lapstore.common.exception.BusinessException;
import com.lapstore.inventory.repo.InventoryBalanceRepository;
import com.lapstore.sales.domain.Cart;
import com.lapstore.sales.domain.CartItem;
import com.lapstore.sales.dto.CartView;

import jakarta.persistence.EntityManager;
import jakarta.persistence.TypedQuery;

class SalesServicesTest {

    @Test
    void detectsOrderedCartTokenForSessionRecovery() {
        EntityManager em = mock(EntityManager.class);
        CartServiceImpl service = new CartServiceImpl(em, mock(PriceHistoryRepository.class),
                mock(InventoryBalanceRepository.class));
        TypedQuery<Long> query = mock(TypedQuery.class);
        when(em.createQuery("select c.id from Cart c where c.cartToken = :t and c.status = 'ORDERED'", Long.class))
                .thenReturn(query);
        when(query.setParameter("t", "11111111-1111-1111-1111-111111111111")).thenReturn(query);
        when(query.setMaxResults(1)).thenReturn(query);
        when(query.getResultList()).thenReturn(List.of(6L));

        assertThat(service.isOrdered("11111111-1111-1111-1111-111111111111")).isTrue();
    }

    @Test
    void cartAddAndViewComputesTotalAndChecksStock() {
        EntityManager em = mock(EntityManager.class);
        PriceHistoryRepository prices = mock(PriceHistoryRepository.class);
        InventoryBalanceRepository balances = mock(InventoryBalanceRepository.class);
        CartServiceImpl service = new CartServiceImpl(em, prices, balances);

        ProductVariant v = sampleVariant(1L, "ThinkPad X1", "i7 / 16GB", 30_000_000L);
        Cart cart = new Cart();
        cart.setCartToken("11111111-1111-1111-1111-111111111111");
        cart.setStatus("ACTIVE");

        TypedQuery<Cart> cartQuery = mock(TypedQuery.class);
        when(em.createQuery(
                "select c from Cart c where c.cartToken = :t and c.status = 'ACTIVE'", Cart.class))
                .thenReturn(cartQuery);
        when(cartQuery.setParameter(eq("t"), any())).thenReturn(cartQuery);
        when(cartQuery.setMaxResults(1)).thenReturn(cartQuery);
        when(cartQuery.getResultList()).thenReturn(List.of(cart));

        TypedQuery<CartItem> existingQuery = mock(TypedQuery.class);
        when(em.createQuery(
                "select i from CartItem i where i.cart.id = :c and i.variant.id = :v", CartItem.class))
                .thenReturn(existingQuery);
        when(existingQuery.setParameter(eq("c"), any())).thenReturn(existingQuery);
        when(existingQuery.setParameter(eq("v"), eq(1L))).thenReturn(existingQuery);
        when(existingQuery.getResultList()).thenReturn(List.of());

        TypedQuery<CartItem> itemsQuery = mock(TypedQuery.class);
        when(em.createQuery(
                "select i from CartItem i join fetch i.variant v join fetch v.product "
                        + "where i.cart.id = :id order by i.id",
                CartItem.class)).thenReturn(itemsQuery);
        when(itemsQuery.setParameter(eq("id"), any())).thenReturn(itemsQuery);

        CartItem ci = new CartItem();
        ci.setCart(cart);
        ci.setVariant(v);
        ci.setQuantity(2);
        when(itemsQuery.getResultList()).thenReturn(List.of(ci));

        when(em.find(ProductVariant.class, 1L)).thenReturn(v);
        when(balances.maxAvailableByVariantId(1L)).thenReturn(3L);
        when(prices.findEffective(eq(1L), any(Instant.class))).thenReturn(List.of());

        service.addItem(cart.getCartToken(), 1L, 2);
        verify(em).persist(any(CartItem.class));

        CartView view = service.view(cart.getCartToken());
        assertThat(view.count()).isEqualTo(2);
        assertThat(view.total()).isEqualTo(60_000_000L);

        assertThatThrownBy(() -> service.addItem(cart.getCartToken(), 1L, 5))
                .isInstanceOf(BusinessException.class);
    }

    @Test
    void cartQuantityUpdateChecksOwnershipAndAvailableStock() {
        EntityManager em = mock(EntityManager.class);
        PriceHistoryRepository prices = mock(PriceHistoryRepository.class);
        InventoryBalanceRepository balances = mock(InventoryBalanceRepository.class);
        CartServiceImpl service = new CartServiceImpl(em, prices, balances);
        String token = "11111111-1111-1111-1111-111111111111";

        Cart cart = mock(Cart.class);
        when(cart.getId()).thenReturn(1L);
        TypedQuery<Cart> cartQuery = mock(TypedQuery.class);
        when(em.createQuery(
                "select c from Cart c where c.cartToken = :t and c.status = 'ACTIVE'", Cart.class))
                .thenReturn(cartQuery);
        when(cartQuery.setParameter(eq("t"), any())).thenReturn(cartQuery);
        when(cartQuery.setMaxResults(1)).thenReturn(cartQuery);
        when(cartQuery.getResultList()).thenReturn(List.of(cart));

        ProductVariant variant = sampleVariant(4L, "ThinkPad X1", "i7 / 16GB", 30_000_000L);
        CartItem item = mock(CartItem.class);
        when(item.getCart()).thenReturn(cart);
        when(item.getVariant()).thenReturn(variant);
        when(em.find(CartItem.class, 9L)).thenReturn(item);
        when(balances.maxAvailableByVariantId(4L)).thenReturn(5L);

        service.updateQuantity(token, 9L, 3);
        verify(item).setQuantity(3);

        assertThatThrownBy(() -> service.updateQuantity(token, 9L, 6))
                .isInstanceOf(BusinessException.class);
        assertThatThrownBy(() -> service.updateQuantity(token, 9L, 11))
                .isInstanceOf(BusinessException.class);
    }

    private static ProductVariant sampleVariant(Long id, String productName, String variantName, long price) {
        Product p = new Product();
        p.setName(productName);
        p.setStatus("ACTIVE");
        ProductVariant v = mock(ProductVariant.class);
        when(v.getId()).thenReturn(id);
        when(v.getProduct()).thenReturn(p);
        when(v.getVariantName()).thenReturn(variantName);
        when(v.getCurrentPrice()).thenReturn(BigDecimal.valueOf(price));
        when(v.getWarrantyMonths()).thenReturn(12);
        when(v.getStatus()).thenReturn("ACTIVE");
        return v;
    }
}
