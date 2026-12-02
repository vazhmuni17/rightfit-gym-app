package com.rightfit.rightfit_gym.dto.challenge;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class LeaderboardEntryDto {
    private Long userId;
    private String fullName;
    private String profileImageUrl;
    private Integer totalPoints;
    private Integer rank;
}
