// Óptica Impresión — programa chiquito que vive en la compu de caja.
//
// El panel (Plantillas y Punto de venta) le manda el ticket ya listo
// en comandos ESC/POS y este programa lo entrega TAL CUAL a la
// impresora de Windows que se eligió (por ejemplo una ticketera de 58 u 80 mm).
// Así el ticket sale directo, sin el diálogo de Chrome, y la impresora
// predeterminada de Windows no se toca: lo demás se sigue imprimiendo
// en la impresora de hojas como siempre.
//
// Escucha solo en 127.0.0.1:17771 (no se ve desde la red) y solo acepta
// peticiones de las páginas del panel (ver allowedOrigin).
//
//	GET  /status  → versión, impresoras instaladas y la predeterminada
//	POST /print   → {"printer":"WL88S","data":"<base64 ESC/POS>","name":"Ticket 1024"}
//
// Uso:
//
//	opticaimpresion.exe               → se activa y queda abriendo con Windows
//	opticaimpresion.exe --desinstalar → deja de abrir con Windows y se cierra
//
// Dominios: además de localhost y *.up.railway.app, la primera vez que la
// página de otro dominio (el propio de la óptica) pide imprimir, el programa
// pregunta en pantalla si se le permite y lo recuerda en
// opticaimpresion-dominios.txt, junto al .exe.
//
// Compilar (desde esta carpeta):
//
//	GOOS=windows GOARCH=amd64 go build -ldflags "-H windowsgui -s -w" -o ../../static/downloads/opticaimpresion.exe
package main

import (
	"encoding/base64"
	"encoding/json"
	"errors"
	"flag"
	"io"
	"log"
	"net"
	"net/http"
	"net/url"
	"os"
	"path/filepath"
	"strings"
	"sync"
	"time"
)

const (
	version = "1.1.0"
	appName = "Óptica Impresión"
	appID   = "optica-impresion"
	addr    = "127.0.0.1:17771"
	maxJob  = 4 << 20 // 4 MB es muchísimo para un ticket
)

var extraOrigins []string

func main() {
	background := flag.Bool("background", false, "arranque automático con Windows (sin avisos)")
	uninstall := flag.Bool("desinstalar", false, "quitar el arranque automático")
	origins := flag.String("origins", "", "orígenes extra permitidos, separados por coma")
	flag.Parse()

	setupLog()
	if *origins != "" {
		extraOrigins = strings.Split(*origins, ",")
	}
	if env := os.Getenv("OPTICA_PRINT_ORIGINS"); env != "" {
		extraOrigins = append(extraOrigins, strings.Split(env, ",")...)
	}

	if *uninstall {
		err := removeAutostart()
		stopRunning()
		if err != nil {
			notify(appName, "No se pudo quitar el arranque automático:\n"+err.Error())
		} else {
			notify(appName, "Listo. Óptica Impresión ya no abrirá con Windows.\n\nPara volver a activarlo, abre el programa otra vez.")
		}
		return
	}

	if err := installAutostart(); err != nil {
		log.Printf("arranque automático: %v", err)
	}

	ln, err := net.Listen("tcp", addr)
	if err != nil {
		// Ya hay uno abierto (o el puerto está ocupado).
		if !*background {
			if pingRunning() {
				notify(appName, "Óptica Impresión ya está activo.\n\nYa puedes imprimir tickets desde el panel.")
			} else {
				notify(appName, "No se pudo iniciar: el puerto 17771 está ocupado por otro programa.")
			}
		}
		return
	}

	if !*background {
		notify(appName, "Óptica Impresión está activo.\n\nYa no hace falta abrirlo de nuevo: arranca solo cada vez que se enciende la compu.\n\nAhora en el panel ve a Plantillas → Ticketera y elige la impresora del ticket.")
	}
	log.Printf("Óptica Impresión %s escuchando en %s", version, addr)

	mux := http.NewServeMux()
	mux.HandleFunc("/status", withCORS(handleStatus))
	mux.HandleFunc("/print", withCORS(handlePrint))
	mux.HandleFunc("/quit", handleQuit)
	srv := &http.Server{Handler: mux, ReadHeaderTimeout: 10 * time.Second}
	if err := srv.Serve(ln); err != nil && !errors.Is(err, http.ErrServerClosed) {
		log.Printf("servidor: %v", err)
	}
}

