package com.example.shop.service;// Email Service for Password Reset


import lombok.RequiredArgsConstructor;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class EmailService {

    private final JavaMailSender mailSender;

    public void sendPasswordResetEmail(String toEmail, String token) {
        String resetLink = "http://localhost:3000/reset-password?token=" + token;

        SimpleMailMessage message = new SimpleMailMessage();
        message.setTo(toEmail);
        message.setSubject("Parolni tiklash");
        message.setText("Parolingizni tiklash uchun quyidagi havolaga bosing:\n\n" +
                resetLink + "\n\n" +
                "Bu havola 24 soat davomida amal qiladi.\n\n" +
                "Agar siz bu so'rovni yubormaganingizdan, bu emailni e'tiborsiz qoldiring.");

        mailSender.send(message);
    }
}