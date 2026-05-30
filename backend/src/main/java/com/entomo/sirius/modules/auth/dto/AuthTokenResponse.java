package com.entomo.sirius.modules.auth.dto;

public record AuthTokenResponse(
        String accessToken,
        String refreshToken,
        long expiresIn,
        UserProfileDto user
) {
}
