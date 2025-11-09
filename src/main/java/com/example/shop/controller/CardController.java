package com.example.shop.controller;


import com.example.shop.dto.request.CardRequest;
import com.example.shop.dto.response.ApiResponse;
import com.example.shop.dto.response.CardResponse;
import com.example.shop.entity.Card;
import com.example.shop.service.CardService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/cards")
@CrossOrigin(origins = "*")
@RequiredArgsConstructor
public class CardController {

    private final CardService cardService;

    @PostMapping("/add")
    public ResponseEntity<ApiResponse<CardResponse>> addCard(
            @RequestParam Long userId,
            @RequestBody CardRequest request) {
        try {
            CardResponse response = cardService.addCard(userId, request);
            return ResponseEntity.ok(new ApiResponse<>(true, "Karta qo'shildi", response));
        } catch (Exception e) {
            return ResponseEntity.badRequest().body(new ApiResponse<>(false, e.getMessage(), null));
        }
    }

    @GetMapping("/user/{userId}")
    public ResponseEntity<ApiResponse<List<Card>>> getUserCards(@PathVariable Long userId) {
        List<Card> cards = cardService.getUserCards(userId);
        return ResponseEntity.ok(new ApiResponse<>(true, "Foydalanuvchi kartalari", cards));
    }

    @DeleteMapping("/{cardId}")
    public ResponseEntity<ApiResponse<String>> deleteCard(@PathVariable Long cardId) {
        try {
            cardService.deleteCard(cardId);
            return ResponseEntity.ok(new ApiResponse<>(true, "Karta o'chirildi", null));
        } catch (Exception e) {
            return ResponseEntity.badRequest().body(new ApiResponse<>(false, e.getMessage(), null));
        }
    }
}
