package com.trgmson.backend.dto.cod;

import java.math.BigDecimal;
import java.time.LocalDate;

import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Digits;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class CodSettlementRequest {
    @NotNull(message = "Ngày đối soát không được để trống")
    private LocalDate settlementDate;

    @NotNull(message = "Số tiền đã nộp không được để trống")
    @DecimalMin(value = "0.00", message = "Số tiền đã nộp không được âm")
    @Digits(integer = 13, fraction = 2, message = "Số tiền tối đa 13 chữ số nguyên và 2 chữ số thập phân")
    private BigDecimal submittedAmount;

    @Size(max = 500, message = "Ghi chú tối đa 500 ký tự")
    private String note;
}
