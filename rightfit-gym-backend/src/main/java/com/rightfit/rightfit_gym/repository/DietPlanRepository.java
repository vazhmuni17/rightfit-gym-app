package com.rightfit.rightfit_gym.repository;

import com.rightfit.rightfit_gym.entity.DietPlan;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;

public interface DietPlanRepository extends JpaRepository<DietPlan, Long> {
    Optional<DietPlan> findByTitle(String title);
}
