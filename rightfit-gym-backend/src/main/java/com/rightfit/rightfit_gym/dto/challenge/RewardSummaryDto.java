package com.rightfit.rightfit_gym.dto.challenge;

import lombok.Data;
import java.util.List;

@Data
public class RewardSummaryDto {
    private Integer totalPoints;
    private Integer currentStreak;
    private Integer longestStreak;
    private List<BadgeDto> badges;
}
