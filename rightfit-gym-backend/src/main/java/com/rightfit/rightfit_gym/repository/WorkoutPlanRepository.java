package com.rightfit.rightfit_gym.repository;

import com.rightfit.rightfit_gym.entity.WorkoutPlan;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;

public interface WorkoutPlanRepository extends JpaRepository<WorkoutPlan, Long> {
    Optional<WorkoutPlan> findByTitle(String title);
}
