// Package brand: datos de la marca de la óptica (línea blanca).
//
// Se configuran con variables de entorno:
//
//	BRAND_NAME   — nombre comercial (panel, sitio, correos, SMS). Default "Óptica Bien".
//	BRAND_EMAIL  — correo público de contacto. Default "contacto@tuoptica.mx".
//	BRAND_COLOR  — color principal de los correos (hex). Default "#161616".
package brand

import (
	"os"
	"regexp"
	"strings"
)

func env(k, def string) string {
	if v := strings.TrimSpace(os.Getenv(k)); v != "" {
		return v
	}
	return def
}

// Name: nombre comercial de la óptica.
func Name() string { return env("BRAND_NAME", "Óptica Bien") }

// Email: correo público de contacto.
func Email() string { return env("BRAND_EMAIL", "contacto@tuoptica.mx") }

var reHex = regexp.MustCompile(`^#[0-9a-fA-F]{6}$`)

// Color: color principal para los correos (encabezados y botones).
func Color() string {
	if c := env("BRAND_COLOR", ""); reHex.MatchString(c) {
		return c
	}
	return "#161616"
}
