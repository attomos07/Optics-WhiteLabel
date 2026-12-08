package admin

import (
	"errors"
	"log"
	"net/http"
	"strconv"

	"github.com/gin-gonic/gin"

	"avante-optics/models"
)

// SUCURSALES (Admin → Configuración): cada óptica da de alta las suyas.
//   - GET    /api/admin/sucursales           todas (activas e inactivas)
//   - POST   /api/admin/sucursales           {label, direccion, telefono, whatsapp, mapa}
//   - PUT    /api/admin/sucursales/:id       mismos campos + activa
//   - DELETE /api/admin/sucursales/:id       solo si nadie la usa
//   - PUT    /api/admin/sucursales-orden     {ids: [..]}

func ListSucursales(c *gin.Context) {
	c.JSON(http.StatusOK, gin.H{"items": models.AdminListSucursales()})
}

func sucursalErr(c *gin.Context, where string, err error) {
	switch {
	case errors.Is(err, models.ErrSucursalNombre):
		c.JSON(http.StatusBadRequest, gin.H{"error": "Escribe el nombre de la sucursal."})
	case errors.Is(err, models.ErrSucursalNotFound):
		c.JSON(http.StatusNotFound, gin.H{"error": "Esa sucursal ya no existe."})
	case errors.Is(err, models.ErrSucursalUltima):
		c.JSON(http.StatusConflict, gin.H{"error": "Debe quedar al menos una sucursal activa."})
	default:
		log.Printf("admin.%s: %v", where, err)
		c.JSON(http.StatusInternalServerError, gin.H{"error": "No se pudo guardar la sucursal. Intenta de nuevo."})
	}
}

func CreateSucursal(c *gin.Context) {
	var in models.SucursalInput
	if err := c.ShouldBindJSON(&in); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Datos inválidos."})
		return
	}
	s, err := models.CreateSucursal(in)
	if err != nil {
		sucursalErr(c, "CreateSucursal", err)
		return
	}
	c.JSON(http.StatusOK, gin.H{"item": s})
}

func UpdateSucursal(c *gin.Context) {
	id, err := strconv.ParseInt(c.Param("id"), 10, 64)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Sucursal inválida."})
		return
	}
	var in models.SucursalInput
	if err := c.ShouldBindJSON(&in); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Datos inválidos."})
		return
	}
	if err := models.UpdateSucursal(id, in); err != nil {
		sucursalErr(c, "UpdateSucursal", err)
		return
	}
	c.JSON(http.StatusOK, gin.H{"ok": true})
}

func DeleteSucursal(c *gin.Context) {
	id, err := strconv.ParseInt(c.Param("id"), 10, 64)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Sucursal inválida."})
		return
	}
	n, err := models.DeleteSucursal(id)
	if errors.Is(err, models.ErrSucursalEnUso) {
		c.JSON(http.StatusConflict, gin.H{"error": "No se puede eliminar: tiene " + strconv.Itoa(n) + " cuenta(s) o vacante(s) asignadas. Cámbialas de sucursal o desactívala.", "en_uso": n})
		return
	}
	if err != nil {
		sucursalErr(c, "DeleteSucursal", err)
		return
	}
	c.JSON(http.StatusOK, gin.H{"ok": true})
}

func MoveSucursales(c *gin.Context) {
	var in struct {
		IDs []int64 `json:"ids"`
	}
	if err := c.ShouldBindJSON(&in); err != nil || len(in.IDs) == 0 {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Orden inválido."})
		return
	}
	if err := models.MoveSucursales(in.IDs); err != nil {
		sucursalErr(c, "MoveSucursales", err)
		return
	}
	c.JSON(http.StatusOK, gin.H{"ok": true})
}
