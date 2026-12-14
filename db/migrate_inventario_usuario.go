package db

import "log"

// EnsureInventoryUsersTable crea la tabla de las cuentas de Inventario
// (como employees, receptionists… cada rol de staff tiene su tabla) y,
// si todavía no existe, la cuenta inicial:
//
// La cuenta se crea con variables de entorno (ver db/seed_staff.go).
//
// Se llama al arrancar; no borra ni cambia cuentas existentes.
func EnsureInventoryUsersTable() {
	if _, err := DB.Exec(`CREATE TABLE IF NOT EXISTS inventory_users (
		id            BIGINT AUTO_INCREMENT PRIMARY KEY,
		name          VARCHAR(120) NOT NULL,
		email         VARCHAR(190) NOT NULL,
		password_hash VARCHAR(255) NOT NULL,
		created_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
		UNIQUE KEY uq_inventory_users_email (email)
	) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci`); err != nil {
		log.Printf("inventario: no se pudo crear la tabla inventory_users: %v", err)
		return
	}
	seedStaffAccount("inventory_users", "INVENTARIO", "Inventario")
}
