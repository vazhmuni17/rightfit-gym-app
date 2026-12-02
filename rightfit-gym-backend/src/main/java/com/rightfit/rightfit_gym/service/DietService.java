package com.rightfit.rightfit_gym.service;

import com.rightfit.rightfit_gym.entity.*;
import com.rightfit.rightfit_gym.repository.*;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.util.List;
import java.util.Map;

@Service
public class DietService {
    private final DietPlanRepository dietRepo;
    private final DietMealRepository mealRepo;

    public DietService(DietPlanRepository dietRepo, DietMealRepository mealRepo){
        this.dietRepo=dietRepo; this.mealRepo=mealRepo;
    }

    public List<DietPlan> getPlans(){return dietRepo.findAll();}
    public DietPlan savePlan(DietPlan plan){return dietRepo.save(plan);}
    
    public DietPlan updatePlan(Long id, DietPlan body){
        DietPlan p = dietRepo.findById(id).orElseThrow(()->new RuntimeException("Diet plan not found"));
        p.setTitle(body.getTitle());
        p.setDayLabel(body.getDayLabel());
        p.setTargetCalories(body.getTargetCalories());
        p.setProtein(body.getProtein());
        p.setCarbs(body.getCarbs());
        p.setFats(body.getFats());
        p.setImageUrl(body.getImageUrl());
        p.setActive(body.getActive());
        return dietRepo.save(p);
    }

    public DietMeal saveMeal(Long planId, DietMeal meal){
        DietPlan plan=dietRepo.findById(planId).orElseThrow(()->new RuntimeException("Diet plan not found"));
        meal.setDietPlan(plan);
        return mealRepo.save(meal);
    }
    public Map<String,Object> getPlanDetails(Long planId){
        DietPlan plan=dietRepo.findById(planId).orElseThrow(()->new RuntimeException("Diet plan not found"));
        return Map.of("plan", plan, "meals", mealRepo.findByDietPlanId(planId));
    }

    @Transactional
    public void deletePlan(Long id){dietRepo.deleteById(id);}
}
