package com.rightfit.rightfit_gym.repository;

import com.rightfit.rightfit_gym.entity.Progress;
import org.springframework.data.jpa.repository.JpaRepository;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

public interface ProgressRepository extends JpaRepository<Progress, Long> {
    List<Progress> findByUserId(Long userId);
    List<Progress> findByUserIdAndProgressDate(Long userId, LocalDate date);
}
