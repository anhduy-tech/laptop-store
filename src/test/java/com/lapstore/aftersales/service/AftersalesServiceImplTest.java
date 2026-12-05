package com.lapstore.aftersales.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.List;
import java.util.Optional;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.test.util.ReflectionTestUtils;

import com.lapstore.aftersales.domain.ReturnRequest;
import com.lapstore.aftersales.dto.ReturnCommand;
import com.lapstore.aftersales.repo.ReturnRequestItemRepository;
import com.lapstore.aftersales.repo.ReturnRequestRepository;
import com.lapstore.common.exception.BusinessException;
import com.lapstore.inventory.domain.SerialItem;
import com.lapstore.inventory.repo.InventoryBalanceRepository;
import com.lapstore.inventory.repo.SerialItemRepository;
import com.lapstore.inventory.repo.SerialStatusHistoryRepository;
import com.lapstore.sales.domain.CustomerOrder;
import com.lapstore.sales.domain.OrderItem;
import com.lapstore.sales.repo.CustomerOrderRepository;
import com.lapstore.staff.repo.AppUserRepository;

class AftersalesServiceImplTest {
    private final CustomerOrderRepository orders = mock(CustomerOrderRepository.class);
    private final SerialItemRepository serials = mock(SerialItemRepository.class);
    private final ReturnRequestRepository requests = mock(ReturnRequestRepository.class);
    private final ReturnRequestItemRepository items = mock(ReturnRequestItemRepository.class);
    private final AftersalesServiceImpl service = new AftersalesServiceImpl(orders, serials, requests, items,
            mock(InventoryBalanceRepository.class), mock(SerialStatusHistoryRepository.class),
            mock(AppUserRepository.class), mock(ApplicationEventPublisher.class), 7);

    private CustomerOrder order;
    private SerialItem serial;

    @BeforeEach
    void setUp() {
        order = new CustomerOrder();
        ReflectionTestUtils.setField(order, "id", 1L);
        order.setOrderCode("LS2611-1234");
        order.setStatus("COMPLETED");
        order.setCustomerPhone("0912345678");
        order.setPlacedAt(Instant.now().minus(2, ChronoUnit.DAYS));
        order.setCompletedAt(Instant.now().minus(2, ChronoUnit.DAYS));

        OrderItem item = new OrderItem();
        item.setOrder(order);
        serial = new SerialItem();
        serial.setSerialNumber("SN001");
        serial.setStatus("SOLD");
        serial.setOrderItem(item);
        ReflectionTestUtils.setField(serial, "id", 9L);

        when(orders.findByOrderCodeIgnoreCase("LS2611-1234")).thenReturn(Optional.of(order));
        when(serials.findBySerialNumber("SN001")).thenReturn(Optional.of(serial));
        when(requests.save(any(ReturnRequest.class))).thenAnswer(i -> i.getArgument(0));
    }

    private static ReturnCommand cmd(String phone) {
        return new ReturnCommand("LS2611-1234", phone, "RETURN", "SN001", "Lỗi màn hình");
    }

    @Test
    void createsRequestedRequestWhenEverythingMatches() {
        service.createReturnRequest(cmd("+84912345678")); // +84 coi như 0
        verify(requests).save(any(ReturnRequest.class));
        verify(items).save(any());
    }

    @Test
    void wrongPhoneGivesGenericError() {
        assertThatThrownBy(() -> service.createReturnRequest(cmd("0999999999")))
                .isInstanceOf(BusinessException.class).hasMessageContaining("khớp");
        verify(requests, never()).save(any());
    }

    @Test
    void rejectsOrderNotCompleted() {
        order.setStatus("SHIPPING");
        assertThatThrownBy(() -> service.createReturnRequest(cmd("0912345678")))
                .isInstanceOf(BusinessException.class);
    }

    @Test
    void rejectsPastReturnWindow() {
        order.setCompletedAt(Instant.now().minus(10, ChronoUnit.DAYS));
        assertThatThrownBy(() -> service.createReturnRequest(cmd("0912345678")))
                .isInstanceOf(BusinessException.class).hasMessageContaining("quá hạn");
    }

    @Test
    void rejectsSerialFromAnotherOrder() {
        CustomerOrder other = new CustomerOrder();
        ReflectionTestUtils.setField(other, "id", 2L);
        OrderItem otherItem = new OrderItem();
        otherItem.setOrder(other);
        serial.setOrderItem(otherItem);
        assertThatThrownBy(() -> service.createReturnRequest(cmd("0912345678")))
                .isInstanceOf(BusinessException.class).hasMessageContaining("không thuộc");
    }

    @Test
    void rejectsSerialAlreadyInOpenRequest() {
        when(items.existsOpenRequestForSerial(9L)).thenReturn(true);
        assertThatThrownBy(() -> service.createReturnRequest(cmd("0912345678")))
                .isInstanceOf(BusinessException.class).hasMessageContaining("đang được xử lý");
    }

    @Test
    void digitsTreatsPlus84AsLeadingZero() {
        assertThat(AftersalesServiceImpl.digits("+84 912 345 678")).isEqualTo("0912345678");
        assertThat(AftersalesServiceImpl.digits("0912.345.678")).isEqualTo("0912345678");
    }

    @Test
    void blankReturnStatusSearchesAllRequests() {
        when(requests.search(null)).thenReturn(List.of());
        when(items.findByReturnRequest_IdIn(List.of())).thenReturn(List.of());

        assertThat(service.returns("  ")).isEmpty();

        verify(requests).search(null);
    }
}
