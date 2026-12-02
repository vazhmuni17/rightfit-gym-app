package com.rightfit.rightfit_gym.service;

import com.rightfit.rightfit_gym.dto.challenge.ChallengeDto;
import com.rightfit.rightfit_gym.dto.challenge.UserChallengeDto;
import com.rightfit.rightfit_gym.entity.*;
import com.rightfit.rightfit_gym.entity.enums.ChallengePeriod;
import com.rightfit.rightfit_gym.entity.enums.ChallengeStatus;
import com.rightfit.rightfit_gym.repository.*;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class ChallengeService {
    private final ChallengeRepository challengeRepository;
    private final UserChallengeRepository userChallengeRepository;
    private final ChallengeStreakRepository streakRepository;
    private final RewardService rewardService;

    public List<ChallengeDto> getAvailableChallenges(ChallengePeriod period) {
        return challengeRepository.findByPeriodAndEndDateAfter(period, LocalDateTime.now())
                .stream().map(this::mapToDto).collect(Collectors.toList());
    }

    public List<ChallengeDto> getAllChallenges() {
        return challengeRepository.findAll()
                .stream().map(this::mapToDto).collect(Collectors.toList());
    }

    @Transactional
    public ChallengeDto createChallenge(Challenge challenge) {
        if (challenge.getStartDate() == null) challenge.setStartDate(LocalDateTime.now());
        if (challenge.getEndDate() == null) challenge.setEndDate(LocalDateTime.now().plusDays(1));
        return mapToDto(challengeRepository.save(challenge));
    }

    @Transactional
    public void deleteChallenge(Long id) {
        challengeRepository.deleteById(id);
    }

    public List<UserChallengeDto> getMyChallenges(User user) {
        return userChallengeRepository.findByUser(user)
                .stream().map(this::mapToUserDto).collect(Collectors.toList());
    }

    @Transactional
    public UserChallengeDto joinChallenge(Long challengeId, User user) {
        Challenge challenge = challengeRepository.findById(challengeId)
                .orElseThrow(() -> new RuntimeException("Challenge not found"));

        if (userChallengeRepository.findByUserAndChallenge(user, challenge).isPresent()) {
            throw new RuntimeException("Already joined this challenge");
        }

        UserChallenge userChallenge = new UserChallenge();
        userChallenge.setUser(user);
        userChallenge.setChallenge(challenge);
        return mapToUserDto(userChallengeRepository.save(userChallenge));
    }

    @Transactional
    public UserChallengeDto updateProgress(Long userChallengeId, Integer increment, User user) {
        UserChallenge userChallenge = userChallengeRepository.findById(userChallengeId)
                .orElseThrow(() -> new RuntimeException("User challenge not found"));

        if (!userChallenge.getUser().getId().equals(user.getId())) {
            throw new RuntimeException("Unauthorized");
        }

        if (userChallenge.getStatus() != ChallengeStatus.ACTIVE) {
            throw new RuntimeException("Challenge is not active");
        }

        userChallenge.setCurrentValue(userChallenge.getCurrentValue() + increment);

        if (userChallenge.getCurrentValue() >= userChallenge.getChallenge().getTargetValue()) {
            userChallenge.setStatus(ChallengeStatus.COMPLETED);
            userChallenge.setCompletedAt(LocalDateTime.now());
            rewardService.awardPoints(user, userChallenge.getChallenge().getRewardPoints(),
                    "Completed challenge: " + userChallenge.getChallenge().getTitle());
            updateStreak(user);
        }

        return mapToUserDto(userChallengeRepository.save(userChallenge));
    }

    private void updateStreak(User user) {
        ChallengeStreak streak = streakRepository.findByUser(user)
                .orElseGet(() -> {
                    ChallengeStreak newStreak = new ChallengeStreak();
                    newStreak.setUser(user);
                    return newStreak;
                });

        LocalDateTime now = LocalDateTime.now();
        if (streak.getLastCheckInDate() == null) {
            streak.setCurrentStreak(1);
        } else if (streak.getLastCheckInDate().toLocalDate().isBefore(now.toLocalDate())) {
            if (streak.getLastCheckInDate().toLocalDate().plusDays(1).isEqual(now.toLocalDate())) {
                streak.setCurrentStreak(streak.getCurrentStreak() + 1);
            } else {
                streak.setCurrentStreak(1);
            }
        }

        if (streak.getCurrentStreak() > streak.getLongestStreak()) {
            streak.setLongestStreak(streak.getCurrentStreak());
        }

        streak.setLastCheckInDate(now);
        streakRepository.save(streak);
    }

    private ChallengeDto mapToDto(Challenge c) {
        ChallengeDto dto = new ChallengeDto();
        dto.setId(c.getId());
        dto.setTitle(c.getTitle());
        dto.setDescription(c.getDescription());
        dto.setType(c.getType());
        dto.setPeriod(c.getPeriod());
        dto.setTargetValue(c.getTargetValue());
        dto.setRewardPoints(c.getRewardPoints());
        dto.setIconUrl(c.getIconUrl());
        dto.setStartDate(c.getStartDate());
        dto.setEndDate(c.getEndDate());
        dto.setAiGenerated(c.isAiGenerated());
        return dto;
    }

    private UserChallengeDto mapToUserDto(UserChallenge uc) {
        UserChallengeDto dto = new UserChallengeDto();
        dto.setId(uc.getId());
        dto.setChallenge(mapToDto(uc.getChallenge()));
        dto.setCurrentValue(uc.getCurrentValue());
        dto.setStatus(uc.getStatus());
        dto.setJoinedAt(uc.getJoinedAt());
        dto.setCompletedAt(uc.getCompletedAt());
        dto.setProgress((double) uc.getCurrentValue() / uc.getChallenge().getTargetValue());
        return dto;
    }
}
