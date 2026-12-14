package models

import (
	"database/sql"
	"errors"
	"regexp"
	"sort"
	"strings"
	"sync"
	"time"

	"avante-optics/db"
)

// SUCURSALES: cada óptica da de alta las suyas en Admin → Configuración
// (tabla "sucursales", ver db.EnsureSucursalesTable). Cada cuenta del
// equipo (admin, recepción, optometría y empleados) y cada vacante
// pertenecen a una sucursal; el sitio público las muestra en "Encuéntranos"
// y en el pie de página.
//
// La clave ("matriz", "centro-2"…) se genera del nombre al crearla y ya
// no cambia, porque es la que guardan las cuentas y las vacantes.

type Sucursal struct {
	ID        int64  `json:"id"`
	Key       string `json:"key"`
	Label     string `json:"label"`
	Direccion string `json:"direccion"`
	Telefono  string `json:"telefono"`
	WhatsApp  string `json:"whatsapp"`
	// Mapa: dirección o "lat,lng" para el mapa y "Cómo llegar".
	Mapa   string `json:"mapa"`
	Orden  int    `json:"orden"`
	Activa bool   `json:"activa"`
}

// MapaQuery: lo que se busca en Google Maps (si no hay, la dirección).
func (s Sucursal) MapaQuery() string {
	if q := strings.TrimSpace(s.Mapa); q != "" {
		return q
	}
	return s.Direccion
}

// WhatsAppDigits: el WhatsApp como lo pide wa.me (52 + 10 dígitos).
func (s Sucursal) WhatsAppDigits() string { return waDigits(s.WhatsApp) }

const sucursalFallbackKey = "matriz"

var (
	ErrSucursalInvalida   = errors.New("sucursal no válida")
	ErrSucursalNotFound   = errors.New("sucursal no encontrada")
	ErrSucursalEnUso      = errors.New("la sucursal tiene cuentas o vacantes asignadas")
	ErrSucursalUltima     = errors.New("debe quedar al menos una sucursal activa")
	ErrSucursalNombre     = errors.New("escribe el nombre de la sucursal")
	sucursalNonAlnum      = regexp.MustCompile(`[^a-z0-9]+`)
	sucursalCache         struct {
		sync.RWMutex
		list   []Sucursal
		loaded time.Time
	}
)

const sucursalCacheTTL = 60 * time.Second // por si hay varias instancias

// staffSucursalTables: rol → tabla de la cuenta.
var staffSucursalTables = map[string]string{
	"admin":        "admins",
	"receptionist": "receptionists",
	"optometrist":  "optometrists",
	"employee":     "employees",
	"auxadmin":     "aux_admins",
}

func invalidateSucursales() {
	sucursalCache.Lock()
	sucursalCache.loaded = time.Time{}
	sucursalCache.Unlock()
}

// allSucursales: todas (activas e inactivas), por orden. Si la tabla no
// existe o está vacía regresa una "Matriz" para que nada truene.
func allSucursales() []Sucursal {
	sucursalCache.RLock()
	if !sucursalCache.loaded.IsZero() && time.Since(sucursalCache.loaded) < sucursalCacheTTL {
		l := sucursalCache.list
		sucursalCache.RUnlock()
		return l
	}
	sucursalCache.RUnlock()

	list := []Sucursal{}
	if db.DB != nil {
		rows, err := db.DB.Query(`SELECT id, clave, nombre, direccion, telefono, whatsapp, mapa, orden, activa
			FROM sucursales ORDER BY orden, id`)
		if err == nil {
			for rows.Next() {
				var s Sucursal
				if rows.Scan(&s.ID, &s.Key, &s.Label, &s.Direccion, &s.Telefono, &s.WhatsApp, &s.Mapa, &s.Orden, &s.Activa) == nil {
					list = append(list, s)
				}
			}
			rows.Close()
		}
	}
	if len(list) == 0 {
		list = []Sucursal{{Key: sucursalFallbackKey, Label: "Matriz", Activa: true}}
	}
	sucursalCache.Lock()
	sucursalCache.list, sucursalCache.loaded = list, time.Now()
	sucursalCache.Unlock()
	return list
}

// ListSucursales: las activas, en orden (selects, sitio público, stats).
func ListSucursales() []Sucursal {
	out := []Sucursal{}
	for _, s := range allSucursales() {
		if s.Activa {
			out = append(out, s)
		}
	}
	if len(out) == 0 {
		out = allSucursales()[:1]
	}
	return out
}

// AdminListSucursales: todas, para Configuración.
func AdminListSucursales() []Sucursal { return allSucursales() }

