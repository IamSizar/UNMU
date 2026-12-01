package moderation

import "testing"

func TestObjectionable(t *testing.T) {
	cases := []struct {
		text string
		want bool
	}{
		{"This stock looks halal to me", false},
		{"Scunthorpe and classic assessments are fine", false},
		{"you are a fucking idiot", true},
		{"F U C K this", false}, // spaced letters are not caught; reports cover them
		{"SHIT company", true},
		{"يا كلب", true},
		{"شركة جيدة", false},
		{"", false},
	}
	for _, c := range cases {
		if got := Objectionable(c.text); got != c.want {
			t.Errorf("Objectionable(%q) = %v, want %v", c.text, got, c.want)
		}
	}
}
