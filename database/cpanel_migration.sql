-- =============================================================================
-- E-CELL DAV JALANDHAR - cPanel Production Migration & Seed SQL
-- =============================================================================
-- Target:   MySQL 5.7+ / MySQL 8.0+ / MariaDB 10.3+ (cPanel phpMyAdmin)
-- Safe:     100% Idempotent (safe to re-run on fresh OR existing databases).
-- Note:     Select your cPanel-prefixed DB in phpMyAdmin FIRST
--           (e.g. cpaneluser_ecell_dav). Intentionally omits CREATE DATABASE
--           and USE statements so it works on any shared hosting DB name.
-- Security: Default admin login is  ecelldavjalandhar@gmail.com / ecell@123  -> CHANGE IMMEDIATELY!
-- Media:    All seeded images use verified Cloudinary URLs (ecell/seed/*).
-- =============================================================================

SET NAMES utf8mb4;
SET time_zone = '+00:00';
SET FOREIGN_KEY_CHECKS = 0;

CREATE TABLE IF NOT EXISTS `admins` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `username` VARCHAR(100) NOT NULL UNIQUE,
    `email` VARCHAR(150) NOT NULL UNIQUE,
    `password_hash` VARCHAR(255) NOT NULL,
    `full_name` VARCHAR(150) NOT NULL,
    `role` ENUM('super_admin', 'event_admin', 'editor') DEFAULT 'super_admin',
    `is_active` TINYINT(1) DEFAULT 1,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `events` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `slug` VARCHAR(200) NOT NULL UNIQUE,
    `title` VARCHAR(255) NOT NULL,
    `category` VARCHAR(100) NOT NULL DEFAULT 'Workshop', -- 'Workshop', 'Competition', 'Seminar', 'Talk', 'Networking', 'Bootcamp', 'Campus Event', 'Other'
    `poster_url` VARCHAR(500) DEFAULT NULL,
    `event_date` DATE NOT NULL,
    `event_time` VARCHAR(100) NOT NULL,
    `venue` VARCHAR(255) NOT NULL,
    `short_description` VARCHAR(500) NOT NULL,
    `about_details` TEXT DEFAULT NULL,
    `learn_points` TEXT DEFAULT NULL, -- JSON or bullet text
    `eligibility` VARCHAR(500) DEFAULT 'Open to all college students',
    `rules` TEXT DEFAULT NULL,
    `schedule` TEXT DEFAULT NULL, -- JSON array of items { time, title, speaker }
    `speakers` TEXT DEFAULT NULL, -- JSON array of { name, role, photo, company }
    `organizers` TEXT DEFAULT NULL, -- JSON or string
    `reg_deadline` DATETIME DEFAULT NULL,
    `max_seats` INT DEFAULT 100,
    `status` ENUM('upcoming', 'live', 'ongoing', 'past', 'cancelled') DEFAULT 'upcoming',
    `registration_mode` ENUM('internal', 'external', 'closed') DEFAULT 'internal',
    `external_reg_url` VARCHAR(500) DEFAULT NULL,
    `is_featured` TINYINT(1) DEFAULT 0,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX `idx_events_status` (`status`),
    INDEX `idx_events_date` (`event_date`),
    INDEX `idx_events_category` (`category`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `event_registrations` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `reg_code` VARCHAR(50) NOT NULL UNIQUE,
    `event_id` INT NOT NULL,
    `full_name` VARCHAR(150) NOT NULL,
    `email` VARCHAR(150) NOT NULL,
    `phone` VARCHAR(25) NOT NULL,
    `college` VARCHAR(200) NOT NULL,
    `course` VARCHAR(100) NOT NULL,
    `semester_year` VARCHAR(50) NOT NULL,
    `student_id` VARCHAR(50) DEFAULT NULL,
    `linkedin_url` VARCHAR(255) DEFAULT NULL,
    `startup_idea` TEXT DEFAULT NULL,
    `status` ENUM('confirmed', 'attended', 'cancelled') DEFAULT 'confirmed',
    `registered_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_reg_event` (`event_id`),
    INDEX `idx_reg_code` (`reg_code`),
    INDEX `idx_reg_email` (`email`),
    CONSTRAINT `fk_registrations_event` FOREIGN KEY (`event_id`) REFERENCES `events` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `team_members` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `name` VARCHAR(150) NOT NULL,
    `designation` VARCHAR(150) NOT NULL,
    `department` VARCHAR(150) NOT NULL,
    `category` VARCHAR(100) NOT NULL DEFAULT 'Core Team', -- 'Faculty / Mentors', 'Core Team', 'Executive Team', 'Event Team', 'Creative Team', 'Technical Team', 'Marketing & PR'
    `is_leadership` TINYINT(1) DEFAULT 0,
    `bio` TEXT DEFAULT NULL,
    `photo_url` VARCHAR(500) DEFAULT NULL,
    `linkedin_url` VARCHAR(255) DEFAULT NULL,
    `instagram_url` VARCHAR(255) DEFAULT NULL,
    `email` VARCHAR(150) DEFAULT NULL,
    `display_order` INT DEFAULT 0,
    `is_active` TINYINT(1) DEFAULT 1,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX `idx_team_category` (`category`),
    INDEX `idx_team_leadership` (`is_leadership`),
    INDEX `idx_team_order` (`display_order`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `gallery` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `title` VARCHAR(200) NOT NULL,
    `category` VARCHAR(100) NOT NULL DEFAULT 'Events', -- 'Events', 'Workshops', 'Team', 'Competitions', 'Campus', 'Behind The Scenes'
    `image_url` VARCHAR(500) NOT NULL,
    `event_name` VARCHAR(200) DEFAULT NULL,
    `caption` VARCHAR(500) DEFAULT NULL,
    `is_featured` TINYINT(1) DEFAULT 0,
    `display_order` INT DEFAULT 0,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_gallery_category` (`category`),
    INDEX `idx_gallery_featured` (`is_featured`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `achievements` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `title` VARCHAR(255) NOT NULL,
    `description` TEXT NOT NULL,
    `achievement_date` VARCHAR(100) NOT NULL,
    `category` VARCHAR(100) DEFAULT 'Competition',
    `image_url` VARCHAR(500) DEFAULT NULL,
    `proof_link` VARCHAR(500) DEFAULT NULL,
    `is_featured` TINYINT(1) DEFAULT 0,
    `display_order` INT DEFAULT 0,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `resources` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `title` VARCHAR(255) NOT NULL,
    `category` VARCHAR(100) NOT NULL DEFAULT 'Entrepreneurship', -- 'Entrepreneurship', 'Startup', 'Marketing', 'Finance', 'Leadership', 'Innovation', 'Career', 'Useful Tools'
    `resource_type` ENUM('Article', 'PDF', 'Link', 'Video', 'Template', 'Guide') DEFAULT 'Guide',
    `file_url` VARCHAR(500) DEFAULT NULL,
    `link_url` VARCHAR(500) DEFAULT NULL,
    `description` TEXT NOT NULL,
    `tags` VARCHAR(255) DEFAULT NULL,
    `is_featured` TINYINT(1) DEFAULT 0,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX `idx_resources_category` (`category`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `contact_messages` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `name` VARCHAR(150) NOT NULL,
    `email` VARCHAR(150) NOT NULL,
    `phone` VARCHAR(30) DEFAULT NULL,
    `subject` VARCHAR(255) NOT NULL,
    `message` TEXT NOT NULL,
    `is_read` TINYINT(1) DEFAULT 0,
    `replied` TINYINT(1) DEFAULT 0,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_messages_read` (`is_read`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `site_settings` (
    `setting_key` VARCHAR(100) PRIMARY KEY,
    `setting_value` TEXT NOT NULL,
    `description` VARCHAR(255) DEFAULT NULL,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `homepage_stats` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `stat_key` VARCHAR(50) NOT NULL UNIQUE,
    `label` VARCHAR(100) NOT NULL,
    `value_number` VARCHAR(50) NOT NULL,
    `suffix` VARCHAR(20) DEFAULT '+',
    `icon_name` VARCHAR(50) DEFAULT 'Users',
    `display_order` INT DEFAULT 0,
    `is_active` TINYINT(1) DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `social_links` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `platform` VARCHAR(50) NOT NULL UNIQUE,
    `url` VARCHAR(255) NOT NULL,
    `handle` VARCHAR(100) DEFAULT NULL,
    `icon_name` VARCHAR(50) DEFAULT 'Globe',
    `is_active` TINYINT(1) DEFAULT 1,
    `display_order` INT DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `member_applications` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `app_code` VARCHAR(50) NOT NULL UNIQUE,
    `full_name` VARCHAR(150) NOT NULL,
    `email` VARCHAR(150) NOT NULL,
    `phone` VARCHAR(25) NOT NULL,
    `college` VARCHAR(200) NOT NULL DEFAULT 'DAV College Jalandhar',
    `course` VARCHAR(100) NOT NULL,
    `semester_year` VARCHAR(50) NOT NULL,
    `student_id` VARCHAR(50) DEFAULT NULL,
    `department_interest` VARCHAR(100) NOT NULL,
    `why_join` TEXT NOT NULL,
    `past_experience` TEXT DEFAULT NULL,
    `linkedin_url` VARCHAR(255) DEFAULT NULL,
    `status` ENUM('pending', 'shortlisted', 'interview_scheduled', 'selected', 'rejected') DEFAULT 'pending',
    `notes` TEXT DEFAULT NULL,
    `applied_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_app_code` (`app_code`),
    INDEX `idx_app_status` (`status`),
    INDEX `idx_app_email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Ensure existing databases support 'live' event status
ALTER TABLE `events` MODIFY COLUMN `status` ENUM('upcoming', 'live', 'ongoing', 'past', 'cancelled') DEFAULT 'upcoming';

-- =============================================================================
-- SEED DATA (Idempotent - will NOT duplicate or overwrite edited records)
-- =============================================================================

-- Default Admin (ecelldavjalandhar@gmail.com / ecell@123 - change immediately after first login!)
INSERT INTO `admins` (`username`, `email`, `password_hash`, `full_name`, `role`) VALUES
('admin', 'ecelldavjalandhar@gmail.com', '$2y$10$t0foTLl0nD1dcIxruCNtLOZPwpY3Bs8QCEkazw.zs39xX.fIQm1EO', 'E-Cell Administrator', 'super_admin')
ON DUPLICATE KEY UPDATE `username` = `username`;

-- Site Settings (preserves customized values on re-run)
INSERT IGNORE INTO `site_settings` (`setting_key`, `setting_value`, `description`) VALUES
('site_name', 'E-CELL DAV JALANDHAR', 'Organization Title'),
('site_tagline', 'Ideas Into Impact.', 'Main Tagline'),
('hero_subtext', 'Empowering students to think beyond classrooms, build meaningful ideas, and explore the world of entrepreneurship.', 'Hero supporting text'),
('contact_email', 'ecell@davjalandhar.ac.in', 'Primary Contact Email'),
('contact_phone', '+91 181 225 5641', 'Official Contact Number'),
('college_address', 'DAV College, Mahatma Hans Raj Marg, Dayanand Nagar, Jalandhar, Punjab 144008', 'College Campus Location'),
('instagram_handle', '@ecell_dav_jalandhar', 'Instagram Username'),
('instagram_url', 'https://instagram.com/ecell_dav_jalandhar', 'Instagram URL'),
('linkedin_url', 'https://linkedin.com/company/ecell-dav-jalandhar', 'LinkedIn Page URL'),
('youtube_url', 'https://youtube.com/@ecelldavjalandhar', 'YouTube Channel URL'),
('enable_registrations', '1', 'Global Registration Switch');

-- Homepage Stats
INSERT IGNORE INTO `homepage_stats` (`stat_key`, `label`, `value_number`, `suffix`, `icon_name`, `display_order`) VALUES
('events_conducted', 'Events Conducted', '20', '+', 'Calendar', 1),
('participants', 'Active Participants', '1500', '+', 'Users', 2),
('workshops', 'Workshops & Bootcamps', '15', '+', 'Lightbulb', 3),
('student_projects', 'Student Initiatives', '10', '+', 'Rocket', 4);

-- Social Links
INSERT IGNORE INTO `social_links` (`platform`, `url`, `handle`, `icon_name`, `display_order`) VALUES
('Instagram', 'https://instagram.com/ecell_dav_jalandhar', '@ecell_dav_jalandhar', 'Instagram', 1),
('LinkedIn', 'https://linkedin.com/company/ecell-dav-jalandhar', 'E-Cell DAV Jalandhar', 'Linkedin', 2),
('YouTube', 'https://youtube.com/@ecelldavjalandhar', 'E-Cell DAV Media', 'Youtube', 3),
('Email', 'mailto:ecell@davjalandhar.ac.in', 'ecell@davjalandhar.ac.in', 'Mail', 4);

-- Events (unique by slug)
INSERT IGNORE INTO `events` (`slug`,`title`,`category`,`poster_url`,`event_date`,`event_time`,`venue`,`short_description`,`about_details`,`learn_points`,`eligibility`,`rules`,`schedule`,`speakers`,`organizers`,`reg_deadline`,`max_seats`,`status`,`registration_mode`,`external_reg_url`,`is_featured`) VALUES ('innovate-x-pitch-2026', 'Innovate-X: Annual Startup Pitch Challenge', 'Competition', 'https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_1200/v1797613544/ecell/seed/photo-1559136555-9303baea8ebd.jpg', '2026-10-15', '10:00 AM - 04:30 PM', 'Auditorium Hall, DAV College Jalandhar', 'Present your innovative startup idea to top angel investors and venture capitalists. Win incubation support and cash grants.', 'Innovate-X is the flagship annual pitching competition hosted by E-Cell DAV Jalandhar. Whether your idea is on a paper napkin or already has an MVP, this platform gives you direct mentorship and access to funding partners.', '[\"How to craft an investor-ready pitch deck\", \"Financial modeling for seed-stage startups\", \"Customer discovery and product validation\", \"Networking with prominent regional founders\"]', 'Open to undergraduate and postgraduate students from all streams.', '1. Teams can comprise 1 to 4 members.\n2. Pitch deck must be submitted 24 hours prior.\n3. Each team gets 7 minutes to pitch followed by 3 minutes Q&A.\n4. Decisions of the jury are final.', '[{\"time\":\"10:00 AM\",\"title\":\"Inauguration & Keynote Address\",\"speaker\":\"E-Cell Mentors\"},{\"time\":\"11:15 AM\",\"title\":\"Round 1: Preliminary Pitches\",\"speaker\":\"Jury Panel\"},{\"time\":\"01:30 PM\",\"title\":\"Networking Lunch & Exhibition\",\"speaker\":\"All Participants\"},{\"time\":\"02:30 PM\",\"title\":\"Final Shark-Tank Style Pitch\",\"speaker\":\"Top 6 Finalists\"},{\"time\":\"04:00 PM\",\"title\":\"Award Ceremony & Winner Announcement\",\"speaker\":\"Chief Guests\"}]', '[{\"name\":\"Harpreet Singh\",\"role\":\"Angel Investor & Founder\",\"company\":\"Punjab Angels Network\",\"photo\":\"https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_400/v1797613538/ecell/seed/photo-1534528741775-53994a69daeb.jpg\"},{\"name\":\"Neha Sharma\",\"role\":\"Product Lead\",\"company\":\"NextGen Tech\",\"photo\":\"https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_400/v1797613552/ecell/seed/photo-1573496359142-b8d87734a5a2.jpg\"}]', 'E-Cell DAV Core Committee', '2026-10-13 23:59:00', 120, 'upcoming', 'internal', NULL, 1);
INSERT IGNORE INTO `events` (`slug`,`title`,`category`,`poster_url`,`event_date`,`event_time`,`venue`,`short_description`,`about_details`,`learn_points`,`eligibility`,`rules`,`schedule`,`speakers`,`organizers`,`reg_deadline`,`max_seats`,`status`,`registration_mode`,`external_reg_url`,`is_featured`) VALUES ('zero-to-one-founder-bootcamp', 'Zero to One: 2-Day Founder Workshop', 'Workshop', 'https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_1200/v1797613531/ecell/seed/photo-1531482615713-2afd69097998.jpg', '2026-10-24', '11:00 AM - 03:30 PM', 'Seminar Hall 2, Tech Block, DAV College', 'An intensive, hands-on masterclass on turning raw ideas into scalable business ventures with real-world frameworks.', 'A comprehensive bootcamp designed to take ambitious students through the rigorous journey of business ideation, market validation, MVP creation, and go-to-market strategies.', '[\"Identifying high-potential market gaps\", \"Building no-code MVPs in under 48 hours\", \"Unit economics and pricing strategy\", \"Navigating legal and trademark essentials\"]', 'Any student with a curious mind and passion for entrepreneurship.', '1. Bring your laptop for practical exercises.\n2. Certificate of completion awarded to 100% attendees.\n3. Pre-read material will be shared upon registration.', '[{\"time\":\"Day 1 - 11:00 AM\",\"title\":\"Ideation & Problem-Solution Fit\",\"speaker\":\"Industry Mentors\"},{\"time\":\"Day 1 - 02:00 PM\",\"title\":\"No-Code MVP Workshop\",\"speaker\":\"Tech Head\"},{\"time\":\"Day 2 - 11:00 AM\",\"title\":\"Growth Hacking & Marketing\",\"speaker\":\"Marketing Lead\"},{\"time\":\"Day 2 - 02:00 PM\",\"title\":\"Mock Pitching & Feedback\",\"speaker\":\"Faculty Advisors\"}]', '[{\"name\":\"Aman Verma\",\"role\":\"Growth Strategist\",\"company\":\"ScaleUp Ventures\",\"photo\":\"https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_400/v1797613513/ecell/seed/photo-1507003211169-0a1dd7228f2d.jpg\"}]', 'E-Cell Workshop & Learning Wing', '2026-10-22 18:00:00', 80, 'upcoming', 'internal', NULL, 1);
INSERT IGNORE INTO `events` (`slug`,`title`,`category`,`poster_url`,`event_date`,`event_time`,`venue`,`short_description`,`about_details`,`learn_points`,`eligibility`,`rules`,`schedule`,`speakers`,`organizers`,`reg_deadline`,`max_seats`,`status`,`registration_mode`,`external_reg_url`,`is_featured`) VALUES ('fireside-chat-unicorn-journey', 'Fireside Chat: Decoding Startup Resilience', 'Talk', 'https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_1200/v1797613502/ecell/seed/photo-1475721027785-f74eccf877e2.jpg', '2026-11-05', '02:00 PM - 04:00 PM', 'College Conference Room & Live Stream', 'A candid conversation with young entrepreneurs on tackling failures, building grit, and scaling sustainable businesses.', 'Get inspired by the authentic stories behind high-growth ventures. Discover what happens behind the scenes when fundraising gets tough, markets shift, and teams build resilient cultures.', '[\"Overcoming early startup stagnation\", \"Team building and founder dynamics\", \"Personal branding for student founders\"]', 'All students and faculty members.', '1. Entry is strictly on first-come-first-serve basis.\n2. Open Q&A session in the last 30 minutes.', '[{\"time\":\"02:00 PM\",\"title\":\"Welcome & Introduction\",\"speaker\":\"E-Cell President\"},{\"time\":\"02:15 PM\",\"title\":\"Fireside Conversation\",\"speaker\":\"Guest Founder & Moderator\"},{\"time\":\"03:15 PM\",\"title\":\"Open Floor Audience Q&A\",\"speaker\":\"Open Session\"},{\"time\":\"03:50 PM\",\"title\":\"Felicitation & Closing Remarks\",\"speaker\":\"Faculty Coordinator\"}]', '[{\"name\":\"Rohan Mehra\",\"role\":\"Co-Founder & CEO\",\"company\":\"AgriTech Innovations\",\"photo\":\"https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_400/v1797613509/ecell/seed/photo-1500648767791-00dcc994a43e.jpg\"}]', 'E-Cell Public Relations Wing', '2026-11-04 12:00:00', 150, 'upcoming', 'internal', NULL, 0);
INSERT IGNORE INTO `events` (`slug`,`title`,`category`,`poster_url`,`event_date`,`event_time`,`venue`,`short_description`,`about_details`,`learn_points`,`eligibility`,`rules`,`schedule`,`speakers`,`organizers`,`reg_deadline`,`max_seats`,`status`,`registration_mode`,`external_reg_url`,`is_featured`) VALUES ('e-summit-dav-2025', 'DAV E-Summit 2025: Horizons of Innovation', 'Seminar', 'https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_1200/v1797613540/ecell/seed/photo-1540575467063-178a50c2df87.jpg', '2025-11-18', '09:30 AM - 05:00 PM', 'Main Auditorium, DAV College Jalandhar', 'The grand annual entrepreneurship summit bringing together 500+ students, 12 keynote speakers, and 20 startup booths.', 'The flagship gathering celebrating student innovation, entrepreneurship culture, and technological disruption across northern India.', '[\"Insights from 12+ tech and business pioneers\", \"Hands-on investor pitch arena\", \"Interactive startup expo\"]', 'Open to all colleges and universities.', 'Event successfully concluded.', '[]', '[]', 'E-Cell DAV Core Committee', '2025-11-15 23:59:00', 500, 'past', 'closed', NULL, 0);

-- Team Members (duplicate-safe via NOT EXISTS)
INSERT INTO `team_members` (`name`,`designation`,`department`,`category`,`is_leadership`,`bio`,`photo_url`,`linkedin_url`,`instagram_url`,`email`,`display_order`,`is_active`) SELECT 'Dr. Rajesh Sharma', 'Faculty Coordinator & Chief Mentor', 'Postgraduate Dept. of Commerce & Management', 'Faculty / Mentors', 1, 'Guiding student initiatives for over a decade with specialization in strategic entrepreneurship and financial governance.', 'https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_600/v1797613548/ecell/seed/photo-1560250097-0b93528c311a.jpg', 'https://linkedin.com', '', 'rajesh.sharma@davjalandhar.ac.in', 1, 1 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `team_members` WHERE `name` = 'Dr. Rajesh Sharma');
INSERT INTO `team_members` (`name`,`designation`,`department`,`category`,`is_leadership`,`bio`,`photo_url`,`linkedin_url`,`instagram_url`,`email`,`display_order`,`is_active`) SELECT 'Prof. Sunita Verma', 'Faculty Co-Coordinator', 'Dept. of Computer Science & IT', 'Faculty / Mentors', 1, 'Passionate educator driving technology innovation, incubation mentoring, and hackathons at DAV College.', 'https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_600/v1797613552/ecell/seed/photo-1573496359142-b8d87734a5a2.jpg', 'https://linkedin.com', '', 'sunita.verma@davjalandhar.ac.in', 2, 1 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `team_members` WHERE `name` = 'Prof. Sunita Verma');
INSERT INTO `team_members` (`name`,`designation`,`department`,`category`,`is_leadership`,`bio`,`photo_url`,`linkedin_url`,`instagram_url`,`email`,`display_order`,`is_active`) SELECT 'Arjun Kapoor', 'President', 'B.Com Professional (Final Year)', 'Core Team', 1, 'Spearheading overall strategy, institutional partnerships, and flagship summit initiatives for E-Cell DAV.', 'https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_600/v1797613538/ecell/seed/photo-1534528741775-53994a69daeb.jpg', 'https://linkedin.com', 'https://instagram.com', 'president.ecell@davjalandhar.ac.in', 3, 1 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `team_members` WHERE `name` = 'Arjun Kapoor');
INSERT INTO `team_members` (`name`,`designation`,`department`,`category`,`is_leadership`,`bio`,`photo_url`,`linkedin_url`,`instagram_url`,`email`,`display_order`,`is_active`) SELECT 'Simran Kaur', 'Vice President', 'BBA (Final Year)', 'Core Team', 1, 'Driving operations, student outreach, and internal cell coordination with a focus on startup community growth.', 'https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_600/v1797613553/ecell/seed/photo-1580489944761-15a19d654956.jpg', 'https://linkedin.com', 'https://instagram.com', 'vp.ecell@davjalandhar.ac.in', 4, 1 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `team_members` WHERE `name` = 'Simran Kaur');
INSERT INTO `team_members` (`name`,`designation`,`department`,`category`,`is_leadership`,`bio`,`photo_url`,`linkedin_url`,`instagram_url`,`email`,`display_order`,`is_active`) SELECT 'Kabir Mehta', 'General Secretary', 'BCA (3rd Year)', 'Core Team', 1, 'Managing inter-departmental logistics, documentation, and executive task execution across all chapters.', 'https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_600/v1797613519/ecell/seed/photo-1519085360753-af0119f7cbe7.jpg', 'https://linkedin.com', '', 'secretary.ecell@davjalandhar.ac.in', 5, 1 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `team_members` WHERE `name` = 'Kabir Mehta');
INSERT INTO `team_members` (`name`,`designation`,`department`,`category`,`is_leadership`,`bio`,`photo_url`,`linkedin_url`,`instagram_url`,`email`,`display_order`,`is_active`) SELECT 'Riya Joshi', 'Head of Events & Logistics', 'B.Com (3rd Year)', 'Event Team', 1, 'Curating impactful workshop experiences, bootcamps, speaker sessions, and competition logistics.', 'https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_600/v1797613538/ecell/seed/photo-1534528741775-53994a69daeb.jpg', 'https://linkedin.com', 'https://instagram.com', 'events.ecell@davjalandhar.ac.in', 6, 1 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `team_members` WHERE `name` = 'Riya Joshi');
INSERT INTO `team_members` (`name`,`designation`,`department`,`category`,`is_leadership`,`bio`,`photo_url`,`linkedin_url`,`instagram_url`,`email`,`display_order`,`is_active`) SELECT 'Aditya Nair', 'Head of Marketing & PR', 'B.Sc Economics (3rd Year)', 'Marketing & PR', 1, 'Building brand visibility, sponsorship outreach, and strategic media alliances across northern India.', 'https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_600/v1797613513/ecell/seed/photo-1507003211169-0a1dd7228f2d.jpg', 'https://linkedin.com', 'https://instagram.com', 'marketing.ecell@davjalandhar.ac.in', 7, 1 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `team_members` WHERE `name` = 'Aditya Nair');
INSERT INTO `team_members` (`name`,`designation`,`department`,`category`,`is_leadership`,`bio`,`photo_url`,`linkedin_url`,`instagram_url`,`email`,`display_order`,`is_active`) SELECT 'Tanya Malhotra', 'Head of Creative & Design', 'B.Voc Web Designing & Media (3rd Year)', 'Creative Team', 1, 'Crafting visual brand identity, UI/UX experiences, posters, and multimedia content for E-Cell.', 'https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_600/v1797613518/ecell/seed/photo-1517841905240-472988babdf9.jpg', 'https://linkedin.com', 'https://instagram.com', 'design.ecell@davjalandhar.ac.in', 8, 1 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `team_members` WHERE `name` = 'Tanya Malhotra');
INSERT INTO `team_members` (`name`,`designation`,`department`,`category`,`is_leadership`,`bio`,`photo_url`,`linkedin_url`,`instagram_url`,`email`,`display_order`,`is_active`) SELECT 'Vikramaditya Rao', 'Technical Head', 'B.Sc Computer Science (3rd Year)', 'Technical Team', 1, 'Leading digital platforms, website architecture, automated registration systems, and tech infrastructure.', 'https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_600/v1797613509/ecell/seed/photo-1500648767791-00dcc994a43e.jpg', 'https://linkedin.com', 'https://instagram.com', 'tech.ecell@davjalandhar.ac.in', 9, 1 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `team_members` WHERE `name` = 'Vikramaditya Rao');

-- Gallery (duplicate-safe via NOT EXISTS)
INSERT INTO `gallery` (`title`,`category`,`image_url`,`event_name`,`caption`,`is_featured`,`display_order`) SELECT 'Grand Inauguration of E-Summit', 'Events', 'https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_1000/v1797613540/ecell/seed/photo-1540575467063-178a50c2df87.jpg', 'E-Summit DAV', 'Dignitaries and faculty inaugurating the annual entrepreneurship summit.', 1, 1 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `gallery` WHERE `title` = 'Grand Inauguration of E-Summit');
INSERT INTO `gallery` (`title`,`category`,`image_url`,`event_name`,`caption`,`is_featured`,`display_order`) SELECT 'Student Pitching in Front of Jury', 'Competitions', 'https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_1000/v1797613544/ecell/seed/photo-1559136555-9303baea8ebd.jpg', 'Innovate-X Challenge', 'Undergraduate team presenting their ed-tech prototype to angel investors.', 1, 2 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `gallery` WHERE `title` = 'Student Pitching in Front of Jury');
INSERT INTO `gallery` (`title`,`category`,`image_url`,`event_name`,`caption`,`is_featured`,`display_order`) SELECT 'Hands-on Business Model Workshop', 'Workshops', 'https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_1000/v1797613531/ecell/seed/photo-1531482615713-2afd69097998.jpg', 'Zero to One Bootcamp', 'Participants actively working on Business Model Canvas templates.', 1, 3 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `gallery` WHERE `title` = 'Hands-on Business Model Workshop');
INSERT INTO `gallery` (`title`,`category`,`image_url`,`event_name`,`caption`,`is_featured`,`display_order`) SELECT 'Core Team Strategy Meet', 'Team', 'https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_1000/v1797613523/ecell/seed/photo-1522071820081-009f0129c71c.jpg', 'E-Cell Planning Meet', 'Student leaders strategizing upcoming calendar events and outreach campaigns.', 0, 4 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `gallery` WHERE `title` = 'Core Team Strategy Meet');
INSERT INTO `gallery` (`title`,`category`,`image_url`,`event_name`,`caption`,`is_featured`,`display_order`) SELECT 'Interactive Audience Q&A', 'Campus', 'https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_1000/v1797613502/ecell/seed/photo-1475721027785-f74eccf877e2.jpg', 'Fireside Talk Series', 'Students engaging with guest startup founders during open Q&A.', 1, 5 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `gallery` WHERE `title` = 'Interactive Audience Q&A');
INSERT INTO `gallery` (`title`,`category`,`image_url`,`event_name`,`caption`,`is_featured`,`display_order`) SELECT 'Behind The Scenes: Production Crew', 'Behind The Scenes', 'https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_1000/v1797613516/ecell/seed/photo-1517245386807-bb43f82c33c4.jpg', 'Annual E-Summit', 'Tech and creative team managing backstage audio-visuals and live streaming.', 0, 6 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `gallery` WHERE `title` = 'Behind The Scenes: Production Crew');

-- Achievements (duplicate-safe via NOT EXISTS)
INSERT INTO `achievements` (`title`,`description`,`achievement_date`,`category`,`image_url`,`proof_link`,`is_featured`,`display_order`) SELECT 'Best Student Entrepreneurship Cell Award (Regional)', 'Recognized for conducting 20+ high impact skill sessions and fostering startup mindset across Punjab colleges.', 'December 2025', 'Institutional Award', 'https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_800/v1797613549/ecell/seed/photo-1567427017947-545c5f8d16ad.jpg', '', 1, 1 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `achievements` WHERE `title` = 'Best Student Entrepreneurship Cell Award (Regional)');
INSERT INTO `achievements` (`title`,`description`,`achievement_date`,`category`,`image_url`,`proof_link`,`is_featured`,`display_order`) SELECT 'Top 3 Finalist at National Smart India Ideathon', 'Student team mentored by E-Cell DAV secured top positions in the sustainable technology track.', 'November 2025', 'Student Innovation', 'https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_800/v1797613529/ecell/seed/photo-1531403009284-440f080d1e12.jpg', '', 1, 2 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `achievements` WHERE `title` = 'Top 3 Finalist at National Smart India Ideathon');
INSERT INTO `achievements` (`title`,`description`,`achievement_date`,`category`,`image_url`,`proof_link`,`is_featured`,`display_order`) SELECT 'Successful Incubation of 4 Campus Startups', 'Facilitated seed guidance and mentor connect resulting in 4 student-led ventures entering active pre-seed testing.', 'August 2025', 'Incubation Milestone', 'https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_800/v1797613521/ecell/seed/photo-1519389950473-47ba0277781c.jpg', '', 1, 3 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `achievements` WHERE `title` = 'Successful Incubation of 4 Campus Startups');

-- Resources (duplicate-safe via NOT EXISTS)
INSERT INTO `resources` (`title`,`category`,`resource_type`,`file_url`,`link_url`,`description`,`tags`,`is_featured`) SELECT 'Startup Idea Validation Canvas (PDF Guide)', 'Startup', 'PDF', '#', '', 'A step-by-step framework to test customer demand, market size, and problem validity before writing code.', 'validation, startup, framework', 1 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `resources` WHERE `title` = 'Startup Idea Validation Canvas (PDF Guide)');
INSERT INTO `resources` (`title`,`category`,`resource_type`,`file_url`,`link_url`,`description`,`tags`,`is_featured`) SELECT 'Investor Pitch Deck Blueprint 2026', 'Entrepreneurship', 'Template', '#', '', 'The 10-slide standard pitch template utilized by leading venture accelerators worldwide.', 'pitch, funding, slides', 1 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `resources` WHERE `title` = 'Investor Pitch Deck Blueprint 2026');
INSERT INTO `resources` (`title`,`category`,`resource_type`,`file_url`,`link_url`,`description`,`tags`,`is_featured`) SELECT 'Essential Financial Modeling for College Founders', 'Finance', 'Guide', '#', '', 'Simple spreadsheet breakdown for unit economics, cash runway calculation, and pricing models.', 'finance, budgeting, runway', 1 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `resources` WHERE `title` = 'Essential Financial Modeling for College Founders');
INSERT INTO `resources` (`title`,`category`,`resource_type`,`file_url`,`link_url`,`description`,`tags`,`is_featured`) SELECT '100+ Curated Free Tools for Student Entrepreneurs', 'Useful Tools', 'Link', '#', 'https://startupsthisway.com', 'A comprehensive directory of free software, no-code builders, design resources, and student developer packs.', 'tools, nocode, productivity', 1 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `resources` WHERE `title` = '100+ Curated Free Tools for Student Entrepreneurs');
INSERT INTO `resources` (`title`,`category`,`resource_type`,`file_url`,`link_url`,`description`,`tags`,`is_featured`) SELECT 'Marketing & Growth Hacking Playbook', 'Marketing', 'Guide', '#', '', 'Actionable strategies for organic social reach, community building, and early user acquisition on zero budget.', 'marketing, growth, community', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `resources` WHERE `title` = 'Marketing & Growth Hacking Playbook');

-- =============================================================================
-- UPGRADE EXISTING DBs: Replace legacy /images/... or empty media URLs
-- =============================================================================
UPDATE `events` SET `poster_url` = 'https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_1200/v1797613544/ecell/seed/photo-1559136555-9303baea8ebd.jpg' WHERE `slug` = 'innovate-x-pitch-2026' AND (`poster_url` IS NULL OR `poster_url` = '' OR `poster_url` LIKE '/images/%');
UPDATE `events` SET `poster_url` = 'https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_1200/v1797613531/ecell/seed/photo-1531482615713-2afd69097998.jpg' WHERE `slug` = 'zero-to-one-founder-bootcamp' AND (`poster_url` IS NULL OR `poster_url` = '' OR `poster_url` LIKE '/images/%');
UPDATE `events` SET `poster_url` = 'https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_1200/v1797613502/ecell/seed/photo-1475721027785-f74eccf877e2.jpg' WHERE `slug` = 'fireside-chat-unicorn-journey' AND (`poster_url` IS NULL OR `poster_url` = '' OR `poster_url` LIKE '/images/%');
UPDATE `events` SET `poster_url` = 'https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_1200/v1797613540/ecell/seed/photo-1540575467063-178a50c2df87.jpg' WHERE `slug` = 'e-summit-dav-2025' AND (`poster_url` IS NULL OR `poster_url` = '' OR `poster_url` LIKE '/images/%');
UPDATE `gallery` SET `image_url` = 'https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_1000/v1797613540/ecell/seed/photo-1540575467063-178a50c2df87.jpg' WHERE `title` = 'Grand Inauguration of E-Summit' AND (`image_url` = '' OR `image_url` LIKE '/images/%');
UPDATE `gallery` SET `image_url` = 'https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_1000/v1797613544/ecell/seed/photo-1559136555-9303baea8ebd.jpg' WHERE `title` = 'Student Pitching in Front of Jury' AND (`image_url` = '' OR `image_url` LIKE '/images/%');
UPDATE `gallery` SET `image_url` = 'https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_1000/v1797613531/ecell/seed/photo-1531482615713-2afd69097998.jpg' WHERE `title` = 'Hands-on Business Model Workshop' AND (`image_url` = '' OR `image_url` LIKE '/images/%');
UPDATE `gallery` SET `image_url` = 'https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_1000/v1797613523/ecell/seed/photo-1522071820081-009f0129c71c.jpg' WHERE `title` = 'Core Team Strategy Meet' AND (`image_url` = '' OR `image_url` LIKE '/images/%');
UPDATE `gallery` SET `image_url` = 'https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_1000/v1797613502/ecell/seed/photo-1475721027785-f74eccf877e2.jpg' WHERE `title` = 'Interactive Audience Q&A' AND (`image_url` = '' OR `image_url` LIKE '/images/%');
UPDATE `gallery` SET `image_url` = 'https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_1000/v1797613516/ecell/seed/photo-1517245386807-bb43f82c33c4.jpg' WHERE `title` = 'Behind The Scenes: Production Crew' AND (`image_url` = '' OR `image_url` LIKE '/images/%');
UPDATE `team_members` SET `photo_url` = 'https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_600/v1797613548/ecell/seed/photo-1560250097-0b93528c311a.jpg' WHERE `name` = 'Dr. Rajesh Sharma' AND (`photo_url` IS NULL OR `photo_url` = '');
UPDATE `team_members` SET `photo_url` = 'https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_600/v1797613552/ecell/seed/photo-1573496359142-b8d87734a5a2.jpg' WHERE `name` = 'Prof. Sunita Verma' AND (`photo_url` IS NULL OR `photo_url` = '');
UPDATE `team_members` SET `photo_url` = 'https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_600/v1797613538/ecell/seed/photo-1534528741775-53994a69daeb.jpg' WHERE `name` = 'Arjun Kapoor' AND (`photo_url` IS NULL OR `photo_url` = '');
UPDATE `team_members` SET `photo_url` = 'https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_600/v1797613553/ecell/seed/photo-1580489944761-15a19d654956.jpg' WHERE `name` = 'Simran Kaur' AND (`photo_url` IS NULL OR `photo_url` = '');
UPDATE `team_members` SET `photo_url` = 'https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_600/v1797613519/ecell/seed/photo-1519085360753-af0119f7cbe7.jpg' WHERE `name` = 'Kabir Mehta' AND (`photo_url` IS NULL OR `photo_url` = '');
UPDATE `team_members` SET `photo_url` = 'https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_600/v1797613538/ecell/seed/photo-1534528741775-53994a69daeb.jpg' WHERE `name` = 'Riya Joshi' AND (`photo_url` IS NULL OR `photo_url` = '');
UPDATE `team_members` SET `photo_url` = 'https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_600/v1797613513/ecell/seed/photo-1507003211169-0a1dd7228f2d.jpg' WHERE `name` = 'Aditya Nair' AND (`photo_url` IS NULL OR `photo_url` = '');
UPDATE `team_members` SET `photo_url` = 'https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_600/v1797613518/ecell/seed/photo-1517841905240-472988babdf9.jpg' WHERE `name` = 'Tanya Malhotra' AND (`photo_url` IS NULL OR `photo_url` = '');
UPDATE `team_members` SET `photo_url` = 'https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_600/v1797613509/ecell/seed/photo-1500648767791-00dcc994a43e.jpg' WHERE `name` = 'Vikramaditya Rao' AND (`photo_url` IS NULL OR `photo_url` = '');
UPDATE `achievements` SET `image_url` = 'https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_800/v1797613549/ecell/seed/photo-1567427017947-545c5f8d16ad.jpg' WHERE `title` = 'Best Student Entrepreneurship Cell Award (Regional)' AND (`image_url` IS NULL OR `image_url` = '');
UPDATE `achievements` SET `image_url` = 'https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_800/v1797613529/ecell/seed/photo-1531403009284-440f080d1e12.jpg' WHERE `title` = 'Top 3 Finalist at National Smart India Ideathon' AND (`image_url` IS NULL OR `image_url` = '');
UPDATE `achievements` SET `image_url` = 'https://res.cloudinary.com/oxkdvezt/image/upload/f_auto,q_auto,w_800/v1797613521/ecell/seed/photo-1519389950473-47ba0277781c.jpg' WHERE `title` = 'Successful Incubation of 4 Campus Startups' AND (`image_url` IS NULL OR `image_url` = '');

SET FOREIGN_KEY_CHECKS = 1;

-- =============================================================================
-- POST-MIGRATION VERIFICATION
-- =============================================================================
SELECT 'admins' AS `table_name`, COUNT(*) AS `rows` FROM `admins`
UNION ALL SELECT 'events', COUNT(*) FROM `events`
UNION ALL SELECT 'event_registrations', COUNT(*) FROM `event_registrations`
UNION ALL SELECT 'team_members', COUNT(*) FROM `team_members`
UNION ALL SELECT 'gallery', COUNT(*) FROM `gallery`
UNION ALL SELECT 'achievements', COUNT(*) FROM `achievements`
UNION ALL SELECT 'resources', COUNT(*) FROM `resources`
UNION ALL SELECT 'contact_messages', COUNT(*) FROM `contact_messages`
UNION ALL SELECT 'site_settings', COUNT(*) FROM `site_settings`
UNION ALL SELECT 'homepage_stats', COUNT(*) FROM `homepage_stats`
UNION ALL SELECT 'social_links', COUNT(*) FROM `social_links`
UNION ALL SELECT 'member_applications', COUNT(*) FROM `member_applications`;
