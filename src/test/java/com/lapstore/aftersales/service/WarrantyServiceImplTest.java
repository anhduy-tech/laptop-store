package com.lapstore.aftersales.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import java.time.Instant;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.test.util.ReflectionTestUtils;

import com.lapstore.aftersales.domain.WarrantyClaim;
import com.lapstore.aftersales.repo.WarrantyClaimRepository;
import com.lapstore.common.exception.BusinessException;
import com.lapstore.inventory.domain.SerialItem;
import com.lapstore.inventory.repo.SerialItemRepository;
import com.lapstore.sales.domain.CustomerOrder;
import com.lapstore.sales.domain.OrderItem;
import com.lapstore.staff.domain.AppUser;
import com.lapstore.staff.repo.AppUserRepository;

class WarrantyServiceImplTest {
    private final WarrantyClaimRepository claims = mock(WarrantyClaimRepository.class);
    private final SerialItemRepository serials = mock(SerialItemRepository.class);
    private final AppUserRepository users = mock(AppUserRepository.class);
    private final WarrantyServiceImpl service = new WarrantyServiceImpl(claims, serials, users);

    private SerialItem serial;

    @BeforeEach
    void setUp() {
        CustomerOrder order = new CustomerOrder();
        order.setCustomerPhone("0912345678");
        OrderItem item = new OrderItem();
        item.setOrder(order);
        serial = new SerialItem();
        serial.setSerialNumber("SN001");
        serial.setOrderItem(item);
        serial.setWarrantyEnd(LocalDate.now().plusMonths(6));
        ReflectionTestUtils.setField(serial, "id", 5L);
        when(serials.findBySerialNumber("SN001")).thenReturn(Optional.of(serial));
        when(users.findByUsernameAndDeletedAtIsNull("staff")).thenReturn(Optional.of(mock(AppUser.class)));
    }

    private WarrantyClaim claim(String status) {
        WarrantyClaim c = new WarrantyClaim();
        c.setCode("BH2611-1111");
        c.setStatus(status);
        c.setSerial(serial);
        c.setReceivedAt(Instant.now());
        when(claims.findByCode("BH2611-1111")).thenReturn(Optional.of(c));
        return c;
    }

    @Test
    void submitCreatesReceivedClaimInWarranty() {
        String code = service.submitClaim("SN001", "+84912345678", "Màn hình sọc");
        assertThat(code).startsWith("BH");
        verify(claims).save(any(WarrantyClaim.class));
    }

    @Test
    void wrongPhoneIsRejectedWithGenericMessage() {
        assertThatThrownBy(() -> service.submitClaim("SN001", "0999999999", "lỗi"))
                .isInstanceOf(BusinessException.class).hasMessageContaining("khớp");
        verify(claims, never()).save(any());
    }

    @Test
    void rejectsSecondOpenClaimForSameSerial() {
        when(claims.existsOpenForSerial(5L)).thenReturn(true);
        assertThatThrownBy(() -> service.submitClaim("SN001", "0912345678", "lỗi"))
                .isInstanceOf(BusinessException.class).hasMessageContaining("đang được xử lý");
    }

    @Test
    void expiredWarrantyIsFlaggedOutOfWarranty() {
        serial.setWarrantyEnd(LocalDate.now().minusDays(1));
        service.submitClaim("SN001", "0912345678", "lỗi");
        verify(claims).save(org.mockito.ArgumentMatchers.argThat((WarrantyClaim c) -> !c.isInWarranty()));
    }

    @Test
    void advanceFollowsAllowedTransitions() {
        WarrantyClaim c = claim("RECEIVED");
        assertThatThrownBy(() -> service.advance("BH2611-1111", "REPAIRING", null, null, "staff"))
                .isInstanceOf(BusinessException.class);
        service.advance("BH2611-1111", "DIAGNOSING", null, null, "staff");
        assertThat(c.getStatus()).isEqualTo("DIAGNOSING");
    }

    @Test
    void closingNeedsResolutionAndSetsCompletedAt() {
        WarrantyClaim c = claim("REPAIRING");
        assertThatThrownBy(() -> service.advance("BH2611-1111", "DONE", " ", null, "staff"))
                .isInstanceOf(BusinessException.class);
        service.advance("BH2611-1111", "DONE", "Thay bàn phím", null, "staff");
        assertThat(c.getStatus()).isEqualTo("DONE");
        assertThat(c.getCompletedAt()).isNotNull();
    }

    @Test
    void blankClaimStatusSearchesAllClaims() {
        when(claims.search(null)).thenReturn(List.of());

        assertThat(service.claims("  ")).isEmpty();

        verify(claims).search(null);
    }
}
