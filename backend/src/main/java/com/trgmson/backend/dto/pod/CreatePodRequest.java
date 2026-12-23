package com.trgmson.backend.dto.pod;

import jakarta.validation.constraints.NotBlank;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@AllArgsConstructor
@NoArgsConstructor
@Data
public class CreatePodRequest {
    @NotBlank(message = "Mã đơn hàng không được để trống")
    private Long shipmentId;

    @NotBlank(message = "Mã tài xế không được để trống")
    private Long driverId;

    @NotBlank(message = "Ảnh minh chứng không được để trống")
    private String imageUrl;

    @NotBlank(message = "Tên người nhận không được để trống")
    private String receiverName;

    private String note;
}