// SucursalDefault: la primera activa (a ella caen las cuentas sin sucursal).
func SucursalDefault() string { return ListSucursales()[0].Key }

func findSucursal(k string) (Sucursal, bool) {
	k = strings.ToLower(strings.TrimSpace(k))
	for _, s := range allSucursales() {
		if s.Key == k {
			return s, true
		}
	}
	return Sucursal{}, false
}

// SucursalValida dice si la clave es de una sucursal dada de alta.
func SucursalValida(k string) bool { _, ok := findSucursal(k); return ok }

// SucursalLabel: clave → nombre (vacía o desconocida → la principal).
func SucursalLabel(k string) string {
	if s, ok := findSucursal(k); ok {
		return s.Label
	}
	return ListSucursales()[0].Label
}

// SucursalesWhatsApp: clave → WhatsApp (wa.me) de cada sucursal.
func SucursalesWhatsApp() map[string]string {
	m := map[string]string{}
	for _, s := range allSucursales() {
		if d := s.WhatsAppDigits(); d != "" {
			m[s.Key] = d
		}
	}
	return m
}

// SucursalWhatsApp: el de esa sucursal o, si no tiene, el de la principal.
func SucursalWhatsApp(k string) string {
	if s, ok := findSucursal(k); ok && s.WhatsAppDigits() != "" {
		return s.WhatsAppDigits()
	}
	for _, s := range ListSucursales() {
		if d := s.WhatsAppDigits(); d != "" {
			return d
		}
	}
	return ""
}

func waDigits(v string) string {
	d := strings.Map(func(r rune) rune {
		if r >= '0' && r <= '9' {
			return r
		}
		return -1
	}, v)
	if len(d) == 10 {
		d = "52" + d
	}
	return d
}

/* ---------- Alta / edición / baja (Admin → Configuración) ---------- */

type SucursalInput struct {
	Label     string `json:"label"`
	Direccion string `json:"direccion"`
	Telefono  string `json:"telefono"`
	WhatsApp  string `json:"whatsapp"`
	Mapa      string `json:"mapa"`
	Activa    *bool  `json:"activa"`
}

func (in *SucursalInput) clean() error {
	cut := func(s string, n int) string {
		s = strings.TrimSpace(s)
		if r := []rune(s); len(r) > n {
			s = string(r[:n])
		}
		return s
	}
	in.Label = cut(in.Label, 80)
	in.Direccion = cut(in.Direccion, 255)
	in.Telefono = cut(in.Telefono, 30)
	in.WhatsApp = cut(in.WhatsApp, 30)
	in.Mapa = cut(in.Mapa, 255)
	if in.Label == "" {
		return ErrSucursalNombre
	}
	return nil
}

func sucursalSlug(name string) string {
	r := strings.NewReplacer("á", "a", "é", "e", "í", "i", "ó", "o", "ú", "u", "ü", "u", "ñ", "n")
	s := sucursalNonAlnum.ReplaceAllString(r.Replace(strings.ToLower(name)), "-")
	s = strings.Trim(s, "-")
	if len(s) > 16 {
		s = strings.Trim(s[:16], "-")
	}
	if s == "" {
		s = "sucursal"
	}
	return s
}

// CreateSucursal da de alta una sucursal al final de la lista.
func CreateSucursal(in SucursalInput) (Sucursal, error) {
	if err := in.clean(); err != nil {
		return Sucursal{}, err
	}
	base := sucursalSlug(in.Label)
	key := base
	for i := 2; SucursalValida(key); i++ {
		key = base + "-" + itoa(i)
	}
	activa := in.Activa == nil || *in.Activa
	var orden int
	_ = db.DB.QueryRow(`SELECT COALESCE(MAX(orden), 0) + 1 FROM sucursales`).Scan(&orden)
	res, err := db.DB.Exec(`INSERT INTO sucursales (clave, nombre, direccion, telefono, whatsapp, mapa, orden, activa)
		VALUES (?, ?, ?, ?, ?, ?, ?, ?)`, key, in.Label, in.Direccion, in.Telefono, in.WhatsApp, in.Mapa, orden, activa)
	if err != nil {
		return Sucursal{}, err
	}
	id, _ := res.LastInsertId()
	invalidateSucursales()
	return Sucursal{ID: id, Key: key, Label: in.Label, Direccion: in.Direccion, Telefono: in.Telefono, WhatsApp: in.WhatsApp, Mapa: in.Mapa, Orden: orden, Activa: activa}, nil
}

