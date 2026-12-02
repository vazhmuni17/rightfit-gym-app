package com.rightfit.rightfit_gym.repository;

import com.rightfit.rightfit_gym.entity.PersonalBest;
import com.rightfit.rightfit_gym.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;

public interface PersonalBestRepository extends JpaRepository<PersonalBest, Long> {
    List<PersonalBest> findByUser(User user);
    Optional<PersonalBest> findByUserAndActivityName(User user, String activityName);
}
