package db

// migrate_base.go — crea todas las tablas del sistema en una base vacía.
//
// Las migraciones db/migrate_*.go solo agregan columnas y tablas nuevas;
// las tablas principales (users, orders, products, appointments, etc.) se
// crearon a mano en la primera instalación. Para que cada cliente nuevo del
// white label arranque solo, EnsureBaseSchema corre schema_base.sql antes de
// todo lo demás. Cada tabla usa IF NOT EXISTS: en una base con datos no
// cambia nada.
//
// Primer administrador: si la tabla admins está vacía y existen
// ADMIN_EMAIL y ADMIN_PASSWORD (ADMIN_NAME es opcional), se crea con esos
// datos. Después puedes borrar esas variables.

import (
	"context"
	_ "embed"
	"log"
	"os"
	"regexp"
	"strings"

	"golang.org/x/crypto/bcrypt"
)

//go:embed schema_base.sql
var schemaBaseSQL string

var reSchemaSplit = regexp.MustCompile(`;\s*\n`)

func EnsureBaseSchema() {
	ctx := context.Background()
	// Una sola conexión: FOREIGN_KEY_CHECKS es por sesión y algunas tablas
	// apuntan a otras que se crean después.
	conn, err := DB.Conn(ctx)
	if err != nil {
		log.Printf("esquema base: no se pudo abrir conexión: %v", err)
		return
	}
	defer conn.Close()

	_, _ = conn.ExecContext(ctx, "SET FOREIGN_KEY_CHECKS = 0")
	defer conn.ExecContext(ctx, "SET FOREIGN_KEY_CHECKS = 1")

	created, failed := 0, 0
	for _, stmt := range reSchemaSplit.Split(schemaBaseSQL, -1) {
		stmt = stripSQLComments(stmt)
		if stmt == "" {
			continue
		}
		if _, err := conn.ExecContext(ctx, stmt); err != nil {
			failed++
			log.Printf("esquema base: %v", err)
			continue
		}
		created++
	}
	log.Printf("esquema base: %d tablas revisadas (%d con error)", created, failed)

	// Fila única que usa el folio de pedidos (ORD-00001, ...).
	if _, err := conn.ExecContext(ctx,
		"INSERT IGNORE INTO order_settings (id, code_prefix, next_number) VALUES (1, 'ORD', 1)"); err != nil {
		log.Printf("esquema base: order_settings: %v", err)
	}

	ensureFirstAdmin(ctx)
}

func stripSQLComments(stmt string) string {
	var b strings.Builder
	for _, line := range strings.Split(stmt, "\n") {
		if strings.HasPrefix(strings.TrimSpace(line), "--") {
			continue
		}
		b.WriteString(line)
		b.WriteString("\n")
	}
	return strings.TrimSpace(b.String())
}

// ensureFirstAdmin crea el primer administrador si todavía no hay ninguno.
func ensureFirstAdmin(ctx context.Context) {
	email := strings.ToLower(strings.TrimSpace(os.Getenv("ADMIN_EMAIL")))
	password := os.Getenv("ADMIN_PASSWORD")
	if email == "" || password == "" {
		return
	}
	var n int
	if err := DB.QueryRowContext(ctx, "SELECT COUNT(*) FROM admins").Scan(&n); err != nil || n > 0 {
		return
	}
	name := strings.TrimSpace(os.Getenv("ADMIN_NAME"))
	if name == "" {
		name = "Administrador"
	}
	hash, err := bcrypt.GenerateFromPassword([]byte(password), bcrypt.DefaultCost)
	if err != nil {
		log.Printf("esquema base: no se pudo crear el primer admin: %v", err)
		return
	}
	if _, err := DB.ExecContext(ctx,
		"INSERT INTO admins (name, email, password_hash) VALUES (?, ?, ?)", name, email, string(hash)); err != nil {
		log.Printf("esquema base: no se pudo crear el primer admin: %v", err)
		return
	}
	log.Printf("esquema base: primer administrador creado (%s). Ya puedes borrar ADMIN_PASSWORD de las variables.", email)
}
