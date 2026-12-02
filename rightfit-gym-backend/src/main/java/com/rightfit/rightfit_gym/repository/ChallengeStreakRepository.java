package com.rightfit.rightfit_gym.repository;

import com.rightfit.rightfit_gym.entity.ChallengeStreak;
import com.rightfit.rightfit_gym.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;

public interface ChallengeStreakRepository extends JpaRepository<ChallengeStreak, Long> {
    Optional<ChallengeStreak> findByUser(User user);
}
