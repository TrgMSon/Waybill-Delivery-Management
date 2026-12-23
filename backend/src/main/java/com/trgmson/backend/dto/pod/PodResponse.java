package com.trgmson.backend.dto.pod;

import java.time.Instant;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@AllArgsConstructor
@NoArgsConstructor
@Data
@Builder
public class PodResponse {
    private Long id;
    private Long shipmentId;
    private Long driverId;
    private String imageUrl;
    private String receiverName;
    private String note;
    private Instant deliveredAt;
}
