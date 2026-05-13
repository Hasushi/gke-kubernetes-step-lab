package main

import "testing"

func TestGetenv(t *testing.T) {
	t.Setenv("SAMPLE_KEY", "value")

	if got := getenv("SAMPLE_KEY", "fallback"); got != "value" {
		t.Fatalf("expected value, got %s", got)
	}

	if got := getenv("MISSING_KEY", "fallback"); got != "fallback" {
		t.Fatalf("expected fallback, got %s", got)
	}
}
