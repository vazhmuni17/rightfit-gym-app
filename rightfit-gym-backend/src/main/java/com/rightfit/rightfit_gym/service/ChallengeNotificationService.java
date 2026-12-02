package com.rightfit.rightfit_gym.service;

import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

@Service
@Slf4j
public class ChallengeNotificationService {
    public void sendChallengeNotification(String title, String message, String topic) {
        log.info("Sending notification to topic {}: {} - {}", topic, title, message);
        // Firebase Cloud Messaging logic would go here
    }
}
