package com.rightfit.rightfit_gym.repository;

import com.rightfit.rightfit_gym.entity.UserBadge;
import com.rightfit.rightfit_gym.entity.User;
import com.rightfit.rightfit_gym.entity.Badge;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;

public interface UserBadgeRepository extends JpaRepository<UserBadge, Long> {
    List<UserBadge> findByUser(User user);
    Optional<UserBadge> findByUserAndBadge(User user, Badge badge);
}
