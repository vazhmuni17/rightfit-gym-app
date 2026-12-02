package com.rightfit.rightfit_gym.repository;

import com.rightfit.rightfit_gym.entity.DietMeal;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface DietMealRepository extends JpaRepository<DietMeal, Long> {

    List<DietMeal> findByDietPlanId(Long dietPlanId);

}
