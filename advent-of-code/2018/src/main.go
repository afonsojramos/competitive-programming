package main

import (
	"log"
	"os"
)

var days = map[string]func(string){
	"1":  solveDay01,
	"2":  solveDay02,
	"3":  solveDay03,
	"4":  solveDay04,
	"5":  solveDay05,
	"7":  solveDay07,
	"8":  solveDay08,
	"9":  solveDay09,
	"10": solveDay10,
	"11": solveDay11,
	"12": solveDay12,
	"13": solveDay13,
	"14": solveDay14,
}

func main() {
	log.SetFlags(0)
	if len(os.Args) != 3 {
		log.Fatal("usage: go run . <day> <input-file>")
	}
	day, path := os.Args[1], os.Args[2]
	solve, ok := days[day]
	if !ok {
		log.Fatalf("unsupported day %q (available: 1-5, 7-14)", day)
	}

	info, err := os.Stat(path)
	if err != nil {
		log.Fatal(err)
	}
	if !info.Mode().IsRegular() {
		log.Fatalf("%s is not a regular file", path)
	}

	input, err := os.ReadFile(path)
	if err != nil {
		log.Fatal(err)
	}
	solve(string(input))
}
