package com.rightfit.rightfit_gym.service;

import com.rightfit.rightfit_gym.entity.*;
import com.rightfit.rightfit_gym.repository.*;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.util.List;
import java.util.Map;

@Service
public class WorkoutService {
    private final WorkoutPlanRepository workoutRepo;
    private final ExerciseRepository exerciseRepo;

    public WorkoutService(WorkoutPlanRepository workoutRepo, ExerciseRepository exerciseRepo){
        this.workoutRepo=workoutRepo; this.exerciseRepo=exerciseRepo;
    }

    public List<WorkoutPlan> getPlans(){return workoutRepo.findAll();}
    public WorkoutPlan savePlan(WorkoutPlan plan){return workoutRepo.save(plan);}
    
    public WorkoutPlan updatePlan(Long id, WorkoutPlan body){
        WorkoutPlan p = workoutRepo.findById(id).orElseThrow(()->new RuntimeException("Workout plan not found"));
        p.setTitle(body.getTitle());
        p.setDayLabel(body.getDayLabel());
        p.setGoal(body.getGoal());
        p.setLevel(body.getLevel());
        p.setImageUrl(body.getImageUrl());
        p.setActive(body.getActive());
        return workoutRepo.save(p);
    }

    public Exercise saveExercise(Long planId, Exercise exercise){
        WorkoutPlan plan=workoutRepo.findById(planId).orElseThrow(()->new RuntimeException("Workout plan not found"));
        exercise.setWorkoutPlan(plan);
        return exerciseRepo.save(exercise);
    }
    public Map<String,Object> getPlanDetails(Long planId){
        WorkoutPlan plan=workoutRepo.findById(planId).orElseThrow(()->new RuntimeException("Workout plan not found"));
        return Map.of("plan", plan, "exercises", exerciseRepo.findByWorkoutPlanIdOrderByDisplayOrderAsc(planId));
    }
    
    @Transactional
    public void deletePlan(Long id){workoutRepo.deleteById(id);}
}
