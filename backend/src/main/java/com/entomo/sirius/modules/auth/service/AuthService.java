package com.entomo.sirius.modules.auth.service;

import com.entomo.sirius.common.exception.BusinessException;
import com.entomo.sirius.modules.auth.dto.AuthTokenResponse;
import com.entomo.sirius.modules.auth.dto.LoginRequest;
import com.entomo.sirius.modules.auth.dto.UserProfileDto;
import com.entomo.sirius.modules.auth.entity.RefreshTokenEntity;
import com.entomo.sirius.modules.auth.entity.Role;
import com.entomo.sirius.modules.auth.entity.UserAccount;
import com.entomo.sirius.modules.auth.repository.RefreshTokenRepository;
import com.entomo.sirius.modules.auth.repository.UserAccountRepository;
import com.entomo.sirius.modules.school.entity.School;
import com.entomo.sirius.modules.school.repository.SchoolRepository;
import com.entomo.sirius.security.JwtService;
import com.entomo.sirius.security.TokenHashUtil;
import io.jsonwebtoken.Claims;
import io.jsonwebtoken.ExpiredJwtException;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.List;

@Service
public class AuthService {

    private final UserAccountRepository userAccountRepository;
    private final SchoolRepository schoolRepository;
    private final RefreshTokenRepository refreshTokenRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;

    public AuthService(
            UserAccountRepository userAccountRepository,
            SchoolRepository schoolRepository,
            RefreshTokenRepository refreshTokenRepository,
            PasswordEncoder passwordEncoder,
            JwtService jwtService
    ) {
        this.userAccountRepository = userAccountRepository;
        this.schoolRepository = schoolRepository;
        this.refreshTokenRepository = refreshTokenRepository;
        this.passwordEncoder = passwordEncoder;
        this.jwtService = jwtService;
    }

    @Transactional
    public AuthTokenResponse login(LoginRequest request) {
        Long schoolId = resolveSchoolId(request.schoolCode());
        UserAccount user = userAccountRepository
                .findByEmailAndSchoolId(request.email().trim().toLowerCase(), schoolId)
                .orElseThrow(() -> unauthorized("Invalid email or password"));

        validateUserCanLogin(user, request.password());
        user.setLastLoginAt(Instant.now());
        return issueTokens(user);
    }

    @Transactional
    public AuthTokenResponse refresh(String refreshToken) {
        Claims claims;
        try {
            claims = jwtService.parseAndValidate(refreshToken, JwtService.TYPE_REFRESH);
        } catch (ExpiredJwtException e) {
            throw unauthorized("Refresh token expired");
        } catch (Exception e) {
            throw unauthorized("Invalid refresh token");
        }

        String tokenHash = TokenHashUtil.sha256(refreshToken);
        RefreshTokenEntity stored = refreshTokenRepository
                .findByTokenHashAndRevokedFalse(tokenHash)
                .orElseThrow(() -> unauthorized("Invalid refresh token"));

        if (stored.getExpiresAt().isBefore(Instant.now())) {
            throw unauthorized("Refresh token expired");
        }

        UserAccount user = userAccountRepository
                .findByUuidAndDeletedFalse(claims.getSubject())
                .orElseThrow(() -> unauthorized("Invalid refresh token"));

        if (user.getStatus() != UserAccount.UserStatus.ACTIVE) {
            throw unauthorized("Account is not active");
        }

        stored.setRevoked(true);
        return issueTokens(user);
    }

    @Transactional(readOnly = true)
    public UserProfileDto getProfile(String userUuid) {
        UserAccount user = userAccountRepository
                .findByUuidAndDeletedFalse(userUuid)
                .orElseThrow(() -> new BusinessException(HttpStatus.NOT_FOUND, "USER_NOT_FOUND", "User not found"));
        return toProfile(user);
    }

    @Transactional
    public void logout(String refreshToken) {
        String tokenHash = TokenHashUtil.sha256(refreshToken);
        refreshTokenRepository.findByTokenHashAndRevokedFalse(tokenHash)
                .ifPresent(token -> token.setRevoked(true));
    }

    private AuthTokenResponse issueTokens(UserAccount user) {
        List<String> roleCodes = user.getRoles().stream().map(Role::getCode).toList();
        Long schoolId = user.getSchool() != null ? user.getSchool().getId() : null;

        String accessToken = jwtService.generateAccessToken(user.getUuid(), schoolId, roleCodes);
        String refreshToken = jwtService.generateRefreshToken(user.getUuid(), schoolId, roleCodes);

        RefreshTokenEntity entity = new RefreshTokenEntity();
        entity.setUser(user);
        entity.setTokenHash(TokenHashUtil.sha256(refreshToken));
        entity.setExpiresAt(Instant.now().plusMillis(jwtService.getRefreshExpirationMs()));
        refreshTokenRepository.save(entity);

        return new AuthTokenResponse(
                accessToken,
                refreshToken,
                jwtService.getAccessExpirationMs() / 1000,
                toProfile(user)
        );
    }

    private void validateUserCanLogin(UserAccount user, String rawPassword) {
        if (user.getStatus() == UserAccount.UserStatus.LOCKED) {
            throw unauthorized("Account is locked");
        }
        if (user.getStatus() != UserAccount.UserStatus.ACTIVE) {
            throw unauthorized("Account is not active");
        }
        if (!passwordEncoder.matches(rawPassword, user.getPasswordHash())) {
            throw unauthorized("Invalid email or password");
        }
    }

    private Long resolveSchoolId(String schoolCode) {
        if (schoolCode == null || schoolCode.isBlank()) {
            return null;
        }
        School school = schoolRepository.findByCodeAndDeletedFalse(schoolCode.trim())
                .orElseThrow(() -> unauthorized("Invalid school code"));
        return school.getId();
    }

    private UserProfileDto toProfile(UserAccount user) {
        School school = user.getSchool();
        return new UserProfileDto(
                user.getUuid(),
                user.getEmail(),
                user.getFirstName(),
                user.getLastName(),
                school != null ? school.getId() : null,
                school != null ? school.getCode() : null,
                user.getRoles().stream().map(Role::getCode).toList()
        );
    }

    private BusinessException unauthorized(String message) {
        return new BusinessException(HttpStatus.UNAUTHORIZED, "UNAUTHORIZED", message);
    }
}
