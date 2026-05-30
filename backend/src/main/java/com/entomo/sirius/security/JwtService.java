package com.entomo.sirius.security;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.ExpiredJwtException;
import io.jsonwebtoken.JwtException;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import org.springframework.stereotype.Service;

import javax.crypto.SecretKey;
import java.nio.charset.StandardCharsets;
import java.util.Date;
import java.util.List;

@Service
public class JwtService {

    public static final String CLAIM_TYPE = "typ";
    public static final String TYPE_ACCESS = "access";
    public static final String TYPE_REFRESH = "refresh";
    public static final String CLAIM_SCHOOL_ID = "schoolId";
    public static final String CLAIM_ROLES = "roles";

    private final JwtProperties properties;
    private final SecretKey secretKey;

    public JwtService(JwtProperties properties) {
        this.properties = properties;
        this.secretKey = Keys.hmacShaKeyFor(properties.secret().getBytes(StandardCharsets.UTF_8));
    }

    public String generateAccessToken(String userUuid, Long schoolId, List<String> roles) {
        return buildToken(userUuid, schoolId, roles, TYPE_ACCESS, properties.accessExpirationMs());
    }

    public String generateRefreshToken(String userUuid, Long schoolId, List<String> roles) {
        return buildToken(userUuid, schoolId, roles, TYPE_REFRESH, properties.refreshExpirationMs());
    }

    public Claims parseAndValidate(String token, String expectedType) {
        try {
            Claims claims = Jwts.parser()
                    .verifyWith(secretKey)
                    .build()
                    .parseSignedClaims(token)
                    .getPayload();
            String type = claims.get(CLAIM_TYPE, String.class);
            if (!expectedType.equals(type)) {
                throw new JwtException("Invalid token type");
            }
            return claims;
        } catch (ExpiredJwtException e) {
            throw e;
        } catch (JwtException e) {
            throw new JwtException("Invalid token", e);
        }
    }

    public long getAccessExpirationMs() {
        return properties.accessExpirationMs();
    }

    public long getRefreshExpirationMs() {
        return properties.refreshExpirationMs();
    }

    private String buildToken(String userUuid, Long schoolId, List<String> roles, String type, long expirationMs) {
        Date now = new Date();
        Date expiry = new Date(now.getTime() + expirationMs);
        return Jwts.builder()
                .subject(userUuid)
                .issuedAt(now)
                .expiration(expiry)
                .claim(CLAIM_TYPE, type)
                .claim(CLAIM_SCHOOL_ID, schoolId)
                .claim(CLAIM_ROLES, roles)
                .signWith(secretKey)
                .compact();
    }
}
