package repositories

import "testing"

// Block is idempotent, Unblock removes it, and a user cannot block themself.
func TestUserBlocks(t *testing.T) {
	db := openPulseTestDB(t)
	f := newPulseFixture(t, db)
	repo := NewUserBlockRepository(db)
	t.Cleanup(func() { db.Exec(`DELETE FROM user_blocks WHERE blocker_id = $1`, f.userID) })

	for i := 0; i < 2; i++ {
		if err := repo.Block(f.userID, f.otherID); err != nil {
			t.Fatalf("block #%d: %v", i+1, err)
		}
	}
	ids, err := repo.BlockedIDs(f.userID)
	if err != nil || len(ids) != 1 || ids[0] != f.otherID {
		t.Fatalf("BlockedIDs = %v, %v; want [%d]", ids, err, f.otherID)
	}
	if err := repo.Block(f.userID, f.userID); err == nil {
		t.Fatal("self-block: want error")
	}
	if err := repo.Unblock(f.userID, f.otherID); err != nil {
		t.Fatalf("unblock: %v", err)
	}
	if ids, _ := repo.BlockedIDs(f.userID); len(ids) != 0 {
		t.Fatalf("after unblock: %v, want empty", ids)
	}
}
