package com.entomo.sirius.modules.auth.dto;

import java.util.List;

public record UserProfileDto(
        String uuid,
        String email,
        String firstName,
        String lastName,
        Long schoolId,
        String schoolCode,
        List<String> roles
) {
}
