package com.example.shop.service;


import com.example.shop.dto.request.OrderItemRequest;
import com.example.shop.dto.response.OrderHistoryResponse;
import com.example.shop.dto.response.OrderItemResponse;
import com.example.shop.dto.response.OrderResponse;
import com.example.shop.entity.*;
import com.example.shop.repository.*;
import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class OrderService {

    private final OrderRepository orderRepo;
    private final ProductRepository productRepo;
    private final CardRepository cardRepo;
    private final UserRepository userRepo;

    @Transactional
    public OrderResponse createOrder(Long userId, Long cardId, List<OrderItemRequest> items) {
        User user = userRepo.findById(userId)
                .orElseThrow(() -> new RuntimeException("Foydalanuvchi topilmadi"));

        Card card = cardRepo.findById(cardId)
                .orElseThrow(() -> new RuntimeException("Karta topilmadi"));

        if (!card.getUser().getId().equals(userId)) {
            throw new RuntimeException("Bu karta sizga tegishli emas");
        }

        double totalAmount = 0.0;
        for (OrderItemRequest item : items) {
            Product product = productRepo.findById(item.getProductId())
                    .orElseThrow(() -> new RuntimeException("Mahsulot topilmadi"));

            if (product.getQuantity() < item.getQuantity()) {
                throw new RuntimeException(product.getName() + " uchun yetarli miqdorda mahsulot yo'q");
            }

            totalAmount += product.getPrice() * item.getQuantity();
        }

        if (card.getBalance() < totalAmount) {
            throw new RuntimeException("Kartada yetarli mablag' yo'q. Kerakli: " + totalAmount +
                    ", Mavjud: " + card.getBalance());
        }

        card.setBalance(card.getBalance() - totalAmount);
        cardRepo.save(card);

        Order order = new Order();
        order.setUser(user);
        order.setCard(card);
        order.setTotalAmount(totalAmount);
        order.setStatus("COMPLETED");
        order.setCreatedAt(LocalDateTime.now());

        for (OrderItemRequest item : items) {
            Product product = productRepo.findById(item.getProductId()).get();

            OrderItem orderItem = new OrderItem();
            orderItem.setOrder(order);
            orderItem.setProduct(product);
            orderItem.setQuantity(item.getQuantity());
            orderItem.setPrice(product.getPrice());

            product.setQuantity(product.getQuantity() - item.getQuantity());
            productRepo.save(product);

            if (order.getOrderItems() == null) {
                order.setOrderItems(new ArrayList<>());
            }
            order.getOrderItems().add(orderItem);
        }

        Order savedOrder = orderRepo.save(order);

        return new OrderResponse(
                savedOrder.getId(),
                totalAmount,
                card.getBalance(),
                "Buyurtma muvaffaqiyatli amalga oshirildi",
                savedOrder.getCreatedAt()
        );
    }

    public List<OrderHistoryResponse> getUserOrderHistory(Long userId) {
        List<Order> orders = orderRepo.findByUserIdOrderByCreatedAtDesc(userId);

        return orders.stream()
                .map(order -> {
                    List<OrderItemResponse> itemResponses = order.getOrderItems().stream()
                            .map(item -> new OrderItemResponse(
                                    item.getProduct().getName(),
                                    item.getQuantity(),
                                    item.getPrice()
                            ))
                            .collect(Collectors.toList());

                    return new OrderHistoryResponse(
                            order.getId(),
                            order.getTotalAmount(),
                            order.getStatus(),
                            order.getCreatedAt(),
                            itemResponses
                    );
                })
                .collect(Collectors.toList());
    }
    @Transactional
    public void deleteOrderHistory(Long userId, Long orderId) {
        Order order = orderRepo.findById(orderId)
                .orElseThrow(() -> new RuntimeException("Buyurtma topilmadi"));

        if (!order.getUser().getId().equals(userId)) {
            throw new RuntimeException("Bu buyurtma sizga tegishli emas");
        }

        orderRepo.delete(order);
    }

    public List<Order> getAllOrders() {
        return orderRepo.findAll();
    }
    
   
}