// UpdateSucursal cambia sus datos (la clave no cambia).
func UpdateSucursal(id int64, in SucursalInput) error {
	if err := in.clean(); err != nil {
		return err
	}
	var activa bool
	if err := db.DB.QueryRow(`SELECT activa FROM sucursales WHERE id = ?`, id).Scan(&activa); err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return ErrSucursalNotFound
		}
		return err
	}
	if in.Activa != nil {
		if activa && !*in.Activa && countActivas() <= 1 {
			return ErrSucursalUltima
		}
		activa = *in.Activa
	}
	_, err := db.DB.Exec(`UPDATE sucursales SET nombre = ?, direccion = ?, telefono = ?, whatsapp = ?, mapa = ?, activa = ? WHERE id = ?`,
		in.Label, in.Direccion, in.Telefono, in.WhatsApp, in.Mapa, activa, id)
	invalidateSucursales()
	return err
}

// MoveSucursales guarda el orden (ids en el orden nuevo).
func MoveSucursales(ids []int64) error {
	for i, id := range ids {
		if _, err := db.DB.Exec(`UPDATE sucursales SET orden = ? WHERE id = ?`, i+1, id); err != nil {
			return err
		}
	}
	invalidateSucursales()
	return nil
}

// DeleteSucursal la borra solo si nadie la usa y no es la última activa.
// Regresa cuántas cuentas y vacantes la tienen cuando está en uso.
func DeleteSucursal(id int64) (int, error) {
	var key string
	var activa bool
	if err := db.DB.QueryRow(`SELECT clave, activa FROM sucursales WHERE id = ?`, id).Scan(&key, &activa); err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return 0, ErrSucursalNotFound
		}
		return 0, err
	}
	if activa && countActivas() <= 1 {
		return 0, ErrSucursalUltima
	}
	n := 0
	tables := []string{"vacantes"}
	for _, t := range staffSucursalTables {
		tables = append(tables, t)
	}
	sort.Strings(tables)
	for _, t := range tables {
		var c int
		if db.DB.QueryRow("SELECT COUNT(*) FROM "+t+" WHERE sucursal = ?", key).Scan(&c) == nil {
			n += c
		}
	}
	if n > 0 {
		return n, ErrSucursalEnUso
	}
	if _, err := db.DB.Exec(`DELETE FROM sucursales WHERE id = ?`, id); err != nil {
		return 0, err
	}
	invalidateSucursales()
	return 0, nil
}

func countActivas() int {
	var n int
	_ = db.DB.QueryRow(`SELECT COUNT(*) FROM sucursales WHERE activa = 1`).Scan(&n)
	return n
}

func itoa(i int) string {
	if i == 0 {
		return "0"
	}
	b := []byte{}
	for i > 0 {
		b = append([]byte{byte('0' + i%10)}, b...)
		i /= 10
	}
	return string(b)
}

/* ---------- Sucursal de cada cuenta del equipo ---------- */

// RolTieneSucursal: solo las cuentas del equipo llevan sucursal.
func RolTieneSucursal(role string) bool { _, ok := staffSucursalTables[role]; return ok }

// StaffSucursal regresa la clave de la sucursal de una cuenta del equipo
// ("" si el rol no lleva sucursal). Sin sucursal válida → la principal.
func StaffSucursal(role string, id int64) string {
	t, ok := staffSucursalTables[role]
	if !ok || id <= 0 {
		return ""
	}
	var s string
	if err := db.DB.QueryRow("SELECT COALESCE(sucursal, '') FROM "+t+" WHERE id = ?", id).Scan(&s); err != nil || !SucursalValida(s) {
		return SucursalDefault()
	}
	return s
}

// SetStaffSucursal cambia la sucursal de una cuenta del equipo.
func SetStaffSucursal(role string, id int64, suc string) error {
	t, ok := staffSucursalTables[role]
	if !ok {
		return nil
	}
	if !SucursalValida(suc) {
		return ErrSucursalInvalida
	}
	_, err := db.DB.Exec("UPDATE "+t+" SET sucursal = ? WHERE id = ?", suc, id)
	return err
}

// SetStaffSucursalByEmail: igual, pero ubicando la cuenta por su correo
// (recién creada, cuando todavía no se tiene el id a la mano).
func SetStaffSucursalByEmail(role, email, suc string) error {
	t, ok := staffSucursalTables[role]
	if !ok {
		return nil
	}
	if !SucursalValida(suc) {
		return ErrSucursalInvalida
	}
	_, err := db.DB.Exec("UPDATE "+t+" SET sucursal = ? WHERE email = ?", suc, email)
	return err
}
