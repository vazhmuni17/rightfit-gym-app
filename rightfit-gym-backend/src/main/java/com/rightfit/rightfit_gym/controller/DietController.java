package com.rightfit.rightfit_gym.controller;

import com.rightfit.rightfit_gym.dto.ApiResponse;
import com.rightfit.rightfit_gym.entity.*;
import com.rightfit.rightfit_gym.service.DietService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/diet")
public class DietController {
    private final DietService service;
    public DietController(DietService service){this.service=service;}

    @GetMapping public ResponseEntity<?> plans(){return ResponseEntity.ok(service.getPlans());}
    @PostMapping public ResponseEntity<?> create(@RequestBody DietPlan plan){return ResponseEntity.ok(service.savePlan(plan));}
    
    @PutMapping("/{id}")
    public ResponseEntity<?> update(@PathVariable Long id, @RequestBody DietPlan plan){
        return ResponseEntity.ok(service.updatePlan(id, plan));
    }

    @GetMapping("/{id}") public ResponseEntity<?> details(@PathVariable Long id){return ResponseEntity.ok(service.getPlanDetails(id));}
    @PostMapping("/{id}/meals") public ResponseEntity<?> addMeal(@PathVariable Long id, @RequestBody DietMeal meal){return ResponseEntity.ok(service.saveMeal(id, meal));}
    
    @DeleteMapping("/{id}") 
    public ResponseEntity<?> delete(@PathVariable Long id){
        service.deletePlan(id); 
        return ResponseEntity.ok(new ApiResponse(true, "Diet plan deleted successfully"));
    }
}
