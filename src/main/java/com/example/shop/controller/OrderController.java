package com.example.shop.controller;

import com.example.shop.dto.request.CreateOrderRequest;
import com.example.shop.dto.response.ApiResponse;
import com.example.shop.dto.response.OrderHistoryResponse;
import com.example.shop.dto.response.OrderResponse;
import com.example.shop.service.OrderService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/orders")
@CrossOrigin(origins = "*")
@RequiredArgsConstructor
public class OrderController {

    private final OrderService orderService;

    @PostMapping("/create")
    public ResponseEntity<ApiResponse<OrderResponse>> createOrder(@RequestBody CreateOrderRequest request) {
        try {
            OrderResponse response = orderService.createOrder(
                    request.getUserId(),
                    request.getCardId(),
                    request.getItems()
            );
            return ResponseEntity.ok(new ApiResponse<>(true, response.getMessage(), response));
        } catch (Exception e) {
            return ResponseEntity.badRequest().body(new ApiResponse<>(false, e.getMessage(), null));
        }
    }

    @GetMapping("/user/{userId}")
    public ResponseEntity<ApiResponse<List<OrderHistoryResponse>>> getUserOrders(@PathVariable Long userId) {
        List<OrderHistoryResponse> orders = orderService.getUserOrderHistory(userId);
        return ResponseEntity.ok(new ApiResponse<>(true, "Buyurtmalar tarixi", orders));
    }

    @DeleteMapping("/{orderId}/user/{userId}")
    public ResponseEntity<ApiResponse<String>> deleteOrder(
            @PathVariable Long orderId,
            @PathVariable Long userId) {
        try {
            orderService.deleteOrderHistory(userId, orderId);
            return ResponseEntity.ok(new ApiResponse<>(true, "Buyurtma o'chirildi", null));
        } catch (Exception e) {
            return ResponseEntity.badRequest().body(new ApiResponse<>(false, e.getMessage(), null));
        }
    }
}
