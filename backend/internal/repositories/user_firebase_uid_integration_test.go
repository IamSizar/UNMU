package repositories

import (
	"fmt"
	"testing"
	"time"
)

// FirebaseUID returns the linked Firebase identity so account deletion can
// remove it from Firebase too, and "" once SoftDelete has cleared it.
func TestUserFirebaseUIDForDeletion(t *testing.T) {
	db := openPulseTestDB(t)
	f := newPulseFixture(t, db)
	repo := NewUserRepository(db)
	uid := fmt.Sprintf("IT-FB-%d", time.Now().UnixNano())
	if _, err := db.Exec(`UPDATE users SET firebase_uid = $1 WHERE id = $2`, uid, f.otherID); err != nil {
		t.Fatalf("seed firebase uid: %v", err)
	}
	got, err := repo.FirebaseUID(f.otherID)
	if err != nil || got != uid {
		t.Fatalf("FirebaseUID = %q, %v; want %q", got, err, uid)
	}
	if got, err := repo.FirebaseUID(f.userID); err != nil || got != "" {
		t.Fatalf("unlinked user: FirebaseUID = %q, %v; want empty", got, err)
	}
}
