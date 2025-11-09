package com.example.shop.service;

import com.example.shop.dto.request.CardRequest;
import com.example.shop.dto.response.CardResponse;
import com.example.shop.entity.Card;
import com.example.shop.entity.User;
import com.example.shop.repository.CardRepository;
import com.example.shop.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;

@Service
@RequiredArgsConstructor
public class CardService {

    private final CardRepository cardRepo;
    private final UserRepository userRepo;

    public CardResponse addCard(Long userId, CardRequest request) {
        User user = userRepo.findById(userId)
                .orElseThrow(() -> new RuntimeException("Foydalanuvchi topilmadi"));

        Card card = new Card();
        card.setUser(user);
        card.setCardNumber(request.getCardNumber());
        card.setExpiryDate(request.getExpiryDate());
        card.setBalance(request.getBalance());
        card.setCreatedAt(LocalDateTime.now());

        Card savedCard = cardRepo.save(card);

        return new CardResponse(
                savedCard.getId(),
                maskCardNumber(savedCard.getCardNumber()),
                savedCard.getExpiryDate(),
                savedCard.getBalance()
        );
    }

    public List<Card> getUserCards(Long userId) {
        return cardRepo.findByUserId(userId);
    }

    private String maskCardNumber(String cardNumber) {
        if (cardNumber.length() == 16) {
            return "**** **** **** " + cardNumber.substring(12);
        }
        return cardNumber;
    }

    public void deleteCard(Long cardId) {
        cardRepo.deleteById(cardId);
    }
}
