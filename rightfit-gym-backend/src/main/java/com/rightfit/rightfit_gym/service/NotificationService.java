package com.rightfit.rightfit_gym.service;
import com.rightfit.rightfit_gym.entity.User;
import java.util.List;

import org.springframework.stereotype.Service;

import com.rightfit.rightfit_gym.entity.Notification;

import com.rightfit.rightfit_gym.repository.NotificationRepository;
import com.rightfit.rightfit_gym.repository.UserRepository;

@Service
public class NotificationService {

    private final NotificationRepository notificationRepo;
    private final UserRepository userRepo;

    public NotificationService(NotificationRepository notificationRepo,
                               UserRepository userRepo) {
        this.notificationRepo = notificationRepo;
        this.userRepo = userRepo;
    }

    // Send notification
    public Notification sendToUser(Long userId, Notification notification) {

        User user = userRepo.findById(userId)
                .orElseThrow(() -> new RuntimeException("User not found"));

        notification.setUser(user);
        notification.setReadStatus(false);
        if (notification.getCreatedAt() == null) {
            notification.setCreatedAt(java.time.LocalDateTime.now());
        }

        return notificationRepo.save(notification);
    }

    // User notifications
    public List<Notification> myNotifications(String mobile) {

        User user = userRepo.findByMobile(mobile)
                .orElseThrow(() -> new RuntimeException("User not found"));

        return notificationRepo.findByUserId(user.getId());
    }




    public Notification markAsRead(Long id) {
        Notification notification = notificationRepo.findById(id)
                .orElseThrow(() -> new RuntimeException("Notification not found"));

        notification.setReadStatus(true);
        return notificationRepo.save(notification);
    }

    public void markAllAsRead(String mobile) {
        User user = userRepo.findByMobile(mobile)
                .orElseThrow(() -> new RuntimeException("User not found"));
                
        List<Notification> unread = notificationRepo.findByUserIdAndReadStatusFalse(user.getId());
        unread.forEach(n -> n.setReadStatus(true));
        notificationRepo.saveAll(unread);
    }

public void deleteNotification(Long id) {
    Notification notification = notificationRepo.findById(id)
            .orElseThrow(() -> new RuntimeException("Notification not found"));

    notificationRepo.delete(notification);
}

    // Admin - All notifications
    public List<Notification> all() {
        return notificationRepo.findAll();
    }
}