package db

// seed_staff.go — cuentas fijas del equipo (Blog, Inventario, Laboratorio).
//
// En Avante estas cuentas venían con correo y contraseña fijos. En la línea
// blanca cada óptica pone los suyos con variables de entorno; si no están,
// no se crea nada (la tabla sí). Solo se crean si todavía no existen; nunca
// cambian una cuenta que ya está. Después puedes borrar las variables.
//
//	BLOG_EMAIL / BLOG_PASSWORD               — cuenta que solo ve Blog
//	INVENTARIO_EMAIL / INVENTARIO_PASSWORD   — panel de Inventario
//	LABORATORIO_EMAIL / LABORATORIO_PASSWORD — panel de Laboratorio
//	(…_NAME opcional en cada una)

import (
	"log"
	"os"
	"strings"

	"golang.org/x/crypto/bcrypt"
)

func seedStaffAccount(table, prefix, defName string) {
	email := strings.ToLower(strings.TrimSpace(os.Getenv(prefix + "_EMAIL")))
	pass := os.Getenv(prefix + "_PASSWORD")
	if email == "" || pass == "" {
		return
	}
	name := strings.TrimSpace(os.Getenv(prefix + "_NAME"))
	if name == "" {
		name = defName
	}
	hash, err := bcrypt.GenerateFromPassword([]byte(pass), bcrypt.DefaultCost)
	if err != nil {
		log.Printf("%s: no se pudo cifrar la contraseña: %v", table, err)
		return
	}
	res, err := DB.Exec("INSERT IGNORE INTO "+table+" (name, email, password_hash) VALUES (?, ?, ?)", name, email, string(hash))
	if err != nil {
		log.Printf("%s: no se pudo crear la cuenta %s: %v", table, email, err)
		return
	}
	if n, _ := res.RowsAffected(); n > 0 {
		log.Printf("%s: cuenta %s creada", table, email)
	}
}
