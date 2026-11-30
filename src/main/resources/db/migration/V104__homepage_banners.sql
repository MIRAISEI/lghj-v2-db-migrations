-- =============================================================================
-- V104: Homepage banners — the public site's Classic hero carousel, managed from
-- the CRM (System → Homepage Banners).
--
-- Each row is one slide: a wide desktop image and an optional phone image, both
-- stored as storage keys (signed links are generated when read, so they never
-- expire in the database), with their pixel sizes so the hero keeps its shape
-- while an image loads. Slides show in sort_order, and only while is_active and
-- inside the optional starts_on / ends_on window (dates in Japan time,
-- inclusive), so seasonal banners can be loaded ahead of time. With no live
-- slide the site keeps its built-in seasonal image.
--
-- Written with IF NOT EXISTS: admin-api and public-api run with
-- ddl-auto=update, so Hibernate may already have created the table.
-- =============================================================================

CREATE TABLE IF NOT EXISTS homepage_banners (
    id              BIGINT       NOT NULL AUTO_INCREMENT,
    title           VARCHAR(150) NOT NULL COMMENT 'Internal name shown in the CRM',
    alt_text        VARCHAR(255) NOT NULL COMMENT 'Read out by screen readers',
    link_url        VARCHAR(500) NULL     COMMENT 'Where the banner links to; the auction list when empty',
    desktop_image   VARCHAR(500) NOT NULL COMMENT 'Storage key, about 2.4:1',
    desktop_width   INT          NOT NULL,
    desktop_height  INT          NOT NULL,
    mobile_image    VARCHAR(500) NULL     COMMENT 'Storage key, about 4:5; phones use the desktop image when empty',
    mobile_width    INT          NULL,
    mobile_height   INT          NULL,
    starts_on       DATE         NULL     COMMENT 'First day shown (Japan time); no limit when empty',
    ends_on         DATE         NULL     COMMENT 'Last day shown (Japan time); no limit when empty',
    is_active       BOOLEAN      NOT NULL DEFAULT TRUE,
    sort_order      INT          NOT NULL DEFAULT 0,
    deleted_at      DATETIME(6)  NULL,
    created_at      DATETIME(6)  NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at      DATETIME(6)  NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    PRIMARY KEY (id),
    INDEX idx_homepage_banners_live (deleted_at, is_active, sort_order)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Homepage banner permissions
INSERT IGNORE INTO permissions (id, name) VALUES
    (UUID(), 'HOMEPAGE_BANNER_READ'),
    (UUID(), 'HOMEPAGE_BANNER_WRITE');

-- ADMIN role gets every permission
INSERT IGNORE INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM roles r
CROSS JOIN permissions p
WHERE r.name = 'ADMIN';
