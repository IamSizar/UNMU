package handlers

import (
	"net/http"

	"halalstocks/internal/moderation"

	"github.com/gin-gonic/gin"
)

// rejectObjectionable answers 422 and returns true when any text contains
// a blocked word (App Store guideline 1.2).
func rejectObjectionable(c *gin.Context, texts ...string) bool {
	for _, t := range texts {
		if moderation.Objectionable(t) {
			c.JSON(http.StatusUnprocessableEntity, gin.H{
				"error": "This contains language that isn't allowed. Please edit it and try again.",
				"code":  "OBJECTIONABLE_CONTENT",
			})
			return true
		}
	}
	return false
}