/* ---------------- CORS / orígenes permitidos ---------------- */

// Solo las páginas del panel pueden pedir impresiones.
func allowedOrigin(origin string) bool {
	if origin == "" {
		return false
	}
	u, err := url.Parse(origin)
	if err != nil {
		return false
	}
	host := strings.ToLower(u.Hostname())
	switch {
	case strings.HasSuffix(host, ".up.railway.app"):
		return u.Scheme == "https"
	case host == "localhost" || host == "127.0.0.1":
		return true
	}
	for _, o := range extraOrigins {
		if strings.EqualFold(strings.TrimRight(strings.TrimSpace(o), "/"), strings.TrimRight(origin, "/")) {
			return true
		}
	}
	// Dominio propio de la óptica: se pregunta una vez en pantalla.
	if u.Scheme == "https" {
		return askOrigin(strings.ToLower(u.Scheme + "://" + u.Host))
	}
	return false
}

/* ---------------- dominios aprobados en esta compu ---------------- */

var (
	originsMu   sync.Mutex
	approved    map[string]bool     // aprobados (se guardan en el archivo)
	rejected    = map[string]bool{} // rechazados en esta sesión (no se vuelve a preguntar)
	originsFile string
)

func loadApproved() {
	approved = map[string]bool{}
	exe, err := os.Executable()
	if err != nil {
		return
	}
	originsFile = filepath.Join(filepath.Dir(exe), "opticaimpresion-dominios.txt")
	b, err := os.ReadFile(originsFile)
	if err != nil {
		return
	}
	for _, l := range strings.Split(string(b), "\n") {
		if l = strings.ToLower(strings.TrimSpace(l)); l != "" && !strings.HasPrefix(l, "#") {
			approved[l] = true
		}
	}
}

// askOrigin: si el dominio ya se aprobó, sí; si no, pregunta una sola vez
// (una pregunta a la vez; mientras se contesta, las demás peticiones esperan).
func askOrigin(origin string) bool {
	originsMu.Lock()
	defer originsMu.Unlock()
	if approved == nil {
		loadApproved()
	}
	if approved[origin] {
		return true
	}
	if rejected[origin] {
		return false
	}
	ok := confirm(appName, "La página "+origin+" quiere imprimir tickets y etiquetas en esta compu.\n\n¿Es el panel de tu óptica? Solo di que sí si lo reconoces.")
	if !ok {
		rejected[origin] = true
		log.Printf("dominio rechazado: %s", origin)
		return false
	}
	approved[origin] = true
	if originsFile != "" {
		if f, err := os.OpenFile(originsFile, os.O_CREATE|os.O_APPEND|os.O_WRONLY, 0o644); err == nil {
			_, _ = f.WriteString(origin + "\n")
			f.Close()
		}
	}
	log.Printf("dominio aprobado: %s", origin)
	return true
}

func withCORS(next http.HandlerFunc) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		origin := r.Header.Get("Origin")
		if !allowedOrigin(origin) {
			writeJSON(w, http.StatusForbidden, map[string]any{"ok": false, "error": "origen no permitido"})
			return
		}
		h := w.Header()
		h.Set("Access-Control-Allow-Origin", origin)
		h.Set("Vary", "Origin")
		h.Set("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
		h.Set("Access-Control-Allow-Headers", "Content-Type")
		// Chrome pide esto para que una página de internet hable con la compu local.
		h.Set("Access-Control-Allow-Private-Network", "true")
		h.Set("Access-Control-Allow-Local-Network", "true")
		h.Set("Access-Control-Max-Age", "600")
		if r.Method == http.MethodOptions {
			w.WriteHeader(http.StatusNoContent)
			return
		}
		next(w, r)
	}
}

/* ---------------- rutas ---------------- */

func handleStatus(w http.ResponseWriter, r *http.Request) {
	printers, err := listPrinters()
	resp := map[string]any{
		"ok":       true,
		"app":      appID,
		"version":  version,
		"printers": printers,
		"default":  defaultPrinter(),
	}
	if err != nil {
		resp["error"] = err.Error()
	}
	writeJSON(w, http.StatusOK, resp)
}

