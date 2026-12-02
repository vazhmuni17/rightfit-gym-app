package com.rightfit.rightfit_gym.repository;

import com.rightfit.rightfit_gym.entity.Notification;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface NotificationRepository extends JpaRepository<Notification, Long> {

    List<Notification> findByUserId(Long userId);
    long countByUserIdAndReadStatusFalse(Long userId);
    List<Notification> findByUserIdAndReadStatusFalse(Long userId);

}
