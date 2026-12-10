package main

import (
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"testing"
)

func TestDayRunner(t *testing.T) {
	dir := t.TempDir()
	binary := filepath.Join(dir, "aoc")
	if output, err := exec.Command("go", "build", "-o", binary, ".").CombinedOutput(); err != nil {
		t.Fatalf("build runner: %v\n%s", err, output)
	}

	for _, test := range []struct {
		day, input, want string
	}{
		{"7", "Step A must be finished before step B can begin.", "AB\n60 A\n61 B\nAB 123"},
		{"13", "><", "1,0"},
		{"14", "01245", "5"},
	} {
		t.Run(test.day, func(t *testing.T) {
			path := filepath.Join(t.TempDir(), "sample input.txt")
			if err := os.WriteFile(path, []byte(test.input), 0600); err != nil {
				t.Fatal(err)
			}
			cmd := exec.Command(binary, test.day, path)
			cmd.Dir = dir
			output, err := cmd.CombinedOutput()
			if err != nil {
				t.Fatalf("run day %s: %v\n%s", test.day, err, output)
			}
			if !strings.Contains("\n"+string(output), "\n"+test.want+"\n") {
				t.Fatalf("day %s output %q, want %q", test.day, output, test.want)
			}
		})
	}
}
