package com.trgmson.backend.controller;

import java.time.LocalDate;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.data.web.PageableDefault;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import com.trgmson.backend.common.ApiResponse;
import com.trgmson.backend.dto.cod.CodSettlementRequest;
import com.trgmson.backend.dto.cod.CodSettlementResponse;
import com.trgmson.backend.model.User;
import com.trgmson.backend.service.CodService;

import jakarta.validation.Valid;

@RestController
@RequestMapping("/api/cod/settlements")
public class CodController {
    private final CodService codService;

    public CodController(CodService codService) {
        this.codService = codService;
    }

    @PostMapping("/my")
    @PreAuthorize("hasRole('DRIVER')")
    public ResponseEntity<ApiResponse<CodSettlementResponse>> submitMySettlement(
            @Valid @RequestBody CodSettlementRequest request,
            @AuthenticationPrincipal User currentUser) {
        CodSettlementResponse settlement = codService.submitSettlement(request, currentUser);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.<CodSettlementResponse>builder()
                        .success(true)
                        .statusCode(HttpStatus.CREATED.value())
                        .message("Nộp đối soát COD thành công")
                        .data(settlement)
                        .build());
    }

    @GetMapping("/my")
    @PreAuthorize("hasRole('DRIVER')")
    public ResponseEntity<ApiResponse<Page<CodSettlementResponse>>> getMySettlements(
            @RequestParam(required = false) LocalDate settlementDate,
            @PageableDefault(size = 20, sort = "settlementDate", direction = Sort.Direction.DESC) Pageable pageable,
            @AuthenticationPrincipal User currentUser) {
        Page<CodSettlementResponse> settlements =
                codService.getMySettlements(settlementDate, pageable, currentUser);
        return ResponseEntity.ok(ApiResponse.success("Lấy lịch sử đối soát COD thành công", settlements));
    }

    @GetMapping
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<Page<CodSettlementResponse>>> getSettlements(
            @RequestParam(required = false) Long driverId,
            @RequestParam(required = false) LocalDate settlementDate,
            @PageableDefault(size = 20, sort = "settlementDate", direction = Sort.Direction.DESC) Pageable pageable) {
        Page<CodSettlementResponse> settlements =
                codService.getSettlements(driverId, settlementDate, pageable);
        return ResponseEntity.ok(ApiResponse.success("Lấy danh sách đối soát COD thành công", settlements));
    }
}
