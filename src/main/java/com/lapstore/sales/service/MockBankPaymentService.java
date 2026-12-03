package com.lapstore.sales.service;

import com.lapstore.sales.dto.MockBankPaymentView;

public interface MockBankPaymentService {
    MockBankPaymentView view(String orderCode);

    MockBankPaymentView recordOutcome(String orderCode, boolean succeeded);

    MockBankPaymentView retry(String orderCode);
}
