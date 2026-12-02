package com.rightfit.rightfit_gym.repository;

import com.rightfit.rightfit_gym.entity.Challenge;
import com.rightfit.rightfit_gym.entity.enums.ChallengePeriod;
import org.springframework.data.jpa.repository.JpaRepository;
import java.time.LocalDateTime;
import java.util.List;

public interface ChallengeRepository extends JpaRepository<Challenge, Long> {
    List<Challenge> findByPeriodAndEndDateAfter(ChallengePeriod period, LocalDateTime date);
    List<Challenge> findByIsAiGeneratedTrueAndEndDateAfter(LocalDateTime date);
}
