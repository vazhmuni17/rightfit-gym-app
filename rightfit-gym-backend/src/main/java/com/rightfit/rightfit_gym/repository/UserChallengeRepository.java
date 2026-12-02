package com.rightfit.rightfit_gym.repository;

import com.rightfit.rightfit_gym.entity.UserChallenge;
import com.rightfit.rightfit_gym.entity.User;
import com.rightfit.rightfit_gym.entity.Challenge;
import com.rightfit.rightfit_gym.entity.enums.ChallengeStatus;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;

public interface UserChallengeRepository extends JpaRepository<UserChallenge, Long> {
    List<UserChallenge> findByUserAndStatus(User user, ChallengeStatus status);
    Optional<UserChallenge> findByUserAndChallenge(User user, Challenge challenge);
    List<UserChallenge> findByUser(User user);
}
