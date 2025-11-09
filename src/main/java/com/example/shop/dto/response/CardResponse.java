package com.example.shop.dto.response;

import lombok.AllArgsConstructor;
import lombok.Data;

@Data
@AllArgsConstructor
public class CardResponse {
    private Long id;
    private String cardNumber; // Masked
    private String expiryDate;
    private Double balance;
}