package com.rightfit.rightfit_gym.controller;

import com.rightfit.rightfit_gym.dto.ApiResponse;
import com.rightfit.rightfit_gym.entity.*;
import com.rightfit.rightfit_gym.service.WorkoutService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/workouts")
public class WorkoutController {
    private final WorkoutService service;
    public WorkoutController(WorkoutService service){this.service=service;}

    @GetMapping public ResponseEntity<?> plans(){return ResponseEntity.ok(service.getPlans());}
    @PostMapping public ResponseEntity<?> create(@RequestBody WorkoutPlan plan){return ResponseEntity.ok(service.savePlan(plan));}
    
    @PutMapping("/{id}")
    public ResponseEntity<?> update(@PathVariable Long id, @RequestBody WorkoutPlan plan){
        return ResponseEntity.ok(service.updatePlan(id, plan));
    }

    @GetMapping("/{id}") public ResponseEntity<?> details(@PathVariable Long id){return ResponseEntity.ok(service.getPlanDetails(id));}
    @PostMapping("/{id}/exercises") public ResponseEntity<?> addExercise(@PathVariable Long id, @RequestBody Exercise exercise){return ResponseEntity.ok(service.saveExercise(id, exercise));}
    
    @DeleteMapping("/{id}") 
    public ResponseEntity<?> delete(@PathVariable Long id){
        service.deletePlan(id); 
        return ResponseEntity.ok(new ApiResponse(true, "Workout plan deleted successfully"));
    }
}
