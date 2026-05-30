-- Sirius V1: platform, academic structure, people, operations, AI support tables

CREATE TABLE schools (
    id              BIGINT       NOT NULL AUTO_INCREMENT,
    uuid            CHAR(36)     NOT NULL,
    code            VARCHAR(50)  NOT NULL,
    name            VARCHAR(255) NOT NULL,
    address         TEXT,
    phone           VARCHAR(30),
    email           VARCHAR(255),
    timezone        VARCHAR(64)  NOT NULL DEFAULT 'UTC',
    logo_url        VARCHAR(512),
    status          ENUM('ACTIVE', 'SUSPENDED', 'TRIAL') NOT NULL DEFAULT 'TRIAL',
    created_at      DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    created_by      BIGINT,
    updated_at      DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
    updated_by      BIGINT,
    deleted         TINYINT(1)   NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    UNIQUE KEY uk_schools_uuid (uuid),
    UNIQUE KEY uk_schools_code (code),
    INDEX idx_schools_status (status),
    INDEX idx_schools_deleted (deleted)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE subscriptions (
    id                  BIGINT       NOT NULL AUTO_INCREMENT,
    school_id           BIGINT       NOT NULL,
    plan_code           VARCHAR(50)  NOT NULL,
    max_students        INT          NOT NULL DEFAULT 500,
    max_teachers        INT          NOT NULL DEFAULT 50,
    ai_tokens_monthly   INT          NOT NULL DEFAULT 10000,
    starts_on           DATE         NOT NULL,
    ends_on             DATE,
    status              ENUM('ACTIVE', 'EXPIRED', 'CANCELLED') NOT NULL DEFAULT 'ACTIVE',
    created_at          DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    created_by          BIGINT,
    updated_at          DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
    updated_by          BIGINT,
    deleted             TINYINT(1)   NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    CONSTRAINT fk_subscriptions_school FOREIGN KEY (school_id) REFERENCES schools (id),
    INDEX idx_subscriptions_school_status (school_id, status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE roles (
    id   BIGINT      NOT NULL AUTO_INCREMENT,
    code VARCHAR(50) NOT NULL,
    name VARCHAR(100) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_roles_code (code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE user_accounts (
    id            BIGINT       NOT NULL AUTO_INCREMENT,
    uuid          CHAR(36)     NOT NULL,
    school_id     BIGINT,
    email         VARCHAR(255) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    first_name    VARCHAR(100) NOT NULL,
    last_name     VARCHAR(100) NOT NULL,
    phone         VARCHAR(30),
    status        ENUM('ACTIVE', 'LOCKED', 'PENDING') NOT NULL DEFAULT 'PENDING',
    last_login_at DATETIME(3),
    created_at    DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    created_by    BIGINT,
    updated_at    DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
    updated_by    BIGINT,
    deleted       TINYINT(1)   NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    UNIQUE KEY uk_user_accounts_uuid (uuid),
    UNIQUE KEY uk_user_accounts_email_school (email, school_id),
    CONSTRAINT fk_user_accounts_school FOREIGN KEY (school_id) REFERENCES schools (id),
    INDEX idx_user_accounts_school_status (school_id, status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE user_roles (
    user_id BIGINT NOT NULL,
    role_id BIGINT NOT NULL,
    PRIMARY KEY (user_id, role_id),
    CONSTRAINT fk_user_roles_user FOREIGN KEY (user_id) REFERENCES user_accounts (id),
    CONSTRAINT fk_user_roles_role FOREIGN KEY (role_id) REFERENCES roles (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE refresh_tokens (
    id         BIGINT       NOT NULL AUTO_INCREMENT,
    user_id    BIGINT       NOT NULL,
    token_hash VARCHAR(255) NOT NULL,
    expires_at DATETIME(3)  NOT NULL,
    revoked    TINYINT(1)   NOT NULL DEFAULT 0,
    created_at DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    CONSTRAINT fk_refresh_tokens_user FOREIGN KEY (user_id) REFERENCES user_accounts (id),
    INDEX idx_refresh_tokens_user (user_id, revoked)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE password_reset_tokens (
    id         BIGINT       NOT NULL AUTO_INCREMENT,
    user_id    BIGINT       NOT NULL,
    token_hash VARCHAR(255) NOT NULL,
    expires_at DATETIME(3)  NOT NULL,
    used       TINYINT(1)   NOT NULL DEFAULT 0,
    created_at DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    CONSTRAINT fk_password_reset_user FOREIGN KEY (user_id) REFERENCES user_accounts (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE audit_logs (
    id          BIGINT       NOT NULL AUTO_INCREMENT,
    school_id   BIGINT,
    user_id     BIGINT,
    action      VARCHAR(100) NOT NULL,
    entity_type VARCHAR(100),
    entity_id   BIGINT,
    ip_address  VARCHAR(45),
    payload     JSON,
    created_at  DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    INDEX idx_audit_logs_school_time (school_id, created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE academic_years (
    id              BIGINT       NOT NULL AUTO_INCREMENT,
    school_id       BIGINT       NOT NULL,
    name            VARCHAR(50)  NOT NULL,
    start_date      DATE         NOT NULL,
    end_date        DATE         NOT NULL,
    is_current      TINYINT(1)   NOT NULL DEFAULT 0,
    created_at      DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    created_by      BIGINT,
    updated_at      DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
    updated_by      BIGINT,
    deleted         TINYINT(1)   NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    CONSTRAINT fk_academic_years_school FOREIGN KEY (school_id) REFERENCES schools (id),
    UNIQUE KEY uk_academic_years_school_name (school_id, name),
    INDEX idx_academic_years_current (school_id, is_current)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE departments (
    id         BIGINT       NOT NULL AUTO_INCREMENT,
    school_id  BIGINT       NOT NULL,
    name       VARCHAR(100) NOT NULL,
    code       VARCHAR(20),
    created_at DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    created_by BIGINT,
    updated_at DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
    updated_by BIGINT,
    deleted    TINYINT(1)   NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    CONSTRAINT fk_departments_school FOREIGN KEY (school_id) REFERENCES schools (id),
    UNIQUE KEY uk_departments_school_code (school_id, code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE subjects (
    id            BIGINT       NOT NULL AUTO_INCREMENT,
    school_id     BIGINT       NOT NULL,
    department_id BIGINT,
    name          VARCHAR(100) NOT NULL,
    code          VARCHAR(20)  NOT NULL,
    created_at    DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    created_by    BIGINT,
    updated_at    DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
    updated_by    BIGINT,
    deleted       TINYINT(1)   NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    CONSTRAINT fk_subjects_school FOREIGN KEY (school_id) REFERENCES schools (id),
    CONSTRAINT fk_subjects_department FOREIGN KEY (department_id) REFERENCES departments (id),
    UNIQUE KEY uk_subjects_school_code (school_id, code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE grade_levels (
    id               BIGINT       NOT NULL AUTO_INCREMENT,
    school_id        BIGINT       NOT NULL,
    academic_year_id BIGINT       NOT NULL,
    name             VARCHAR(50)  NOT NULL,
    sort_order       INT          NOT NULL DEFAULT 0,
    created_at       DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    created_by       BIGINT,
    updated_at       DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
    updated_by       BIGINT,
    deleted          TINYINT(1)   NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    CONSTRAINT fk_grade_levels_school FOREIGN KEY (school_id) REFERENCES schools (id),
    CONSTRAINT fk_grade_levels_year FOREIGN KEY (academic_year_id) REFERENCES academic_years (id),
    INDEX idx_grade_levels_year (academic_year_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE teachers (
    id            BIGINT       NOT NULL AUTO_INCREMENT,
    school_id     BIGINT       NOT NULL,
    employee_code VARCHAR(50)  NOT NULL,
    first_name    VARCHAR(100) NOT NULL,
    last_name     VARCHAR(100) NOT NULL,
    email         VARCHAR(255) NOT NULL,
    phone         VARCHAR(30),
    department_id BIGINT,
    user_id       BIGINT       NOT NULL,
    status        ENUM('ACTIVE', 'INACTIVE') NOT NULL DEFAULT 'ACTIVE',
    created_at    DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    created_by    BIGINT,
    updated_at    DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
    updated_by    BIGINT,
    deleted       TINYINT(1)   NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    CONSTRAINT fk_teachers_school FOREIGN KEY (school_id) REFERENCES schools (id),
    CONSTRAINT fk_teachers_department FOREIGN KEY (department_id) REFERENCES departments (id),
    CONSTRAINT fk_teachers_user FOREIGN KEY (user_id) REFERENCES user_accounts (id),
    UNIQUE KEY uk_teachers_school_code (school_id, employee_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE class_sections (
    id                  BIGINT       NOT NULL AUTO_INCREMENT,
    school_id           BIGINT       NOT NULL,
    grade_level_id      BIGINT       NOT NULL,
    name                VARCHAR(50)  NOT NULL,
    homeroom_teacher_id BIGINT,
    capacity            INT          DEFAULT 40,
    created_at          DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    created_by          BIGINT,
    updated_at          DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
    updated_by          BIGINT,
    deleted             TINYINT(1)   NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    CONSTRAINT fk_class_sections_school FOREIGN KEY (school_id) REFERENCES schools (id),
    CONSTRAINT fk_class_sections_grade FOREIGN KEY (grade_level_id) REFERENCES grade_levels (id),
    CONSTRAINT fk_class_sections_teacher FOREIGN KEY (homeroom_teacher_id) REFERENCES teachers (id),
    UNIQUE KEY uk_class_sections_grade_name (grade_level_id, name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE students (
    id           BIGINT       NOT NULL AUTO_INCREMENT,
    uuid         CHAR(36)     NOT NULL,
    school_id    BIGINT       NOT NULL,
    admission_no VARCHAR(50)  NOT NULL,
    first_name   VARCHAR(100) NOT NULL,
    last_name    VARCHAR(100) NOT NULL,
    date_of_birth DATE,
    gender       ENUM('MALE', 'FEMALE', 'OTHER'),
    email        VARCHAR(255),
    phone        VARCHAR(30),
    address      TEXT,
    user_id      BIGINT,
    status       ENUM('ACTIVE', 'GRADUATED', 'TRANSFERRED', 'WITHDRAWN') NOT NULL DEFAULT 'ACTIVE',
    created_at   DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    created_by   BIGINT,
    updated_at   DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
    updated_by   BIGINT,
    deleted      TINYINT(1)   NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    UNIQUE KEY uk_students_uuid (uuid),
    CONSTRAINT fk_students_school FOREIGN KEY (school_id) REFERENCES schools (id),
    CONSTRAINT fk_students_user FOREIGN KEY (user_id) REFERENCES user_accounts (id),
    UNIQUE KEY uk_students_admission (school_id, admission_no),
    INDEX idx_students_school_status (school_id, status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE parents (
    id         BIGINT       NOT NULL AUTO_INCREMENT,
    school_id  BIGINT       NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    last_name  VARCHAR(100) NOT NULL,
    email      VARCHAR(255),
    phone      VARCHAR(30)  NOT NULL,
    user_id    BIGINT,
    created_at DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    created_by BIGINT,
    updated_at DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
    updated_by BIGINT,
    deleted    TINYINT(1)   NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    CONSTRAINT fk_parents_school FOREIGN KEY (school_id) REFERENCES schools (id),
    INDEX idx_parents_school (school_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE parent_students (
    parent_id    BIGINT NOT NULL,
    student_id   BIGINT NOT NULL,
    relationship ENUM('FATHER', 'MOTHER', 'GUARDIAN', 'OTHER') NOT NULL,
    is_primary   TINYINT(1) NOT NULL DEFAULT 0,
    PRIMARY KEY (parent_id, student_id),
    CONSTRAINT fk_parent_students_parent FOREIGN KEY (parent_id) REFERENCES parents (id),
    CONSTRAINT fk_parent_students_student FOREIGN KEY (student_id) REFERENCES students (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE student_enrollments (
    id               BIGINT       NOT NULL AUTO_INCREMENT,
    school_id        BIGINT       NOT NULL,
    student_id       BIGINT       NOT NULL,
    academic_year_id BIGINT       NOT NULL,
    class_section_id BIGINT       NOT NULL,
    roll_no          VARCHAR(20),
    enrolled_on      DATE         NOT NULL,
    status           ENUM('ACTIVE', 'COMPLETED', 'TRANSFERRED') NOT NULL DEFAULT 'ACTIVE',
    created_at       DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    created_by       BIGINT,
    updated_at       DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
    updated_by       BIGINT,
    deleted          TINYINT(1)   NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    CONSTRAINT fk_enrollments_student FOREIGN KEY (student_id) REFERENCES students (id),
    CONSTRAINT fk_enrollments_year FOREIGN KEY (academic_year_id) REFERENCES academic_years (id),
    CONSTRAINT fk_enrollments_section FOREIGN KEY (class_section_id) REFERENCES class_sections (id),
    UNIQUE KEY uk_enrollments_student_year (student_id, academic_year_id),
    INDEX idx_enrollments_section (class_section_id, status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE teacher_subjects (
    id               BIGINT NOT NULL AUTO_INCREMENT,
    teacher_id       BIGINT NOT NULL,
    subject_id       BIGINT NOT NULL,
    class_section_id BIGINT NOT NULL,
    academic_year_id BIGINT NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT fk_teacher_subjects_teacher FOREIGN KEY (teacher_id) REFERENCES teachers (id),
    CONSTRAINT fk_teacher_subjects_subject FOREIGN KEY (subject_id) REFERENCES subjects (id),
    CONSTRAINT fk_teacher_subjects_section FOREIGN KEY (class_section_id) REFERENCES class_sections (id),
    CONSTRAINT fk_teacher_subjects_year FOREIGN KEY (academic_year_id) REFERENCES academic_years (id),
    UNIQUE KEY uk_teacher_subjects_alloc (teacher_id, subject_id, class_section_id, academic_year_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE attendance_sessions (
    id               BIGINT NOT NULL AUTO_INCREMENT,
    school_id        BIGINT NOT NULL,
    class_section_id BIGINT NOT NULL,
    session_date     DATE   NOT NULL,
    taken_by         BIGINT NOT NULL,
    created_at       DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    created_by       BIGINT,
    updated_at       DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
    updated_by       BIGINT,
    deleted          TINYINT(1) NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    CONSTRAINT fk_attendance_sessions_section FOREIGN KEY (class_section_id) REFERENCES class_sections (id),
    UNIQUE KEY uk_attendance_sessions (class_section_id, session_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE attendance_records (
    id         BIGINT NOT NULL AUTO_INCREMENT,
    session_id BIGINT NOT NULL,
    student_id BIGINT NOT NULL,
    status     ENUM('PRESENT', 'ABSENT', 'LATE', 'EXCUSED') NOT NULL,
    remarks    VARCHAR(255),
    PRIMARY KEY (id),
    CONSTRAINT fk_attendance_records_session FOREIGN KEY (session_id) REFERENCES attendance_sessions (id),
    CONSTRAINT fk_attendance_records_student FOREIGN KEY (student_id) REFERENCES students (id),
    UNIQUE KEY uk_attendance_records (session_id, student_id),
    INDEX idx_attendance_records_student (student_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE assignments (
    id               BIGINT        NOT NULL AUTO_INCREMENT,
    school_id        BIGINT        NOT NULL,
    class_section_id BIGINT        NOT NULL,
    subject_id       BIGINT        NOT NULL,
    teacher_id       BIGINT        NOT NULL,
    title            VARCHAR(255)  NOT NULL,
    description      TEXT,
    due_date         DATETIME(3)   NOT NULL,
    max_score        DECIMAL(6, 2),
    created_at       DATETIME(3)   NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    created_by       BIGINT,
    updated_at       DATETIME(3)   NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
    updated_by       BIGINT,
    deleted          TINYINT(1)    NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    CONSTRAINT fk_assignments_section FOREIGN KEY (class_section_id) REFERENCES class_sections (id),
    INDEX idx_assignments_section_due (class_section_id, due_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE assignment_submissions (
    id             BIGINT NOT NULL AUTO_INCREMENT,
    assignment_id  BIGINT NOT NULL,
    student_id     BIGINT NOT NULL,
    submitted_at   DATETIME(3),
    content        TEXT,
    attachment_url VARCHAR(512),
    score          DECIMAL(6, 2),
    feedback       TEXT,
    status         ENUM('PENDING', 'SUBMITTED', 'GRADED', 'LATE') NOT NULL DEFAULT 'PENDING',
    created_at     DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    created_by     BIGINT,
    updated_at     DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
    updated_by     BIGINT,
    deleted        TINYINT(1) NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    CONSTRAINT fk_submissions_assignment FOREIGN KEY (assignment_id) REFERENCES assignments (id),
    CONSTRAINT fk_submissions_student FOREIGN KEY (student_id) REFERENCES students (id),
    UNIQUE KEY uk_submissions (assignment_id, student_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE exams (
    id               BIGINT       NOT NULL AUTO_INCREMENT,
    school_id        BIGINT       NOT NULL,
    academic_year_id BIGINT       NOT NULL,
    name             VARCHAR(100) NOT NULL,
    exam_type        ENUM('UNIT', 'MIDTERM', 'FINAL', 'QUIZ') NOT NULL,
    start_date       DATE,
    end_date         DATE,
    created_at       DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    created_by       BIGINT,
    updated_at       DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
    updated_by       BIGINT,
    deleted          TINYINT(1)   NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    CONSTRAINT fk_exams_year FOREIGN KEY (academic_year_id) REFERENCES academic_years (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE exam_subjects (
    id               BIGINT       NOT NULL AUTO_INCREMENT,
    exam_id          BIGINT       NOT NULL,
    subject_id       BIGINT       NOT NULL,
    class_section_id BIGINT       NOT NULL,
    max_marks        DECIMAL(6, 2) NOT NULL,
    pass_marks       DECIMAL(6, 2),
    PRIMARY KEY (id),
    CONSTRAINT fk_exam_subjects_exam FOREIGN KEY (exam_id) REFERENCES exams (id),
    CONSTRAINT fk_exam_subjects_subject FOREIGN KEY (subject_id) REFERENCES subjects (id),
    UNIQUE KEY uk_exam_subjects (exam_id, subject_id, class_section_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE mark_entries (
    id              BIGINT NOT NULL AUTO_INCREMENT,
    exam_subject_id BIGINT NOT NULL,
    student_id      BIGINT NOT NULL,
    marks_obtained  DECIMAL(6, 2),
    grade           VARCHAR(5),
    remarks         TEXT,
    created_at      DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    created_by      BIGINT,
    updated_at      DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
    updated_by      BIGINT,
    deleted         TINYINT(1) NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    CONSTRAINT fk_mark_entries_exam_subject FOREIGN KEY (exam_subject_id) REFERENCES exam_subjects (id),
    CONSTRAINT fk_mark_entries_student FOREIGN KEY (student_id) REFERENCES students (id),
    UNIQUE KEY uk_mark_entries (exam_subject_id, student_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE report_cards (
    id               BIGINT NOT NULL AUTO_INCREMENT,
    student_id       BIGINT NOT NULL,
    academic_year_id BIGINT NOT NULL,
    exam_id          BIGINT,
    overall_grade    VARCHAR(10),
    ai_comment       TEXT,
    teacher_comment  TEXT,
    published        TINYINT(1) NOT NULL DEFAULT 0,
    created_at       DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    created_by       BIGINT,
    updated_at       DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
    updated_by       BIGINT,
    deleted          TINYINT(1) NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    CONSTRAINT fk_report_cards_student FOREIGN KEY (student_id) REFERENCES students (id),
    INDEX idx_report_cards_student_year (student_id, academic_year_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE announcements (
    id           BIGINT       NOT NULL AUTO_INCREMENT,
    school_id    BIGINT       NOT NULL,
    title        VARCHAR(255) NOT NULL,
    body         TEXT         NOT NULL,
    target_roles JSON,
    published_at DATETIME(3),
    created_at   DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    created_by   BIGINT,
    updated_at   DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
    updated_by   BIGINT,
    deleted      TINYINT(1)   NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    CONSTRAINT fk_announcements_school FOREIGN KEY (school_id) REFERENCES schools (id),
    INDEX idx_announcements_school_pub (school_id, published_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE notifications (
    id         BIGINT       NOT NULL AUTO_INCREMENT,
    user_id    BIGINT       NOT NULL,
    title      VARCHAR(255) NOT NULL,
    message    TEXT         NOT NULL,
    read_at    DATETIME(3),
    created_at DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    CONSTRAINT fk_notifications_user FOREIGN KEY (user_id) REFERENCES user_accounts (id),
    INDEX idx_notifications_user (user_id, read_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE teacher_observations (
    id           BIGINT NOT NULL AUTO_INCREMENT,
    student_id   BIGINT NOT NULL,
    teacher_id   BIGINT NOT NULL,
    observation  TEXT   NOT NULL,
    observed_on  DATE   NOT NULL,
    created_at   DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    created_by   BIGINT,
    PRIMARY KEY (id),
    CONSTRAINT fk_teacher_observations_student FOREIGN KEY (student_id) REFERENCES students (id),
    INDEX idx_teacher_observations_student (student_id, observed_on)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE ai_insights (
    id           BIGINT NOT NULL AUTO_INCREMENT,
    school_id    BIGINT NOT NULL,
    student_id   BIGINT NOT NULL,
    insight_type ENUM('AT_RISK', 'ATTENDANCE', 'PERFORMANCE') NOT NULL,
    severity     ENUM('LOW', 'MEDIUM', 'HIGH') NOT NULL,
    summary      TEXT   NOT NULL,
    factors      JSON,
    generated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    dismissed    TINYINT(1) NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    CONSTRAINT fk_ai_insights_student FOREIGN KEY (student_id) REFERENCES students (id),
    INDEX idx_ai_insights_school (school_id, dismissed, severity)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE ai_generation_logs (
    id           BIGINT       NOT NULL AUTO_INCREMENT,
    school_id    BIGINT       NOT NULL,
    user_id      BIGINT       NOT NULL,
    feature_code VARCHAR(50)  NOT NULL,
    input_hash   VARCHAR(64),
    tokens_used  INT,
    created_at   DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    INDEX idx_ai_generation_logs_school (school_id, created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Seed system roles
INSERT INTO roles (code, name) VALUES
    ('SUPER_ADMIN', 'Super Administrator'),
    ('SCHOOL_ADMIN', 'School Administrator'),
    ('TEACHER', 'Teacher'),
    ('PARENT', 'Parent'),
    ('STUDENT', 'Student');
