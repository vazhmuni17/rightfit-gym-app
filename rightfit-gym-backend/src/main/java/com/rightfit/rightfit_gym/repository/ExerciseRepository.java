package com.rightfit.rightfit_gym.repository;

import com.rightfit.rightfit_gym.entity.Exercise;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface ExerciseRepository extends JpaRepository<Exercise, Long> {

    List<Exercise> findByWorkoutPlanIdOrderByDisplayOrderAsc(Long workoutPlanId);

}
