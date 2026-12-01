// Package moderation holds a minimal objectionable-word filter for user
// posts, comments and chat (App Store guideline 1.2 asks for a method to
// filter objectionable material). It is a first line only: reports and
// the admin review queue handle everything the list misses.
package moderation

import (
	"strings"
	"unicode"
)

// blockedWords are matched as whole words, case-insensitively.
var blockedWords = map[string]bool{
	// English profanity and slurs.
	"fuck": true, "fucking": true, "fucker": true, "motherfucker": true,
	"shit": true, "bullshit": true, "bitch": true, "cunt": true,
	"asshole": true, "bastard": true, "dick": true, "pussy": true,
	"whore": true, "slut": true, "nigger": true, "nigga": true,
	"faggot": true, "retard": true, "porn": true,
	// Arabic insults.
	"كلب": true, "حمار": true, "حقير": true, "عاهرة": true, "شرموطة": true,
	"قحبة": true, "منيك": true, "زبي": true, "خول": true, "كس": true,
}

// Objectionable reports whether text contains a blocked word.
func Objectionable(text string) bool {
	words := strings.FieldsFunc(strings.ToLower(text), func(r rune) bool {
		return !unicode.IsLetter(r) && !unicode.IsNumber(r)
	})
	for _, w := range words {
		if blockedWords[w] {
			return true
		}
	}
	return false
}
