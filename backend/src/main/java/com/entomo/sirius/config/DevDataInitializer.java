package com.entomo.sirius.config;

import com.entomo.sirius.modules.auth.entity.Role;
import com.entomo.sirius.modules.auth.entity.UserAccount;
import com.entomo.sirius.modules.auth.repository.RoleRepository;
import com.entomo.sirius.modules.auth.repository.UserAccountRepository;
import com.entomo.sirius.modules.school.entity.School;
import com.entomo.sirius.modules.school.repository.SchoolRepository;
import com.entomo.sirius.security.RoleConstants;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Profile;
import org.springframework.security.crypto.password.PasswordEncoder;

import java.util.Set;
import java.util.UUID;

@Configuration
@Profile("dev")
public class DevDataInitializer {

    private static final Logger log = LoggerFactory.getLogger(DevDataInitializer.class);

    @Bean
    CommandLineRunner seedDevUsers(
            SchoolRepository schoolRepository,
            UserAccountRepository userAccountRepository,
            RoleRepository roleRepository,
            PasswordEncoder passwordEncoder
    ) {
        return args -> {
            boolean alreadySeeded = schoolRepository.findByCodeAndDeletedFalse("DEMO")
                    .flatMap(school -> userAccountRepository.findByEmailAndSchoolId(
                            "admin@school.local", school.getId()))
                    .isPresent();
            if (alreadySeeded) {
                return;
            }

            School school = schoolRepository.findByCodeAndDeletedFalse("DEMO").orElseGet(() -> {
                School created = new School();
                created.setUuid(UUID.randomUUID().toString());
                created.setCode("DEMO");
                created.setName("Demo International School");
                created.setStatus(School.SchoolStatus.ACTIVE);
                return schoolRepository.save(created);
            });

            Role schoolAdminRole = roleRepository.findByCode(RoleConstants.SCHOOL_ADMIN)
                    .orElseThrow(() -> new IllegalStateException("SCHOOL_ADMIN role missing — run Flyway migrations"));

            UserAccount admin = new UserAccount();
            admin.setUuid(UUID.randomUUID().toString());
            admin.setSchool(school);
            admin.setEmail("admin@school.local");
            admin.setPasswordHash(passwordEncoder.encode("password"));
            admin.setFirstName("School");
            admin.setLastName("Admin");
            admin.setStatus(UserAccount.UserStatus.ACTIVE);
            admin.setRoles(Set.of(schoolAdminRole));
            userAccountRepository.save(admin);

            log.info("Dev user seeded: admin@school.local / password (school code: DEMO)");
        };
    }
}