var printMu sync.Mutex

func handlePrint(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodPost {
		writeJSON(w, http.StatusMethodNotAllowed, map[string]any{"ok": false, "error": "usa POST"})
		return
	}
	var body struct {
		Printer string `json:"printer"`
		Data    string `json:"data"`
		Name    string `json:"name"`
	}
	if err := json.NewDecoder(io.LimitReader(r.Body, maxJob*2)).Decode(&body); err != nil {
		writeJSON(w, http.StatusBadRequest, map[string]any{"ok": false, "error": "datos inválidos"})
		return
	}
	body.Printer = strings.TrimSpace(body.Printer)
	if body.Printer == "" {
		writeJSON(w, http.StatusBadRequest, map[string]any{"ok": false, "error": "falta la impresora"})
		return
	}
	raw, err := base64.StdEncoding.DecodeString(body.Data)
	if err != nil || len(raw) == 0 {
		writeJSON(w, http.StatusBadRequest, map[string]any{"ok": false, "error": "el ticket viene vacío"})
		return
	}
	if len(raw) > maxJob {
		writeJSON(w, http.StatusRequestEntityTooLarge, map[string]any{"ok": false, "error": "el ticket es demasiado grande"})
		return
	}
	name := strings.TrimSpace(body.Name)
	if name == "" {
		name = "Ticket"
	}

	printMu.Lock()
	err = printRaw(body.Printer, name, raw)
	printMu.Unlock()
	if err != nil {
		log.Printf("imprimir en %q: %v", body.Printer, err)
		writeJSON(w, http.StatusBadGateway, map[string]any{"ok": false, "error": err.Error()})
		return
	}
	log.Printf("impreso %q en %q (%d bytes)", name, body.Printer, len(raw))
	writeJSON(w, http.StatusOK, map[string]any{"ok": true})
}

// /quit solo se acepta desde la misma compu y sin Origin (lo usa --desinstalar).
func handleQuit(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodPost || r.Header.Get("Origin") != "" || r.Header.Get("X-Optica-Quit") != "1" {
		w.WriteHeader(http.StatusForbidden)
		return
	}
	w.WriteHeader(http.StatusNoContent)
	go func() { time.Sleep(200 * time.Millisecond); os.Exit(0) }()
}

/* ---------------- utilidades ---------------- */

func writeJSON(w http.ResponseWriter, code int, v any) {
	w.Header().Set("Content-Type", "application/json; charset=utf-8")
	w.WriteHeader(code)
	_ = json.NewEncoder(w).Encode(v)
}

func pingRunning() bool {
	c := http.Client{Timeout: 1500 * time.Millisecond}
	req, _ := http.NewRequest(http.MethodGet, "http://"+addr+"/status", nil)
	req.Header.Set("Origin", "http://localhost")
	res, err := c.Do(req)
	if err != nil {
		return false
	}
	defer res.Body.Close()
	var s struct {
		App string `json:"app"`
	}
	_ = json.NewDecoder(res.Body).Decode(&s)
	return s.App == appID
}

func stopRunning() {
	c := http.Client{Timeout: 1500 * time.Millisecond}
	req, _ := http.NewRequest(http.MethodPost, "http://"+addr+"/quit", nil)
	req.Header.Set("X-Optica-Quit", "1")
	if res, err := c.Do(req); err == nil {
		res.Body.Close()
	}
}

// Bitácora chiquita junto al .exe (se reinicia si pasa de 1 MB).
func setupLog() {
	exe, err := os.Executable()
	if err != nil {
		return
	}
	p := filepath.Join(filepath.Dir(exe), "opticaimpresion.log")
	if st, err := os.Stat(p); err == nil && st.Size() > 1<<20 {
		_ = os.Remove(p)
	}
	f, err := os.OpenFile(p, os.O_CREATE|os.O_APPEND|os.O_WRONLY, 0o644)
	if err != nil {
		return
	}
	log.SetOutput(f)
	log.SetFlags(log.LstdFlags)
	log.Printf("---- inicio v%s ----", version)
}
