package com.rightfit.rightfit_gym.service;

import com.rightfit.rightfit_gym.dto.challenge.PersonalBestDto;
import com.rightfit.rightfit_gym.entity.PersonalBest;
import com.rightfit.rightfit_gym.entity.User;
import com.rightfit.rightfit_gym.repository.PersonalBestRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class PersonalBestService {
    private final PersonalBestRepository repository;

    public List<PersonalBestDto> getMyBests(User user) {
        return repository.findByUser(user).stream().map(this::mapToDto).collect(Collectors.toList());
    }

    @Transactional
    public PersonalBestDto updateBest(User user, String activityName, Double value, String unit) {
        Optional<PersonalBest> existing = repository.findByUserAndActivityName(user, activityName);
        if (existing.isPresent()) {
            if (value > existing.get().getValue()) {
                existing.get().setValue(value);
                existing.get().setAchievedAt(LocalDateTime.now());
                return mapToDto(repository.save(existing.get()));
            }
            return mapToDto(existing.get());
        } else {
            PersonalBest pb = new PersonalBest();
            pb.setUser(user);
            pb.setActivityName(activityName);
            pb.setValue(value);
            pb.setUnit(unit);
            return mapToDto(repository.save(pb));
        }
    }

    private PersonalBestDto mapToDto(PersonalBest pb) {
        PersonalBestDto dto = new PersonalBestDto();
        dto.setId(pb.getId());
        dto.setActivityName(pb.getActivityName());
        dto.setValue(pb.getValue());
        dto.setUnit(pb.getUnit());
        dto.setAchievedAt(pb.getAchievedAt());
        return dto;
    }
}
