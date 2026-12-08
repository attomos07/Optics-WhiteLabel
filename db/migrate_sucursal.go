package db

import "log"

// EnsureSucursalesTable crea la tabla de sucursales (Admin → Configuración
// → Sucursales). Si está vacía da de alta una "Matriz" para empezar; la
// óptica le cambia el nombre y agrega las demás desde el panel.
//
// SQL equivalente (por si se prefiere crearla a mano en Railway):
//
//	CREATE TABLE sucursales (
//	  id         INT AUTO_INCREMENT PRIMARY KEY,
//	  clave      VARCHAR(20)  NOT NULL UNIQUE,
//	  nombre     VARCHAR(80)  NOT NULL,
//	  direccion  VARCHAR(255) NOT NULL DEFAULT '',
//	  telefono   VARCHAR(30)  NOT NULL DEFAULT '',
//	  whatsapp   VARCHAR(30)  NOT NULL DEFAULT '',
//	  mapa       VARCHAR(255) NOT NULL DEFAULT '',
//	  orden      INT          NOT NULL DEFAULT 0,
//	  activa     TINYINT(1)   NOT NULL DEFAULT 1,
//	  created_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP
//	);
//	INSERT INTO sucursales (clave, nombre, orden) VALUES ('matriz', 'Matriz', 1);
func EnsureSucursalesTable() {
	_, err := DB.Exec(`CREATE TABLE IF NOT EXISTS sucursales (
		id         INT AUTO_INCREMENT PRIMARY KEY,
		clave      VARCHAR(20)  NOT NULL UNIQUE,
		nombre     VARCHAR(80)  NOT NULL,
		direccion  VARCHAR(255) NOT NULL DEFAULT '',
		telefono   VARCHAR(30)  NOT NULL DEFAULT '',
		whatsapp   VARCHAR(30)  NOT NULL DEFAULT '',
		mapa       VARCHAR(255) NOT NULL DEFAULT '',
		orden      INT          NOT NULL DEFAULT 0,
		activa     TINYINT(1)   NOT NULL DEFAULT 1,
		created_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP
	)`)
	if err != nil {
		log.Printf("sucursales: no se pudo crear la tabla: %v", err)
		return
	}
	var n int
	if err := DB.QueryRow(`SELECT COUNT(*) FROM sucursales`).Scan(&n); err == nil && n == 0 {
		if _, err := DB.Exec(`INSERT INTO sucursales (clave, nombre, orden) VALUES ('matriz', 'Matriz', 1)`); err != nil {
			log.Printf("sucursales: no se pudo dar de alta la Matriz: %v", err)
		}
	}
}

// EnsureStaffSucursal agrega la columna "sucursal" a las cuentas del
// equipo (admins, recepción, optometría y empleados). Vacía = la
// sucursal principal (la primera activa). Se llama al arrancar.
func EnsureStaffSucursal() {
	EnsureSucursalesTable()
	for _, t := range []string{"admins", "receptionists", "optometrists", "employees"} {
		var exists int
		if err := DB.QueryRow(`SELECT COUNT(*) FROM information_schema.TABLES
			WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = ?`, t).Scan(&exists); err != nil || exists == 0 {
			continue
		}
		if err := addColumnIfMissing(t, "sucursal", "VARCHAR(20) NOT NULL DEFAULT ''"); err != nil {
			log.Printf("sucursal: no se pudo agregar %s.sucursal: %v", t, err)
		}
	}
}
