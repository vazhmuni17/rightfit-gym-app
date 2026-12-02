package com.rightfit.rightfit_gym.controller;

import com.rightfit.rightfit_gym.dto.ai.FoodAnalysisResponse;
import com.rightfit.rightfit_gym.service.FoodAiService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

@RestController
@RequestMapping("/api/ai/food")
public class FoodAiController {

    private final FoodAiService foodAiService;

    public FoodAiController(FoodAiService foodAiService) {
        this.foodAiService = foodAiService;
    }

    @PostMapping("/analyse")
    public ResponseEntity<FoodAnalysisResponse> analyseFood(@RequestParam("image") MultipartFile file) {
        return ResponseEntity.ok(foodAiService.analyseFoodImage(file));
    }
}
