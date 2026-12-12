-- Esquema base del sistema (todas las tablas). Se crea solo en una base
-- vacía: cada tabla usa IF NOT EXISTS, así que en una base que ya tiene
-- datos no cambia nada. Las columnas nuevas las siguen agregando las
-- migraciones de db/migrate_*.go.
-- Sacado de la estructura de producción (sin datos), dic 2026.

CREATE TABLE IF NOT EXISTS `admins` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `sucursal` varchar(20) NOT NULL DEFAULT 'hermosillo',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_admins_email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `ads` (
  `id` int NOT NULL AUTO_INCREMENT,
  `title` varchar(150) NOT NULL,
  `position` enum('main','side1','side2') NOT NULL,
  `image_key` varchar(255) NOT NULL,
  `link_url` varchar(500) DEFAULT NULL,
  `start_at` datetime NOT NULL,
  `end_at` datetime NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `agenda_closed_days` (
  `fecha` date NOT NULL,
  `motivo` varchar(120) NOT NULL DEFAULT '',
  `created_by` varchar(120) NOT NULL DEFAULT '',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`fecha`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `appointment_followups` (
  `appointment_id` bigint NOT NULL,
  `compro` tinyint(1) NOT NULL DEFAULT '0',
  `revision_meses` tinyint DEFAULT NULL,
  `updated_by` varchar(120) NOT NULL DEFAULT '',
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`appointment_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `appointment_tags` (
  `appointment_id` bigint NOT NULL,
  `tag` varchar(20) NOT NULL,
  `updated_by` varchar(120) NOT NULL DEFAULT '',
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`appointment_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `appointments` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `appt_date` date NOT NULL,
  `appt_time` varchar(10) NOT NULL,
  `nombre` varchar(100) NOT NULL DEFAULT '',
  `apellido` varchar(100) NOT NULL DEFAULT '',
  `celular` varchar(20) NOT NULL DEFAULT '',
  `status` varchar(20) NOT NULL DEFAULT 'pendiente',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `user_id` bigint DEFAULT NULL,
  `cancel_reason` varchar(500) DEFAULT NULL,
  `correo` varchar(255) NOT NULL DEFAULT '',
  `cuestionario` json DEFAULT NULL,
  `reminder_24h_sent_at` timestamp NULL DEFAULT NULL,
  `reminder_1h_sent_at` timestamp NULL DEFAULT NULL,
  `fecha_nacimiento` varchar(10) DEFAULT NULL,
  `origen` varchar(12) NOT NULL DEFAULT 'web',
  PRIMARY KEY (`id`),
  KEY `idx_appointments_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `aux_admins` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(120) NOT NULL,
  `email` varchar(190) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `sucursal` varchar(20) NOT NULL DEFAULT 'hermosillo',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `blog_categories` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(60) NOT NULL,
  `slug` varchar(60) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `slug` (`slug`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `blog_post_tags` (
  `post_id` int NOT NULL,
  `tag_id` int NOT NULL,
  PRIMARY KEY (`post_id`,`tag_id`),
  KEY `tag_id` (`tag_id`),
  CONSTRAINT `blog_post_tags_ibfk_1` FOREIGN KEY (`post_id`) REFERENCES `blog_posts` (`id`) ON DELETE CASCADE,
  CONSTRAINT `blog_post_tags_ibfk_2` FOREIGN KEY (`tag_id`) REFERENCES `blog_tags` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `blog_posts` (
  `id` int NOT NULL AUTO_INCREMENT,
  `title` varchar(200) NOT NULL,
  `category` varchar(60) NOT NULL,
  `excerpt` varchar(220) NOT NULL,
  `content` text NOT NULL,
  `image_key` varchar(255) NOT NULL,
  `author` varchar(120) DEFAULT NULL,
  `status` enum('borrador','publicado') NOT NULL DEFAULT 'borrador',
  `published_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `blog_tags` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(60) NOT NULL,
  `slug` varchar(60) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `slug` (`slug`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `blog_users` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(120) NOT NULL,
  `email` varchar(190) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_blog_users_email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `bolsa_config` (
  `id` int NOT NULL,
  `correos` varchar(600) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `whatsapp` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `caja_config` (
  `k` varchar(60) NOT NULL,
  `v` varchar(255) NOT NULL DEFAULT '',
  PRIMARY KEY (`k`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `caja_cortes` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `caja` varchar(40) NOT NULL DEFAULT 'Caja 1',
  `usuario` varchar(120) NOT NULL DEFAULT '',
  `desde` datetime DEFAULT NULL,
  `hasta` datetime NOT NULL,
  `contado_efectivo` decimal(12,2) NOT NULL DEFAULT '0.00',
  `contado_cheque` decimal(12,2) NOT NULL DEFAULT '0.00',
  `contado_vales` decimal(12,2) NOT NULL DEFAULT '0.00',
  `contado_tarjeta` decimal(12,2) NOT NULL DEFAULT '0.00',
  `contado_transferencia` decimal(12,2) NOT NULL DEFAULT '0.00',
  `calculado_efectivo` decimal(12,2) NOT NULL DEFAULT '0.00',
  `calculado_cheque` decimal(12,2) NOT NULL DEFAULT '0.00',
  `calculado_vales` decimal(12,2) NOT NULL DEFAULT '0.00',
  `calculado_tarjeta` decimal(12,2) NOT NULL DEFAULT '0.00',
  `calculado_transferencia` decimal(12,2) NOT NULL DEFAULT '0.00',
  `retiro_efectivo` decimal(12,2) NOT NULL DEFAULT '0.00',
  `retiro_cheque` decimal(12,2) NOT NULL DEFAULT '0.00',
  `retiro_vales` decimal(12,2) NOT NULL DEFAULT '0.00',
  `retiro_tarjeta` decimal(12,2) NOT NULL DEFAULT '0.00',
  `retiro_transferencia` decimal(12,2) NOT NULL DEFAULT '0.00',
  `contado` decimal(12,2) NOT NULL DEFAULT '0.00',
  `calculado` decimal(12,2) NOT NULL DEFAULT '0.00',
  `diferencia` decimal(12,2) NOT NULL DEFAULT '0.00',
  `retirado` decimal(12,2) NOT NULL DEFAULT '0.00',
  `reporte` longtext NOT NULL,
  `created_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_caja_cortes_caja` (`caja`,`hasta`),
  KEY `idx_caja_cortes_created` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `caja_movimientos` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `caja` varchar(40) NOT NULL DEFAULT 'Caja 1',
  `tipo` varchar(10) NOT NULL,
  `concepto` varchar(30) NOT NULL,
  `forma_pago` varchar(20) NOT NULL DEFAULT 'efectivo',
  `monto` decimal(12,2) NOT NULL DEFAULT '0.00',
  `comentario` varchar(200) NOT NULL DEFAULT '',
  `referencia` varchar(80) NOT NULL DEFAULT '',
  `usuario` varchar(120) NOT NULL DEFAULT '',
  `created_at` datetime NOT NULL,
  `cancelado` tinyint(1) NOT NULL DEFAULT '0',
  `cancelado_por` varchar(120) NOT NULL DEFAULT '',
  `cancelado_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_caja_mov_created` (`caja`,`created_at`),
  KEY `idx_caja_mov_cancel` (`caja`,`cancelado_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `caja_propina_cortes` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `caja` varchar(40) NOT NULL DEFAULT 'Caja 1',
  `usuario` varchar(120) NOT NULL DEFAULT '',
  `desde` datetime DEFAULT NULL,
  `hasta` datetime NOT NULL,
  `efectivo` decimal(12,2) NOT NULL DEFAULT '0.00',
  `tarjeta` decimal(12,2) NOT NULL DEFAULT '0.00',
  `transferencia` decimal(12,2) NOT NULL DEFAULT '0.00',
  `vales` decimal(12,2) NOT NULL DEFAULT '0.00',
  `cheque` decimal(12,2) NOT NULL DEFAULT '0.00',
  `total` decimal(12,2) NOT NULL DEFAULT '0.00',
  `created_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_caja_prop` (`caja`,`hasta`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `carousel_logos` (
  `id` int NOT NULL AUTO_INCREMENT,
  `logo_key` varchar(255) NOT NULL,
  `brand` varchar(255) NOT NULL DEFAULT '',
  `position` int NOT NULL DEFAULT '0',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `chat_conversations` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `kind` varchar(10) NOT NULL,
  `name` varchar(80) DEFAULT NULL,
  `direct_key` varchar(80) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `direct_key` (`direct_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `chat_members` (
  `conversation_id` bigint NOT NULL,
  `staff_role` varchar(32) NOT NULL,
  `staff_id` bigint NOT NULL,
  `last_read_message_id` bigint NOT NULL DEFAULT '0',
  `joined_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`conversation_id`,`staff_role`,`staff_id`),
  KEY `idx_members_staff` (`staff_role`,`staff_id`),
  CONSTRAINT `fk_members_conversation` FOREIGN KEY (`conversation_id`) REFERENCES `chat_conversations` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `chat_messages` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `conversation_id` bigint NOT NULL,
  `sender_role` varchar(32) NOT NULL,
  `sender_id` bigint NOT NULL,
  `body` text NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_messages_conversation` (`conversation_id`,`id`),
  CONSTRAINT `fk_messages_conversation` FOREIGN KEY (`conversation_id`) REFERENCES `chat_conversations` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `clarito_documents` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `form_key` varchar(40) NOT NULL,
  `form_name` varchar(120) NOT NULL,
  `client_name` varchar(190) NOT NULL DEFAULT '',
  `file_name` varchar(255) NOT NULL,
  `object_key` varchar(700) NOT NULL DEFAULT '',
  `size_bytes` bigint NOT NULL DEFAULT '0',
  `drive_id` varchar(128) NOT NULL,
  `folder_id` varchar(128) NOT NULL DEFAULT '',
  `folder_path` varchar(500) NOT NULL DEFAULT '',
  `web_link` varchar(500) NOT NULL DEFAULT '',
  `created_by` varchar(120) NOT NULL DEFAULT '',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_clarito_created` (`created_at`),
  KEY `idx_clarito_key` (`object_key`(255))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `clarito_plus_registros` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `hoja` varchar(20) NOT NULL,
  `folio` varchar(40) NOT NULL DEFAULT '',
  `nombre` varchar(160) NOT NULL DEFAULT '',
  `datos` mediumtext NOT NULL,
  `created_by` varchar(120) NOT NULL DEFAULT '',
  `updated_by` varchar(120) NOT NULL DEFAULT '',
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_cp_hoja` (`hoja`,`id`),
  KEY `idx_cp_folio` (`hoja`,`folio`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `clarito_settings` (
  `id` tinyint NOT NULL,
  `settings` text NOT NULL,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `clarito_share_links` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `token` char(24) NOT NULL,
  `object_key` varchar(700) NOT NULL,
  `created_by` varchar(120) NOT NULL DEFAULT '',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `expires_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_clarito_share_token` (`token`),
  KEY `idx_clarito_share_key` (`object_key`(255))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `clarito_sign_requests` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `token` char(64) NOT NULL,
  `form_name` varchar(160) NOT NULL DEFAULT '',
  `client_name` varchar(190) NOT NULL DEFAULT '',
  `field_label` varchar(190) NOT NULL DEFAULT '',
  `status` varchar(16) NOT NULL DEFAULT 'pendiente',
  `draft_key` varchar(300) NOT NULL DEFAULT '',
  `signature` mediumtext,
  `signed_ip` varchar(64) NOT NULL DEFAULT '',
  `signed_ua` varchar(255) NOT NULL DEFAULT '',
  `created_by` varchar(120) NOT NULL DEFAULT '',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `expires_at` datetime NOT NULL,
  `signed_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_clarito_sign_token` (`token`),
  KEY `idx_clarito_sign_created` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `documentos` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `token` varchar(40) NOT NULL,
  `title` varchar(200) NOT NULL,
  `category` varchar(20) NOT NULL DEFAULT 'otros',
  `file_name` varchar(255) NOT NULL,
  `object_key` varchar(600) NOT NULL,
  `content_type` varchar(120) NOT NULL DEFAULT '',
  `size_bytes` bigint NOT NULL DEFAULT '0',
  `views` int NOT NULL DEFAULT '0',
  `created_by` varchar(120) NOT NULL DEFAULT '',
  `updated_by` varchar(120) NOT NULL DEFAULT '',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_documentos_token` (`token`),
  KEY `idx_documentos_cat` (`category`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `drive_connection` (
  `id` tinyint NOT NULL,
  `email` varchar(190) NOT NULL DEFAULT '',
  `name` varchar(190) NOT NULL DEFAULT '',
  `refresh_token` text NOT NULL,
  `access_token` text,
  `expiry` datetime DEFAULT NULL,
  `root_id` varchar(128) NOT NULL DEFAULT '',
  `root_name` varchar(190) NOT NULL DEFAULT '',
  `settings` text,
  `status` varchar(20) NOT NULL DEFAULT 'ok',
  `last_error` varchar(500) NOT NULL DEFAULT '',
  `connected_by` varchar(120) NOT NULL DEFAULT '',
  `connected_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `checked_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `ecommerce_settings` (
  `id` tinyint NOT NULL,
  `envio_domicilio` tinyint(1) NOT NULL DEFAULT '0',
  `actualizado` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `employees` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(120) NOT NULL,
  `email` varchar(190) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `sucursal` varchar(20) NOT NULL DEFAULT 'hermosillo',
  PRIMARY KEY (`id`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `exam_templates` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(120) NOT NULL,
  `canvas_w` int NOT NULL DEFAULT '816',
  `canvas_h` int NOT NULL DEFAULT '1056',
  `elements` json NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `kind` varchar(20) NOT NULL DEFAULT '',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `eye_exams` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `template_id` bigint NOT NULL,
  `patient_name` varchar(120) NOT NULL,
  `patient_phone` varchar(30) NOT NULL DEFAULT '',
  `data` json NOT NULL,
  `created_by_role` varchar(20) NOT NULL DEFAULT '',
  `created_by_id` bigint NOT NULL DEFAULT '0',
  `created_by_name` varchar(120) NOT NULL DEFAULT '',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `user_id` bigint DEFAULT NULL,
  `appointment_id` bigint DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `updated_by_name` varchar(120) DEFAULT NULL,
  `client_uuid` varchar(36) DEFAULT NULL,
  `device_id` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_eye_exams_client_uuid` (`client_uuid`),
  KEY `idx_eye_exams_user_id` (`user_id`),
  KEY `idx_eye_exams_appt` (`appointment_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `faq_items` (
  `id` int NOT NULL AUTO_INCREMENT,
  `question` text NOT NULL,
  `answer` text NOT NULL,
  `position` int NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `favorites` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `product_id` varchar(50) NOT NULL,
  `name` varchar(255) NOT NULL,
  `brand` varchar(100) DEFAULT '',
  `price` varchar(50) NOT NULL,
  `old_price` varchar(50) DEFAULT '',
  `icon` varchar(20) DEFAULT '',
  `image` varchar(500) NOT NULL DEFAULT '',
  `badge` varchar(50) DEFAULT '',
  `url` varchar(255) DEFAULT '',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_user_product` (`user_id`,`product_id`),
  CONSTRAINT `fk_favorites_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `inv_ajustes` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `tipo` varchar(12) NOT NULL DEFAULT 'fisico',
  `comentario` varchar(255) NOT NULL DEFAULT '',
  `usuario` varchar(120) NOT NULL DEFAULT '',
  `articulos` int NOT NULL DEFAULT '0',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_inv_ajustes_fecha` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `inv_categorias` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `departamento_id` bigint NOT NULL,
  `nombre` varchar(60) NOT NULL,
  `comision` decimal(5,2) NOT NULL DEFAULT '0.00',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_inv_cat` (`departamento_id`,`nombre`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `inv_colores` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `nombre` varchar(30) NOT NULL,
  `hex` varchar(7) NOT NULL DEFAULT '#888888',
  `codigo` varchar(4) NOT NULL DEFAULT '',
  `orden` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_inv_color` (`nombre`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `inv_departamentos` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `nombre` varchar(60) NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_inv_dep_nombre` (`nombre`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `inv_fotos` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `item_id` bigint NOT NULL,
  `object_key` varchar(255) NOT NULL,
  `ctype` varchar(40) NOT NULL DEFAULT 'image/jpeg',
  `orden` int NOT NULL DEFAULT '0',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_inv_fotos_item` (`item_id`,`orden`,`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `inv_materiales` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `nombre` varchar(30) NOT NULL,
  `orden` int NOT NULL DEFAULT '0',
  `identificador` varchar(4) NOT NULL DEFAULT '',
  `subidentificador` varchar(30) NOT NULL DEFAULT '',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_inv_material` (`nombre`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `inv_mov_borrados` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `lote` varchar(24) NOT NULL,
  `mov_id` bigint NOT NULL DEFAULT '0',
  `item_id` bigint NOT NULL DEFAULT '0',
  `clave` varchar(60) NOT NULL DEFAULT '',
  `descripcion` varchar(255) NOT NULL DEFAULT '',
  `tipo` varchar(20) NOT NULL,
  `cantidad` int NOT NULL DEFAULT '0',
  `existencia_antes` int NOT NULL DEFAULT '0',
  `existencia_despues` int NOT NULL DEFAULT '0',
  `venta_id` bigint DEFAULT NULL,
  `comentario` varchar(255) NOT NULL DEFAULT '',
  `usuario` varchar(120) NOT NULL DEFAULT '',
  `mov_fecha` datetime DEFAULT NULL,
  `exist_hoy` int DEFAULT NULL,
  `exist_queda` int DEFAULT NULL,
  `revertido` tinyint(1) NOT NULL DEFAULT '0',
  `borrado_por` varchar(120) NOT NULL DEFAULT '',
  `borrado_desde` varchar(20) NOT NULL DEFAULT '',
  `borrado_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_inv_borr_fecha` (`borrado_at`),
  KEY `idx_inv_borr_lote` (`lote`),
  KEY `idx_inv_borr_item` (`item_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `inv_movimientos` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `item_id` bigint NOT NULL,
  `tipo` varchar(20) NOT NULL,
  `cantidad` int NOT NULL DEFAULT '0',
  `existencia_antes` int NOT NULL DEFAULT '0',
  `existencia_despues` int NOT NULL DEFAULT '0',
  `ajuste_id` bigint DEFAULT NULL,
  `venta_id` bigint DEFAULT NULL,
  `comentario` varchar(255) NOT NULL DEFAULT '',
  `usuario` varchar(120) NOT NULL DEFAULT '',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_inv_mov_item` (`item_id`,`created_at`),
  KEY `idx_inv_mov_fecha` (`created_at`),
  KEY `idx_inv_mov_ajuste` (`ajuste_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `inv_piezas` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `numero` varchar(24) DEFAULT NULL,
  `item_id` bigint NOT NULL,
  `estado` varchar(12) NOT NULL DEFAULT 'disponible',
  `origen` varchar(20) NOT NULL DEFAULT '',
  `ajuste_id` bigint DEFAULT NULL,
  `venta_id` bigint DEFAULT NULL,
  `salida_ajuste_id` bigint DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `salida_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_inv_piezas_numero` (`numero`),
  KEY `idx_inv_piezas_item` (`item_id`,`estado`,`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `inv_reglas` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `tipo` varchar(10) NOT NULL,
  `campo` varchar(12) NOT NULL,
  `valor` varchar(60) NOT NULL,
  `monto` decimal(10,2) NOT NULL DEFAULT '0.00',
  `usuario` varchar(120) NOT NULL DEFAULT '',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_inv_regla` (`tipo`,`campo`,`valor`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `inventory_items` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `clave` varchar(60) DEFAULT NULL,
  `descripcion` varchar(200) NOT NULL,
  `marca` varchar(60) NOT NULL DEFAULT '',
  `precio_costo` decimal(12,2) NOT NULL DEFAULT '0.00',
  `precio_venta` decimal(12,2) NOT NULL DEFAULT '0.00',
  `cantidad` int NOT NULL DEFAULT '0',
  `cantidad_actual` int NOT NULL DEFAULT '0',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `clave_alterna` varchar(60) NOT NULL DEFAULT '',
  `departamento_id` bigint DEFAULT NULL,
  `categoria_id` bigint DEFAULT NULL,
  `unidad_compra` varchar(12) NOT NULL DEFAULT 'PZA',
  `unidad_venta` varchar(12) NOT NULL DEFAULT 'PZA',
  `factor` decimal(10,3) NOT NULL DEFAULT '1.000',
  `servicio` tinyint(1) NOT NULL DEFAULT '0',
  `iva` tinyint(1) NOT NULL DEFAULT '1',
  `precio_2` decimal(12,2) NOT NULL DEFAULT '0.00',
  `precio_3` decimal(12,2) NOT NULL DEFAULT '0.00',
  `precio_4` decimal(12,2) NOT NULL DEFAULT '0.00',
  `mayoreo_2` int NOT NULL DEFAULT '0',
  `mayoreo_3` int NOT NULL DEFAULT '0',
  `mayoreo_4` int NOT NULL DEFAULT '0',
  `inv_minimo` int NOT NULL DEFAULT '0',
  `inv_maximo` int NOT NULL DEFAULT '0',
  `localizacion` varchar(60) NOT NULL DEFAULT '',
  `sin_rastreo` tinyint(1) NOT NULL DEFAULT '0',
  `tipo_armazon` varchar(60) NOT NULL DEFAULT '',
  `color_principal` varchar(40) NOT NULL DEFAULT '',
  `colores_extra` varchar(120) NOT NULL DEFAULT '',
  `mica_tipo` varchar(12) NOT NULL DEFAULT '',
  `materiales` varchar(160) NOT NULL DEFAULT '',
  `promo_pct` decimal(5,2) NOT NULL DEFAULT '0.00',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_inventory_clave` (`clave`),
  KEY `idx_inventory_desc` (`descripcion`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `inventory_users` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(120) NOT NULL,
  `email` varchar(190) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_inventory_users_email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `lab_order_sheets` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `kind` varchar(20) NOT NULL DEFAULT 'laboratorio',
  `folio` int DEFAULT NULL,
  `exam_id` bigint DEFAULT NULL,
  `template_id` bigint NOT NULL,
  `patient_name` varchar(160) NOT NULL DEFAULT '',
  `patient_phone` varchar(40) NOT NULL DEFAULT '',
  `user_id` bigint DEFAULT NULL,
  `data` longtext NOT NULL,
  `created_by_role` varchar(30) NOT NULL DEFAULT '',
  `created_by_id` bigint NOT NULL DEFAULT '0',
  `created_by_name` varchar(120) NOT NULL DEFAULT '',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  `updated_by_name` varchar(120) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_lab_order_sheets_folio` (`kind`,`folio`),
  KEY `idx_lab_order_sheets_exam` (`exam_id`),
  KEY `idx_lab_order_sheets_created` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `lab_users` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(120) NOT NULL,
  `email` varchar(190) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_lab_users_email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `marca_assets` (
  `clave` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tipo` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `data` mediumblob NOT NULL,
  `updated_by` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`clave`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `offline_devices` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `nombre` varchar(80) NOT NULL DEFAULT '',
  `prefijo` varchar(10) NOT NULL DEFAULT '',
  `staff_role` varchar(20) NOT NULL,
  `staff_id` bigint NOT NULL,
  `staff_name` varchar(120) NOT NULL DEFAULT '',
  `staff_email` varchar(190) NOT NULL DEFAULT '',
  `token_hash` char(64) NOT NULL,
  `revocado` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `last_seen_at` datetime DEFAULT NULL,
  `last_sync_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_offline_devices_token` (`token_hash`),
  KEY `idx_offline_devices_staff` (`staff_role`,`staff_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `optometrists` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(120) NOT NULL,
  `email` varchar(190) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `sucursal` varchar(20) NOT NULL DEFAULT 'hermosillo',
  PRIMARY KEY (`id`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `order_settings` (
  `id` int NOT NULL,
  `code_prefix` varchar(10) NOT NULL DEFAULT 'ORD',
  `next_number` int NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `order_status_history` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `order_id` bigint NOT NULL,
  `status` varchar(60) NOT NULL,
  `changed_by` varchar(120) NOT NULL DEFAULT '',
  `changed_role` varchar(30) NOT NULL DEFAULT '',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_osh_order` (`order_id`,`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `order_statuses` (
  `id` int NOT NULL AUTO_INCREMENT,
  `status_key` varchar(40) NOT NULL,
  `label` varchar(60) NOT NULL,
  `color` varchar(20) NOT NULL DEFAULT '#767b8a',
  `sort_order` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `status_key` (`status_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `orders` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `order_code` varchar(20) NOT NULL DEFAULT '',
  `product_name` varchar(120) NOT NULL,
  `product_brand` varchar(80) NOT NULL DEFAULT '',
  `quantity` int NOT NULL DEFAULT '1',
  `unit_price` decimal(10,2) NOT NULL,
  `total` decimal(10,2) NOT NULL,
  `rx_option` varchar(120) NOT NULL DEFAULT '',
  `rx_od` varchar(20) NOT NULL DEFAULT '',
  `rx_oi` varchar(20) NOT NULL DEFAULT '',
  `customer_name` varchar(120) NOT NULL DEFAULT '',
  `user_id` bigint DEFAULT NULL,
  `status` varchar(20) NOT NULL DEFAULT 'recibido',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `inventory_id` bigint DEFAULT NULL,
  `lab_notes` varchar(500) NOT NULL DEFAULT '',
  `pos_sale_id` bigint DEFAULT NULL,
  `lab_sheet_id` bigint DEFAULT NULL,
  `lab_sin_hoja` tinyint(1) NOT NULL DEFAULT '0',
  `lab_externo` tinyint(1) NOT NULL DEFAULT '0',
  `lab_directo` tinyint(1) NOT NULL DEFAULT '0',
  `lab_limpio` tinyint(1) NOT NULL DEFAULT '0',
  `convenio` varchar(20) NOT NULL DEFAULT '',
  `convenio_empresa` varchar(80) NOT NULL DEFAULT '',
  `pago_ref` varchar(40) NOT NULL DEFAULT '',
  `entrega` varchar(12) NOT NULL DEFAULT '',
  `entrega_direccion` text,
  `lab_entrega` date DEFAULT NULL,
  `lab_express` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `idx_orders_user_id` (`user_id`),
  KEY `idx_orders_pos_sale` (`pos_sale_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `pagos_clip` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `ref` varchar(40) NOT NULL,
  `clip_id` varchar(100) NOT NULL DEFAULT '',
  `url` text,
  `monto` decimal(12,2) NOT NULL DEFAULT '0.00',
  `estado` varchar(20) NOT NULL DEFAULT 'pendiente',
  `clip_estado` varchar(60) NOT NULL DEFAULT '',
  `items` mediumtext,
  `cliente_nombre` varchar(160) NOT NULL DEFAULT '',
  `cliente_email` varchar(160) NOT NULL DEFAULT '',
  `cliente_tel` varchar(40) NOT NULL DEFAULT '',
  `user_id` bigint DEFAULT NULL,
  `order_ids` varchar(400) NOT NULL DEFAULT '',
  `creado` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `pagado` datetime DEFAULT NULL,
  `actualizado` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `entrega` varchar(12) NOT NULL DEFAULT 'sucursal',
  `entrega_direccion` text,
  PRIMARY KEY (`id`),
  UNIQUE KEY `ref` (`ref`),
  KEY `idx_pagos_clip_clip_id` (`clip_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `patient_antecedentes` (
  `patient_key` varchar(190) NOT NULL,
  `patient_name` varchar(190) NOT NULL DEFAULT '',
  `data` text NOT NULL,
  `updated_by` varchar(120) NOT NULL DEFAULT '',
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`patient_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `pos_clients` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `numero` varchar(20) NOT NULL,
  `clave` varchar(30) NOT NULL DEFAULT '',
  `nombre` varchar(120) NOT NULL,
  `celular` varchar(20) NOT NULL DEFAULT '',
  `representante` varchar(120) NOT NULL DEFAULT '',
  `dias_credito` int NOT NULL DEFAULT '0',
  `limite_credito` decimal(12,2) NOT NULL DEFAULT '0.00',
  `created_by` varchar(120) NOT NULL DEFAULT '',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `client_uuid` varchar(36) DEFAULT NULL,
  `correo` varchar(160) NOT NULL DEFAULT '',
  `nacimiento` varchar(10) NOT NULL DEFAULT '',
  `direccion` varchar(255) NOT NULL DEFAULT '',
  `tipo` varchar(10) NOT NULL DEFAULT 'Particular',
  `empresa` varchar(120) NOT NULL DEFAULT '',
  `pasatiempo` varchar(120) NOT NULL DEFAULT '',
  `profesion` varchar(120) NOT NULL DEFAULT '',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_pos_clients_numero` (`numero`),
  UNIQUE KEY `uq_pos_clients_client_uuid` (`client_uuid`),
  KEY `idx_pos_clients_nombre` (`nombre`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `pos_credit_payments` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `credit_id` bigint NOT NULL,
  `client_id` bigint NOT NULL,
  `monto` decimal(12,2) NOT NULL DEFAULT '0.00',
  `forma_pago` varchar(20) NOT NULL DEFAULT 'efectivo',
  `referencia` varchar(80) NOT NULL DEFAULT '',
  `cajero` varchar(120) NOT NULL DEFAULT '',
  `fecha` date NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `cancelado` tinyint(1) NOT NULL DEFAULT '0',
  `cancelado_por` varchar(120) NOT NULL DEFAULT '',
  `cancelado_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_pos_pay_credit` (`credit_id`),
  KEY `idx_pos_pay_client` (`client_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `pos_credits` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `sale_id` bigint NOT NULL,
  `client_id` bigint NOT NULL,
  `monto` decimal(12,2) NOT NULL DEFAULT '0.00',
  `saldo` decimal(12,2) NOT NULL DEFAULT '0.00',
  `fecha` date NOT NULL,
  `vence` date DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_pos_credits_sale` (`sale_id`),
  KEY `idx_pos_credits_client` (`client_id`,`saldo`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `pos_sale_items` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `sale_id` bigint NOT NULL,
  `inventory_id` bigint DEFAULT NULL,
  `clave` varchar(60) NOT NULL DEFAULT '',
  `descripcion` varchar(200) NOT NULL,
  `cantidad` int NOT NULL DEFAULT '1',
  `precio` decimal(12,2) NOT NULL DEFAULT '0.00',
  `descuento` decimal(5,2) NOT NULL DEFAULT '0.00',
  `importe` decimal(12,2) NOT NULL DEFAULT '0.00',
  PRIMARY KEY (`id`),
  KEY `idx_pos_items_sale` (`sale_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `pos_sales` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `client_id` bigint DEFAULT NULL,
  `cliente` varchar(120) NOT NULL DEFAULT '',
  `cajero` varchar(120) NOT NULL DEFAULT '',
  `subtotal` decimal(12,2) NOT NULL DEFAULT '0.00',
  `descuento` decimal(12,2) NOT NULL DEFAULT '0.00',
  `total` decimal(12,2) NOT NULL DEFAULT '0.00',
  `efectivo` decimal(12,2) NOT NULL DEFAULT '0.00',
  `tarjeta` decimal(12,2) NOT NULL DEFAULT '0.00',
  `transferencia` decimal(12,2) NOT NULL DEFAULT '0.00',
  `vales` decimal(12,2) NOT NULL DEFAULT '0.00',
  `cheque` decimal(12,2) NOT NULL DEFAULT '0.00',
  `credito` decimal(12,2) NOT NULL DEFAULT '0.00',
  `cambio` decimal(12,2) NOT NULL DEFAULT '0.00',
  `referencia` varchar(80) NOT NULL DEFAULT '',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `propina` decimal(12,2) NOT NULL DEFAULT '0.00',
  `propina_forma` varchar(20) NOT NULL DEFAULT '',
  `cancelada` tinyint(1) NOT NULL DEFAULT '0',
  `cancelada_at` datetime DEFAULT NULL,
  `cancelada_por` varchar(120) NOT NULL DEFAULT '',
  `cancel_motivo` varchar(200) NOT NULL DEFAULT '',
  `client_uuid` varchar(36) DEFAULT NULL,
  `offline_folio` varchar(30) NOT NULL DEFAULT '',
  `offline_at` datetime DEFAULT NULL,
  `device_id` bigint DEFAULT NULL,
  `cita_id` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_pos_sales_client_uuid` (`client_uuid`),
  KEY `idx_pos_sales_client` (`client_id`),
  KEY `idx_pos_sales_created` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `postulaciones` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `vacante_id` bigint NOT NULL DEFAULT '0',
  `vacante_titulo` varchar(160) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `sucursal` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `nombre` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `correo` varchar(160) COLLATE utf8mb4_unicode_ci NOT NULL,
  `telefono` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `mensaje` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `cv_key` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `cv_nombre` varchar(160) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `cv_tipo` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `cv_size` int NOT NULL DEFAULT '0',
  `cv_token` varchar(48) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `estado` varchar(12) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'nueva',
  `canal` varchar(12) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'correo',
  `correo_enviado` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_post_vac` (`vacante_id`,`created_at`),
  KEY `idx_post_estado` (`estado`,`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `product_images` (
  `id` int NOT NULL AUTO_INCREMENT,
  `product_id` int NOT NULL,
  `image_key` varchar(255) NOT NULL,
  `position` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `product_id` (`product_id`),
  CONSTRAINT `product_images_ibfk_1` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `product_inv_fotos` (
  `product_id` bigint NOT NULL,
  `inv_foto_id` bigint NOT NULL,
  `aprobada` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`product_id`,`inv_foto_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `products` (
  `id` int NOT NULL AUTO_INCREMENT,
  `title` varchar(150) NOT NULL,
  `brand` varchar(100) NOT NULL,
  `year` varchar(4) DEFAULT NULL,
  `model` varchar(100) DEFAULT NULL,
  `price` decimal(10,2) NOT NULL DEFAULT '0.00',
  `old_price` decimal(10,2) NOT NULL DEFAULT '0.00',
  `promo_ends_at` datetime DEFAULT NULL,
  `icon` varchar(20) NOT NULL DEFAULT 'round',
  `badge` varchar(40) NOT NULL DEFAULT '',
  `description` text NOT NULL,
  `logo_key` varchar(255) NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `inv_item_id` bigint DEFAULT NULL,
  `tipo_armazon` varchar(60) NOT NULL DEFAULT '',
  `materiales` varchar(160) NOT NULL DEFAULT '',
  `mica_tipo` varchar(12) NOT NULL DEFAULT '',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `receptionists` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(120) NOT NULL,
  `email` varchar(190) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `sucursal` varchar(20) NOT NULL DEFAULT 'hermosillo',
  PRIMARY KEY (`id`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `settings` (
  `key` varchar(50) NOT NULL,
  `value` varchar(255) NOT NULL,
  PRIMARY KEY (`key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `site_settings` (
  `id` int NOT NULL,
  `titulo` varchar(255) NOT NULL DEFAULT '',
  `titulo_destacado` varchar(255) NOT NULL DEFAULT '',
  `subtitulo` varchar(500) NOT NULL DEFAULT '',
  `btn_principal_texto` varchar(100) NOT NULL DEFAULT '',
  `btn_principal_link` varchar(255) NOT NULL DEFAULT '',
  `btn_secundario_texto` varchar(100) NOT NULL DEFAULT '',
  `btn_secundario_link` varchar(255) NOT NULL DEFAULT '',
  `facebook` varchar(255) NOT NULL DEFAULT '',
  `instagram` varchar(255) NOT NULL DEFAULT '',
  `whatsapp` varchar(255) NOT NULL DEFAULT '',
  `video_key` varchar(255) NOT NULL DEFAULT '',
  `ocultar_nav_tienda` tinyint(1) NOT NULL DEFAULT '0',
  `ocultar_seccion_promos` tinyint(1) NOT NULL DEFAULT '0',
  `ocultar_seccion_anuncios` tinyint(1) NOT NULL DEFAULT '0',
  `ocultar_seccion_tienda` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `sms_queue` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `celular` varchar(20) NOT NULL,
  `mensaje` varchar(320) NOT NULL,
  `status` varchar(20) NOT NULL DEFAULT 'pendiente',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `sent_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_sms_queue_status` (`status`,`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `solicitudes_factura` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `nombre` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `rfc` varchar(13) COLLATE utf8mb4_unicode_ci NOT NULL,
  `regimen` varchar(3) COLLATE utf8mb4_unicode_ci NOT NULL,
  `cp` varchar(5) COLLATE utf8mb4_unicode_ci NOT NULL,
  `uso_cfdi` varchar(4) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'G03',
  `forma_pago` varchar(2) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `correo` varchar(160) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ticket_key` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `ticket_nombre` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `ticket_tipo` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `ticket_size` int NOT NULL DEFAULT '0',
  `ticket_folio` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `estado` varchar(12) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pendiente',
  `correo_enviado` tinyint(1) NOT NULL DEFAULT '0',
  `facturada_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_fac_estado` (`estado`,`created_at`),
  KEY `idx_fac_rfc` (`rfc`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `staff_activity_log` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `staff_role` varchar(32) NOT NULL,
  `staff_id` bigint NOT NULL,
  `staff_name` varchar(120) NOT NULL DEFAULT '',
  `kind` varchar(16) NOT NULL,
  `action` varchar(64) NOT NULL DEFAULT '',
  `description` varchar(500) NOT NULL,
  `context` varchar(300) NOT NULL DEFAULT '',
  `page` varchar(255) NOT NULL DEFAULT '',
  `method` varchar(8) NOT NULL DEFAULT '',
  `path` varchar(255) NOT NULL DEFAULT '',
  `status_code` smallint NOT NULL DEFAULT '0',
  `details` text,
  `ip` varchar(45) NOT NULL DEFAULT '',
  `user_agent` varchar(255) NOT NULL DEFAULT '',
  `created_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  KEY `idx_activity_created` (`created_at`),
  KEY `idx_activity_staff` (`staff_role`,`staff_id`,`created_at`),
  KEY `idx_activity_kind` (`kind`,`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `staff_announcement_recipients` (
  `announcement_id` bigint NOT NULL,
  `staff_role` varchar(32) NOT NULL,
  `staff_id` bigint NOT NULL,
  `read_at` datetime DEFAULT NULL,
  PRIMARY KEY (`announcement_id`,`staff_role`,`staff_id`),
  KEY `idx_recipients_staff` (`staff_role`,`staff_id`,`read_at`),
  CONSTRAINT `fk_recipients_announcement` FOREIGN KEY (`announcement_id`) REFERENCES `staff_announcements` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `staff_announcements` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `title` varchar(150) NOT NULL,
  `body` text NOT NULL,
  `body_html` mediumtext,
  `audience` varchar(16) NOT NULL,
  `audience_role` varchar(32) DEFAULT NULL,
  `created_by_admin_id` bigint NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_announcements_created` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `staff_preferences` (
  `role` varchar(30) NOT NULL,
  `staff_id` bigint NOT NULL,
  `data` longtext NOT NULL,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`role`,`staff_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `ticket_templates` (
  `kind` varchar(32) NOT NULL,
  `data` mediumtext NOT NULL,
  `updated_by` varchar(120) NOT NULL DEFAULT '',
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`kind`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `tryon_estilos` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `slug` varchar(60) NOT NULL,
  `nombre` varchar(60) NOT NULL,
  `image_key` varchar(200) NOT NULL DEFAULT '',
  `base` tinyint(1) NOT NULL DEFAULT '0',
  `orden` int NOT NULL DEFAULT '0',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_tryon_slug` (`slug`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `users` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(150) NOT NULL,
  `email` varchar(190) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `phone` varchar(30) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `role` varchar(20) NOT NULL DEFAULT 'cliente',
  `auth_provider` varchar(20) NOT NULL DEFAULT 'formulario',
  `apellido` varchar(255) NOT NULL DEFAULT '',
  `fecha_nacimiento` date DEFAULT NULL,
  `direccion` varchar(500) NOT NULL DEFAULT '',
  PRIMARY KEY (`id`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `vacantes` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `titulo` varchar(160) COLLATE utf8mb4_unicode_ci NOT NULL,
  `descripcion` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `descripcion_html` mediumtext COLLATE utf8mb4_unicode_ci,
  `sucursal` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'hermosillo',
  `tipos` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `salario_min` decimal(12,2) NOT NULL DEFAULT '0.00',
  `salario_max` decimal(12,2) NOT NULL DEFAULT '0.00',
  `salario_periodo` varchar(12) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'mensual',
  `salario_oculto` tinyint(1) NOT NULL DEFAULT '0',
  `horario_tipo` varchar(12) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'fijo',
  `horario_texto` varchar(160) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `horario_json` text COLLATE utf8mb4_unicode_ci,
  `publicada` tinyint(1) NOT NULL DEFAULT '1',
  `created_by` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_vac_pub` (`publicada`,`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
