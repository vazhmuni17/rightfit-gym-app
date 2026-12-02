package com.rightfit.rightfit_gym.service;

import com.rightfit.rightfit_gym.dto.challenge.BadgeDto;
import com.rightfit.rightfit_gym.dto.challenge.RewardSummaryDto;
import com.rightfit.rightfit_gym.entity.*;
import com.rightfit.rightfit_gym.entity.enums.RewardTransactionType;
import com.rightfit.rightfit_gym.repository.*;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class RewardService {
    private final RewardTransactionRepository rewardTransactionRepository;
    private final UserBadgeRepository userBadgeRepository;
    private final BadgeRepository badgeRepository;
    private final ChallengeStreakRepository streakRepository;

    @Transactional
    public void awardPoints(User user, Integer points, String description) {
        RewardTransaction transaction = new RewardTransaction();
        transaction.setUser(user);
        transaction.setPoints(points);
        transaction.setDescription(description);
        transaction.setType(RewardTransactionType.CHALLENGE_COMPLETION);
        rewardTransactionRepository.save(transaction);
        checkBadgeEligibility(user);
    }

    public RewardSummaryDto getRewardSummary(User user) {
        RewardSummaryDto dto = new RewardSummaryDto();
        Integer totalPoints = rewardTransactionRepository.getTotalPointsByUser(user);
        dto.setTotalPoints(totalPoints != null ? totalPoints : 0);

        ChallengeStreak streak = streakRepository.findByUser(user).orElse(new ChallengeStreak());
        dto.setCurrentStreak(streak.getCurrentStreak());
        dto.setLongestStreak(streak.getLongestStreak());

        List<UserBadge> userBadges = userBadgeRepository.findByUser(user);
        dto.setBadges(userBadges.stream().map(ub -> {
            BadgeDto bDto = mapToBadgeDto(ub.getBadge());
            bDto.setAwardedAt(ub.getAwardedAt());
            return bDto;
        }).collect(Collectors.toList()));

        return dto;
    }

    private void checkBadgeEligibility(User user) {
        Integer totalPoints = rewardTransactionRepository.getTotalPointsByUser(user);
        if (totalPoints == null) totalPoints = 0;

        List<Badge> allBadges = badgeRepository.findAll();
        List<Long> earnedBadgeIds = userBadgeRepository.findByUser(user)
                .stream().map(ub -> ub.getBadge().getId()).collect(Collectors.toList());

        for (Badge badge : allBadges) {
            if (!earnedBadgeIds.contains(badge.getId()) && totalPoints >= badge.getPointsRequired()) {
                UserBadge userBadge = new UserBadge();
                userBadge.setUser(user);
                userBadge.setBadge(badge);
                userBadgeRepository.save(userBadge);
            }
        }
    }

    private BadgeDto mapToBadgeDto(Badge b) {
        BadgeDto dto = new BadgeDto();
        dto.setId(b.getId());
        dto.setName(b.getName());
        dto.setDescription(b.getDescription());
        dto.setImageUrl(b.getImageUrl());
        dto.setCategory(b.getCategory());
        dto.setPointsRequired(b.getPointsRequired());
        return dto;
    }
}
