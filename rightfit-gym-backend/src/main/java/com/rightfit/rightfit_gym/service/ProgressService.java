package com.rightfit.rightfit_gym.service;

import com.rightfit.rightfit_gym.dto.ProgressRequest;
import com.rightfit.rightfit_gym.entity.*;
import com.rightfit.rightfit_gym.repository.*;
import org.springframework.stereotype.Service;
import java.time.LocalDate;
import java.util.List;

@Service
public class ProgressService {
    private final ProgressRepository progressRepo;
    private final UserRepository userRepo;

    public ProgressService(ProgressRepository progressRepo, UserRepository userRepo){
        this.progressRepo=progressRepo; this.userRepo=userRepo;
    }

    public Progress addProgress(String mobile, ProgressRequest req){
        User user=userRepo.findByMobile(mobile).orElseThrow(()->new RuntimeException("User not found"));
        List<Progress> existing = progressRepo.findByUserIdAndProgressDate(user.getId(), LocalDate.now());
        Progress p = existing.isEmpty() ? new Progress() : existing.get(0);
        if (existing.isEmpty()) {
            p.setUser(user); p.setProgressDate(LocalDate.now());
        }
        if (req.getWeight() != null) p.setWeight(req.getWeight());
        if (req.getBmi() != null) p.setBmi(req.getBmi()); 
        if (req.getChest() != null) p.setChest(req.getChest());
        if (req.getWaist() != null) p.setWaist(req.getWaist());
        if (req.getArms() != null) p.setArms(req.getArms());
        if (req.getImageUrl() != null) p.setImageUrl(req.getImageUrl());
        if (req.getNotes() != null) p.setNotes(req.getNotes());
        return progressRepo.save(p);
    }

    public List<Progress> myProgress(String mobile){
        User user=userRepo.findByMobile(mobile).orElseThrow(()->new RuntimeException("User not found"));
        return progressRepo.findByUserId(user.getId());
    }
    public Progress addPhoto(String mobile, String imageUrl, String notes){
        User user=userRepo.findByMobile(mobile).orElseThrow(()->new RuntimeException("User not found"));
        // Always create a new photo record (not upsert) so history is preserved
        Progress p = new Progress();
        p.setUser(user);
        p.setProgressDate(LocalDate.now());
        p.setImageUrl(imageUrl);
        p.setNotes(notes != null ? notes : "Progress Photo");
        return progressRepo.save(p);
    }

    public List<Progress> myPhotos(String mobile){
        User user=userRepo.findByMobile(mobile).orElseThrow(()->new RuntimeException("User not found"));
        return progressRepo.findByUserId(user.getId())
            .stream().filter(p -> p.getImageUrl() != null && !p.getImageUrl().isEmpty())
            .collect(java.util.stream.Collectors.toList());
    }
}
