package handlers

import (
	"log"
	"net/http"
	"strconv"

	"halalstocks/internal/repositories"

	"github.com/gin-gonic/gin"
)

// UserBlocksHandler serves /api/me/blocks (App Store 1.2: users can block
// abusive users). The app hides blocked users' content on its side.
type UserBlocksHandler struct {
	blocks *repositories.UserBlockRepository
}

func NewUserBlocksHandler(blocks *repositories.UserBlockRepository) *UserBlocksHandler {
	return &UserBlocksHandler{blocks: blocks}
}

// List — GET /api/me/blocks → {"blockedUserIds": [..]}
func (h *UserBlocksHandler) List(c *gin.Context) {
	userID, ok := requireUserID(c)
	if !ok {
		return
	}
	ids, err := h.blocks.BlockedIDs(userID)
	if err != nil {
		log.Printf("[blocks] %v", err)
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Could not load blocked users."})
		return
	}
	c.JSON(http.StatusOK, gin.H{"blockedUserIds": ids})
}

// Block — POST /api/me/blocks/:userId
func (h *UserBlocksHandler) Block(c *gin.Context) {
	h.change(c, h.blocks.Block)
}

// Unblock — DELETE /api/me/blocks/:userId
func (h *UserBlocksHandler) Unblock(c *gin.Context) {
	h.change(c, h.blocks.Unblock)
}

func (h *UserBlocksHandler) change(c *gin.Context, apply func(blocker, blocked int64) error) {
	userID, ok := requireUserID(c)
	if !ok {
		return
	}
	target, err := strconv.ParseInt(c.Param("userId"), 10, 64)
	if err != nil || target <= 0 || target == userID {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Invalid user."})
		return
	}
	if err := apply(userID, target); err != nil {
		log.Printf("[blocks] %v", err)
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Could not update block."})
		return
	}
	c.Status(http.StatusNoContent)
}
