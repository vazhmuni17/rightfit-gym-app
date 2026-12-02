package com.rightfit.rightfit_gym.controller;

import com.rightfit.rightfit_gym.dto.ProgressRequest;
import com.rightfit.rightfit_gym.service.ProgressService;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import java.util.Map;

@RestController
@RequestMapping("/api/progress")
public class ProgressController {
    private final ProgressService service;
    public ProgressController(ProgressService service){this.service=service;}

    @PostMapping
    public ResponseEntity<?> add(Authentication auth, @RequestBody ProgressRequest request){return ResponseEntity.ok(service.addProgress(auth.getName(), request));}

    @GetMapping("/my")
    public ResponseEntity<?> my(Authentication auth){return ResponseEntity.ok(service.myProgress(auth.getName()));}

    @GetMapping("/photos")
    public ResponseEntity<?> photos(Authentication auth){return ResponseEntity.ok(service.myPhotos(auth.getName()));}

    @PostMapping("/photos")
    public ResponseEntity<?> addPhoto(Authentication auth, @RequestBody Map<String,String> body){
        return ResponseEntity.ok(service.addPhoto(auth.getName(), body.get("imageUrl"), body.get("notes")));
    }
}
