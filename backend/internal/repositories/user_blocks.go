package repositories

import (
	"database/sql"
	"fmt"
)

// UserBlockRepository stores who blocked whom (mig 0065). The app hides a
// blocked user's posts, comments, reels and chat messages from the blocker.
type UserBlockRepository struct {
	db *sql.DB
}

func NewUserBlockRepository(db *sql.DB) *UserBlockRepository {
	return &UserBlockRepository{db: db}
}

// Block records that blocker blocked blocked. Repeating it is a no-op.
func (r *UserBlockRepository) Block(blocker, blocked int64) error {
	_, err := r.db.Exec(`
		INSERT INTO user_blocks (blocker_id, blocked_id) VALUES ($1, $2)
		ON CONFLICT DO NOTHING`, blocker, blocked)
	if err != nil {
		return fmt.Errorf("block user %d by %d: %w", blocked, blocker, err)
	}
	return nil
}

// Unblock removes the block, if any.
func (r *UserBlockRepository) Unblock(blocker, blocked int64) error {
	_, err := r.db.Exec(`DELETE FROM user_blocks WHERE blocker_id = $1 AND blocked_id = $2`, blocker, blocked)
	if err != nil {
		return fmt.Errorf("unblock user %d by %d: %w", blocked, blocker, err)
	}
	return nil
}

// BlockedIDs lists the users blocker has blocked, newest first.
func (r *UserBlockRepository) BlockedIDs(blocker int64) ([]int64, error) {
	rows, err := r.db.Query(`
		SELECT blocked_id FROM user_blocks WHERE blocker_id = $1
		ORDER BY created_at DESC LIMIT 1000`, blocker)
	if err != nil {
		return nil, fmt.Errorf("list blocks of %d: %w", blocker, err)
	}
	defer rows.Close()
	ids := []int64{}
	for rows.Next() {
		var id int64
		if err := rows.Scan(&id); err != nil {
			return nil, fmt.Errorf("scan block of %d: %w", blocker, err)
		}
		ids = append(ids, id)
	}
	return ids, rows.Err()
}
