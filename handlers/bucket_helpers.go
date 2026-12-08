package handlers

// Utilidades compartidas para archivos en el bucket (Guías y otros
// módulos que suben PDF). Antes vivían junto con el módulo de formatos
// de Avante; en la línea blanca quedan aquí solas.

import (
	"context"
	"log"
	"net/http"
	"path/filepath"
	"regexp"
	"strings"
	"time"

	"github.com/gin-gonic/gin"

	"avante-optics/storage"
)

var bucketBadChars = regexp.MustCompile(`[\\/:*?"<>|\x00-\x1f\x7f]+`)

// cleanFileName limpia un nombre de archivo o carpeta (sin "/").
func cleanFileName(s string) string {
	s = bucketBadChars.ReplaceAllString(strings.TrimSpace(s), " ")
	s = strings.Join(strings.Fields(s), " ")
	s = strings.Trim(s, ". ")
	if r := []rune(s); len(r) > 120 {
		s = strings.TrimSpace(string(r[:120]))
	}
	return s
}

func bucketValidKey(key, prefix string) bool {
	return strings.HasPrefix(key, prefix) && len(key) > len(prefix) && len(key) <= 700 &&
		!strings.Contains(key, "..") && !strings.Contains(key, "//") && !strings.HasSuffix(key, "/")
}

func bucketBaseName(key string) string {
	if i := strings.LastIndex(key, "/"); i >= 0 {
		return key[i+1:]
	}
	return key
}

// bucketPDFName quita la extensión, limpia y vuelve a poner ".pdf".
func bucketPDFName(name string) string {
	base := strings.TrimSpace(name)
	if strings.EqualFold(filepath.Ext(base), ".pdf") {
		base = base[:len(base)-4]
	}
	base = cleanFileName(base)
	if base == "" {
		return ""
	}
	return base + ".pdf"
}

func bucketCtx(c *gin.Context) (context.Context, context.CancelFunc) {
	return context.WithTimeout(c.Request.Context(), 90*time.Second)
}

func bucketErr(c *gin.Context, where string, err error) {
	log.Printf("bucket.%s: %v", where, err)
	c.JSON(http.StatusBadGateway, gin.H{"error": "El almacenamiento no respondió. Intenta de nuevo."})
}

func bucketNotReady(c *gin.Context) bool {
	if storage.Ready() {
		return false
	}
	c.JSON(http.StatusServiceUnavailable, gin.H{"error": "El bucket de almacenamiento no está configurado en el servidor.", "code": "no_bucket"})
	return true
}

func staffName(c *gin.Context) string {
	v, _ := c.Get("staff_name")
	s, _ := v.(string)
	return s
}

// docBaseURL: esquema + host de la petición (para armar links públicos).
func docBaseURL(c *gin.Context) string {
	scheme := "https"
	if p := c.GetHeader("X-Forwarded-Proto"); p != "" {
		scheme = strings.TrimSpace(strings.Split(p, ",")[0])
	} else if c.Request.TLS == nil && (strings.HasPrefix(c.Request.Host, "localhost") || strings.HasPrefix(c.Request.Host, "127.")) {
		scheme = "http"
	}
	return scheme + "://" + c.Request.Host
}
